# apdt optional operations adapters

The dispatch flow only uses the harness's native subagents and return channels; none of the facilities below are required. Read them only when you actually use the corresponding runtime mechanism — they are not a prerequisite for loading the role skill.

| Task | Doc |
|---|---|
| herdr pane / tab / startup and capacity | [`ops/runtime.md`](ops/runtime.md) |
| Orca worktree / orchestrated dispatch / terminal messages | [`harness/orca.md`](harness/orca.md) |
| Inbox messages, claiming and closing out | [`ops/comms.md`](ops/comms.md) |
| Multi-writer file claims | [`ops/file-claim.md`](ops/file-claim.md) |
| helper lifecycle | [`ops/helper.md`](ops/helper.md) |
| Permission troubleshooting | [`ops/permission-notes.md`](ops/permission-notes.md) |
| Third-party skills / MCP by name | [`ops/optional-skills.md`](ops/optional-skills.md) |
| Optional runtime facility tiers | [`ops/adapter-matrix.md`](ops/adapter-matrix.md) |

The main flow only requires the core artifact directories. `inbox/`, `locks/`, helper and herdr/Orca spawned resources are optional runtime state and should not end up in the formal deliverables.
