# apdt Quickstart

A single-tier (档位) lean thin path with 6 roles (DIR / DM / AM / DE / TM / apdt-spec-reviewer): Define → Implement → Review & Deliver. DIR writes the SPEC straight to disk with `to-spec`; AM does the research first-hand along the channel matrix; TM runs the collection directly and writes the report. Research, issue, handoff and board are enabled on demand. For tiers see [`README.md`](README.md); the workflow canonical doc is [`apdt-dir/team/06-workflow.md`](apdt-dir/team/06-workflow.md).

## 1. Install

```bash
npm install -g billion-context --prefix=~/.local
bash apdt-dir/scripts/init-project.sh <project-root>               # create the skeleton and install the 6 role skills
bash apdt-dir/scripts/install-skills.sh <project-root>             # only install the 6 role skills into the project
bash apdt-dir/scripts/init-project.sh <project-root> --skip-skills # only create directories, install later
bash apdt-dir/scripts/install-skills.sh --user --harness all       # optional: user-level discovery root
bash apdt-dir/scripts/init-project.sh <project-root> --with-comms  # optional: inbox/ and locks/ (not created by default)
```

The standalone apdt toolkit has only the `lean` tier: `--profile lean` is equivalent to the default, while passing lite/standard/full or `--with` errors out (rc=2, never silently ignored). `--copy` turns the default symlinks into copies.

## 2. Run

1. **Define**: DIR confirms the goal, what is out of scope and the AC; for a small change the AC goes into the ticket, for a full requirement it lands in `docs/pd/acceptance/` first for the user to confirm; DIR writes the SPEC straight to disk with `to-spec`.
2. **Implement**: DM splits the tickets with `to-tickets` and creates the worktree; DE does one commit per ticket, and `code-review` is only an author self-check; all tickets under the same SPEC form the review set.
3. **评审与交付** (Review & Delivery): DM dispatches an `apdt-spec-reviewer` that took no part in the implementation (first pass in a fresh context; on rework, prefer reusing the original session and store the verdict (判词) separately instead of overwriting it) to give an independent verdict per ticket; once every ticket is PASS, run merge → re-run the gates (门) after the merge (`apdt verify --full`; in a consuming repo with no project script only the full gate set runs) → push. When the contract's `final_review.triggers` fires, 条件 (conditionally) add one SPEC-level final review before the merge.

## 3. Check

```bash
bash apdt-dir/bin/apdt verify .             # every gate (default; run it when you change the contract, the matrices or the scripts)
bash apdt-dir/bin/apdt verify --runtime .   # only the kickoff gates (fast daily loop)
bash apdt-dir/bin/apdt verify --full .      # every gate plus unit tests and negative controls (before merging; a consuming repo runs .apdt/project-verify.sh)
bash apdt-dir/scripts/check-apdt.sh .       # compatibility entry point (equivalent to apdt verify); apdt help lists the other subcommands
```

## 4. Tiers (档位)

The standalone apdt toolkit keeps only the `lean` tier, with 6 roles split between resident panes and subagents:

| Role | Form | Main responsibility |
|---|---|---|
| apdt-dir | pane | Authorization, AC, writing the SPEC with `to-spec`, final sign-off |
| apdt-dm | pane | Ticket splitting, worktree, integration, merge/push |
| apdt-am | pane (on demand) | Researches first-hand along the channel matrix and leaves a trace |
| apdt-de | subagent | One commit per ticket: implementation plus author self-check |
| apdt-tm | pane (on demand) | Test plan, direct evidence collection and test report |
| apdt-spec-reviewer | subagent | Independent verdict per ticket |

Role responsibilities and verdicts live only in each `SKILL.md` and in [`apdt-dir/team/01-org.md`](apdt-dir/team/01-org.md).

## 5. What to read

- Collaboration and reporting protocol: [`apdt-dir/team.md`](apdt-dir/team.md) · [`apdt-dir/team/03-comms.md`](apdt-dir/team/03-comms.md)
- Dispatch templates and platform adaptation: [`apdt-dir/team/07b-dispatch.md`](apdt-dir/team/07b-dispatch.md)
- Naming and contract: [`apdt-dir/team/04-naming.md`](apdt-dir/team/04-naming.md) · [`apdt-dir/apdt_contract.yaml`](apdt-dir/apdt_contract.yaml)
- Diagrams: [`docs/diagrams/`](docs/diagrams/README.md) — role topology, three-phase workflow, gate map, dispatch sequence (Mermaid source plus SVG)
