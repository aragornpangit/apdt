# ADE orchestration adapter: Orca

Orca is an orchestration layer (ADE), not a harness: what runs inside it is still one of the agent CLIs in the `harnesses:` section of [`../harness_matrix.yaml`](../harness_matrix.yaml). For the common rules see [`COMMON.md`](COMMON.md); for the machine facts see the matrix's `ades.orca` (`kind: ade`); `runtimes:` and `ades:` are two parallel sections, herdr is not a substrate of Orca, and the two are **two parallel runtime platforms** of which exactly one is chosen after `runtime-detect.sh` decides. Read this page only when you actually use Orca orchestration; it does not change the `harnesses:` section or the `per_harness` list.

## Runtime

1. `orca serve --no-pairing --json` starts the headless runtime (stays in the foreground), and `orca open --json` starts the desktop side; first confirm `runtime.state=ready` with `orca status --json`.
2. When it is not started, `status` reports `stale_bootstrap/disconnected` and the `worktree` / `terminal` / `orchestration` commands report `runtime_unavailable`; that is a state problem, not a skill incompatibility.
3. On Linux a bare `orca` may be the GNOME screen reader; pick the executable per the current session's rules (`ORCA_CLI_COMMAND` / `orca-ide` / `orca-dev`) and do not hardcode it.

## Skills

- `install-skills.sh <worktree> --copy --harness all` lays down the lean six role skills (dir/dm/am/de/tm/spec-reviewer). The landing points are four skills directories; pi additionally gets one subagent definition directory `.pi/agents/`; `check-apdt.sh` inside the worktree should report `ALL_PASS`.
- `orca skills installed --json` lists the user-installed skills (including apdt-\*, each with a selector id); project-level `.agents/skills` takes precedence over a same-named user-level skill.
- `orca skills list/get` only serves Orca's own version-matching guide, so `skills get apdt-dir` reports `Unknown skill topic` — that is not a defect.
- `orca skills share` publishes an external link, needs Settings → Share Skills plus the user's explicit authorization, and is not a prerequisite for team communication by default.
- If the agent in a terminal has no Skill tool (e.g. pi-coding-agent), degrade to reading `SKILL.md` directly per [`pi-coding-agent.md`](pi-coding-agent.md); do not assume slash commands are available.

## Workspaces and dispatch (派发)

