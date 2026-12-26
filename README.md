# Linux Server Administration Toolkit

A small, read-only Bash portfolio project reflecting ARKTECH SOLUTIONS' practical hosting and infrastructure support workflow. Suitable for Linux systems, including conventional VPS and cPanel/WHM environments, without requiring root privileges.

## Commands

```bash
# Local resource checks
bash bin/healthcheck.sh --path / --disk-warn 85 --mem-warn 90

# Optional status of an explicitly named local systemd unit
bash bin/healthcheck.sh --service ssh.service

# Resolve a host using the system resolver
bash bin/dns-check.sh localhost

# Verify a locally held backup using a previously trusted digest
bash bin/verify-backup.sh ./sample-backup.tar.gz '<64-hex-digest>'

# Reproducible checks
bash tests/run-tests.sh
```

The backup command compares an existing file to a trusted digest; it does not create a backup or prove that a backup can be restored. The DNS command checks only the requested hostname and does not print the resolved addresses.

## Exit codes

| Code | Meaning |
| --- | --- |
| 0 | Healthy / verified |
| 1 | Warning / failed verification |
| 2 | Invalid arguments or unavailable prerequisite |

## Design

- Bash strict mode, argument validation and quoted paths.
- No root, destructive commands, automatic remediation or service restarts.
- No hard-coded production hosts, IPs, access tokens, passwords or customer data.
- Read-only health, DNS and backup integrity checks.
- Reproducible local test fixtures with cleanup; GitHub Actions CI.
- [Generic incident-response workflow](docs/incident-method.md).

Requires a standard GNU/Linux userland with Bash, coreutils, awk, getent and Linux /proc. Optional service checks require systemd. On Windows, use WSL or another Linux environment.

No license grant is implied. Review the public release and choose a license before distributing.
