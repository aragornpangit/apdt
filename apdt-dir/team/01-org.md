# Team topology and write authority

This document only draws the topology, the dispatch edges and the single write-authority table. Role responsibilities, inputs/outputs/prohibitions and verdict wording live only in each role's `SKILL.md`; workflow conditional branches are in [`06-workflow.md`](06-workflow.md); the reporting protocol is in [`03-comms.md`](03-comms.md).

## Topology (shape and dispatch edges)

```text
User
│
├─ apdt-dir                 [resident pane]  AC ruling / sign-off of the user-approved requirement text / SPEC landing
│  ├─ apdt-am              [resident pane]  research line; gathers evidence per channel in person and writes the single research report
│  ├─ apdt-tm              [resident pane]  readiness verdict surface + direct evidence collection + test report
│  └─ apdt-dm              [resident pane]  ticket splitting / worktree / integration / merge/push
│     ├─ apdt-de{1..N}     [subagent]   one ticket one DE, one ticket one commit, never creates its own worktree
│     └─ apdt-spec-reviewer{1..N} [subagent] first pass in fresh context, not involved in implementation; per-ticket three-state verdict
```

The standalone apdt toolkit has only the lean profile (档位/profile): six roles `apdt-dir` / `apdt-dm` / `apdt-am` / `apdt-de` / `apdt-tm` / `apdt-spec-reviewer`. The SPEC is landed by DIR directly with `to-spec`; AM gathers evidence per channel matrix in person and leaves a trace; TM runs the collection directly and writes the evidence. Dispatched roles can only go through harness-native subagents or named agents; if unavailable, mark `[UNK]`, never degrade to a pane; when a resident role runs out of capacity (容量不足) it spawns a same-role helper (派生同角色 helper — an expander 扩容器, not a dispatch channel), details in [`../ops/helper.md`](../ops/helper.md).

## Dispatch edges

| Dispatcher | Dispatch target |
|---|---|
| `apdt-dir` | `apdt-dm` / `apdt-am` (research line) / `apdt-tm` |
| `apdt-dm` | `apdt-de{1..N}` / `apdt-spec-reviewer{1..N}` (independent review; first pass in fresh context, rework re-judgement reuses the original session) |

`apdt-dir` never dispatches `apdt-de` / `apdt-spec-reviewer` directly; `apdt-dm` never dispatches `apdt-tm`. `direct_message_edges` are cross-line read-only/conclusion message edges (generalized from `direct_dm_tm_allowed`): `apdt-dm ↔ apdt-tm`, `apdt-de ↔ apdt-tm`, `apdt-de ↔ apdt-spec-reviewer` may connect directly to pass conclusions / read-only evidence, but none of them changes the dispatch edges, nor hands over write authority or the four powers. Observation channels are held layer by layer along the dispatch edges; the rules are in [`03-comms.md`](03-comms.md).

## Main chain

```text
User ↔ DIR: draft AC → user confirms item by item →(AM research as needed)→ requirement text (user-approved)
  → SPEC landing (DIR uses `to-spec`) → TM designs readiness → A14
  → DM splits tickets along the vertical delivery chain → DE implements (code-review author self-check) → apdt-spec-reviewer independent review, per-ticket verdict →(device track) TM collects directly and issues the report
  →(triggered per contract `final_review.triggers`) SPEC-level final review → merge → re-run gates after merging (including `smoke:`) → push → DIR signs off each AC (the pure software track needs no TM report; the evidence is complete per-ticket verdicts + post-merge gate pass)
```

A change in AC semantics goes through a SPEC `-V{N+1}`. Two gates (门/gate) run in series: once the SPEC is stable pending AC, DIR lands it with `to-spec` (DIR no longer approves), readiness is derived from the SPEC's `## 验证面` section and designed by TM (DIR no longer approves), and A14 runs before the first DE dispatch. Failure recovery, the review ladder and acceptance disposition are in [`06-workflow.md`](06-workflow.md).

## Role responsibility granularity (角色主责颗粒)