- One worktree per implementation unit: `orca repo add --path <path>` → `orca worktree create --repo path:<path> --name <name> --setup skip --json`, matching the isolation requirement in [`../team/07-discipline.md`](../team/07-discipline.md).
- **Use the pane title to fix the name at launch, not the tab title**: `paneTitle` is the human-readable **intent anchor**, not the agent's session identity; the three-layer identification is in the next section. In the terminal area right-click "Set Title" → "Pane Title" and write the role name; `tabTitle` is display only and is **never a criterion for identity or layout**. A resident pane's `paneTitle` must exactly equal `apdt-dir` / `apdt-dm` / `apdt-am` / `apdt-tm` (with the current role prefix; an old prefix always counts as naming residue and must be corrected by a human in the Orca desktop side). Deployment is **one resident role, one pane** (dir/dm/am/tm, identified by `paneTitle`; `apdt-tm` has been resident since 2026-12-07, abbreviated TM); dispatched roles (pde/de/ae/te/spec-reviewer) are subagents, get no new pane, and a subagent does not change the parent pane's title.
- `orca agent launch --agent <id> --worktree path:<path> --surface terminal --json` returns a terminal handle; the first-turn prompt is injected with `orca terminal send`, and you must not assume the prompt is accepted just because it launched. But `agent launch` does not go through the matrix's `bili` launch chain by default, so it cannot be used for a resident harness session that needs the endpoint proxy.
- **Always launch from the matrix**: use `orca-launch.sh <harness> --worktree path:<path>` to start the terminal; it issues the matrix's `start_cmd` `bili <launcher> -- <client>` and registers the ledger, and `orca-reap.sh` reaps afterwards. Do not use `agent launch` directly to start a bare client that bypasses billion-context.
- **This machine carries a local Orca patch**: `pi:"--approve",opencode:"--auto",` is inserted after `YW={` in `orcad-artifacts/.../out/cli/index.js` and after `yA={` in `orcad-server.js`, so that `agent launch` goes yolo for every harness. The original files keep a `.bak-apdt-yolo` backup, and `node --check` passes. **An Orca upgrade overwrites this, so it must be re-applied after upgrading**; it takes effect only after restarting the runtime (`systemctl --user restart orca-serve`), and the restart ends all current terminals.
- **The handle belongs only to the dispatcher**: the handle returned at creation is only the receipt for that one time and the credential for reaping resources, and is never passed upwards; later messages must be resolved uniquely again by paneTitle (+worktree), and reusing the ledger or the previous handle is forbidden.
- **Spawned terminals must be reaped**: `orca-launch.sh` writes `<项目根>/.apdt/orca-terminals.tsv`, and `orca-reap.sh [--role <name>] [--list|--dry-run]` closes them from the ledger; a terminal started by hand is closed with `orca terminal close --terminal <handle>`. The rules are in "Lifecycle of spawned resources" in [`../team/07-discipline.md`](../team/07-discipline.md).
- **Delivery is three steps (with a receipt)**: `orca terminal send` does **not** append a carriage return by default, so `--enter` must be explicit; always use `orca terminal send --terminal <id> --text '<msg>' --enter --wait-submit 15`, then re-check the submission receipt (see [`../team/03-comms.md`](../team/03-comms.md); the herdr counterpart is `herdr agent prompt --wait` returning `agent_prompted` + `pane read`, not three steps of typing on the keyboard). `--wait-submit` only observes an already-accepted prompt, and on timeout it returns an input-accepted receipt and **does not resend**; when transmission is ambiguous, resend verbatim with the returned `--retry-request <id>` rather than composing new text.
- For dependency-free units dispatched in parallel use `orchestration task-create` / `dispatch` / `worker-start`; to wait use `terminal wait --for tui-idle`, `orchestration worker-read` / `ask`, avoiding pointless polling. When `worker-start` fails (`selector_not_found` / no match), re-dispatch via the harness's native subagent; it is **forbidden** to start a dispatched role with `terminal create` / `agent launch` (that is how resident panes are launched, not how dispatch works).
- Subagents report only to their dispatcher: `orchestration reply` / `send` point at the dispatcher's handle, and a finished worker goes through `worker_done`; interconnecting roles remains forbidden per [`../team.md`](../team.md).
- Commands such as `orchestration task-list` report `no_active_sender_terminal` when called bare from the CLI; they need `--from <own terminal handle>` or to be run inside an Orca terminal with `ORCA_TERMINAL_HANDLE`.
- The concurrency ceiling is the intersection of the matrix's `harnesses:` values and Orca's current capacity; the matrix sets no separate ADE ceiling.

## Differences from the herdr adapter (two parallel platforms, one chosen by `runtime-detect.sh`)

- `send-msg.sh` / `setup-team.sh` and `apdt_herdr_*` in `lib-apdt.sh` are available only under the herdr runtime; under Orca use the Orca native commands in this page instead, and do not fake multiple agents. `msg-done.sh` only manipulates files and works on both platforms.
- Helper alter egos are **supported on both platforms** (`spawn-helper.sh` picks the branch per `runtime-detect.sh`): on the orca side, `orca terminal create --title {角色}-helper` starts the terminal, delivery is three steps, and both ledgers are registered; `close-helper.sh` reaps with `terminal close` and clears the registry row. The semantics are still in [`../ops/helper.md`](../ops/helper.md): not a role, one-way reporting, the four powers never transferred.
- The Orca doorbell is carried by `orca terminal send --terminal <id> --text '<msg>' --enter --wait-submit 15` + `orchestration inbox`; the herdr doorbell is carried by `send-msg.sh` + `apdt_pane_by_label` looking `label → pane_id` up fresh and then going through `herdr agent prompt --wait` (the only channel, delivery criterion `agent_prompted`; no falling back to typing in the terminal). After sending, both re-check the submission in three steps, see [`../ops/runtime.md`](../ops/runtime.md).
- `file-claim.sh` is still usable for coordinating several writers inside the same worktree; isolation across worktrees is guaranteed by Orca's physical boundary.

