# Runtime boundary (single source of truth)

This file is the **only carrier** for "which runtime a role lives in, whether it may spawn processes, and where the scripts come from". Each role's `SKILL.md` may only carry a one-line pointer and **must not restate** any of it; scattered restatements drift as the platform evolves.

## 1. Two-axis detection (the first thing to do after loading a role skill)

- `$APDT_SCRIPTS/harness-detect.sh` decides the **harness**, `$APDT_SCRIPTS/runtime-detect.sh` decides the **runtime platform** (herdr / orca / none). Members always follow `harnesses:` / `runtimes:` / `ades:` in `apdt-dir/harness_matrix.yaml`; **never hard-code the counts in documentation**. Beyond these two probes, run no initialization script at all.
- If detection fails, **report to the dispatcher** and mark `[UNK]`: do not guess a default, do not degrade.
- **Both scripts always use absolute paths**. The relative path `apdt-dir/scripts/...` only holds at the project root; the working directory of DE / apdt-spec-reviewer is `<main worktree>/.worktrees/<ticket>` or a review worktree (an independent checkout with no `apdt-dir/` inside), so relative paths always fail.
- `$APDT_SCRIPTS` comes from one of two places: the `APDT_SCRIPTS=` printed by `worktree.sh add` in the dispatch prompt; or run `bash <any path you can locate>/apdt-paths.sh` yourself (prints `APDT_ROOT` / `APDT_SCRIPTS` / `APDT_SKILLS`).

## 2. Who may spawn processes, and who may not

- **Resident roles** (dir / dm / am / tm): one role one pane (一个角色一个 pane), identified by a stable role label (稳定角色标签; herdr `label`, Orca `paneTitle`; for Orca session identity also read `orcaSessionId`), **never by tab** (不以 tab 为判据); when detected as herdr / orca, rename the pane-level name to this role's name. Before every send, **look up the current address live** (实时现查当次地址; herdr `pane_id`, Orca terminal `handle`) on the current platform; it is valid for this send only and is never cached (不缓存); stop if the match is not unique.
- **Dispatched roles** (pde / de / ae / te / spec-reviewer): **subagents** whose `run_id` looks like `apdt-de{n}`, `apdt-spec-reviewer{n}`. `apdt-tm` has been a resident pane (`run_id apdt-tm`) since 2026-12-07. **Do not create panes** (`orca terminal create` / `orca agent launch` / `herdr pane create` are forbidden), **do not self-spawn a same-named agent**; only report back to the dispatcher, and be reclaimed when done.
- **Dispatch goes through subagents only** (`team.md` principle 8): always use the harness-native subagent or a named agent; if unavailable, report `[UNK]`, **never degrade to a pane**. When adapting to herdr / Orca, only spawn a helper (a clone of the role itself, not a role; available on both platforms, see [`../ops/helper.md`](../ops/helper.md)) or a resident terminal; **spawning creates a reclaim responsibility**: completion, failure and abandonment all require cleanup (see [`07-discipline.md`](07-discipline.md)).

## 3. Read platform details on demand (this file issues no commands)

| What you need | Where to read |
| --- | --- |
| Platform adaptation overview, pane lifecycle | [`02-runtime.md`](02-runtime.md) |
| herdr's three pane steps and reclaim | [`../ops/runtime.md`](../ops/runtime.md) |
| Orca's `terminal send --enter --wait-submit` | [`../harness/orca.md`](../harness/orca.md) |
| The "receipt three steps" re-check after delivery | [`03-comms.md`](03-comms.md) |
| Start commands / skill directories / concurrency caps | [`../harness_matrix.yaml`](../harness_matrix.yaml) |

## 4. Pre-flight check for Android projects

When the target repository is an Android project, **before starting work** confirm that `android-cli`, the Android skills set and platform-tools (including `adb`) are installed as described in [`../ops/optional-skills.md`](../ops/optional-skills.md); if anything is missing, mark `[SKILL_UNAVAILABLE]` and report to the dispatcher (dir / dm are also responsible for coordinating the installation); **never skip it silently**.
