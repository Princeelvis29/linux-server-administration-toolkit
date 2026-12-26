#!/usr/bin/env bash
# Read-only host resource checks. Exit: 0 healthy, 1 warning, 2 invalid/unavailable.
set -euo pipefail
export LC_ALL=C
usage() { printf '%s\n' 'Usage: healthcheck.sh [--path PATH] [--disk-warn 1..100] [--mem-warn 1..100] [--service UNIT]'; }
fail() { printf 'ERROR: %s\n' "$*" >&2; exit 2; }
path='/'
disk_warn=85
mem_warn=90
services=()
percent() { [[ $1 =~ ^[0-9]{1,3}$ ]] && (( 10#$1 >= 1 && 10#$1 <= 100 )); }
while (( $# )); do
  case "$1" in
    --help|-h) usage; exit 0 ;;
    --path) (( $# >= 2 )) || fail 'Missing path'; path=$2; shift 2 ;;
    --disk-warn) (( $# >= 2 )) && percent "$2" || fail 'Invalid disk threshold'; disk_warn=$((10#$2)); shift 2 ;;
    --mem-warn) (( $# >= 2 )) && percent "$2" || fail 'Invalid memory threshold'; mem_warn=$((10#$2)); shift 2 ;;
    --service) (( $# >= 2 )) || fail 'Missing service name'; [[ $2 =~ ^[A-Za-z0-9][A-Za-z0-9_.@-]{0,120}$ ]] || fail 'Invalid service name'; services+=("$2"); shift 2 ;;
    *) fail 'Unknown option; see --help' ;;
  esac
done
[[ -e "$path" ]] || fail 'Selected filesystem path does not exist'
[[ -r /proc/meminfo ]] || fail 'Linux /proc/meminfo unavailable'
disk="$(df -P -- "$path" | awk 'NR == 2 {gsub(/%/, "", $5); print $5}')"
[[ $disk =~ ^[0-9]+$ ]] || fail 'Could not parse disk usage'
mem="$(awk '/^MemTotal:/ {t=$2} /^MemAvailable:/ {a=$2; seen=1} END {if(t>0 && seen && a>=0 && a<=t) printf "%d", (t-a)*100/t; else exit 2}' /proc/meminfo)" || fail 'Could not parse memory usage'
[[ $mem =~ ^[0-9]+$ ]] || fail 'Memory usage unavailable'
status=0
check() {
  local kind=$1 value=$2 threshold=$3 grade=OK
  if (( value >= threshold )); then grade=WARN; status=1; fi
  printf '%s=%s%% threshold=%s%% status=%s\n' "$kind" "$value" "$threshold" "$grade"
}
printf '%s\n' 'ARKTECH read-only host health report'
check disk_used "$disk" "$disk_warn"
check memory_used "$mem" "$mem_warn"
if [[ -r /proc/loadavg ]]; then
  read -r load1 load5 load15 _ < /proc/loadavg
  printf 'load_average=%s,%s,%s\n' "$load1" "$load5" "$load15"
fi
for service in "${services[@]}"; do
  command -v systemctl >/dev/null || fail 'systemctl unavailable'
  if systemctl is-active --quiet "$service"; then
    printf 'service=%s status=ACTIVE\n' "$service"
  else
    printf 'service=%s status=NOT_ACTIVE_OR_UNAVAILABLE\n' "$service"; status=1
  fi
done
printf 'result=%s\n' "$([[ $status -eq 0 ]] && printf OK || printf WARN)"
exit "$status"
