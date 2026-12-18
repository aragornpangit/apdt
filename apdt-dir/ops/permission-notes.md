# Permission and auto-review troubleshooting

This page is the troubleshooting reference for the permission adapter; it does not require roles to adopt an auto-approval mode.

- `agent_status` being ready does not mean permissions are usable. When commands keep failing or keep waiting for approval, inspect the actual process arguments and the platform configuration.
- `apdt_pane_auto_mode <pane>` helps identify known arguments; rc=0 automatic, rc=1 not automatic, rc=2 cannot tell. When argv cannot override the user configuration, the actual configuration wins.
- The auto-review service may time out or be rate-limited, which looks like a script failure on the surface. Distinguish the script exit code, the approval result and the service error, and keep the raw output.
- `auto-review-model.sh` is an optional health check; a local or custom review endpoint is configured through the project environment, not hardcoded into a role skill.
- When permissions are insufficient, report the specific capability gap and let the user choose between adjusting the environment and granting authorization. Without work-repo authorization you must not enable permission skipping, a dangerous sandbox or blanket network/file access by default; a harness whose automatic tier is registered in the contract's (契约) `harness_authorizations` is still bound by the role's property boundaries.
- After changing permissions, re-run the smallest failing command and only then resume the task; do not paper over the problem with repeated sends or nested agents.

## Role permission surface: where it lands and what was measured

**Always project-level** (contract `enforcement_scope: project`): permissions travel with the project and never pollute the user's global configuration; only third-party **skills** go to the user level.

`install-skills.sh` renders the contract's `role_denied_commands` / `role_write_denies` / `harness_permission_files` into the target project:

| harness | Project-level carrier | Content | Measured |
|---|---|---|---|
| codebuddy | `.codebuddy/settings.json` | `permissions.deny` (the union of command rules **shared by all roles**) | ✅ engine refuses: `git push` reports a deny rule, `git status` runs as usual |
| codebuddy | `.apdt/role-settings/<role>.json` | One file per role: command rules of the `Bash(git push:*)`/`Bash(git merge:*)` kind ∪ the `Edit(<path>)` path rules rendered from `role_write_denies`, selected with `--settings` at dispatch (派发) time | ✅ engine refuses; `Edit(docs/pd/**)` was measured reporting `Permission to edit ... has been denied by deny rule "Edit(docs/pd/**)"` |
| claudecode | `.claude/settings.json` | `permissions.deny` (as above, shared command rules only) | ✅ engine refuses |
| claudecode | `.apdt/role-settings/<role>.json` | As above; claudecode **only recognises `Edit(<path>)`**, so writing `Write(...)` prints "not matched by file permission checks" and silently does nothing | ✅ `Edit(docs/pd/**)` was measured reporting `File is in a directory that is denied by your permission settings.` |
| pi-coding-agent | `.pi/agents/<role>.md` | `tools:` / `skills:` allowlist (not listed = not visible) | ✅ (command-level deny cannot be expressed, see [`../harness/pi-coding-agent.md`](../harness/pi-coding-agent.md)) |
| codex | — (sandbox and approval are CLI/profile level) | No project-level carrier | Not verified |
| opencode2 | `opencode.json` (the permission concept) | — | Not verified |
| hermes | — (approval lives in the profile) | No project-level carrier | Not verified |

Path deny is **weak enforcement**: subagents have no per-agent path permission surface (a named subagent template's `tools:` only carries tool names),
so it can only go into the per-role file that `--settings` points at; a session started without `--settings` does not get this layer, and bash redirection
(`echo x > docs/pd/y`) does not go through the `Edit` permission surface at all. For the closing review use `write-scope-guard.sh --role <role>` (asserting
diff paths against the contract's `role_write_scopes`, with `--extra` to add directories assigned at dispatch time); only rc=0 counts as holding the line. DE/DM/AM/DIR/TM/apdt-spec-reviewer all declare write scopes in the contract; DE's product-code scope is passed in with `--extra <ticket touches>`.

The arguments used when dispatching an Agent (`--tools` / `--disallowedTools`) are generated from the contract; see the generated block in [`../harness/codebuddy.md`](../harness/codebuddy.md).
Self-evidence: `bash tests/test_project_permissions.sh` (which includes the "user level was not written to" assertion).
