# harness differences: hermes

For the common rules see [`COMMON.md`](COMMON.md); for the machine facts see [`../harness_matrix.yaml`](../harness_matrix.yaml).

## Skills and permissions

- The user-level skill directory is `~/.hermes/skills/`; the project level can use `.hermes/skills/` and `.agents/skills/`, but they are only loaded inside `skills.trusted_project_dirs`. Before using a project skill for the first time, run `hermes skills trust` (or write the project root into that configuration).
- **User-level layout (globally available, no per-project trust)**: symlink the existing `~/.agents/skills/apdt-*` into `~/.hermes/skills/`:
  ```bash
  for d in ~/.agents/skills/apdt-*; do ln -sfn "$d" ~/.hermes/skills/"$(basename "$d")"; done
  ```
  Verification: running `hermes skills list | grep apdt-` from any directory should show 8 entries (`Source=local`). The symlinks point at the whole-directory symlink `~/.agents/skills`, which finally resolves to the skill repo, so changing the repo takes effect with no reinstall. The project-level landing point is still laid by `install-skills.sh`, and the two do not conflict (project level wins on a name clash).
- **Third-party skills must be laid into `~/.hermes/skills` as well**: `~/.hermes/skills` is hermes's `skills.dir_user` in the matrix, so `bash scripts/install-third-party-skills.sh` covers it automatically (13 skills, idempotent; `--check` verifies readability and explicit-only unlocking). Skipping that layout means `apdt-de` cannot get `tdd` / `implement` / `code-review` under hermes and can only degrade with `[SKILL_UNAVAILABLE]`.
- Skills are invoked as `/<技能名>`; `hermes skills list` shows the installed skills, and `hermes chat -s <技能名>` can preload one at launch.
- The launch command `bili hermes -- hermes chat --yolo` is the yolo tier (no per-call approval), consistent with the other harnesses; when you need to narrow it, explicitly override with an `APDT_HARNESS_CMD` that keeps the `bili hermes --` prefix and state the reason. `--yolo` does not replace `hermes skills trust`: project skills still need to be trusted before they load.
- Once project skills are trusted, `.agents/skills` is shared with codex/opencode/pi and needs no duplicate layout.
- **The skill landing point must be a whole-directory symlink, never "a real directory plus symlinks pointing outside it"**: hermes runs a `skills_guard` scan on the parent directory of each project `SKILL.md`, and any symlink inside the directory pointing outside is judged `symlink_escape` (critical/traversal), isolating the whole skill — it enters neither the skill index nor the slash commands. The symptom is that the startup banner still reports "N project skill(s)" but one `/<技能>` completion is missing. `install-skills.sh` already lays it this way (link mode uses whole-directory symlinks; copy mode copies real files per `CORE_ITEMS`).
- Scan conclusions are cached by content digest in `~/.hermes/cache/project_skill_scans` (shared across projects and path-independent). Identical content reuses the old conclusion even if the directory layout changed, so delete that cache first when troubleshooting and then re-measure.

## Subagents

- The native subagent tool is `delegate_task` (`goal` / `context` / `tasks`), and the concurrency ceiling is read from `delegation.max_concurrent_children` (default 10).
- `delegate_task` has no skill argument; at dispatch (派发) time give the absolute path of the role's `SKILL.md` in `context` for the subagent to `read`, consistent with `subagent_skill: read`.
- Subagents report only to their dispatcher; when that is unavailable, report the capability gap rather than faking a team with nested processes.

## Doorbell and first-turn prompt

- The first-turn prompt can be injected with `hermes chat -q '<text>'`; an apdt pane launch does not assume a first-turn prompt, so with `first_prompt: false` launch first and send the `/apdt-*` skill command once ready.
- The herdr doorbell goes **only** through `herdr agent prompt` (2026-12-14 user ruling, "Submit a prompt to an agent"), and the delivery criterion is obtaining `agent_prompted`; without it you get rc=5 reporting non-delivery, and you must **not** fall back to `pane send-text` + `pane send-keys enter` (that types into the terminal instead of submitting a prompt, and Enter gets swallowed when the input box is busy). When herdr does not recognise the agent (`agent_not_found` / `agent_not_ready`), locate it first with `herdr agent explain <pane>`, then handle it per [`../ops/runtime.md`](../ops/runtime.md), still following the three-step re-check in [`../team/03-comms.md`](../team/03-comms.md).
