# General workflow

Main chain: **User ↔ DIR → DM → DE (code-review author self-check) / apdt-spec-reviewer (independent review verdict) → DM
delivery**; the test line hangs off the side as **DIR → TM** (TM runs the collection directly and issues the report; AM
gathers evidence in person; the SPEC is landed by DIR), and on the device track DIR signs off AC only after receiving TM's
test report; **on the pure software track DIR signs off AC directly and needs no TM report** (evidence = complete
per-ticket `apdt-spec-reviewer` verdicts + post-merge gate pass; `software_track_ac_signoff.requires_tm_report: false`).
Insert AM per task; do not string the whole team together for routine work.

## Default path (3 阶段 / three phases)

The standalone apdt toolkit has only the lean profile, and the three execution phases (阶段/phase) are fixed.

1. **Define**: DIR confirms the goal, what is out of scope and the acceptance wording. For a small change the AC goes into
   the ticket; for a full requirement, first land the AC in `docs/pd/acceptance/` and hand it to the user for
   confirmation, and the SPEC body carries a `## 需求` section. **The SPEC is landed by DIR directly with `to-spec`**
   (`spec_owner: apdt-dir`); landing completes it, with no further approval.
2. **Build**: DM splits tickets with `to-tickets` into `docs/dev/tickets/`, and when one SPEC has several tickets it then
   uses `implement-spec` to orchestrate dispatch by task graph / frontier (each ticket is still given its worktree by DM
   with an explicit `--base` and integrated per SPEC, and merge/push belong to DM only); DE closes a single ticket with
   `implement` (internally red-green per `tdd`, with `code-review` at the end only as an author self-check leaving rc /
   evidence) and commits one ticket at a time; the author self-check writes no authoritative verdict.
3. **Review and deliver**: DM takes all tickets under the same SPEC (同一 SPEC) as the review set (`review_set`) and
   dispatches one `apdt-spec-reviewer` that did not implement any ticket of that SPEC (first pass in fresh context; rework
   re-judgement preferably reuses the original session) to judge each ticket `PASS/FAIL/INCONCLUSIVE` and write the
   authoritative verdict into `docs/dev/reviews/`; DE's `code-review` is only an author self-check. When some tickets are
   done, DM may run a **per-SPEC early integration smoke** (早期集成冒烟; runs the SPEC `smoke:`,
   `integration.early_smoke`; it does not replace the post-merge gate of ③). Once all tickets PASS, close in four steps in
   order: **① (conditional) SPEC-level final review** → **② merge** → **③ re-run gates after merging** → **④ push**
   (details below).
   - **① SPEC-level final review (conditional step)**: the contract `spec_delivery.final_review` defaults to `none` and is
     executed only when a trigger condition is hit (`cross_ticket_architecture` / `shared_contract` / `high_risk`) — after
     all tickets are `PASS` and before merge, dispatch one new `apdt-spec-reviewer` session (fresh context, not involved in
     any ticket of this SPEC) whose input is the full `main...<integration branch>` diff plus the SPEC, checking only three
     things: architecture consistent with the SPEC, duplicated implementation across tickets, and coverage of the
     `{seq}.ac{NN}` criteria. The final review changes no code and returns problems to the responsible ticket. **No machine
     check is defined for it** (a full diff cannot be judged reliably by machine). When no trigger condition is hit, skip
     this step and go straight to ②.
   - **② merge**: DM performs one merge on that SPEC's integration branch (never a per-ticket merge).
   - **③ Re-run gates after merging**: after merge and before push, it is **mandatory to re-run**
     `bash apdt-dir/bin/apdt verify --full <项目根>` **on the integration branch** (all gates; the maintenance repo also
     includes unit tests + negative controls, and a consuming repo additionally runs `.apdt/project-verify.sh`, strict
     semantics by default: a SKIP that should have executed is an evidence gap); if the SPEC declares `smoke:`, run that
     command as well and check the expected exit code. If any segment FAILs, push is not allowed (`revert` is one of the
     four powers, is never automatic, and is handled by DM under authorization).
   - **④ push**: push only to the GitLab remote, one single push; tickets move from `REVIEW` to `DONE` together.

   Why ③ cannot be skipped: all tickets PASS only proves the truth inside each ticket, while the tree after merging
   tickets is a **new object** — it can fail to compile, can define things twice, and can let two individually green
   criteria cancel each other out. Running the gate only once "before merging" means signing off the post-merge tree with
   pre-merge evidence.

