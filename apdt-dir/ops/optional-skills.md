# Optional: third-party skill and MCP naming table

Read this only after the project has enabled this adapter; the general tool conventions are in [`../team/03-comms.md`](../team/03-comms.md). This table constrains the **dispatcher** (派发者) and does not rewrite a role's `SKILL.md`: when dispatching the corresponding role, the prompt must name the skills/MCP below by name. The enhanced B variant separately writes "required skills + degradation" into each role's `SKILL.md` and has the A6f machine check re-verify it; the two do not conflict — this table governs naming at dispatch time, `SKILL.md` governs what the role carries with it.

| Role skill | Dispatcher names / role uses | Purpose |
|---|---|---|
| `apdt-dir` | `grilling`, `to-spec` (`grilling` is required whenever clarification is needed, `to-spec` is required to land the SPEC; `grill-me` and `grill-with-docs` as needed; `handoff` only when the user triggers it explicitly) | Questioning a requirement to the bottom, cross-examining a plan against the docs, landing the SPEC on disk, resuming the same role across sessions |
| `apdt-dm` | `to-tickets`, `implement-spec` (`handoff` only when the user triggers it explicitly) | Assessing the input and splitting it into several tickets; `implement-spec` then orchestrates the dispatch (派发) of the whole SPEC along the task graph / frontier after to-tickets (merge/push still belong to DM); when the context is about to fill up, the same role resumes in a later session |
| `apdt-de` | `implement`, `tdd`, `code-review` | `implement` closes a single ticket end to end (internally calling `tdd` red-green, then `code-review` at the end as the author's self-check, then commit); `tdd` is required at the lower level and the red-green loop must not be skipped; the author self-check rc and evidence are reported with the ticket and are not an authoritative verdict (判词) |
| `apdt-spec-reviewer` | None required (无必用) (`handoff` only when the user triggers it explicitly) | Independently reviewing each ticket against the SPEC, verifying evidence and gate (门) readings, and writing the authoritative verdict (判词) `PASS/FAIL/INCONCLUSIVE` under `docs/dev/reviews/` |
| `apdt-tm` | None required (无必用) (`handoff` is used only when the user explicitly triggers a same-role cross-session resume) | Readiness matrix, device matrix, vertical delivery chain, and directly executing collection and the test plan/report |
| `apdt-am` | None required (无必用) (`handoff` only when the user triggers it explicitly) | Gathering evidence first-hand per channel, cross-checking and consolidating; resuming the same role across sessions |

The machine-readable role→skill mapping is the contract's (契约) `third_party_skills.role_skills` (the A6f forward machine check reads from there rather than hardcoding it in a script). Skill names match the upstream mattpocock/skills directory names; upstream has no `to-prd`, so the SPEC is landed by DIR with `to-spec` (`spec_owner: apdt-dir`).

## Skills vendored in the repo

From 2026-11-19 to 2026-12-14 the REA companion skill `reverse-engineer-anything/` shipped with the repo. **On 2026-12-14 the user ruled to decouple REA completely**: that directory, the contract's `third_party_skills.vendored` entry, the `mcp_channels` registration, the install chain and the gate/test references have all been removed (see `apdt-dir/CHANGELOG.md`). The contract's `vendored` keeps an empty table as a registration slot for similar skills in the future, and the A6m gate doubles as the guardrail that keeps REA from flowing back in.

## Conditional dependencies for Android projects (DM / DE)

Android projects only. Before starting work, these two roles must confirm `android-cli`, the Android skills collection and platform-tools; non-Android projects neither install them nor block on them.

```bash
# 获取 Android 官方技能仓（也可由维护者集中准备）
gh repo clone android/skills
# 在克隆目录按上游说明把全部技能安装到目标 Android 项目
android skills add --all --project=<Android项目根>
# platform-tools 从官方页下载并配置 PATH 后验证
adb --version
```

- Source: `https://github.com/android/skills`; the real skill `android-cli` lives at `devtools/android-cli/`. `android-skills` is the name of the skill collection/plugin — **there is no single directory called `android-skill`**.
- Official platform-tools download: `https://developer.android.com/tools/releases/platform-tools`; if `adb` is unavailable, mark it `[SKILL_UNAVAILABLE]` and coordinate the install along the DM reporting line.
