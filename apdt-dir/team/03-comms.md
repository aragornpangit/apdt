# Reporting protocol (platform-neutral canon)

This section is the single source for all reporting, handoff, receipt and observation-channel rules; role `SKILL.md`
files, `team.md`, `ops/comms.md` and `07b-dispatch.md` only reference this section and never restate it. The inbox
direction table and the message-writing commands are in [`../ops/comms.md`](../ops/comms.md).

## Single-line reporting

A direct subagent reports results, evidence and open items to its **dispatcher** only through the native return channel the
dispatcher provided; cross-domain issues are closed by the common coordinator. Inter-role interconnection, skipping levels
and cross-department direct links are all forbidden (the only exception is the cross-line read-only/conclusion message
edges listed in the "allowed directions" table of [`../ops/comms.md`](../ops/comms.md): `apdt-dm ↔ apdt-tm`,
`apdt-de ↔ apdt-tm`, `apdt-de ↔ apdt-spec-reviewer`; `direct_message_edges` only opens message edges, dispatch edges and
write authority are unchanged), and this prohibition does not depend on topology, role combination or whether the inbox
is enabled. Blocking and missing capability are reported in the same direction, and a report contains the goal, the
conclusion, the artifacts, the evidence and the open items.

**Observation channels are held layer by layer along the reporting line**: a subordinate pane / terminal handle and the
live screen belong only to its direct dispatcher (`apdt-dir` → `apdt-dm` / `apdt-am` / `apdt-tm`; `apdt-dm` → `apdt-de` /
`apdt-spec-reviewer`), and must not be requested, handed over or read across levels. A superior verifies only through
re-checkable artifacts (commit SHA, diff, test output, log paths); the integration ref is handed over only through ticket
commit/push, and no native, inbox or Orca lateral direct link is opened.

Currently ruled message edges: the test line belongs to the product side (DIR dispatches TM, TM reports to DIR and runs the
collection directly); on 2026-12-14 the user ruled to open `direct_dm_tm_allowed` — **DM ↔ TM has a message edge**, so test
conclusions and readiness gaps can reach DM directly without being forced through DIR; on 2026-12-16
`direct_message_edges` was generalized to cross-line read-only/conclusion edges: `apdt-de ↔ apdt-tm` (DE asks directly for
test conclusions / environment readings) and `apdt-de ↔ apdt-spec-reviewer` (verdict evidence clarification; the reviewer
is read-only/conclusion only and assigns no work), none of which changes the dispatch edges: DM still does not dispatch TM,
TM is still dispatched by DIR, and the reviewer is still dispatched only by DM. Historical anchors are in
[`../ops/comms.md`](../ops/comms.md).

## Receipt three steps

Send the text → submit → re-check that the submission was accepted; a missing step counts as not delivered, and delivery is
never judged from "the terminal was written to". **In herdr, submit and re-check are the same action**:
`herdr agent prompt <pane> <text> --wait` (2026-12-14 user ruling, the only channel); only getting `agent_prompted` counts
as accepted, paired with `pane read` to read the reply; do not fall back to `pane send-text` + `pane send-keys enter` (that
types into the terminal: it bypasses the agent submission surface, and Enter is swallowed when the input box is busy).
Orca uses `orca terminal send --terminal <id> --text '<msg>' --enter --wait-submit 15` (`terminal send` does not append a
carriage return by default). Platform commands are chosen by the detection result of [`02-runtime.md`](02-runtime.md).

## Long receipts and handoff documents

The terminal scrollback window is limited, and switching harness or session means switching process, so context can only
be continued through self-description:

- When a receipt exceeds one screen (about 40 lines), write it to `<role>-reply-<YYMMDD>T<HHMM>.md` and return only
  "path + three-line conclusion" in the terminal.
- `handoff` is triggered explicitly by the user (用户) before the previous session ends: it compresses the current progress into
  a handoff document for the **same role** (同一角色) to read and continue in the next session, instead of relying on
  recollection. A handoff document is not a cross-role communication channel, nor a prerequisite for any role to start work.
- The handoff document writes evidence paths rather than conclusion summaries, so the successor re-checks by path. Files
  under `/tmp` get lost; key conclusions are written back into the in-repo evidence bucket and the handoff document keeps
  only pointers.

```markdown
# <role> handoff — <topic> (<YYYY-MM-DD HH:MM>)

## Goal and status
- Goal: <one sentence>
- Current status: <done / in progress / blocked>
- Last action and result: <command or action> ⇒ <rc / conclusion>

## Artifacts and evidence (must be reproducible)
| Artifact | Path (absolute or in-repo) | Identity / checksum |
|---|---|---|
| … | … | <sha256 / commit / 文件行号> |

## Open items (the successor must know)
- <to decide / to run / to supply>

## Scope limits (must not be extrapolated)
- <no cross-package comparison / single writer / sample n / superseded rounds>

## Next steps (in order)
1. …
```

## Tools and skills

Choose the tools that are available and suitable in the current environment per task; no vendor, skill package or version
is forced; when a third-party adapter is enabled, name it item by item as described in
[`../ops/optional-skills.md`](../ops/optional-skills.md). When a tool is unavailable, explain the impact and adopt a
verifiable alternative; capabilities that need user authorization are never opened by the role itself. After loading a
skill, detect the two environment axes per [`02-runtime.md`](02-runtime.md); platform invocation details are read in
[`../harness/README.md`](../harness/README.md) only when actually used. Files shared by several writers may be coordinated
with [`../ops/file-claim.md`](../ops/file-claim.md); a single writer needs no extra ceremony.

## Bulletin board and sequence handoff

A handoff does not copy the whole report, it only passes the sequence number: the board is an index, the inbox is the
source of truth.

```bash
bash apdt-dir/scripts/board-append.sh --role <role> --type claim|change|test|done|block \
     --summary "one sentence" [--ref "commit SHA/path"]
bash apdt-dir/scripts/board-tail.sh --from <sequence-number>
bash apdt-dir/scripts/board-tail.sh --last 8
bash apdt-dir/scripts/board-verify.sh
```

Sequence numbers are unique across the project, monotonically increasing and never reused; they are allocated by
`board-append.sh` inside `flock`, and the board must never be written by hand; the handoff form is `详见 #000012`.
`msg-done.sh` writes a `done` entry automatically when closing. A board write failure does not block closing, but a red
`board-verify.sh` must be fixed immediately. Board sequence numbers and the ticket numbers / acceptance numbers of
`04-naming.md` are two separate numbering spaces.