## Runtime steady state: addressing, instance isolation, reaping (measured 2026-11-16)

> This section only states Orca runtime discipline and changes neither the `harnesses:` section nor any criterion. Each item corresponds to a first-hand measurement on this machine.

1. **One role, one harness, no switching midway**: switching harness = switching process, the context can only continue through self-description, and `agentIdentity` lags (it once reported `None`). To change tier, start a new pane and dispatch a new role; do not restart and swap the CLI inside the original pane.
2. **Resolve in real time before sending; caching handles is forbidden**: `ORCA_TERMINAL_HANDLE` becomes invalid when a pane restarts; before every `terminal send` / orchestration send, query again with `orca-resolve.sh <paneName> [worktree名]`. `ORCA_PANE_KEY` is only the pane coordinate used for places correlation, not a sending address.
   - The ledger `.apdt/orca-terminals.tsv` only records resource ownership for `orca-reap.sh` to reap; the sending logic must not read it for addressing.
   - `agentIdentity` lags and is not used as an intent, addressing or session-identity key.
3. **Naming still goes through `paneTitle`**: `rename` only changes the tab title; `set-pane-title` needs the desktop side under headless. The name is set by a human in the UI and only read by scripts; resetting it is also done by a human.
4. **The `Cannot find module './impl/format'` from `orca agent hooks status` is fixed but recurs after an upgrade**:
   The root cause is that orca 1.4.237's `out/cli/index.js` inlined the jsonc-parser main module while the UMD branch still does `require("./impl/format")`,
   and the bundle does not include the four `impl/*` submodules. The fix is to copy this machine's `jsonc-parser` (3.x, UMD build)
   `impl/{format,edit,scanner,parser,string-intern}.js` into `<artifact>/out/cli/impl/`.
   Script: `scripts/orca-fix-cli-impl.sh` (idempotent; `--check` only decides). **Run it once after every orca upgrade**,
   otherwise the hooks subsystem is silently unavailable. Before it is fixed, do not use hooks to judge liveness; use `connected`／`agentIdentity` from `terminal list --json` instead.
5. **Hermes instance isolation**: on this machine the gateway and the agent share the default `~/.hermes` (including `memory/`, `skills/`, `state.db`), and they have already overwritten each other.
   Multiple instances must each set `HERMES_HOME`, and skills should be copies rather than shared symlinks.
6. **Reap bare shells promptly**: a pane with `identity=None` and no foreground process is residue; close it with `orca terminal close --terminal <handle>`,
   but first run `orca terminal read` to look at the foreground so you do not kill a running command by mistake.
7. **Only one writer at a time per evidence directory**: concurrent writes into the same bucket overwrite each other (measured on 2026-11-16 with 135: two paths running the same `raw/` at once
   gave non-monotonic window timestamps and unreadable readings). When roles share a bucket, split it per path or take a lock first.
8. **Long receipts go to disk, the terminal only gets a pointer**: a receipt longer than one screen must be written to `<role>-reply-<ts>.md`, and the terminal gets the path plus three lines of conclusion; key conclusions are written back into the repo's evidence bucket, since `/tmp` artifacts get lost.

## Orca's three identification layers: intent, addressing, identity (never merged)

The identification chain is fixed as **paneName (`paneTitle`) → terminalHandle → agent**: the pane name is the entry point, the handle is used for a single addressing, and agent identity is verified with `orcaSessionId`; **tabs take no part in identification**.

| Layer | Field | Sole responsibility | Discipline |
|---|---|---|---|
| Intent layer | paneName (the actual field is `paneTitle`, may carry a worktree) | The human-readable anchor expressing which pane you are looking for | Looked up fresh every time, exact match, hit count must be ==1; stop on a collision or a miss |
| Addressing layer | terminal `handle` | The real address for this `terminal send` | Re-resolve before every send; caching in the ledger, in environment variables or from the previous handle is forbidden |
| Identity layer | `orcaSessionId` | Deciding whether it is the same agent session | Correlate via the places and paneKey from `orca agent show <id> --json`; a name or a handle cannot stand in for it |

