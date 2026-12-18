# Naming conventions

Existing project naming conventions take precedence; new artifacts follow this format, and migrating historical artifacts
must preserve traceability. The machine-readable copy of the naming facts is the contract (契约/contract)
`naming_contract`; when the two disagree, the contract wins.

- File names use a short slug; requirements, specs and tickets reference each other through stable identifiers; message
  sequence numbers are never reused; old artifacts are migrated with `apdt-dir/scripts/migrate-naming.sh` (dry-run by
  default, `--apply` to execute).
- Timestamps are uniformly `{YYMMDD}T{HHMM}` (10 characters, date and time separated by `T`, e.g. `251204T1649`); `NN` is
  the artifact identity, `V{N}` is the version of that same identity, and retired numbers are never recycled.
- **Requirements come first**: whether the requirement comes from a user submission or from a discovered problem, DIR first
  assigns the requirement `{seq}` (a stable identifier; SPEC names use `{seq}.spc-*`); once the AC is confirmed, DIR lands
  the SPEC directly with `to-spec`, and the SPEC, tickets, criteria, research and evidence all hang off the same `{seq}`.

## Product documents (DIR)

| Artifact | Form | Directory |
|---|---|---|
| Acceptance criteria (AC prerequisite) | `{seq}.acc-{slug}-{YYMMDD}T{HHMM}-V{N}.yaml` | `docs/pd/acceptance/` |
| SPEC | `{seq}.spc-{slug}-{YYMMDD}T{HHMM}-V{N}.md` | `docs/pd/spec/` |
| Test plan (one YAML with two sections: `readiness` verdict surface + `plan` case table) | `{seq}.tp{NN}-{slug}-{YYMMDD}T{HHMM}-V{N}.yaml` | `docs/test/plan/` |
| Test report | `{seq}.tr{NN}-{slug}-{YYMMDD}T{HHMM}.md` | `docs/test/report/` |

- AC and the SPEC share the same `{seq}` (one requirement maps to one SPEC; if a requirement is too big, split it into
  several `{seq}.ac{NN}`, never split the SPEC); DIR records the user-approved version and time, and at the same time DIR
  lands the SPEC technical contract with `to-spec` (single writer, DIR does not approve a second time).
- Acceptance criteria `{seq}.ac{NN}`: first hand them to the user for item-by-item confirmation in acceptance_criteria,
  then write them into the SPEC; they increment within the same `{seq}` and are never reused. SPEC criteria point back
  item by item; the SPEC sha256 and the testplan verdict surface must agree in both directions, and a semantic change goes
  through a SPEC `-V{N+1}`.

## Research (AM)

| Artifact | Form | Directory |
|---|---|---|
| Research report (with Proposal) | `{seq}.ana{NN}-{slug}-{YYMMDD}T{HHMM}-V{N}.md` | `docs/analysisDpt/` |

- The research dimension is **requirement-level** (2026-12-04 user ruling): AM researches against `{seq}.ac{NN}`, `{seq}`
  is taken from that SPEC, and `.ana{NN}` increments within the same `{seq}`; AM scans the channel matrix in person and
  leaves a trace as report input, and no ticket-level research directory is created.

## Tickets (DM)

| Artifact | Form | Directory |
|---|---|---|
| Ticket | `{seq}.tck{NN}-{slug}-{YYMMDD}T{HHMM}-V{N}.md` | `docs/dev/tickets/` |

- `.tck{NN}` increments only within the same SPEC (同一 SPEC, the same `{seq}`); `{seq}` is taken from the owning SPEC (a
  small single-ticket change with no SPEC of its own keeps the requirement `{seq}` that DIR assigned).
- Historical ticket / ticket-era research names (`{seq}.{NN}-ticket-…`, `spc{seq}.tck{NN}.ana{NN}-…`) are kept for
  traceability only and are no longer created.

## Delivery granularity (DM)

