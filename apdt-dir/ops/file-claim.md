# Optional: multi-writer file claims

Only enable this when several roles must share the same file and it cannot be split; a single-writer workspace needs no locking ceremony.

```bash
bash apdt-dir/scripts/file-claim.sh check|claim|release <path> <owner>
bash apdt-dir/scripts/file-claim.sh list
```

- Lock records live in `locks/` in the main workspace and can be overridden with `APDT_LOCKS_DIR`; `owner` should uniquely identify the holding instance.
- `rc=3` means the path is claimed by someone else: wait, pick another path, or report to the dispatcher — never delete another party's active lock.
- The lock lifetime is configured by `APDT_CLAIM_TTL` (seconds); long-running tasks renew under that policy.
- Taking over an expired lock must record the original owner; if the other party is still writing, you may not preempt it merely because it expired.
- `inbox/` (收件箱) and `locks/` themselves are not registered; real artifacts must still respect the single-writer boundary.
