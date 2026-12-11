#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
heavy="$repo_dir/scripts/heavy.sh"
work="$(mktemp -d)"
trap 'pkill -f "$work" 2>/dev/null || true; rm -rf "$work"' EXIT

unset HEAVY_HELD
export HEAVY_DIR="$work/q" HEAVY_POLL_SECONDS=1
# Thresholds no machine reaches, so only the slot decides.
export HEAVY_MAX_LOAD=100000 HEAVY_MIN_AVAIL_GB=0 HEAVY_MAX_SWAPOUT_PAGES=1000000000 HEAVY_MAX_DISK_MBS=1000000

status=0
"$heavy" >/dev/null 2>&1 || status=$?
test "$status" = 2

status=0
"$heavy" false || status=$?
test "$status" = 1
status=0
"$heavy" sh -c 'exit 75' || status=$?
test "$status" = 75

"$heavy" --check | grep -Fxq ok

# Nested heavy commands reuse the outer slot instead of waiting for it.
test "$("$heavy" "$heavy" echo nested)" = nested

# The second command starts only after the first releases the only slot.
"$heavy" sh -c "echo first-start >>'$work/log'; sleep 3; echo first-end >>'$work/log'" &
sleep 1
"$heavy" sh -c "echo second-start >>'$work/log'" 2>"$work/queued"
wait
test "$(cat "$work/log")" = "$(printf 'first-start\nfirst-end\nsecond-start')"
grep -Fq 'all 1 slot(s) in use' "$work/queued"

# A busy machine keeps the command queued with the reason.
status=0
HEAVY_MAX_LOAD=0 "$heavy" --check >"$work/check" || status=$?
test "$status" = 1
grep -Fq 'load' "$work/check"
HEAVY_MAX_LOAD=0 "$heavy" touch "$work/ran" 2>"$work/busy" &
pid=$!
sleep 4
kill "$pid"
test ! -e "$work/ran"
grep -Fq 'heavy: queued - load' "$work/busy"
