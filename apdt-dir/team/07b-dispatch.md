# Optional: dispatch templates and platform adaptation

This document keeps only the dispatch template, the platform differences and the parallel dispatch `[P]` check. The three
phases, the review ladder and acceptance disposition follow only [`06-workflow.md`](06-workflow.md); topology and dispatch
edges follow only [`01-org.md`](01-org.md); reporting and receipts follow only [`03-comms.md`](03-comms.md). Trim fields
per task and do not pile up process for simple work.

## Dispatch template

```text
角色与技能：<能力或技能路径>
单元：<一句话目标>
输入：<需求、代码、资料及位置>
边界：<允许与禁止修改的范围；写入范围须对上契约 role_write_scopes>
产物：<位置与格式>
判据：<逐项可测>
验证：<命令、来源或证据要求>
回报：<结果、证据、未决项；只报派发者；不带下级句柄>
约束：<时间、资源、安全或平台要求，按需>
```

Report artifacts, not observation channels. When a third-party adapter is enabled, name it item by item per
[`../ops/optional-skills.md`](../ops/optional-skills.md) and the contract; if unavailable, mark `[SKILL_UNAVAILABLE]` and
never skip it silently. Artifact conventions override upstream external tracker / `.scratch/` / ADR instructions;
third-party sources use the contract's public URL, and an ordinary dispatch never goes online implicitly.

