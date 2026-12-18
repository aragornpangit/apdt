# harness differences: codebuddy

For the common rules see [`COMMON.md`](COMMON.md); for the machine facts see [`../harness_matrix.yaml`](../harness_matrix.yaml).

- The project skill directory is `.codebuddy/skills/` and the user-level one is `~/.codebuddy/skills/`.
- Skills are invoked as `/<技能名>`; the subagent tool is named `Agent` (measured on 2.186.0, with arguments `subagent_type` / `description` / `prompt` / `run_in_background`; the `teammate` written in old docs does not exist), and a subagent uses the unique role name and states the task explicitly.
- Whether a skill enters the model's visible list depends only on `disable-model-invocation: true` in the `SKILL.md` frontmatter; **setting it to true merely removes it from the recommended list, it does not block**: measured on 2.189.0, `Skill("<名>")` returns the skill body in both the main session and subagents (no refusal, no warning), and the only one where it has an effect is claudecode (see [`claudecode.md`](claudecode.md)). `allow_implicit_invocation` in `agents/openai.yaml` is a codex-specific field that codebuddy does not read. A third-party explicit-only skill must point at `~/.agents/skills-unlocked/<name>` and be re-verified with `install-third-party-skills.sh --check`.
- The launch profile (档位) goes through billion-context: `CODEBUDDY_AUTO_REVIEW_TIMEOUT_MS=300000 bili codebuddy -- codebuddy --permission-mode auto --subagent-permission-mode auto`. Entering a new directory for the first time may still incur one trust confirmation; `auto` is not the same as allowing everything and is still bound by CodeBuddy's permission policy.
- A codebuddy pane does not use `cbc-herdr` for status reporting (that plugin is not enabled); **the doorbell still goes through `herdr agent prompt`** (the only channel, 2026-12-14 user ruling) and must not switch to `pane send-text` just because cbc status reporting is missing. If `agent prompt` reports `agent_not_ready`, first run `herdr agent explain <pane>` to see how herdr recognises the foreground process (process detection recognises both executable names `cbc` and `codebuddy`), then handle it per [`../ops/runtime.md`](../ops/runtime.md); `send-msg.sh` never falls back to typing on the keyboard and reports non-delivery with rc=5 if it was not accepted.
- The actual concurrency ceiling is read from the matrix or the current environment configuration; maxing it out is not required.
- When a skill cannot be invoked, read the corresponding `SKILL.md`; when subagents cannot be used, report the capability gap.
- **Named subagents** (2026-11-26 user ruling, isomorphic to claudecode): once `.codebuddy/agents/apdt-*.md` is registered you can address `Agent{type:"apdt-de"}` directly, and `install-skills.sh --harness codebuddy` lays it in; the frontmatter `tools:` is generated from the contract's (契约) `role_tools` × codebuddy aliases (stage ④ of `gen-role-agents.sh`), hand-editing means drift and the A6o gate (门) goes red. **Only when it is not laid down or the mechanism is unavailable** do you fall back to `general-purpose` plus naming the skill in the prompt (`/<技能名>`) or giving an absolute `SKILL.md` path, marked `[UNK]`; whether the subagent can read it depends on that naming, since cbc does not automatically inherit the skill list. Judge from the `Agent`'s `tool_result`, not just from the final `result` text — the main session tends to `Read` it again itself and mix it into a paraphrase.
- **Role tool surface** (2026-11-22): when dispatching with the `general-purpose` fallback you must pass `--tools`, with the values in the table below. This is how the cbc side turns "a read-only role does not modify files" from prose into a permission surface — the `auto` permission tier does not restrict the tool set, while a named subagent directly consumes the `tools:` in its definition file.

<!-- gen:role-tools:codebuddy（由 gen-role-agents.sh 生成，勿手改） -->
派 Agent 时带的参数（由契约 `role_tools` / `role_denied_commands` 生成）：

| 角色 | `--tools` | `--disallowedTools` |
|---|---|---|
| `apdt-de` | `Read,Grep,Glob,Bash,Edit,Write,Skill,ToolSearch` | `Bash(git push:*),Bash(git merge:*)` |
| `apdt-spec-reviewer` | `Read,Grep,Glob,Bash,Write,Skill,ToolSearch` | `Bash(git push:*),Bash(git merge:*)` |

（`Skill` 用来调用技能、`ToolSearch` 用来发现工具；MCP server 由各 harness 的 MCP 配置文件注册，不进 `--tools`。`--disallowedTools` 是**引擎级**拒绝：实测 `Bash(git push:*)` 直接报 deny rule，命令根本跑不出去。）
<!-- /gen:role-tools:codebuddy -->
