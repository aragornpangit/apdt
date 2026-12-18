# SPEC template (9.0.0: single path + single source of truth for the verification surface; TM produces a testplan only on the device track)

> The four second-level headings are fixed, in a fixed order: `## 需求` → `## 验证面` → `## 方案` → `## 判据`.
> `## 需求溯源（grill）` is fixed before `## 需求`: DIR grills the requirement through with grilling → DIR writes it into the SPEC with to-spec (the SPEC has a single writer) → checked when the user approves the requirement body.
> `## 验证面` holds exactly one ` ```yaml verification ` fenced block, with key names carried over from `readiness_*` in test-plan.schema.
> `spec` / `spec_sha256` do not go inside the block (referencing yourself is meaningless); the device track still writes a separate testplan.
> This table does not restate the AC wording, it only references `spec_ac`; scenarios, user outcomes and verdict conditions are whatever the AC file pointed to by acceptance_criteria says.

# {seq} · {slug}（SPEC V1）

## 背景

<!-- Background and constraints -->

## 需求溯源（grill）

grill: yes            # yes | none; with none you must add a reason line
rounds:
  - 问: <the key question that was pressed>
    用户裁定: <the user's own words or key points>
    未采纳: <the rejected option + why>
未决: <questions still open; write "none" if there are none>

## 需求

<!-- The four original PRD sections: goal / user scenarios / out of scope / open questions -->
- Goal:
- User scenarios:
- Out of scope:
- Open questions:

## 验证面

```yaml
verification:
  track: software            # software | device
  acceptance_criteria: docs/pd/acceptance/{seq}.acc-{slug}-{YYMMDD}T{HHMM}-V1.yaml
  acceptance_criteria_sha256: "0000000000000000000000000000000000000000000000000000000000000000"
  created_by: apdt-dir
  approved_by: apdt-dir
  surfaces:
    - spec_ac: "{seq}.ac01"
      surface: host
      command: 运行命令
      evidence: docs/dev/evidence/{seq}/ac01/
      owner: apdt-de
      state: READY           # READY | MISSING | OUT-OF-SCOPE
  delivery_chain:
    - type: walking-skeleton
      tickets: ["{seq}.tck01"]
      exit_criteria: 端到端骨架
  wip_policy:
    new_scope: next_batch
    verification_debt_only: true
```

## 方案

<!-- Technical approach, boundaries, dependencies -->

## 判据

<!-- Testable criteria one by one and how they map to {seq}.acNN -->
