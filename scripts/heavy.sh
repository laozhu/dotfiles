#!/usr/bin/env bash
# Run a resource-heavy command once a machine-wide slot is free and CPU, memory and disk have headroom.
set -uo pipefail

slots=${HEAVY_SLOTS:-1}
ncpu=$(sysctl -n hw.ncpu)
max_load=${HEAVY_MAX_LOAD:-$((ncpu * 4 / 3))}
min_avail_gb=${HEAVY_MIN_AVAIL_GB:-8}
max_swapout_pages=${HEAVY_MAX_SWAPOUT_PAGES:-200}
max_disk_mbs=${HEAVY_MAX_DISK_MBS:-400}
dir=${HEAVY_DIR:-$HOME/.cache/heavy}
poll=${HEAVY_POLL_SECONDS:-10}

usage() { echo "usage: heavy <command> [args...] | heavy --check" >&2; }

vm() { vm_stat | awk -v k="$1" -F: '$1 == k { gsub(/[ .]/, "", $2); print $2 }'; }

# Prints why the machine is busy, or nothing when it has headroom. Takes about 2 seconds.
busy_reason() {
  local load page s0 s1 disk avail reasons=()
  load=$(sysctl -n vm.loadavg | awk '{ print $2 }')
  page=$(sysctl -n hw.pagesize)
  s0=$(vm Swapouts)
  disk=$(iostat -d -c 2 -w 2 | awk 'NR > 3 { mbs = 0; for (i = 3; i <= NF; i += 3) mbs += $i } END { printf "%d", mbs }')
  s1=$(vm Swapouts)
  avail=$((($(vm "Pages free") + $(vm "Pages inactive") + $(vm "Pages speculative")) * page / 1073741824))
  awk -v l="$load" -v m="$max_load" 'BEGIN { exit !(l >= m) }' && reasons+=("load $load >= $max_load")
  [ $((s1 - s0)) -le "$max_swapout_pages" ] || reasons+=("swapping out $((s1 - s0)) pages in 2s")
  [ "$avail" -ge "$min_avail_gb" ] || reasons+=("available memory ${avail}GB < ${min_avail_gb}GB")
  [ "$disk" -lt "$max_disk_mbs" ] || reasons+=("disk ${disk}MB/s >= ${max_disk_mbs}MB/s")
  if [ ${#reasons[@]} -gt 0 ]; then
    local IFS=';'
    echo "${reasons[*]}" | sed 's/;/, /g'
  fi
}

case "${1:-}" in
  "")
    usage
    exit 2
    ;;
  --check)
    reason=$(busy_reason)
    echo "${reason:-ok}"
    [ -z "$reason" ]
    exit
    ;;
  # Runs inside the slot lock: refuse with 75 when busy, otherwise mark the start and run.
  __locked)
    marker=$2
    shift 2
    reason=$(busy_reason)
    if [ -n "$reason" ]; then
      echo "$reason" >"$marker.busy"
      exit 75
    fi
    : >"$marker"
    HEAVY_HELD=1 exec "$@"
    ;;
esac

# A heavy command started by another one already holds a slot; queueing again would deadlock.
[ -z "${HEAVY_HELD:-}" ] || exec "$@"

mkdir -p "$dir"
marker="$dir/started.$$"
trap 'rm -f "$marker" "$marker.busy"' EXIT
last_note=0

while :; do
  reason=
  for i in $(seq 1 "$slots"); do
    # lockf also exits 75 when the slot is taken; the marker tells that apart from the command's own status.
    lockf -s -k -t 0 "$dir/slot-$i" "$0" __locked "$marker" "$@"
    status=$?
    [ -e "$marker" ] && exit "$status"
    if [ -e "$marker.busy" ]; then
      reason=$(cat "$marker.busy")
      rm -f "$marker.busy"
      break
    fi
  done
  now=$(date +%s)
  if [ $((now - last_note)) -ge 60 ]; then
    echo "heavy: queued - ${reason:-all $slots slot(s) in use}" >&2
    last_note=$now
  fi
  sleep "$poll"
done
