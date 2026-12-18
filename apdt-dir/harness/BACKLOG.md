# Per-harness improvement list (BACKLOG)

> Source: end-to-end measurements across the six harnesses (the historical test reports have been cleaned up and are not shipped with the install).
> Only unresolved items are kept; `DONE` items have been folded into the repo, see CHANGELOG. Every item must state its "criterion".
> O5 (OpenCode v2 `@<skill-id>`) was closed out in 5.19.11; its three criteria and evidence are in CHANGELOG.

| # | Item | Criterion | Status |
|---|---|---|---|
| X3 | codex `spawn_agent` closed loop on a third-party gateway | On 2026-12-15 it was verified on `unv-ty` + `deepseek-v4.1-flash-1017` that a native subagent can receive the task, execute it and report back. When the first attempt returns an empty task shell, resend a follow-up to the same agent; if it is still empty, degrade. Re-run the minimal-payload closed loop after the configuration, provider or model changes. | **DONE（2026-12-15）**: the current combination works; the known first empty payload recovers via a follow-up. The 2026-12-14 `encrypted_content` reading is kept as historical regression background |
| D1 | Schematizing the `DESIGN.md` §3 artifacts (P2): ticket, verification_readiness and acceptance_disposition already have schemas and matching gates (门); the remaining kinds still have neither schema nor gate validation; capability eval layer 1 currently has 7 cases (including a ticket field defect) | ① One schema per artifact kind under `apdt-dir/artifacts/`, with fields split into identity/content/evidence; ② **add gates that really read the artifact files**, validating required fields against the schema and replaying the evidence block (cmd/exit/sha), so deleting one required field must go red; ③ once the gates land, add the matching artifact-defect corpora to `run-capability-evals.sh` to restore a discriminating recall measurement | **Partially landed (2026-12-05)**: ticket (A12), verification_readiness (A14), acceptance_disposition (A13) and the `ticket_missing_fields` corpus are in (A15/A16 together with change_order/acceptance_criteria were deleted with 8.0.0); the remaining SPEC/REVIEW/HANDOFF/TEST-REPORT/RESEARCH and "evidence block replay" are PENDING (owner: DM splits tickets → DE implements → apdt-spec-reviewer independently accepts) |
| D2 | Three `role_permissions` debts have no enforcer: `apdt-am` writes no product code (`enforced_by: none`); `apdt-de` must not push/merge has no enforcer on the pi side (pi only has tool-name deny, which cannot express "forbid a given command inside bash"); `apdt-dm` merge/push executes within the authorized scope (2026-11-30 audit: the originally attached `gate_exists: 16-a6i-workflow.sh` is a **fake enforcer** — A6i only makes structural text assertions and does not enforce the authorized scope; changed to `none` on 2026-12-14 and counted as debt) | ① If AM ever gets named subagents, reuse the `*_agent_tools` enforcers (isomorphic to claude/cbc); ② for the DE pi side, switch to machine-checkable criteria: CI verifies that the push comes from an allowed branch/author, or worktree branch protection; ③ DM's authorized scope: CI verifies the push comes from an allowed branch/author plus a remote allowlist (isomorphic to ②); ④ before closing, never present it as "guaranteed", only as debt | **DEBT** (honestly registered in the contract (契约); owner: DIR for the authorization mechanism, DM for landing the CI criteria) |
| D3 | `DESIGN.md` §7 `apdt trace <ticket>` lifecycle observability: it appears only in that document across the whole repo and has no implementation | `apdt trace <ticket>` can rebuild where a ticket is currently stuck from git + artifacts: worktree/branch → commits → review verdict (判词) → merge/push; without relying on a manual ledger | **PENDING** (a design item, not landed; owner: DM splits tickets → DE implements) |

## codex multi-channel convention (2026-12-15)

Native `spawn_agent` has closed the loop on `unv-ty` + `deepseek-v4.1-flash-1017`, and apdt's subagent dispatch (派发) goes through that channel by default.

`codex exec` is still used for one-off tasks that need a separate process and a separate context. It does not share the main session's context and does not pose as a native subagent report; only when the native channel fails do you degrade per `[SUBAGENT_UNAVAILABLE]` to the main pane or another harness. The complete criteria are in the "Multiple subagents" section of [`codex.md`](codex.md).

