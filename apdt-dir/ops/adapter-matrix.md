# Optional Runtime Adapter Matrix

The main flow does not depend on this table. The capabilities below are kept as on-demand tools so that capabilities already measured in practice are not deleted, but none of them may become a prerequisite for a role to start work.

| Category | Script / doc | Activation condition |
|---|---|---|
| Inbox (收件箱) | `send-msg.sh`, `msg-take.sh`, `msg-done.sh`, `comms.md` | Cross-pane roles cannot use the native return channel |
| helper | `spawn-helper.sh`, `helper-report.sh`, `close-helper.sh`, `helper.md` | A **capacity expander** (容量扩容器) for when a resident role is short on capacity — it must be spawned (派生), never replaced by an extra subagent of the same role; it is not a channel for a **dispatched role**; both herdr and orca support it, and it is reaped on completion |
| File claim | `file-claim.sh`, `file-claim.md` | Several writers inside the same worktree need coordination |
| herdr | `setup-team.sh`, `launch.sh`, `runtime.md`, `lib-apdt.sh apdt_herdr_*` | Enabled when `runtime-detect.sh` ⇒ herdr; `label → pane_id` is looked up fresh every time |
| Orca | `orca-resolve.sh`, `orca-launch.sh`, `orca-reap.sh`, `orca-pane-snapshot.sh`, `harness/orca.md` | Enabled when `runtime-detect.sh` ⇒ orca; every send resolves uniquely in real time, and the ledger is used only for reaping |
| Orca (local maintenance tools, not shipped with the install) | `orca-fix-cli-impl.sh`, `orca-yolo-check.sh` | Fix/inspect this machine's Orca artifact and CLI implementation; hardcodes `$HOME/.config/orca`, for maintenance adaptation only, not a product runtime prerequisite |
| CodeBuddy review | `auto-review-model.sh`, `permission-notes.md` | You use a local review endpoint and need a health gate (门) |
| Context budget | `ctx-budget.sh` | You are close to the harness context threshold and need to quantify the remaining budget |
| Hermes isolation | `hermes-isolated.sh` | Several Hermes instances coexist and user-level state must be isolated |
| Maintenance | `bump-version.sh`, `install-git-hooks.sh` | Maintaining the skill repo itself |

Both herdr and Orca are optional runtime platforms; `runtime-detect.sh` determines the current environment and exactly one of the two is enabled. Neither platform's scripts nor its docs are a prerequisite for a role to start work.

A4 of `check-apdt.sh --verbose` verifies that both main-flow scripts and optional scripts are registered; registration means the executable and its test responsibility are clear, not that the main flow must run every script.
