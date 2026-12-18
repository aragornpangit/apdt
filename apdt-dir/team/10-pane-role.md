# Optional: common pane-role actions (herdr / Orca)

Use this page only when a role is deployed in a pane (herdr or Orca). Identity, addressing and pane rules follow section 2
of [`00-runtime-boundary.md`](00-runtime-boundary.md); this page only writes the pane-side actions.

- Platform identity-layer details are in [`../harness/orca.md`](../harness/orca.md) and
  [`../ops/runtime.md`](../ops/runtime.md); this page does not repeat the addressing rules.
- After startup, rename the **pane title** to this role's name: the titles of the four resident panes must be exactly
  `apdt-dir` / `apdt-dm` / `apdt-am` / `apdt-tm` (the current role prefix; an old prefix counts as naming residue and must
  be corrected by hand). One resident role one pane, and a subagent never renames its parent pane's title. The standalone
  apdt toolkit has only the lean profile, and all four resident panes are started (AM gathers evidence in person, TM
  collects directly).
- **Identity and address are separated**: the rules are in section 2 of
  [`00-runtime-boundary.md`](00-runtime-boundary.md) (stable role label, never by tab, look up every time and never
  cache, stop if the match is not unique).
- A role declares the capacity and lifecycle intent it needs; the concrete pane creation and closing are performed by the
  current platform's runtime script.
- Dispatch goes only through the harness-native subagent and never creates a new pane; dispatched roles (`apdt-de` /
  `apdt-spec-reviewer`) report only to their dispatcher.
- Before closing, confirm the work is closed, to avoid closing another role's pane along with it.
- Skill invocation prefixes and the subagent method are generated from the harness matrix, never guessed by hand.
- On completion, blocking or when a ruling is needed, report the goal, the conclusion, the artifacts, the evidence and the
  open items to the dispatcher.

Detailed operations are in [`../ops/runtime.md`](../ops/runtime.md), [`../ops/comms.md`](../ops/comms.md) and
[`../ops/helper.md`](../ops/helper.md).
