# Optional: the herdr / Orca pane runtime adapter

Both runtime platforms (herdr, Orca) can host resident roles; **a role starting work does not depend on any platform detail**, so read this page only when deploying into panes. The unified addressing abstraction is in [`../team/02-runtime.md`](../team/02-runtime.md): identify by stable role label, look the current address up fresh before every send, never cache. The herdr commands are in this section; Orca's identification, launch, delivery and reaping are in [`../harness/orca.md`](../harness/orca.md).

## Shared: role identity and layout

- Resident panes: one each of `apdt-dir` / `apdt-dm` / `apdt-am` / `apdt-tm`, and the title must exactly equal the corresponding role name (with the current role prefix; an old prefix counts as naming residue and must be corrected by hand).
- **One resident role, one pane**: never cram two resident roles into one pane, and never split inside a resident pane (a helper is the temporary exception and is reaped on completion).
- A tab is only a terminal display grouping and is **never a criterion for role identity or layout**.
- Before closing, verify the in-progress tasks and the workspace state so that other roles' panes are not taken down with it.

## herdr channel

```bash
herdr pane list | jq
```

This yields the mapping between `label` (stable role identity, e.g. `apdt-dir`) and `pane_id` (the current address, e.g. `w8:p1`):
- Locate a role uniquely by `label`; `terminal_id` / `terminal_title` are not addressing targets.
- **Look `label → pane_id` up fresh before every send**; it is valid for that send only and is **never cached**; stop and report if the hit is not unique or is missing.
- The scripts already build this resolution in: `apdt_pane_by_label` / `apdt_herdr_*` in `lib-apdt.sh`, which `send-msg.sh` / `setup-team.sh` call; you do not need to hand-write `jq` when calling directly.

**Doorbell submission (2026-12-14 user ruling)**: once `pane_id` is resolved, submit with `herdr agent prompt <pane> <text> --wait` (the CLI describes itself as "Submit a prompt to an agent"). This is the **only** doorbell channel on herdr: the delivery criterion is a returned `agent_prompted`; without it `send-msg.sh` exits rc=5 and states explicitly that the message was written to disk but not delivered.

Do not fall back to `pane send-text` + `pane send-keys enter`: that types into the terminal, ① it never passes through herdr's agent submission surface, so you get no observable receipt; ② when the input box is busy the Enter gets swallowed (the text goes in, the carriage return does not); ③ and so "the command did not error" gets mistaken for delivery. `pane read` is still used for **reading replies**, not for deciding whether a submission was accepted.

Failure codes and handling (no backoff retries):

| Output | Meaning | Handling |
|---|---|---|
| `agent_not_found` | That pane is not an agent herdr recognises | Run `herdr agent explain <pane>` to see the recognition result; a bare shell has to be reopened as an agent pane |
| `agent_not_ready` | The foreground process was not recognised as an agent (common with cbc) | As above; `send-msg.sh` additionally reports an `apdt_pane_is_cbc` hit |
| `agent_blocked` | The agent is blocked and the submission was refused | Ask the user to clear the block first; do not redeliver |
| `agent_prompt_stalled` | Accepted, but no working/blocked state was observed | Re-check the pane output (it may still be running the previous turn) |

The wait ceiling is `APDT_DOORBELL_TIMEOUT_MS` (default 15000).

Deploying the full team is an explicit step, not a skill-loading step. There are four resident panes: `apdt-dir` / `apdt-dm` / `apdt-am` / `apdt-tm` (the lean profile (档位) enables all four):

```bash
bash apdt-dir/scripts/setup-team.sh --harness <name>
```

The launch command and the readiness method follow the harness matrix.

## Orca channel

- Launching a role: use `orca-launch.sh <harness> --worktree path:<path>` uniformly for yolo (following the matrix's `start_cmd`; for CodeBuddy that is `--permission-mode auto --subagent-permission-mode auto`); `orca agent launch` goes through Orca's own argument table and is not guaranteed to match the matrix.
- Identification and delivery: before sending, `orca-resolve.sh <paneName> [worktree名]` uniquely looks up the current handle, and you stop on a name collision or a missing target; then `orca terminal send --terminal <id> --text '<msg>' --enter --wait-submit 15`. Dispatched roles are always the harness's native subagents and never get a new pane.
- Under headless with `desktopWindowStatus: blocked`, `set-pane-title` returns `terminal_handle_stale` for every pane and the CLI cannot rename them; reproduction details are in [`../harness/orca.md`](../harness/orca.md).

## Launch profile (档位) and naming

After a role launches, fix its name first: herdr's pane `label` and Orca's `paneTitle` are both stable role-identity anchors; Orca's session identity is read separately from `orcaSessionId`. Before every send, Orca re-resolves the current handle uniquely with `orca-resolve.sh <paneName> [worktree名]`, while herdr looks `pane_id` up fresh with `apdt_pane_by_label`; stop on a collision or a miss.

The launch profile uses each harness's automatic mode (arguments are in the matrix's `start_cmd`, measured against `<harness> --help`). Entering a new project for the first time still incurs one directory-trust prompt or `hermes skills trust` — that is a trust threshold. CodeBuddy uses `--permission-mode auto --subagent-permission-mode auto` (main session and subagents share the auto tier) and does not allow everything by default; Codex's current automatic tier in the matrix also opens the sandbox, as explained in [`../harness/codex.md`](../harness/codex.md).

