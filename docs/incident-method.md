# Production incident workflow

This generic operating procedure illustrates a safe support approach without describing any live client system.

1. Establish the affected service and scope; record the observed error and time.
2. Confirm disk/memory pressure, process health and resolver behavior.
3. Review authenticated logs in the authorized environment. Never paste credentials, account paths or customer details into a public issue.
4. Compare current files/configuration against an approved baseline; select a minimal fix.
5. Verify a known-good backup and a rollback plan before any write.
6. Obtain the appropriate approval, apply the smallest targeted remediation, and verify service behavior.
7. Record the outcome with redacted evidence and separate follow-up actions.

The toolkit implements read-only diagnostic checks, not automated repair. It does not restart services, modify firewalls, change permissions, trigger backups, or perform restores.
