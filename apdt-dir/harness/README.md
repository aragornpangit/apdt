# Optional harness adapters

## Terminology (two axes, never mixed)

- **harness** = the CLI that hosts the agent; there are 6: `pi-coding-agent` / `codebuddy`(cbc) / `claudecode` / `codex` / `hermes` / `opencode2`. The criterion: it has its own skill-discovery directory, slash prefix, subagent mechanism and launch profile (档位) — that is, it appears in the matrix's `harnesses:` section.
- **harness runtime platform (harness-runtime-platform)** = the environment that hosts the harness's execution; it only provides pane / worktree / UI / orchestration / communication primitives, and what runs inside it is still some harness — **it is not a harness**. The matrix has two sections, each member carrying its own `kind`: `runtimes:` (herdr, `kind: pane-runtime`) and `ades:` (Orca, `kind: ade`); the two sections can be stacked and are never merged into a single enum.

`harness-detect.sh` only determines the harness, `runtime-detect.sh` only determines the harness runtime platform; the two are orthogonal and are never merged into a single enum.

When actually using a platform, read [`COMMON.md`](COMMON.md) plus the one matching difference doc:

- [`pi-coding-agent.md`](pi-coding-agent.md)
- [`codebuddy.md`](codebuddy.md)
- [`claudecode.md`](claudecode.md)
- [`codex.md`](codex.md)
- [`hermes.md`](hermes.md)
- [`opencode2.md`](opencode2.md)

The skill directories, invocation prefixes, launch commands and concurrency capabilities have [`../harness_matrix.yaml`](../harness_matrix.yaml) as their single machine fact. There are three places where named subagent definitions live: pi-coding-agent's templates are in `pi-coding-agent-agents/`, claudecode's `.claude/agents/` definitions are in `claudecode-agents/`, and codebuddy's definitions are in `codebuddy-agents/` (their frontmatter is generated from the contract's (契约) `role_tools`/`role_skills`, see [`pi-coding-agent.md`](pi-coding-agent.md), [`claudecode.md`](claudecode.md) and [`codebuddy.md`](codebuddy.md)).

## Optional harness runtime platform adapters

A runtime platform member is not a harness: what runs inside it is still one of the agents above. Default collaboration does not depend on them; read an adapter only when you actually need multi-pane, terminal orchestration or that runtime platform's capabilities. The machine facts live in the matrix's `runtimes:` / `ades:` sections respectively; the `harnesses:` section and `per_harness` are unchanged:

- [`orca.md`](orca.md) — the Orca runtime platform: Orca worktrees, orchestrated dispatch (派发) and terminal message mapping (`ades.orca`).
- For the herdr side (`runtimes.herdr`) see [`../ops/runtime.md`](../ops/runtime.md), which belongs to `ops_docs`; enabled when `runtime-detect.sh` ⇒ herdr.

Exactly one of the two runtime platforms is used, decided by `runtime-detect.sh` and read on demand; neither is a prerequisite for a role to start work.

`BACKLOG.md` is maintenance material and is not on any role's load path. After loading a role skill, first probe the harness and its runtime platform per step 1 of [`../team/02-runtime.md`](../team/02-runtime.md); this directory is read only when the task needs platform capabilities.