```bash
bash apdt-dir/scripts/orca-resolve.sh apdt-am [worktree名]
# 输出 HANDLE / WORKTREE / PANE_KEY；字段不全或命中不唯一即失败
bash apdt-dir/scripts/orca-resolve.sh apdt-am [worktree名] --expect-session <orcaSessionId>
# 额外验证会话未变化，且 agent show places 含当前 tabId:leafId
```

- The optional worktree filter narrows the range via `orca terminal list --worktree name:<名> --json`, and zero hits must not fall back to the full set; without the filter, a collision across worktrees fails just the same.
- The resolver by default depends only on terminal list and does not pass off "addressing succeeded" as "session identity verified". When continuity is needed you must use `--expect-session`, and stop if the current session is missing or changed, if agent show fails, or if places does not contain the current pane.
- A pane restart can change the handle; a same-named pane may have a different agent; the same agent may also span panes. Only orcaSessionId and places can answer the session-identity question.
- `title` / `tabTitle` are display hints, `agentIdentity` lags, and `PANE_KEY` is only a coordinate; none of the three substitutes for the three-layer fields.
- A chat session has no terminal handle and cannot go through the terminal resolver; its session lives under the `structured-agent-session-<id>` prefix of `paneKey` and is handled with the chat commands instead.
- The spawn ledger is used only for resource reaping; `send-msg.sh` calls the resolver on every send, and when resolution fails the message may stay in the inbox (收件箱), but it returns non-zero and must not call terminal send.

## Tooling (landed 2026-11-17, every row runnable)

| Script | What it does | Usage | When to run |
|---|---|---|---|
| `scripts/orca-resolve.sh` | Unique fresh lookup by paneTitle(+worktree); outputs the current handle; optional orcaSessionId/places verification | `<paneName> [worktree] [--expect-session <id>]` | **Before every Orca send**; caching the result is forbidden |
| `scripts/orca-yolo-check.sh` (local maintenance tool, not shipped with the install) | Checks whether the local patches on both artifacts are still there (the CLI needs `impl/*`; the daemon needs `pi:"--approve"`) | `bash orca-yolo-check.sh [--fix]` | **After every change of `orca --version`**; rc≠0 means an upgrade overwrote the patch |
| `scripts/orca-fix-cli-impl.sh` (local maintenance tool, not shipped with the install) | Fills in `out/cli/impl/*` (idempotent) | `--check` only decides | When hooks report `Cannot find module './impl/format'` |
| `scripts/orca-pane-snapshot.sh` | Drops a `handle / pane_key / identity / connected / title` snapshot into `.apdt/` | `--print` only looks, writes nothing | **Once before and once after dispatching** (to answer "who was that pane at the time" afterwards) |
| `scripts/ctx-budget.sh` | Context budget early warning | `--json`／`--quiet` (can be hooked) | After each delivery unit completes in a long session |
| `scripts/hermes-isolated.sh` | A separate `HERMES_HOME` per instance (skills as copies) | `<名> --dry-run` to look first | When starting a hermes agent instance |

**Two measured conventions (do not read them by intuition)**:

1. **This machine has two artifacts, each with its own consumer**: the `orca` launcher points at `<artifact>/out/cli/index.js` (the CLI side, needs `impl/*`),
   while the daemon process's `--app-version`／`--entry-path` point at **another** artifact (the daemon side, needs `pi:"--approve"`).
   Measured: CLI→`…repair-1` (has impl, no yolo), daemon→`0.1.0+033018f7660d` (has yolo, no impl).
   ⇒ **Checking only "the newest artifact" misses cases**; you must check each by role (`orca-yolo-check.sh` is implemented this way).
2. **The context budget cannot be measured over the whole jsonl**: the log keeps the entire history (including what has already been compacted), and the whole file measured 9.4 MB while the current window was only 0.45 MB
   ⇒ using the whole file reads 110K as 3M. `ctx-budget.sh` measures only the bytes after the most recent `"type":"session-meta"` compaction point
   and marks that baseline in its output; the token figure is still a range estimate (bytes/4 … bytes/2.5), **not an exact value**.
