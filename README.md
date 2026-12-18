# apdt

**APDT (A Product-team Toolkit) — a multi-role software delivery skill pack.**

A single-tier (档位) lean thin path with 6 roles (DIR / DM / AM / DE / TM / apdt-spec-reviewer), split into 3 phases (阶段): **Define** (DIR writes the SPEC straight to disk with `to-spec`) → **Implement** (DM splits the tickets, DE does one commit per ticket with `code-review` as an author self-check) → **Review & Deliver** (`apdt-spec-reviewer` reviews independently, DM merges and pushes). Research and device execution are conditional actions inside a phase: AM gathers evidence first-hand along the channel matrix, TM runs the collection directly and writes the report. The only workflow source of truth is [`apdt-dir/team/06-workflow.md`](apdt-dir/team/06-workflow.md).

## Install

```bash
npm install -g billion-context --prefix=~/.local
bash apdt-dir/scripts/init-project.sh <project-root>               # create the project skeleton and install the 6 role skills (symlinks by default)
bash apdt-dir/scripts/install-skills.sh <project-root>             # only install the 6 role skills into the project
bash apdt-dir/scripts/init-project.sh <project-root> --skip-skills # only create directories, install later
bash apdt-dir/scripts/init-project.sh <project-root> --with-comms  # optional: also create inbox/ and locks/ (inbox adapter)
```

The standalone apdt toolkit ships a single tier, `lean` (6 roles); it offers no lite/standard/full and no `--with` add-ons (passing one errors out instead of being silently ignored). `--copy` turns the default symlinks into copies. For harness / runtime platform detection see [`QUICKSTART.md`](QUICKSTART.md); for details see [`apdt-dir/OPS.md`](apdt-dir/OPS.md).

## Verify

```bash
bash apdt-dir/bin/apdt verify <project-root>            # every gate (default)
bash apdt-dir/bin/apdt verify --verbose <project-root>  # also print each OK item
bash apdt-dir/scripts/check-apdt.sh <project-root>      # compatibility shell, equivalent to apdt verify
```

Structural facts are driven by `apdt-dir/apdt_contract.yaml` and `harness_matrix.yaml`; rule ownership, gates (门) and artifact contracts (契约) are described in [`DESIGN.md`](DESIGN.md). The repo self-check also runs negative controls and unit tests: `bash apdt-dir/checks/run-negative.sh`, `python3 tests/run_suite.py --all`; the fast and slow integration tiers can be selected with `--fast` / `--slow` respectively.

## Diagrams

Four core diagrams live in [`docs/diagrams/`](docs/diagrams/README.md), each as a Mermaid source (`.mmd`) next to its rendered SVG: role topology and write authority, the three-phase workflow, the gate and registry map, and the dispatch/reporting sequence.

## Further reading

| Topic | Canonical doc |
|---|---|
| Collaboration principles and reporting protocol | [`apdt-dir/team.md`](apdt-dir/team.md) · [`apdt-dir/team/03-comms.md`](apdt-dir/team/03-comms.md) |
| Topology, write permissions, role forms | [`apdt-dir/team/01-org.md`](apdt-dir/team/01-org.md) |
| The 3-phase workflow | [`apdt-dir/team/06-workflow.md`](apdt-dir/team/06-workflow.md) |
| Dispatch templates and platform adaptation | [`apdt-dir/team/07b-dispatch.md`](apdt-dir/team/07b-dispatch.md) |
| Naming and directories | [`apdt-dir/team/04-naming.md`](apdt-dir/team/04-naming.md) · [`apdt-dir/team/05-dirs.md`](apdt-dir/team/05-dirs.md) |
| Script inventory and version maintenance | contract `core_scripts` / `optional_scripts` / `version_sources` · [`apdt-dir/CHANGELOG.md`](apdt-dir/CHANGELOG.md) |

The contract is the machine-readable source of truth; where this page conflicts with the deep docs, the contract and the corresponding canonical doc win.

## License

[MIT](LICENSE) © 2026 aragornpangit. For the third-party originals see [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).