## Runtime adapters' private exit codes were not uniformly documented — **closed out (2026-12-14)**

The exit codes of gate-type scripts are unified by the contract's `exit_codes` (0/1/2/3/4/5). The runtime adapters have additional private codes
(`close-helper`'s rc=3 "unread reports remain, not closing", `ctx-budget`'s rc=5 "action line reached",
`spawn-helper`'s rc=5 "created but the handle cannot be resolved", etc.), and these cannot be derived from the contract table.

How it was closed out: **not by documenting them one by one, but by adding a gate**. A5b (`checks/08-a5b-platform.sh`) gained the assertion
"any script containing `exit 4` / `exit 5` must have an 'exit codes' section in its header", with the criterion "using a private code obliges you to declare it",
while scripts using only 0/1/2/3 are consistent with the contract table and are not forced to be rewritten. Negative control: delete the exit-code section of `setup-team.sh` ⇒ it must go red and hit
`头部未声明含义：setup-team.sh` (that negative control went red correctly the first time it was written but **did not hit the token**, and run-negative reported
blind=1 — the reason being that when several scripts hit, each one prints `ok` while only one `bad` line is emitted, and verify's token matching needs one line per hit;
the list has since been changed to a single comma-joined line, bringing blind to zero).

The 8 scripts filled in this round: `setup-team.sh` / `close-helper.sh` / `ctx-budget.sh` / `hermes-isolated.sh` /
`orca-launch.sh` / `orca-pane-snapshot.sh` / `spawn-helper.sh` / `orca-fix-cli-impl.sh`.
The README's wording "gate-type scripts" can stay, because the private codes now carry their own authoritative explanation.

## pi-coding-agent dispatch had no platform-native channel — **closed out (2026-12-14 re-measurement on pi 1.10.0 + pi-subagents 0.90.0)**

The original conclusion (measured 2026-11-22 on pi 1.5.2): no `delegate` tool, `.pi/agents/*.md` not consumed, so you could only start another process
with `--no-skills --skill <allowlist>` plus the template body as the system prompt, and a missed injection silently degraded to "the skill does not exist".
**That conclusion no longer holds on 1.10.0**; it was overturned by measurement:

- After installing `npm:pi-subagents` there **is a native `subagent` tool**, and it **directly consumes project `.pi/agents/*.md`**:
  put a definition with `name: probe` at `/tmp/pitest/.pi/agents/probe.md`, and the main session's `subagent({agent:"probe"})`
  dispatches successfully (the subagent runs `echo PI_SUBAGENT_OK` and reports it verbatim, Mission `f7587d61`, 4.3s, quota 1/64).
  The error when the definition is missing is also useful: it lists the available inventory (13 builtin / user agents / project agents) and points at the closest substitutable agent,
  rather than failing silently.
- Therefore the "thin wrapper script" close-out direction **need not be done** — the spec is already an executable capability and the bridge lives in the extension.
- The landing-point discipline is unchanged (confirmed by measurement): project `<root>/.pi/agents/`, user `~/.pi/agent/agents/`; **do not scan** `~/.pi/agents/`.
  This machine's `~/.pi/agent/agents/` currently holds apdt's 4 agent roles (ae/de/pde/te), consistent with the contract
  (dir/dm/am/tm are pane roles and need no subagent definitions). `gen-role-agents.sh --check` rc=0.
- Points that still need care: when the extension is not installed it falls back to the old path (start another pi process + allowlist), where a missed allowlist injection is still a silent degradation —
  so the matrix's `required_extensions` still requires `npm:pi-subagents`, and the A17 gate keeps guarding it.

## REA channel reachable ≠ backend ready (measured 2026-11-22; REA was decoupled on 2026-12-14, only the historical criteria remain)

Historical measurement: after `mcp:rea` was fixed on the pi-coding-agent side, subagents could use 255 `mcp__rea__*` tools; but that machine's REA **analysis backend** was not configured:
`binary_session` reported ghidra/ida/kuna as `not_configured`, the hopper executable was missing (`/opt/hopper/bin/Hopper`),
and `list_documents` / `binary_overview` were both `target_required` (you must `open_binary` first).
On 2026-12-14 the user ruled to decouple REA completely (subagents were refused startup under the third-party gateway + the backend had long been unavailable),
and the directory, contract, templates and install chain have all been removed; this section is historical record only, not a to-do.

## `codebase-design`, referenced by `tdd`, was at no landing point — **closed out (decided 2026-11-22, re-checked 2026-12-14 with all five landing points present)**

Scanning the cross-references in the bodies of all landed skills, the only dangling reference was `tdd` → `codebase-design`
(the forwarding targets of `~/.codebuddy/skills/{grill-me,grill-with-docs,implement}` — `grilling` / `domain-modeling` /
`code-review` / `tdd` — are all present). `codebase-design` existed only in the upstream source clone `~/.agents/skills-src/mattpocock-skills/skills/engineering/`,
and at the time neither the user-level nor the project-level landing points of the 5 harnesses had it (the contract's `names` was 10 entries then, and it was not among them; as of 2026-12-06 it is 12).

Impact: the `tdd` body tells it to "call the Skill tool with "codebase-design" for the vocabulary"; the Skill tool would report an unknown skill,
and reading `SKILL.md` directly would not get it either. The degradation requirement has been written into the naming table (`ops/optional-skills.md`).
**Decided (2026-11-22)**: choose ① lay it down — the contract's `names` went from 10 to 11 at the time, `scripts/install-third-party-skills.sh` had already laid it into the 5 harnesses' user-level landing points with `--check` ALL_LINKED, and on the CodeBuddy side the Skill channel was measured loading `codebase-design` directly; the "10 entries" wording in the docs has been synced to 11 (as of 2026-12-06 it is 12).

**Re-checked 2026-12-14**: `~/.agents` / `~/.codebuddy` / `~/.claude` / `~/.opencode` / `~/.hermes` — all five user-level landing points have `codebase-design/`, and `--check` reports ALL_LINKED ⇒ the dangling reference is eliminated; this section is kept only as a historical criterion record and is no longer a to-do.

## Deterministic layering of hard rules and the debt list (2026-11-22)

The determinism of a constraint = **the determinism of its earliest enforcer**, in this order:

```
平台工具面（引擎拒绝） > 服务端 CI（不可绕过） > 本地 hook（可 --no-verify） > 门（跑了才有效）
                        > 数据 + 生成器（0，是放大器） > 散文 md（0，概率性）
```

The carrier does not determine strength, the **consumer** does: the same yml, read by the platform > read by CI > read by a gate > read by nobody (=0);
an md asserted by a gate has the determinism of that gate.

`role_permissions:` registers the enforcer of every hard rule on record, and the A8 gate (`checks/24-hardrules.sh`) verifies
① the type is legal ② the declared enforcer **really enforces** (`pi_coding_agent_tools_exclude:` reads the template's tools line, `ci_job_exists:`
reads `.gitlab-ci.yml`, `gate_exists:` reads the registry level); no enforcer (`enforced_by: none`)
is always a WARN and counts as debt.

The current counts of hard rules and debt are output by the A8 gate's own measurement and are not hardcoded in the docs (measured 2026-12-14: 17 hard rules,
13 with an enforcer / 4 debt). The current 3 debts are: `apdt-am` writes no product code, `apdt-de` must not push/merge on the pi side (pi only has tool-name deny and cannot express
"forbid a given command inside bash"), and `apdt-dm` merge/push within the authorized scope (judged a fake enforcer by the 2026-11-30 audit,
changed to `none` on 2026-12-14 and counted as debt).
The read-only surface is already engine-level on all three sides: pi `inheritSkills` template tools, claudecode `.claude/agents/`, codebuddy `.codebuddy/agents/`
(the latter two generated from the same `role_tools`, with A6n / A6o catching drift and A8's `claudecode_agent_tools` / `codebuddy_agent_tools`
really reading the tools line of the definition files). Debt is not "guaranteed", so do not present it as guaranteed.
Direction for closing out: ① define "must not change assertions / must not push" as diff-level criteria in CI (machine checks by path / branch) rather than continuing to write them in md;
② `apdt-am` currently has no engine-level constraint at all — if they ever become named subagents, the same set of `*_agent_tools` enforcers can be reused.
