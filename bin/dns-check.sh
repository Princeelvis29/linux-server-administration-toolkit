#!/usr/bin/env bash
# Resolve only an explicitly supplied hostname through the local system resolver.
set -euo pipefail
export LC_ALL=C
if [[ ${1:-} == --help || ${1:-} == -h ]]; then
  printf '%s\n' 'Usage: dns-check.sh HOSTNAME'; exit 0
fi
if (( $# != 1 )); then printf '%s\n' 'ERROR: expected one hostname' >&2; exit 2; fi
host=$1
valid='^([A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?)(\.([A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?))*\.?$'
if [[ ! $host =~ $valid || ${#host} -gt 253 ]]; then
  printf '%s\n' 'ERROR: invalid hostname' >&2; exit 2
fi
command -v getent >/dev/null || { printf '%s\n' 'ERROR: getent unavailable' >&2; exit 2; }
if result="$(getent ahosts "$host")" && [[ -n "$result" ]]; then
  count="$(printf '%s\n' "$result" | awk '{print $1}' | sort -u | wc -l | tr -d ' ')"
  printf 'dns_resolution=PASS unique_addresses=%s\n' "$count"
  exit 0
fi
printf '%s\n' 'dns_resolution=FAIL' >&2
exit 1
