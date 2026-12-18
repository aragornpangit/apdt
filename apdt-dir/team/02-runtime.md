# Optional: harness runtime platform adaptation

Role skills are not bound to a runtime platform; the collaboration channel is fixed to the harness-native subagent
(dispatched roles have no pane alternative). After loading, first complete the two-axis environment detection of step 1;
only load the matching adapter when the task needs platform-specific skill invocation, subagents or multi-pane
orchestration.

1. Detect both axes after loading: `$APDT_SCRIPTS/harness-detect.sh` decides the current harness (the list follows
   `harnesses:` in `harness_matrix.yaml`, not hard-coded here), `$APDT_SCRIPTS/runtime-detect.sh` decides the harness
   runtime platform (herdr / orca / none); when it cannot be recognized, report to the dispatcher and do not guess a default.
   - **Run both scripts with absolute paths** (`$APDT_SCRIPTS/harness-detect.sh`). The relative path `apdt-dir/scripts/...`
     only holds at the project root: DE's working directory is `<main worktree>/.worktrees/<ticket>` (an independent
     checkout with no `apdt-dir/` inside), so a relative path inevitably fails with "no such file or directory".
   - `$APDT_SCRIPTS` comes from one of two places: the `APDT_SCRIPTS=` printed by `worktree.sh add` in the dispatch prompt;
     or run `bash <any path you can locate>/apdt-paths.sh` yourself (prints `APDT_ROOT` / `APDT_SCRIPTS` / `APDT_SKILLS`).
   - When detected as herdr / orca, identity, addressing and pane rules follow **only** section 2 of
     [`00-runtime-boundary.md`](00-runtime-boundary.md) (stable role label, never by tab, look up every time and never
     cache); helper clones (`{role}-helper`, not a role) are in [`../ops/helper.md`](../ops/helper.md). Platform command
     details are read on demand: herdr in [`../ops/runtime.md`](../ops/runtime.md), Orca in
     [`../harness/orca.md`](../harness/orca.md); both re-check submission with the "receipt three steps".
2. Read [`../harness/COMMON.md`](../harness/COMMON.md) and one difference document for the current platform.
3. Start commands, skill directories, invocation prefixes and concurrency capability follow
   [`../harness_matrix.yaml`](../harness_matrix.yaml).
4. Subagent naming, skill injection and waiting use the platform-native capability; when unavailable, degrade explicitly
   and never fake multi-agent work.
5. Concurrency is decided by dependencies and capacity; **when capacity becomes the bottleneck, first spawn a same-role
   helper** (派生同角色 helper — the expander 扩容器 of a resident role, which must not be replaced by an extra same-role
   subagent); only when helpers are still not enough, open more same-role subagents. After receiving tickets, `apdt-dm`
   **fills the slots in one go** for independent units using a workflow or several subagents and dispatches `apdt-de`
   directly (see `apdt-dm/SKILL.md` and [`07-discipline.md`](07-discipline.md)); only dependencies or shared resources
   justify serializing, with the reason written down. The configured value is only a global cap.
6. When using a harness runtime platform, also read the adapters listed in
   [`../harness/README.md`](../harness/README.md); neither herdr nor Orca is a harness, so do not change the matrix's
   `harnesses:` section and do not add `per_harness` entries. Runtime platforms are split into two sections, `runtimes:`
   (herdr) and `ades:` (Orca), each member carrying a `kind`; `harness-detect.sh` only decides the harness,
   `runtime-detect.sh` only decides the runtime platform.

The delivery channel is decided by the runtime platform detected in step 1, never guessed from the harness: when detected
as herdr, use the three pane steps in [`../ops/runtime.md`](../ops/runtime.md); when detected as orca, read the
`terminal send --enter --wait-submit` three steps in [`../harness/orca.md`](../harness/orca.md); both must re-check
submission with the "receipt three steps" of [`03-comms.md`](03-comms.md).

The herdr pane lifecycle is in [`../ops/runtime.md`](../ops/runtime.md). Execute step 1 after loading a role skill;
steps 2–6 are executed only when the task needs platform capability.
