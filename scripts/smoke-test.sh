#!/usr/bin/env bash
# Lightweight liveness check: confirms each lab's HTTP endpoint answers.
# This is NOT a vulnerability check - it only proves the container started,
# bound its port, and is serving something. Run after `make up` /
# `make up-legacy` / any of the per-lab `make <name>` targets.
#
# CORE_TARGETS are everything in docker-compose.yml, started by a bare
# `docker compose up --build` - a failure here is a real problem and makes
# this script (and `make check`) exit non-zero.
#
# HEAVY_TARGETS are crAPI / PyGoat / VulnerableApp, which live outside
# docker-compose.yml and only start via `make crapi` / `make pygoat` /
# `make vulnerableapp` after `git submodule update --init --recursive`. Not
# having started them yet is the NORMAL, default state, not a bug - so
# these are reported for information only and never affect the exit code.
# Pass --strict to also fail on these, e.g. right after you've started one
# on purpose and want to confirm it came up.
set -uo pipefail

strict=0
[[ "${1:-}" == "--strict" ]] && strict=1

declare -A CORE_TARGETS=(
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

declare -A HEAVY_TARGETS=(
  ["crapi"]="http://127.0.0.1:8888/"
  ["pygoat"]="http://127.0.0.1:8000/"
  ["vulnerableapp"]="http://127.0.0.1:80/"
)

check_one() {
  local name="$1" url="$2"
  # curl's -w already writes "000" on total connection failure (refused,
  # timeout, DNS, etc) - it does this REGARDLESS of curl's own exit code,
  # so don't also `|| echo "000"` here: that doubles up into "000000" on
  # every real failure. Only fall back if curl produced no output at all.
  local code
  code=$(curl -s -o /dev/null -w "%{http_code}" --max-time 5 "$url" 2>/dev/null)
  code="${code:-000}"
  printf "%s\t%s\t%s\t%s\n" "$name" "$url" "$code"
}

fail=0

echo "-- core labs (docker compose up --build) --"
for name in "${!CORE_TARGETS[@]}"; do
  IFS=$'\t' read -r n url code < <(check_one "$name" "${CORE_TARGETS[$name]}")
  if [[ "$code" =~ ^(2|3)[0-9]{2}$ ]]; then
    printf "OK    %-16s %-45s [%s]\n" "$n" "$url" "$code"
  else
    printf "FAIL  %-16s %-45s [%s]\n" "$n" "$url" "$code"
    fail=1
  fi
done

echo
echo "-- heavy labs (only if started separately via 'make <name>') --"
for name in "${!HEAVY_TARGETS[@]}"; do
  IFS=$'\t' read -r n url code < <(check_one "$name" "${HEAVY_TARGETS[$name]}")
  if [[ "$code" =~ ^(2|3)[0-9]{2}$ ]]; then
    printf "OK    %-16s %-45s [%s]\n" "$n" "$url" "$code"
  elif [[ "$strict" -eq 1 ]]; then
    printf "FAIL  %-16s %-45s [%s]\n" "$n" "$url" "$code"
    fail=1
  else
    printf "SKIP  %-16s %-45s [not started - run 'make %s']\n" "$n" "$url" "$n"
  fi
done

exit $fail
