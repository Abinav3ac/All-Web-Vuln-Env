#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

clone_if_missing() {
  local name="$1" url="$2" path="$repo_root/labs/$1"
  if [[ -d "$path/.git" ]]; then
    printf 'Ready: %s\n' "$name"
    return
  fi
  if [[ -e "$path" ]] && find "$path" -mindepth 1 -maxdepth 1 -print -quit | grep -q .; then
    printf 'Refusing to overwrite non-empty labs/%s\n' "$name" >&2
    return 1
  fi
  rmdir "$path" 2>/dev/null || true
  printf 'Cloning %s into labs/%s...\n' "$url" "$name"
  git clone --depth 1 "$url" "$path"
}

clone_if_missing crapi https://github.com/OWASP/crAPI.git
clone_if_missing pygoat https://github.com/adeyosemanputra/pygoat.git
clone_if_missing vulnerableapp https://github.com/SasanLabs/VulnerableApp.git
clone_if_missing dvws-node https://github.com/snoopysecurity/dvws-node.git

for compose_file in \
  "$repo_root/labs/crapi/deploy/docker/docker-compose.yml" \
  "$repo_root/labs/pygoat/docker-compose.yml" \
  "$repo_root/labs/vulnerableapp/docker-compose.yml" \
  "$repo_root/labs/dvws-node/docker-compose.yml"; do
  if [[ ! -f "$compose_file" ]]; then
    printf 'Expected Compose file is missing: %s\n' "$compose_file" >&2
    exit 1
  fi
done

# PyGoat's image build previously created only top-level wheels, then let
# pip resolve missing dependencies against PyPI in the runtime stage. Build
# the full runtime wheel set once and install from it offline. Black and
# pre-commit are development tools; Pillow is installed by PyGoat's separate
# vulnerable Pillow lab container, so none belong in the main app image.
python3 - "$repo_root/labs/pygoat/Dockerfile" <<'PY'
from pathlib import Path
import sys

dockerfile = Path(sys.argv[1])
text = dockerfile.read_text()
old_wheel = "RUN pip wheel --no-cache-dir --no-deps -w /wheels -r requirements.txt"
old_wheel_current = (
    "RUN --mount=type=cache,target=/root/.cache/pip \\\n"
    "    sed -e '/^black==/d' -e '/^pre_commit==/d' requirements.txt > /tmp/requirements-runtime.txt \\\n"
    "    && PIP_DEFAULT_TIMEOUT=600 PIP_RETRIES=10 pip wheel -w /wheels -r /tmp/requirements-runtime.txt \\\n"
    "    && rm /tmp/requirements-runtime.txt"
)
new_wheel = (
    "RUN --mount=type=cache,target=/root/.cache/pip \\\n"
    "    sed -e '/^black==/d' -e '/^pre_commit==/d' -e '/^Pillow==/d' requirements.txt > /tmp/requirements-runtime.txt \\\n"
    "    && PIP_DEFAULT_TIMEOUT=600 PIP_RETRIES=10 pip wheel -w /wheels -r /tmp/requirements-runtime.txt \\\n"
    "    && rm /tmp/requirements-runtime.txt"
)
old_install = "RUN pip install --no-cache-dir /wheels/* \\\n    && rm -rf /wheels"
new_install = "RUN pip install --no-cache-dir --no-index /wheels/* \\\n    && rm -rf /wheels"

if old_wheel in text:
    text = text.replace(old_wheel, new_wheel, 1)
elif old_wheel_current in text:
    text = text.replace(old_wheel_current, new_wheel, 1)
elif "RUN PIP_DEFAULT_TIMEOUT=120 pip wheel --no-cache-dir -w /wheels -r requirements.txt" in text:
    text = text.replace("RUN PIP_DEFAULT_TIMEOUT=120 pip wheel --no-cache-dir -w /wheels -r requirements.txt", new_wheel, 1)
if old_install in text:
    text = text.replace(old_install, new_install, 1)

if new_wheel not in text or new_install not in text:
    raise SystemExit(f"PyGoat Dockerfile layout changed; cannot apply local build fix: {dockerfile}")

if not text.startswith("# syntax=docker/dockerfile:1.7\n"):
    text = "# syntax=docker/dockerfile:1.7\n" + text

dockerfile.write_text(text)
PY