## Reaping spawned resources

The spawner is responsible for reaping the panes / terminals / processes it spawned (the rules are in "Lifecycle of spawned resources" in [`../team/07-discipline.md`](../team/07-discipline.md)):

- herdr: `herdr pane close <id>`; helper panes use `close-helper.sh` (which runs the inbox (收件箱) safety check).
- Orca: `orca-launch.sh` starts the terminal and registers it in `.apdt/orca-terminals.tsv`, and `orca-reap.sh` reaps it on completion; a terminal started by hand is closed with `orca terminal close --terminal <handle>`.
- Long-lived role panes (`apdt-dir` / `apdt-dm` / `apdt-am` / `apdt-tm`) are deployment infrastructure and are out of reaping scope.

For helper see [`helper.md`](helper.md); for file claims see [`file-claim.md`](file-claim.md).

## The sentinel (the safety net for silent stalls)

Every resident pane is idle but the ticket is still open — that is a **silent** stall: no error, no exit code, only time draining away.
`monitor-tick.sh` is exactly that safety net: it reports only two states and stays quiet about everything else.

| State | Determination | Handling |
|---|---|---|
| `ALL-WAITING-BUT-OPEN` | Every role's inbox is empty and `.doing/` is empty, yet open tickets remain | Name the corresponding role; if there is still no response, a human steps in |
| `MISSED-MSG` | Some role's inbox has an `.md` left unclaimed for more than `--stale-min` minutes | Remind that role to claim it, or reassign it |

Usage:

```bash
bash apdt-dir/scripts/monitor-install.sh --root <项目根> --every 3   # 挂上（幂等）
bash apdt-dir/scripts/monitor-tick.sh --root <项目根> --dry-run -v   # 先看它会不会叫
bash apdt-dir/scripts/monitor-stop.sh  --root <项目根>               # 收口时撤掉
```

Discipline:

- **De-duplication**: the same alert is reported only once per `--window` (default 30) minutes; a sentinel that is "always ringing" is the same as no sentinel.
- **Exit codes**: `0` = no alert this round; `3` = alerts (handle them as alerts, this is **not a script error**); `2` = usage error.
- **Role allowlist** defaults to `apdt-dir apdt-dm apdt-am`; use `APDT_MONITOR_ROLES` to override when a project uses different role names, e.g. `APDT_MONITOR_ROLES="apdt-dir apdt-dm apdt-am"`.
- **Self-evidence is mandatory**: `bash tests/test_monitor.sh` (three negative controls N1/N2/N3 plus ten silent positive controls P1). Without the positive controls you get a false-positive sentinel that "rings every round".
- The sentinel only sends messages and keeps books; it **never assigns work and never starts a pane** — dispatch (派发) still goes exclusively through native subagents (`team.md` principle 8).

## Sleep protocol (waiting: idle without burning context)

A resident role is not "thinking all the time just because it is open". **Both inboxes being empty is the signal to sleep**:

| Condition | Action |
|---|---|
| `inbox/<role>/` has no `*.md` and `.doing/` is empty | Enter `waiting`: **no more self-initiated polling, no proactive repo scanning, no repeated self-checks** |
| Named by a `send-msg.sh` message | Wake up: claim with `msg-take.sh` first, then work |
| You want to check "is there anything new" | Use the sentinel (`monitor-tick.sh`); **do not scan on your own timer** |
| The task as a whole closes out | The sentinel is removed by `monitor-stop.sh`; the role stays waiting |

Discipline:

- **No broadcast**: `send-msg.sh --all` and the recipients `all` / `*` all exit 2. A broadcast wakes every resident role at once and burns everyone's context together; to notify several people, **name them one by one**.
- **Waking requires a read-back**: a `send` returning `input_accepted` only means the keyboard received it, which is **not the same as it having been read**; after sending you must read the screen back to confirm it actually started.
- **Sleeping is not losing contact**: while `waiting`, the sentinel `monitor-tick.sh` still makes the stale determination against `--stale-min` and names the role (corrected 2026-12-07: the stale determination is not in `lib-apdt.sh` but in the sentinel; when `ROLE_BACKLOG` reaches `--backlog-min` it also drops into that role's own inbox). A stalled role will be named.

## Switching models (a relay, not a hot swap)

Use `switch-model.sh` when quota runs out or when cross-validation is needed:

```bash
bash apdt-dir/scripts/switch-model.sh <role> <model> [--harness H] [--check] [--dry-run]
```

- **Capability boundary**: a running session **cannot hot-swap its model** (that is a host runtime capability); this script changes the model for the **next launch**.
- A busy role (something in progress in `.doing/`) is refused outright (rc=3): close out what is in progress first, and do not switch while still working.
- After the switch the script prints the **handoff sequence number** (the last board entry); once the new session picks up, it first catches up with `board-tail.sh --from <序号>`.
- **Context may be lost, the sequence number may not** — start work only after catching up, never advance from memory.
- Per-harness landing points: codebuddy/claude/pi/opencode write json, codex writes toml, hermes writes yaml (`model.default`); a `.bak` is always left before writing, and a failed write returns rc=4.
