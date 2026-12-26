#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf -- "$tmp"' EXIT
pass=0
check() {
  local name=$1 expected=$2; shift 2
  local actual=0
  "$@" >"$tmp/output" 2>&1 || actual=$?
  if [[ "$actual" != "$expected" ]]; then
    printf 'FAIL %s (expected %s, got %s)\n' "$name" "$expected" "$actual" >&2
    cat "$tmp/output" >&2
    exit 1
  fi
  printf 'PASS %s\n' "$name"
  pass=$((pass + 1))
}
for script in "$ROOT"/bin/*.sh "$ROOT"/tests/*.sh; do bash -n "$script"; done
printf 'test backup content\n' > "$tmp/backup file.txt"
expected="$(sha256sum < "$tmp/backup file.txt")"; expected="${expected%% *}"
check 'backup matches' 0 bash "$ROOT/bin/verify-backup.sh" "$tmp/backup file.txt" "$expected"
check 'backup mismatch' 1 bash "$ROOT/bin/verify-backup.sh" "$tmp/backup file.txt" "$(printf '%064d' 0)"
check 'invalid digest' 2 bash "$ROOT/bin/verify-backup.sh" "$tmp/backup file.txt" invalid
check 'missing file' 2 bash "$ROOT/bin/verify-backup.sh" "$tmp/missing" "$expected"
check 'invalid threshold' 2 bash "$ROOT/bin/healthcheck.sh" --disk-warn 101
check 'missing path' 2 bash "$ROOT/bin/healthcheck.sh" --path "$tmp/missing"
check 'invalid service name' 2 bash "$ROOT/bin/healthcheck.sh" --service '-bad'
check 'reject URL as DNS host' 2 bash "$ROOT/bin/dns-check.sh" 'https://example.invalid'
check 'reject option-like DNS host' 2 bash "$ROOT/bin/dns-check.sh" '--help.invalid'
check 'local resolver' 0 bash "$ROOT/bin/dns-check.sh" localhost
# A full disk or memory is an allowed warning; verify report shape without forcing status.
actual=0
bash "$ROOT/bin/healthcheck.sh" --path "$tmp" --disk-warn 100 --mem-warn 100 > "$tmp/health" || actual=$?
[[ $actual == 0 || $actual == 1 ]]
grep -q '^disk_used=' "$tmp/health"
grep -q '^memory_used=' "$tmp/health"
grep -q '^result=' "$tmp/health"
pass=$((pass+1))
printf 'PASS read-only resource report\nAll %d checks passed.\n' "$pass"
