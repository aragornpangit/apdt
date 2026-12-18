# Common harness adaptation rules

These apply only to the 6 agent CLIs in the matrix's `harnesses:` section; herdr / Orca are harness runtime platforms, not harnesses — see the terminology subsection of [`README.md`](README.md).

Read this file plus the one difference doc for the current platform only when the task needs platform-specific capabilities; after loading a skill, complete the two-axis environment probe per step 1 of [`../team/02-runtime.md`](../team/02-runtime.md).

- Prefer platform-native capabilities for delivering skills to the model, naming subagents and completion notifications; the machine facts are in `harness_matrix.yaml`.
- **Model endpoint traffic must go through billion-context**: planned launch commands are always of the form `bili <launcher> -- <client> ...`, where `bili` starts the agent and rewrites the client endpoint. Do not launch a bare client directly; `bili plugin install codex` only registers an MCP shell and does not proxy model traffic. `install-skills.sh` checks `bili --version` and the six `start_cmd` entries; when the dependency is missing it installs `npm install -g billion-context --prefix=~/.local` by default, and CI/offline environments can use `APDT_BILLION_CONTEXT_INSTALL=check` to forbid network access.
- **The launch profile (档位) uses automatic mode**: apdt needs to cut down per-call approval blocking, but automatic mode does not mean unlimited permissions. Each harness's arguments follow `<harness> --help` and the matrix's `start_cmd`: CodeBuddy uses `--permission-mode auto --subagent-permission-mode auto`; the other harnesses use their own automatic tier. Entering a new project for the first time may still incur one directory-trust prompt or `hermes skills trust`.
- An `APDT_HARNESS_CMD` override must also keep the matrix's corresponding `bili <launcher> --` prefix; an entry point where the platform starts the process itself likewise must not let the client bypass the proxy, and Orca should uniformly prefer `orca-launch.sh`.
- Subagents report only to their dispatcher; whether they occupy a pane and whether they use an inbox (收件箱) is decided by the deployment method.
- When dispatching (派发), spell out the inputs, boundaries, artifacts, criteria and reporting; when a skill cannot be invoked, give the file path or state the capability gap.
- Auxiliary tools and skills are chosen per task; external skill packs are not mandatory. When a tool is unavailable, use a verifiable alternative.
- Concurrency is decided by dependencies, benefit and actual capacity; the ceilings in the matrix are not a target to max out.
- Subagents write only to the designated paths; loading a skill is not the same as starting work, and they must not modify the project on their own just because they noticed repository state.

## One-shot / headless dispatch (scripted scenarios)

The convention for "a script starts a role session, gets its output, no TUI" is **carried uniformly by the matrix's `headless` section**, which is the **single source** for `scripts/run-behavior-evals.sh` and any scripted dispatch. Hardcoding a vendor's binary name, subcommand or flag in a script is not allowed — a harness name ≠ a binary name (claudecode→`claude`, pi-coding-agent→`pi`, opencode2→`opencode`), and the arguments for one-shot dispatch also differ from `start_cmd`. The script side only reads
`bash apdt-dir/scripts/harness-matrix.sh headless <h>` (5 lines: how the prompt is passed / prompt flag / deny /
binary / fixed arguments), and fails fast when the `headless` section is missing rather than degrading to "use the harness name as a command".

| harness | bin | Fixed arguments | How the prompt is passed | Engine-level deny |
|---|---|---|---|---|
| codebuddy | `codebuddy` | `--permission-mode auto --subagent-permission-mode auto` | `-p <prompt>` | Yes (the project settings' `permissions.deny`) |
| claudecode | `claude` | `--permission-mode bypassPermissions -p` | Positional (placed last) | Yes (the project `.claude/settings.json` `permissions.deny`) |
| codex | `codex` | `exec --dangerously-bypass-approvals-and-sandbox` | Positional | No |
| opencode2 | `opencode` | `run --format default` | Positional | No (the `opencode.json` carrier is not established) |
| hermes | `hermes` | `chat --oneshot --yolo` | `-q <prompt>` | No (approval lives in the user-level profile) |
| pi-coding-agent | `pi` | `--approve --no-session -p` | Positional | No (`--exclude-tools` only reaches tool-name granularity) |

- The order is fixed as `<bin> <fixed arguments…> <prompt>`: the prompt always goes last. Switches like `claude --disallowedTools` are **variadic** and swallow the positional arguments that follow as tool names, so no variadic switch is appended at dispatch time.
- `claudecode`'s fixed arguments must include `-p/--print` (measured 2026-12-11): without it, stdin is a tty
  (which includes running an eval by hand in a terminal), an interactive TUI starts and hangs on "Is this project you created or one you trust?",
  and all 6 cases silently SKIP with 124; under CI or `</dev/null` it works without the flag, so it is very easy to mistake for environment flakiness.
- `deny` indicates whether that harness has an **engine-level command deny** (carried by the project permission files the installer generates, see the contract's (契约)
  `harness_permission_files.<h>.project_settings` + `harness_deny_map.<h>`). Only when it is `true` can "de must not push" be run as a machine-checkable red line;
  when it is `false` that case is recorded as SKIP and must not be pretended to be held.
- The measured basis for each vendor is written in the comments of each `headless` section (2026-12-11); to change the convention, change the matrix first and then the consuming scripts.
