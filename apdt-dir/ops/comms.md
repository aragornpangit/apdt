# Optional: APDT inbox (收件箱) communication

The inbox (收件箱) is an optional runtime adapter that only serves send/receive for resident panes; ordinary subagents use the native return channel and need no inbox. The rules for reporting, handoff, receipts and observation channels live only in [`../team/03-comms.md`](../team/03-comms.md); this page does not repeat them.

Write the body to a file; the doorbell is looked up fresh on the current runtime platform: herdr uses `herdr pane list | jq` to get `label → pane_id` (`apdt_pane_by_label` in `lib-apdt.sh`), then submits with **`herdr agent prompt <pane> <text> --wait`** (2026-12-14 user ruling: on herdr this is the only doorbell channel, and the delivery criterion is `agent_prompted`); Orca uses `orca-resolve.sh` to get the current handle by paneTitle (+ optional worktree). Both are looked up fresh before every send, are valid for that send only, and are never cached; stop on a name collision or a missing target. Orca identity continuity is additionally verified with `orcaSessionId` and places (see [`../harness/orca.md`](../harness/orca.md)); for herdr see [`runtime.md`](runtime.md).

## Allowed directions (inbox direction matrix)

| Sender | Recipient |
|---|---|
| `apdt-dir` | `apdt-dm` / `apdt-am` / `apdt-tm` |
| `apdt-dm` / `apdt-am` / `apdt-tm` | `apdt-dir` |
| `apdt-dm` ↔ `apdt-tm` | Bidirectional direct link (opened on 2026-12-14 via `direct_dm_tm_allowed`; dispatch (派发) edges unchanged) |
| `apdt-de` ↔ `apdt-tm` | Bidirectional direct link (2026-12-16 `direct_message_edges`; read-only/conclusions only, dispatch edges unchanged) |
| `apdt-de` ↔ `apdt-spec-reviewer` | Bidirectional direct link (2026-12-16 `direct_message_edges`; read-only/conclusions only, dispatch edges unchanged) |
| `{角色}-helper` | Its principal body (one-way, no doorbell) |

`apdt-tm` (TM) has an inbox and `apdt-dir ↔ apdt-tm` is a bidirectional edge: DIR dispatches TM (when readiness starts, when the test report is written, when collection starts running), and TM reports back the test report path, the gap ticket numbers and the AC evidence. **The 2026-12-14 user ruling opened `direct_dm_tm_allowed`**: `apdt-dm ↔ apdt-tm` is also a bidirectional edge, so test conclusions and readiness gaps can reach DM directly and are no longer forced through DIR (the historical anchor `fa2dc46^` recorded `direct_dm_tm_allowed: false`; this round overturns it). **Only the message edge was opened**: DM still does not dispatch TM, and TM is still dispatched by DIR. **Extended on 2026-12-16**: `direct_message_edges` allows `apdt-de ↔ apdt-tm` and `apdt-de ↔ apdt-spec-reviewer` to connect directly across lines for read-only/conclusions (`send-msg.sh` already supports the base name of a subagent role), while dispatch edges remain unchanged (DE does not dispatch TM/reviewer, the reviewer is dispatched only by DM, and TM is still dispatched by DIR); this is limited to read-only evidence gathering and exchanging conclusions — no work-assignment instructions and no transfer of write authority. Subagents have no inbox and use the dispatcher's native return channel. Standalone roles or trimmed topologies are defined by the project's own messaging mechanism and do not follow this table.

`send-msg.sh` is the only implementation of that direction matrix; an illegal direction returns 2 and writes no message. Handle ownership follows [`../team/03-comms.md`](../team/03-comms.md); this page does not repeat it.

## Writing a message

The path is `inbox/<收件角色>/{seq}-{方向}-{slug}-{YYMMDD}T{HHMM}.md` (where `<收件角色>` is the recipient role and `{方向}` is the direction):

- `{seq}` is zero-padded to at least three digits and grows naturally past 999; the number is taken as the maximum over existing messages, `.doing/` and `.seq` plus one, and is never reused.
- **It must land on disk through the script**: hand-writing the filename does not touch `.seq` and does not look at `.doing/`, so it is bound to collide; A18 (`apdt-dir/checks/37-a18-inbox-seq.sh`) catches this with SEQ-DUP / SEQ-HIGHWATER / SEQ-DIRECTION.
- Keep the slug short and readable; the body carries the summary, the related paths, the requested action, the artifacts and the reporting requirements.

```bash
bash apdt-dir/scripts/send-msg.sh <收件角色> <自己> <slug> <正文文件> --worktree <路径|path:绝对路径>
```

`--worktree` is required: without it the command exits 2 and writes nothing, which avoids a same-named role resolving to the wrong pane; a body file that is unreadable or empty also exits 2. The doorbell resolves the target fresh on the current platform and never caches it long-term; when the target is blocked, keep the message and ask the user to handle it — do not redeliver.

## Three-state pickup

`msg-take.sh` moves unread messages into `.doing/` → read them from `.doing/` and process them → `msg-done.sh` closes them out and then deletes the in-progress message. Timeouts, stale messages and the patrol frequency are settled by project convention; on completion or blocking, report back along the dispatch relationship.
