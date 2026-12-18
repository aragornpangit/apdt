# APDT Design

> This document covers only design positions, layering, role forms, artifact contracts (契约) and gate (门) architecture. Current facts are governed by `apdt-dir/apdt_contract.yaml` and `apdt-dir/team/`; the status board lives in BACKLOG / CHANGELOG, the workflow in [`team/06-workflow.md`](apdt-dir/team/06-workflow.md), and role responsibilities in [`team/01-org.md`](apdt-dir/team/01-org.md) and each `SKILL.md`.

## 0. Three design positions

1. **The bottleneck of an AI team is context and evidence, not document output.** A rule a machine could judge drifts the moment it lives only in prose.
2. **Contract ⊃ gate ⊃ docs.** A rule has only three legal homes: machine-readable in the contract, executable in a gate, or purely explanatory prose; explanatory prose must never be the sole carrier.
3. **Artifact = interface.** The delivery boundary is defined by the artifact, the artifact by its schema, and the schema is validated by a gate; an artifact without replayable evidence counts as unfinished.

## 1. Layering

```text
Contract layer   apdt_contract.yaml              who may do what, where artifacts land, what the thresholds are (sole source of truth)
Gate layer       checks/<id>.sh + registry.yaml  turns the contract into executable verdicts plus negative controls
Role layer       role × SKILL.md + conditionally loaded docs   only the context the current phase needs
Adapter layer    harness_matrix.yaml + ops/      platform differences appear only in these two layers
```

An upper layer may not override a lower one; a lower layer may not copy the rule text of an upper one, it may only reference an id.

## 2. Role forms

The form is decided by whether the role holds state across tasks: DIR holds authorization, DM holds merge/push rights and the integration worktree, AM holds the research line, TM holds the test line, so they are resident panes; DE / apdt-spec-reviewer are single-task subagents, created on dispatch, reporting only to their dispatcher, and reclaimed when they finish. For the full topology, dispatch edges and write-permission table see [`team/01-org.md`](apdt-dir/team/01-org.md); for the dispatch mechanism see [`team/07b-dispatch.md`](apdt-dir/team/07b-dispatch.md).

The standalone apdt toolkit has exactly one tier (档位), `lean` (DIR / DM / AM / DE / TM / apdt-spec-reviewer). There is only one execution path: `Define → Implement → Review & Deliver` in 3 phases (阶段), with research, readiness and device execution all conditional actions inside a phase; DIR writes the SPEC straight to disk with `to-spec` (`spec_owner: apdt-dir`), and on a pure software track DIR signs off the AC directly on the per-ticket verdicts (判词) plus the post-merge gates (no TM report needed).

The unit of work is fixed as `{seq}.ac{NN}` / SPEC / ticket: the AC is the acceptance atom, the SPEC is the product goal and also the unit of integration, full test runs, merge, push and rollback, and the ticket is the unit of implementation verdicts. All tickets under the same SPEC form the review set, and an `apdt-spec-reviewer` that took no part in the implementation gives a verdict per ticket (first pass in a fresh context; on rework, reuse the original session and store the verdict separately); the delivery unit is the SPEC, not a single ticket. For each role's unit of responsibility and the verdict criteria see [`team/01-org.md`](apdt-dir/team/01-org.md) and the role `SKILL.md`.

## 3. Artifact contracts

Artifact types are governed by `apdt-dir/artifacts/*.schema.yaml` and the contract's `naming_contract` / `workflow_contract`; for the authoritative writers and the required evidence blocks see the write-permission table in [`team/01-org.md`](apdt-dir/team/01-org.md). Schema fields fall into three groups: **identity** (seq / version / parent reference), **content** (business fields) and **evidence** (`cmd` / `exit` / `sha`). Gates that have landed validate the required fields against the matching schema and replay the executable evidence; artifact types that have not landed yet are recorded as structured-validation debt under `harness/BACKLOG.md` D1. Artifact locations follow the project convention (see `team/05-dirs.md`); a schema governs shape, not path.

## 4. Gate architecture

```text
apdt-dir/checks/registry.yaml          id → description / level / applicable target / negative-control sample
apdt-dir/checks/<NN>-<id>-<slug>.sh    one gate per file
apdt-dir/scripts/check-apdt.sh          compatibility shell (the only implementation is bin/apdt)
apdt-dir/checks/run-negative.sh        standalone entry point for negative controls
```

Every check must declare a `negative`: injecting a violating sample must turn it red; a check with no negative control counts as unimplemented. A red `block`-level check blocks immediately, and a `warn` must state its reason in the registry. A new check must ship a negative-control run record in the same PR. The exit codes of `check-apdt.sh` are `0`=PASS / `1`=FAIL / `4`=INCONCLUSIVE; `4` means not a single executable check really ran, so PASS must not be concluded from it. The `2` / `3` / `5` codes of gating scripts follow the contract's `exit_codes`.

## 5. Context economy

The budget has two layers: `skill_budgets` (SKILL.md bytes) and `closure_budgets` (must-read line counts, capped separately for panes and subagents). The numbers are read from the contract only; for measured readings use `check-closure.sh --verbose`. `skill_budgets` may only be raised by "deleting an equal amount first"; closures are counted in two tiers, must-read and on-demand, and a bare path mention does not count as must-read but must be recognized by a gate as on-demand. A resident pane over budget is solved by **conditional loading**, not by inflating the budget.

## 6. Evidence economy

The replayable block of every artifact is the triple command + exit code + SHA; a gate replays it once and records the result, and the reporting convention is "conclusion + evidence path/SHA + residue". Testing is tiered: DE runs the affected tests plus one key regression, `apdt-spec-reviewer` runs the static gates plus the ticket-surface / impact-surface tests, and each SPEC runs the full suite exactly once on its integration branch. Only a successful result with an exact `tree SHA + command + tool versions + config hash` may be reused; failures, overrides, INCONCLUSIVE and tool/config drift must not match. Review is stratified by risk: an independent ticket-level review is always required, and a cross-ticket architecture change / shared contract / high-risk SPEC gets one extra SPEC-level final review.

## 7. Evolution rules

The contract `version` increases monotonically; a breaking change must ship a migration script. A budget increase must state in the same PR "what was deleted or pushed down". The CHANGELOG records only "why it changed", it does not restate the diff. No external tracker or database: the source of truth stays git + artifacts; do not add documents just to "look engineered", and do not push process details back into SKILL.md. For rejected mechanisms and the reasons see the historical records (CHANGELOG / BACKLOG) beyond [`team/09-check.md`](apdt-dir/team/09-check.md); this document does not repeat them.
