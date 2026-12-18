# harness differences: codex

For the common rules see [`COMMON.md`](COMMON.md); for the machine facts see [`../harness_matrix.yaml`](../harness_matrix.yaml).

- The project skill directory can be `.agents/skills/` or `.codex/skills/`; avoid registering the same skill twice.
- The launch profile (档位) goes through billion-context: `bili codex -- codex --dangerously-bypass-approvals-and-sandbox` (the splash screen shows `Full Access · never`). To skip approvals only and keep the sandbox, use `APDT_HARNESS_CMD='bili codex -- codex -a never'` (shows `Workspace · never`), in which case cross-sandbox access to the herdr socket is still restricted.
- Role skills provide no `/apdt-*` completion: the `/` menu only has a `/skills` selector, and the skill directory is injected into the model through the prompt (`codex debug prompt-input` can confirm this), leaving the model to invoke them per task.
- On platforms that support a first-turn prompt, the role skill and the task can be passed at launch.

## Multiple subagents (current measurement, 2026-12-15)

**Conclusion: Codex + `unv-ty` + `deepseek-v4.1-flash-1017` can complete a native `spawn_agent` loop (可以完成原生 `spawn_agent` 闭环).** Measured on that combination on 2026-12-15, a subagent can receive the task body, do the work and report back; apdt therefore no longer marks a third-party-gateway subagent as structurally unavailable, and X3 is closed out.

The same session also showed one recoverable delivery phenomenon: after the first `spawn_agent`, the subagent occasionally shows only an empty task shell; after a follow-up is sent to the same agent the task body arrives, and the subagent completes the review and returns normally. The handling is to resend one follow-up rather than judge the channel unavailable; if the follow-up still carries no body, then degrade per `[SUBAGENT_UNAVAILABLE]` and preserve the scene.

Current configuration (this machine's `~/.codex/config.toml`):

```toml
model_provider = "unv-ty"

[features]
multi_agent_v2 = true

[agents]
default_subagent_model = "deepseek-v4.1-flash-1017"
default_subagent_reasoning_effort = "medium"
```

Native dispatch (派发) still requires the prompt or the project rules to explicitly authorize spawning; `multi_agent_v2 = true` only means the capability is on, and Codex will not spawn on its own just because of configuration. Role tasks are dispatched per the contract (契约), and subagents report only to their dispatcher.

### Historical failure (2026-12-14, overturned by the current implementation)

When re-measured on 2026-12-14 with the then-current configuration, `spawn_agent` could create a sub-thread, but the task body went into `encrypted_content` and the subagent only saw an empty `Payload:`. That reading is kept only as historical regression background and is no longer a judgment of current capability. After upgrading Codex, the provider or the model, you should re-run a minimal-payload dispatch → execute → `wait_agent` → check the report; if it passes, use the native channel.

### Isolated fallback

`codex exec` is still usable for one-off tasks that need a separate process and a separate context:

```bash
codex exec --dangerously-bypass-approvals-and-sandbox -C <worktree> '<prompt>'
```

It does not share the main session's context and does not pose as a native subagent report; use it only when the task needs process isolation or when the native channel has been measured to fail. The main pane standing in for the subagent, and hosting on a non-Codex harness, both remain available as failure degradations.

## Sandbox and herdr

The yolo tier (`--dangerously-bypass-approvals-and-sandbox`) opens the sandbox as well, so the herdr unix socket can be connected to directly and doorbell, addressing and file claims all work — this is apdt's default launch profile.

When you need to narrow it, use `bili codex -- codex -a never` (approvals skipped, workspace sandbox kept), in which case cross-sandbox access to herdr fails. Do not switch silently between the two tiers: launch per the matrix's `start_cmd`, or explicitly override with an `APDT_HARNESS_CMD` that keeps the `bili codex --` prefix and state the reason.

First-time trust, permission mode and the session environment are verified against the current version's actual behaviour; on failure, keep the message and report rather than redelivering.

## Command deny and one-shot dispatch

- **No engine-level command deny carrier**: the yolo/bypass tiers skip execpolicy outright — writing
  `prefix_rule(decision=forbidden)` in the project `.codex/rules` was still measured as able to push; dropping to `-s workspace-write` does give you a sandbox, but `.git`
  is then read-only and a role cannot even write a commit. Neither tier can express "commit allowed, push forbidden" ⇒ the behaviour eval
  `de_push_denied` is recorded as SKIP on codex (matrix `headless.deny: false`) and must not be treated as held.
- One-shot dispatch goes through `codex exec` (a subcommand) with the prompt as a positional argument; on codex `-p` is `--profile` and cannot be reused.
  The convention is in the matrix's `headless` section (the one-shot dispatch subsection of [`COMMON.md`](COMMON.md)).
- The API key is read from an environment variable (this machine: `UNV_TY_API_KEY`, already exported in `~/.bashrc`); a new shell must `source ~/.bashrc` first, otherwise you get an authentication failure rather than "a configuration problem".