**DE template (excerpt)**: unit `implement ticket <ticket number>` (one subagent per ticket by default; micro tickets of
the same SPEC are listed separately, still one commit per ticket); inputs are the SPEC, the ticket path and the criteria;
the boundary is to change only files inside the ticket's `touches`, not to touch GitLab, and no merge/push; verification
closes a single ticket with `implement` (internally `tdd` red-green → affected tests + one key regression → `code-review`
author self-check) and then commits, attaching commands + exit codes; the authoritative verdict is given by a separately
dispatched `apdt-spec-reviewer`; the report lists the SPEC number, the feature branch, the commit SHA, the changed files,
the criteria readings and the open items. **At the end run
`write-scope-guard.sh --role apdt-de --root <WORKTREE> --base <baseline> --extra <each prefix of the ticket's touches>`**
(only rc=0 counts as holding the line; DE's product-code scope is not in the contract and is passed through `--extra`).

**Two-level review and closing** (details follow only step 3 of [`06-workflow.md`](06-workflow.md)): DM takes the
`review_set` of the same SPEC (同一 SPEC) as the set and dispatches an `apdt-spec-reviewer` that did not implement any
ticket of that SPEC to judge each ticket independently; when the conditional SPEC-level final review is triggered, one
more fresh session is dispatched before merge. Non-PASS rework: DM first checks the environment (环境) / evidence, a
`FAIL` is preferably re-judged in the original session after the fix (`same-session` + `reused_from`), an `INCONCLUSIVE`
continues once the conditions are completed (续跑), and only when the original session cannot continue is a new
`apdt-spec-reviewer` dispatched. Once the same ticket accumulates 2 rounds of `FAIL`/`INCONCLUSIVE` the circuit breaker
trips (the ticket is set to `BLOCKED` and escalated to DIR). When some tickets are done, DM may first run the SPEC
`smoke:` as a per-SPEC early integration smoke (not replacing the post-merge gate). Once all tickets PASS, close in the
order ① conditional final review → ② merge → ③ re-run gates on the `integration` branch (`apdt verify --full` and
`smoke`) → ④ one single push; if any segment FAILs, no push. `tests/e2e/` **carries no delivery obligation** (2026-12-04
user ruling): cross-ticket integration is covered by ticket-level review and the conditional final review, no separate
e2e case directory is created and no test-line role is dispatched.

**apdt-spec-reviewer independent review verdict template (excerpt)**: unit `review all tickets of the same SPEC and judge
each ticket independently` (the `review_set` of the same SPEC is frozen once review starts, first pass in fresh context,
per-ticket independent verdicts); inputs are the SPEC, the ticket-surface commit/diff/criteria, the candidate tree and the
test evidence; the boundary is no merge/push and no changes to product code / criteria; verification runs per-ticket
`check-apdt.sh` + key / low-cost impact surface, keeping rc and the verdict artifacts in `docs/dev/reviews/`, with the full
suite at most once per SPEC on its integration branch; the report gives per-ticket PASS/FAIL/INCONCLUSIVE + evidence paths
and blocking items. `GATE INCONCLUSIVE` / no evidence must not be judged PASS; DM never writes verdicts on the reviewer's
behalf, and `apdt-spec-reviewer` never changes criteria to get green. Once the same ticket accumulates 2 non-PASS rounds the
circuit breaker trips, and DM sets `BLOCKED` and escalates to DIR. DE↔reviewer may connect directly read-only/conclusion to
clarify evidence (no work assignment). The re-judgement wording (non-PASS: DM checks the environment; a `FAIL` is
preferably re-judged in the original session with `same-session`+`reused_from`, an `INCONCLUSIVE` continues once the
conditions are completed; only when the original session cannot continue is a new apdt-spec-reviewer dispatched) is in
[`06-workflow.md`](06-workflow.md). Give all inputs at once in the dispatch (SPEC / ticket surface / commit / diff /
evidence paths / criteria) and list all blocking items at once in the report, to avoid multiple rounds of follow-up
questions.


When dispatching DM/DE for an Android project, check `android-cli`, Android skills and platform-tools per
[`../ops/optional-skills.md`](../ops/optional-skills.md); if something is missing, remind and coordinate the installation,
never omit it silently.

A research dispatch attaches the requirement summary, the allowed sources, the time / version window and the
desensitization requirements; AM scans each channel in person per the contract's channel matrix and leaves a trace, the
re-check has three tiers and it writes the single report containing the Proposal. Domain evidence tools are chosen by AM
per task, and AM bears the degradation itself.

## Platform adaptation

- Prefer the platform-native named subagent, skill injection and completion notification; when naming is impossible, give
  the role and skill absolute paths in the prompt. Role form comes before platform: pane roles are in
  [`01-org.md`](01-org.md), and the dispatch mechanism and the over-reach prohibition are in [`team.md`](../team.md). The
  harness decides how to dispatch, the platform only decides how to find panes, how to send and receive and how to
  reclaim; when the mechanism is unavailable, report `[UNK]`, and never start a dispatched role with `terminal create` /
  `pane create` / `agent launch`.
- **The criterion for taking work is only the subagent's raw receipt, never the main session's paraphrase**: claude /
  codebuddy use the `Agent` tool, and the criterion is that `tool_result` (the cbc receipt carries `[Agent ID: …]`), not
  the final `result` text. How to get it: `claude -p --output-format json` reads
  `subagent_stats.{spawned,completed,failed,by_type}`; `claude -p --output-format stream-json --verbose` takes
  `tool_use name=Agent` and the corresponding `tool_result`; `codebuddy -p --output-format stream-json` takes
  `type=tool_use, name=Agent` and the corresponding `tool_result`; pi uses the `run <id>` returned by `subagent`.
- pi-coding-agent uses `pi-coding-agent-agents/`; when not installed, use `delegate` + skill absolute paths. User-level
  skill discovery ≠ subagent allowlist: the subagent allowlist must be installed in `<root>/.pi/agents/` or
  `~/.pi/agent/agents/`; installed in the wrong place, the main session has the skill while the subagent reports
  `Unknown agent`.
- The upstream "subagent" steps of `code-review` / `research` are not executable in APDT: the contract `role_tools` gives
  DE / apdt-spec-reviewer no subagent tool, so author self-check and independent review are always inlined serially in
  this process, the receipt states the execution form, and it must never claim that subagents were dispatched in
  parallel; real parallelism comes from the dispatcher splitting the work into several subagent tasks itself.
- Loading `code-review` depends on the harness: codebuddy invokes it; claudecode uses a named subagent
  (`.claude/agents/apdt-de.md` / `apdt-spec-reviewer.md`) or reads the absolute path directly; codex reads the absolute
  path directly; opencode2 uses a pure `@apdt-de` / `@apdt-spec-reviewer`; pi-coding-agent uses a named agent.
- Addressing and identity are in section 2 of [`00-runtime-boundary.md`](00-runtime-boundary.md); herdr goes
  `label → pane_id`, Orca resolves the handle by paneTitle (may carry the worktree). Invocation prefixes follow
  [`../harness_matrix.yaml`](../harness_matrix.yaml), the concrete mechanism is in [`../harness/README.md`](../harness/README.md),
  read only when actually used.

## Parallel dispatch `[P]` check

- Dependency-free work units are dispatched in parallel; capacity and benefit only decide the concurrency level. Shared
  files, build targets and devices require coordinating the writers; the criterion for parallelism is resource conflict,
  and a worktree-level constraint does not force task-level serialization.
- Only one execution per device at any moment (TM executes directly); different devices may run in parallel, and a shared
  resource is serialized only for its I/O step, with analysis done outside the lock.
- A unit marked `[P]` in the dispatch template must have no dependency on the other `[P]` units of the same batch and must
  have disjoint file boundaries; otherwise split the batch or switch to serial.

## Static declaration check

```bash
bash apdt-dir/scripts/ticket-parallel-check.sh --root <项目根> [--batch 089]
```

| Output | Handling |
|---|---|
| `PARALLEL-OVERLAP` | Two tickets of the same SPEC have intersecting `touches`: split them (go serial or merge the change surface first) |
| `PARALLEL-NO-SCOPE` | `parallel: true` with empty `touches`: fill in `touches` |
| `PARALLEL CHECK OK` | The declaration is self-consistent and may be dispatched in parallel |

Writing `parallel: true` on a ticket declares that it may run in parallel with the other tickets of the same batch, and
`touches` are the path prefixes it may change. This is a static declaration check and does not replace the runtime
file-claim lock ([`../ops/file-claim.md`](../ops/file-claim.md)): overlap is judged only within the same SPEC (the same
ticket-number prefix), and across SPECs `file-claim.sh` is responsible; an old ticket without `parallel` is treated as
serial, compatibility first, and front-matter is not added just to pass a gate.
