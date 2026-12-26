#!/usr/bin/env bash
# Verify a local file against a known SHA-256 without writing or restoring anything.
set -euo pipefail
export LC_ALL=C
if [[ ${1:-} == --help || ${1:-} == -h ]]; then
  printf '%s\n' 'Usage: verify-backup.sh FILE EXPECTED_SHA256'; exit 0
fi
if (( $# != 2 )); then printf '%s\n' 'ERROR: expected FILE and SHA-256' >&2; exit 2; fi
file=$1 expected=$2
if [[ ! -f "$file" || ! -r "$file" ]]; then printf '%s\n' 'ERROR: unreadable regular file' >&2; exit 2; fi
if [[ ! $expected =~ ^[A-Fa-f0-9]{64}$ ]]; then printf '%s\n' 'ERROR: invalid SHA-256' >&2; exit 2; fi
command -v sha256sum >/dev/null || { printf '%s\n' 'ERROR: sha256sum unavailable' >&2; exit 2; }
# Read via stdin: avoid filename escaping and do not reveal private paths.
actual="$(sha256sum < "$file")"
actual="${actual%% *}"
if [[ ${actual,,} == ${expected,,} ]]; then
  printf '%s\n' 'backup_integrity=PASS (SHA-256 matches)'; exit 0
fi
printf '%s\n' 'backup_integrity=FAIL (SHA-256 mismatch)' >&2
exit 1