The delivery granularity is the **SPEC**: all tickets under the same SPEC (同一 SPEC) form the review set `review_set`.
Once review starts the set is frozen; changing the set counts as a new delivery state. The SPEC is the granularity of
integration, full test run, merge, push and rollback; it is not a business acceptance unit and must not add or rewrite
`{seq}.ac{NN}`.

- Each ticket still has its own `{seq}.tck{NN}`, `candidate_commit`, `review_commit` and `merge_commit`; tickets of the
  same SPEC share one `push_remote` target, and delivery creates no separate record artifact.
- Only one `apdt-spec-reviewer` session is dispatched per SPEC (first pass in fresh context, not involved in the
  implementation), and within that session each ticket is judged independently PASS/FAIL/INCONCLUSIVE. On a non-PASS the
  original verdict is kept: DM checks the environment (环境) / conditions, a `FAIL` is preferably re-judged in the original
  session after the fix (`same-session` + `reused_from` stores the verdict separately), an `INCONCLUSIVE` continues after
  the conditions are completed; only when the original session has been reclaimed or its context cannot be continued is a
  new `apdt-spec-reviewer` session dispatched (still fresh context); while any ticket is not PASS, that SPEC must not be
  completed.
- Evidence and review verdicts are control artifacts, not working granularity; the acceptance_criteria YAML is the AC
  container.

## Evidence and continuation

- Evidence: `{seq}.ev{NN}-{slug}-{YYMMDD}T{HHMM}` (directory or file).
- TM is one of the six lean roles and a resident pane; lean has no TE, TM writes `docs/dev/evidence/` directly and gives
  PASS/FAIL/INCONCLUSIVE on the testplan; raw evidence must be committed with the ticket's `evidence_commit`.

- Inheritance: AC and the SPEC share `{seq}`; the `{seq}` of a ticket and of an ana are both taken from the owning SPEC.
  Research is requirement-level, so an ana carries no parent ticket number. This inheritance is really scanned by the A19
  gate (门/gate) against artifact file names (a broken link is FAIL).

## Reserved words

- The reserved artifact segments follow the contract `naming_contract.reserved`: `ev` / `tck` / `ana` / `spc` / `tp` /
  `tr`. The AC identifier segment `ac` and the AC container segment `acc` are separate and are not reserved artifact
  segments; a segment with letters is never used as a ticket number. `NN` starts at 01, increments within its own space and
  is never recycled after retirement.
- History: `tp` / `tc` / `tr` were retired when the test line moved out on 2026-11-26. On 2026-12-07, after `apdt-tm` was
  promoted to a resident pane and took back test-line orchestration, `tp` / `tr` were re-enabled; `tc` (a standalone case
  file) was retired again the same day — the case table is merged into the plan body, the plan is the only index of cases,
  and there is no longer one file per case. `vrg` was retired the same day as well: readiness is merged into section 1 of
  the testplan, there is no longer a standalone verification-readiness matrix file (`docs/dev/verification/` is retired
  too), and the testplan therefore carries a `-V{N}` version segment — V1→V2 when cases are added. Role names changed on
  2026-12-10 from the old long names to the short name `apdt-tm`; the old names went into the contract
  `naming.legacy_role_names`, and the installer cleans up the old directories accordingly (no aliases, no symlinks).

## Sequence spaces (two of them, never mix)

| Space | Form | Who allocates | Range |
|---|---|---|---|
| Requirement sequence | `{seq}.ac{NN}`, `{seq}.acc`, `{seq}.spc`, `{seq}.tp{NN}`, `{seq}.tck{NN}`, `{seq}.ana{NN}`, `{seq}.ev{NN}` | manually per this file | increments project-wide; the same number across directories is the same requirement |
| Bulletin board sequence | `#000123` | `board-append.sh` | continuous project-wide |

- The two must never substitute for each other: `#000123` is never a ticket number, `089.tck02` is never a board sequence
  number; a gap or duplicate in the board sequence is a defect, and `board-verify.sh` must report `SEQ-GAP` / `SEQ-DUP`.
  The inbox is in [`../ops/comms.md`](../ops/comms.md), the machine checks are in [`09-check.md`](09-check.md).