On a non-PASS the existing verdict is kept and old verdicts are never overwritten. Rework follows the loop below, and all
three steps must leave a trace (**setting the ticket state is delegated to DE**; DM no longer reads the verdict body and
writes on DE's behalf). **Rework circuit breaker** (熔断): once the same ticket accumulates 2 rounds of
`FAIL`/`INCONCLUSIVE` (`rework_breaker.max_rounds: 2`), it trips — the ticket is set to `BLOCKED` and DM escalates to DIR
for a ruling (change criteria / split the ticket / reduce scope / accept the risk); unbounded ping-pong is not allowed:

1. **DM dispatches DE to fix**: a ticket judged `FAIL` is fixed by a DE dispatched by DM (the original DE in a new session
   or a new DE), still in the original worktree and on the original feature branch, one commit per ticket; the dispatch
   attaches the verdict path.
2. **DE sets the state and fixes**: after receiving the fix dispatch, DE sets the ticket to `REOPEN` and writes
   `reopen_reason` pointing back to that verdict (`review_commit` or `evid` path); after the fix it updates
   `candidate_commit` and moves the ticket back to `REVIEW`. DE does not judge whether its own fix is right, and must not
   push the ticket straight to `DONE`.
3. **DM re-judges with the original apdt-spec-reviewer**: once the ticket is back in `REVIEW`, DM preferably reuses the
   original `apdt-spec-reviewer` session to re-judge (复用原 session; `same-session`, `reused_from` points back to the
   previous verdict version, and verdicts are stored per version); only when the original session has been reclaimed or its
   context cannot be continued is a new session dispatched (fresh context, still not involved in implementing any ticket of
   that SPEC). The previous round's verdict is kept, never overwritten or written back.

A ticket judged `INCONCLUSIVE` is not set to `REOPEN` — that is an environment (环境) / evidence problem, not an
implementation defect (but it counts toward the circuit-breaker rounds): DM first checks `candidate_commit`, the
environment / device / dependencies and the completeness of the evidence, and once the conditions are completed it
**preferably lets the original `apdt-spec-reviewer` session continue and re-judge** (续跑); only when the original session
has been reclaimed or its context cannot be continued is a new `apdt-spec-reviewer` session dispatched (fresh context).

**The `apdt-spec-reviewer` verdict must never be re-judged by DM, and rework must never be committed by DM on DE's
behalf** — DM only has commit authority, not write authority (写权/write authority). Changing the SPEC's review set enters
a new delivery state.

## Device track (a conditional branch inside review_deliver, not a phase)

When device / performance / injection experiments are needed, execute inside the `review_deliver` phase per a READY
testplan, resource locks and evidence directories: TM (dispatched by DIR) schedules device windows by resource occupancy,
runs the collection directly, writes `docs/dev/evidence`, and gives `PASS/FAIL/INCONCLUSIVE` per the test plan, without
judging tickets or AC. The software track needs no testplan; the only source of the verdict surface is the SPEC's
`## 验证面` yaml block (A14 checks the tracks separately).

## Delivery granularity

The working granularity is fixed as **`{seq}.ac{NN}`, SPEC, ticket**. The three carry respectively the acceptance atom, the
product goal plus technical contract, and the implementation verdict; the granularity of integration, testing, merge, push
and rollback is the SPEC (all tickets under the same SPEC).

Role responsibility granularity (角色主责颗粒): DIR owns the final closure of `{seq}.ac{NN}` and signs off the
user-approved requirement text; DM owns `{seq}.tck{NN}` with the SPEC as delivery granularity; DE owns a single
`{seq}.tck{NN}`; `apdt-spec-reviewer` scopes itself to the ticket set of the same SPEC (同一 SPEC) with `{seq}.tck{NN}` as
verdict granularity. The SPEC is landed by DIR with `to-spec` and belongs to no role's primary responsibility granularity
above.

Evidence and review verdicts are control artifacts, not working granularity; the acceptance_criteria YAML is the
versioned container of the AC. Once review starts, `review_set` is frozen and any change produces a new delivery state.
The authoritative review verdict is written by `apdt-spec-reviewer` alone; the author DE's `code-review` self-check does
not occupy `docs/dev/reviews/`.

## Acceptance disposition (conditional)

A straight-through PASS closes with the ticket commit and push and requires no extra disposition table. Only when a
non-PASS, `ACCEPTED-RISK`, a scope change, `DEFERRED`/`MUST-NOW` or a user request for an audit trail appears does DM write
`docs/handoff/{seq}-disposition-{YYMMDD}T{HHMM}-V{N}.tsv`, DIR rules item by item, and DE only checks the evidence.

- The only allowed states are `PASS / FAIL / OUT-OF-SCOPE / ACCEPTED-RISK / DEFERRED / MUST-NOW`.
- Only `FAIL` / `MUST-NOW` block sign-off; `DEFERRED` must carry `owner + due + risk`.
- `OUT-OF-SCOPE` must have a user ruling and a reason and must not be rewritten as PASS; `ACCEPTED-RISK` must state the
  risk in a sentence.
- `PASS` must have re-checkable evidence; non-blocking rows must not be deleted, and a partial PASS must not be passed off
  as a whole AC.

Run `bash apdt-dir/checks/32-a13-disposition.sh` when needed.

## Minimum artifact fields

- SPEC: the approved SPEC (including the requirement text) / research references, Proposal trade-offs, the approach,
  testable criteria, test seams, `smoke` (**optional**: one executable integration command + expected exit code, which DM
  may run as an early integration smoke when some tickets are done, and must run after ③ and before push; if it is not
  written, record `smoke: none` and explain the reason in the SPEC, and DM **explicitly accepts** it when re-running the
  gates after ③ and writes that into the delivery report (accepted by the final review session when the final review is
  triggered) — "not written" does not mean "not needed"), out of scope, dependencies.
- ticket: goal, inputs, criteria, verdict surface, file boundary, dependencies, status, verification, `gitlab_issue`;
  status values `REVIEW` / `REOPEN` / `DONE` / `BLOCKED` (all enforced by `status_values` in
  `apdt-dir/artifacts/ticket.schema.yaml`); `REVIEW` records `candidate_commit` / `review_commit` / `evidence_commit`,
  `REOPEN` records the failed candidate `candidate_commit` + `reopen_reason` (pointing back to the verdict), `BLOCKED`
  records `reopen_reason` (the blocking source), `DONE` adds `merge_commit` / `push_remote`; hardware additionally records
  the device and exit evidence.
- Verification plan: `seq`, `track`, `status`, the SPEC and its sha256, the per-AC verdict surface, the vertical delivery
  chain, WIP; the device track additionally records the device matrix. The collection strategy is chosen per scenario
  following `apdt-dir/policy.md`; it is not a mandatory protocol.

Fields may be adjusted per project template; a complete format cannot replace verifiable content.

## Loop (循环)

When something is uncovered, DIR hands it to DM to open a new ticket; when a new requirement appears, go back to the define
phase. After release the next round begins, and the loop reuses the same delivery and acceptance wording.
