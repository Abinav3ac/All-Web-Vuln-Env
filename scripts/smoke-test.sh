#!/usr/bin/env bash
# Lightweight liveness check: confirms each lab's HTTP endpoint answers.
# This is NOT a vulnerability check - it only proves the container started,
# bound its port, and is serving something. Run after `make up` /
# `make up-legacy` / any of the per-lab `make <name>` targets.
#
# ROOT_TARGETS are everything in docker-compose.yml, started by root Compose
# `docker compose up --build` - a failure here is a real problem and makes
# this script (and `make check`) exit non-zero.
#
# UPSTREAM_TARGETS are crAPI / PyGoat / VulnerableApp / DVWS, which use their
# own Compose files and start through `make up-all` or individual Make targets.
# Not having started them yet is normal, so they are reported as skipped by
# default. Pass --strict after `make up-all` to require all 13 endpoints.
set -uo pipefail

strict=0
[[ "${1:-}" == "--strict" ]] && strict=1

declare -A ROOT_TARGETS=(
  ["juice-shop"]="http://127.0.0.1:3010/"
  ["dvwa"]="http://127.0.0.1:8080/login.php"
  ["bwapp"]="http://127.0.0.1:8081/install.php"
  ["mutillidae"]="http://127.0.0.1:8082/index.php"
  ["nodegoat"]="http://127.0.0.1:4000/"
  ["dvna"]="http://127.0.0.1:9090/"
  ["dvga"]="http://127.0.0.1:5013/"
  ["brokencrystals"]="http://127.0.0.1:8092/"
  ["hackazon"]="http://127.0.0.1:8086/"
)

declare -A UPSTREAM_TARGETS=(
  ["crapi"]="http://127.0.0.1:8888/"
  ["pygoat"]="http://127.0.0.1:8000/"
  ["vulnerableapp"]="http://127.0.0.1:8085/"
  ["dvws-node"]="http://127.0.0.1:8087/"
)

check_one() {
  local name="$1" url="$2"
  # curl's -w already writes "000" on total connection failure (refused,
  # timeout, DNS, etc) - it does this REGARDLESS of curl's own exit code,
  # so don't also `|| echo "000"` here: that doubles up into "000000" on
  # every real failure. Only fall back if curl produced no output at all.
  local code
  # Follow redirects so a 301 to a dead TLS endpoint is not reported as a
  # healthy lab. Keep the final response code, which becomes 000 if a redirect
  # target cannot be reached (for example, HTTP redirected to HTTPS on a
  # port that only publishes HTTP).
  code=$(curl -s -L -o /dev/null -w "%{http_code}" --max-time 10 "$url" 2>/dev/null)
  code="${code:-000}"
  # Mutillidae's database-offline diagnostic page returns HTTP 200, so check
  # its body as well as the status to catch a broken DB hostname/network.
  if [[ "$name" == "mutillidae" ]] && \
     curl -s -L --max-time 10 "$url" 2>/dev/null | grep -Eqi 'database server at .* appears to be offline'; then
    code=000
  fi
  printf "%s\t%s\t%s\t%s\n" "$name" "$url" "$code"
}

fail=0

echo "-- root Compose labs --"
for name in "${!ROOT_TARGETS[@]}"; do
  IFS=$'\t' read -r n url code < <(check_one "$name" "${ROOT_TARGETS[$name]}")
  if [[ "$code" =~ ^(2|3)[0-9]{2}$ ]]; then
    printf "OK    %-16s %-45s [%s]\n" "$n" "$url" "$code"
  else
    printf "FAIL  %-16s %-45s [%s]\n" "$n" "$url" "$code"
    fail=1
  fi
done

echo
echo "-- upstream Compose labs (started by 'make up-all') --"
for name in "${!UPSTREAM_TARGETS[@]}"; do
  IFS=$'\t' read -r n url code < <(check_one "$name" "${UPSTREAM_TARGETS[$name]}")
  if [[ "$code" =~ ^(2|3)[0-9]{2}$ ]]; then
    printf "OK    %-16s %-45s [%s]\n" "$n" "$url" "$code"
  elif [[ "$strict" -eq 1 ]]; then
    printf "FAIL  %-16s %-45s [%s]\n" "$n" "$url" "$code"
    fail=1
  else
    target="$name"
    [[ "$name" == "dvws-node" ]] && target="dvws"
    printf "SKIP  %-16s %-45s [not started - run 'make %s']\n" "$n" "$url" "$target"
  fi
done

exit $fail