| Role | Primary responsibility granularity | Verdict granularity |
|---|---|---|
| DIR | `{seq}.ac{NN}` / sign-off of the user-approved requirement text | per-AC ruling; landing the SPEC completes it, no further approval |
| DM | `{seq}.tck{NN}` | ticket splitting, integration per SPEC, merge and push; does not judge tickets |
| DE | `{seq}.tck{NN}` | one commit per ticket + author self-check / test evidence; does not judge tickets |
| apdt-spec-reviewer | the ticket set of the same SPEC (同一 SPEC) | per-ticket PASS/FAIL/INCONCLUSIVE; never re-judges, never judges AC |
| AM | requirement-level research | AM writes the single research report (with Proposal), gathers evidence channel by channel in person and leaves a trace |
| TM | device-track testplan and test report | collects evidence directly and issues the report; only judges the testplan three-state, never tickets, never closes AC |

The SPEC is landed by DIR with `to-spec`; it is the cross-role technical contract (契约/contract) and belongs to no role's primary responsibility granularity above. One `apdt-spec-reviewer` session (dispatched by DM, first pass in fresh context) covers all tickets under the same SPEC (同一 SPEC), and its verdict (判词/verdict) granularity is the ticket; on a non-PASS the original verdict is kept: after a `FAIL` is fixed, prefer re-judging in the original session, and an `INCONCLUSIVE` is followed up by DM after checking the environment (环境) / evidence; only when the original session has been reclaimed or its context cannot be continued is a new session dispatched. `review_set` is frozen when review starts; the ticket set must not be swapped by re-dispatching.

## Sole authoritative writer

| Artifact | Writer |
|---|---|
| `docs/pd/acceptance/` acceptance criteria | DIR drafts, user confirms |
| `docs/pd/spec/` SPEC (requirement text + technical contract) | DIR lands it directly with `to-spec`; landing completes it, no second approval |
| `docs/test/plan/` test plan | TM |
| `docs/test/report/` test report | TM |
| `docs/dev/tickets/` tickets | DM issues numbers and creates them; ticket status and commit fields are moved by DE per the verdict |
| `docs/dev/reviews/` per-ticket independent review verdicts | `apdt-spec-reviewer` (dispatched by DM; first pass in fresh context, rework re-judgement reuses the original session) |
| `docs/analysisDpt/` research reports and Proposal | AM |
| `docs/dev/evidence/` designated subdirectories | TM writes directly; device windows and locks belong to TM |
| Acceptance disposition table | DM is the single writer; DIR rules, `apdt-spec-reviewer` checks the evidence |

`docs/handoff/` and `docs/dev/evidence/` are shared physical directories, which does not mean shared file authority; the sole writer of a given kind of file is still decided by the table above and [`05-dirs.md`](05-dirs.md).

## Permissions and prohibition lines

| Permission | Holder |
|---|---|
| Final AC ruling / sign-off of the user-approved requirement text | DIR; final approval of the requirement text belongs to the user; SPEC/readiness are not approved by DIR; software-track AC sign-off needs no TM report |
| merge / push / rollback / release | DM, and requires project authorization; the four powers are never handed to DE / helper / DIR |
| Code review | `apdt-spec-reviewer` (not involved in implementing any ticket of that SPEC; first pass in fresh context, rework re-judgement reuses the original session); the author DE's `code-review` is only an author self-check and produces no authoritative verdict |
| Device windows and resource locks | TM schedules them by resource occupancy; one execution per device at any moment (TM has exclusive execution) |

**All device / hardware related testing, verification and experiments are TM's responsibility**: TM writes the plan, allocates device windows and evidence directories, runs the collection directly and closes the report. DIR, DM, DE and verify have **zero device contact**: they must not deploy, debug, collect or experiment on real devices / dev boards / cameras themselves, and must not ask for device handles, screens or live sessions; they only consume TM reports and evidence. Software-track criteria are not transferred because of this; the device track follows a READY testplan.

Dispatched roles report only to their dispatcher by default; the cross-line read-only/conclusion message edges (`apdt-de↔apdt-tm`, `apdt-de↔apdt-spec-reviewer`) change neither reporting nor dispatch ownership, and the role is reclaimed when done; dispatch (派发/dispatch) follows the role's form, mark `[UNK]` when unavailable, never degrade to a pane. The user may invoke any role directly; when used standalone it obeys the task-specified relationship and does not build the remaining roles. Runtime detection, addressing and reclaim are only in [`00-runtime-boundary.md`](00-runtime-boundary.md); inbox directions are in [`../ops/comms.md`](../ops/comms.md); development worktree discipline is in [`07-discipline.md`](07-discipline.md).
