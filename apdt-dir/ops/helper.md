# Optional: the helper adapter (a temporary alter ego for a resident role)

A helper is a temporary execution alter ego of a resident pane role (`apdt-dir` / `apdt-dm` / `apdt-am` / `apdt-tm`), **not a role**: it appears in neither the contract's (契约) `skills:` nor `naming.roles`, it has no `run_id` of its own, and it uses the principal body's skill (`apdt-dm-helper` loads `apdt-dm`). Use one only when the backlog can be split off independently, the extra capacity pays off, and the principal body is still busy with other work; whether to spawn (派生) is the principal body's call.

Criterion (observable, ruled on 2026-11-04): the principal body's pane is in a working state, and the same role has ≥1 backlog item left unprocessed for more than 10 minutes; the old rule of thumb — "overwhelmed / reports piling up / backlog still open, all three at once" — is retired because it had no observable criterion.

## Spawn → assign work → report back and review

```bash
bash apdt-dir/scripts/spawn-helper.sh <apdt-dir|apdt-dm|apdt-am> "<任务>"
bash apdt-dir/scripts/helper-report.sh <本体角色> <回报正文文件>   # run on the helper side
bash apdt-dir/scripts/close-helper.sh <apdt-dir|apdt-dm|apdt-am>      # reaped on the principal body side
```

- **Spawn**: the platform is decided by `runtime-detect.sh`; herdr and orca **both support it**.
  - **The harness is inherited from the principal body** (fixed 2026-12-07): `harness-detect.sh` checks the session this process lives in ⇒ column 4 of the registry `.apdt/panes.tsv` ⇒ and only then falls back to `codebuddy` (on fallback it warns on stderr and suggests an explicit `--harness`). The old behaviour always fell back to `codebuddy` (nobody in the repo sets `APDT_HARNESS`), so when the principal body ran claudecode/codex/pi, the helper it spawned loaded the wrong skills and the wrong permission tier. Running with `--dry-run` prints `harness=<name>（来源=explicit|detected|registry|default）`.
  - herdr: inside the tab that holds the spawner's own pane, split downwards from the spawner's pane, labelled `{角色}-helper` (must be run inside the spawner's pane).
  - orca: `orca terminal create` starts a terminal titled `{角色}-helper` and registers it in the reap ledger `.apdt/orca-terminals.tsv` and the addressing registry `.apdt/panes.tsv`; under headless, `set-pane-title` is unreliable, so the registry is the authority for identity.
  - Bare runs (`none`) have no helper, and `unknown` (the two platforms' markers conflict) is refused outright rather than guessed.
- **Assign work**: the task is handed over **once**, together with the spawn, spelling out the inputs, the boundaries, the artifacts and the report; after that, send nothing further to its input box. The skill is the principal body's (`apdt-dir`→`apdt-dir` / `apdt-dm`→`apdt-dm` / `apdt-am`→`apdt-am`).
- **Report back and review**: by default a helper has no inbox (收件箱) of its own and receives nothing; its results are written back **one-way** to the principal body with `helper-report.sh` (`inbox/<principal body>/`, direction `{角色}-helper2{角色}`, no doorbell); the principal body scans its inbox, verifies and books the results itself — the conclusion belongs to the principal body.
- **It carries no independent adjudication**: the four powers of merge, push, rollback and release can never be transferred and are always executed by the `apdt-dm` principal body; hardware device write operations likewise belong to the principal body. Shared device operations still follow project authorization.

When it is done, reap it with `close-helper.sh` (herdr closes the pane; orca runs `terminal close` and clears the registry row). Before closing, confirm the results are booked, the workspace is cleaned up and the related messages are closed out; keep the spawner's pane / terminal and do not take other resources down with it. Orphan reaping: `orca-reap.sh` handles them uniformly from the ledger.

## Trigger surface: who actually makes "the backlog is visible" happen

F1's `ROLE_BACKLOG` is only produced when `monitor-tick.sh` **runs periodically**; the script never runs by itself.
**The system crontab is not modified by default** (it is shared state and needs a user ruling). The duty to trigger belongs to **the on-duty DIR of the project that enabled helper (or that project's maintainer)** (触发义务归启用 helper 的项目的当班 DIR):

- When someone is on duty, DIR runs `bash apdt-dir/scripts/monitor-tick.sh --root <项目根>` manually once before starting a round of dispatch (派发);
  repeat it as needed if the round is long. Once `ROLE_BACKLOG` names a role, that resident role's principal body decides whether to spawn a helper —
  the sentinel does not decide for it.
- When periodic automation is wanted, DIR **asks the user to rule on it** first and only then runs `monitor-install.sh`; cron must not be installed on the user's behalf without such a ruling.
- The WARN gate (门) A20 in `apdt-dir/checks/` verifies this responsibility: if helper is enabled, `monitor-tick.sh` is not on cron,
  and this doc does not state who is responsible for mounting it manually, it reports WARN (non-blocking) as a reminder to name an owner.
