# apdt diagrams

Four core diagrams, each kept as a Mermaid source file (`.mmd`) next to the SVG rendered from it.
The `.mmd` file is the editable source; regenerate the SVG with:

```bash
cd docs/diagrams
for f in *.mmd; do mmdc -i "$f" -o "${f%.mmd}.svg" -b white; done
```

| Diagram | Source | Rendered | What it shows |
|---|---|---|---|
| Role topology, dispatch edges and write authority | [`01-role-topology.mmd`](01-role-topology.mmd) | [`01-role-topology.svg`](01-role-topology.svg) | The six lean roles, which pane dispatches which subagent, the read-only message edges, the hard dispatch bans and the sole authoritative writer per artifact directory. |
| Three-phase workflow | [`02-three-phase-workflow.mmd`](02-three-phase-workflow.mmd) | [`02-three-phase-workflow.svg`](02-three-phase-workflow.svg) | Define → build → review and deliver, the A14 readiness gate, the rework loop with its two-round breaker, the four-step closeout (conditional final review → merge → re-run gates → push) and the software/device acceptance split. |
| Gate and registry map | [`03-gate-registry-map.mmd`](03-gate-registry-map.mmd) | [`03-gate-registry-map.svg`](03-gate-registry-map.svg) | The 28 check files behind `apdt verify`, grouped by theme, with their gate ids, entry counts and the two WARN-only gates, plus the negative-control runner. |
| Dispatch, reporting and closeout sequence | [`04-dispatch-and-inbox.mmd`](04-dispatch-and-inbox.mmd) | [`04-dispatch-and-inbox.svg`](04-dispatch-and-inbox.svg) | The end-to-end message flow from the user through DIR, AM, TM, DM, DE and the independent reviewer, including rework, the conditional final review and AC sign-off per track. |

Facts in these diagrams are derived from [`apdt-dir/team/01-org.md`](../../apdt-dir/team/01-org.md),
[`apdt-dir/team/06-workflow.md`](../../apdt-dir/team/06-workflow.md),
[`apdt-dir/team/07b-dispatch.md`](../../apdt-dir/team/07b-dispatch.md),
[`apdt-dir/checks/registry.yaml`](../../apdt-dir/checks/registry.yaml) and
[`apdt-dir/apdt_contract.yaml`](../../apdt-dir/apdt_contract.yaml).
When a diagram and the contract disagree, the contract wins.
