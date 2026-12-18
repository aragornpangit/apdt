# Directories and artifact boundaries

1. Artifact locations follow the task or project convention; write only to explicitly assigned paths and never create a
   parallel directory on your own.
2. Requirements, research, implementation, review and runtime messages may have different owners, but a given artifact has
   exactly one authoritative writer.
3. Implementers and reviewers deliver evidence by reporting by default; when something must be written to disk, write it to
   the location the task specifies.
4. Temporary files, runtime channels and local credentials must never be mixed into formal deliverables or commits.

When no convention exists, the following optional layout may be used:

```text
docs/pd/acceptance/ AC prerequisite acceptance criteria (DIR drafts, user confirms; `{seq}.acc-…`)
docs/pd/spec/      technical spec (DIR 用 to-spec 直接落盘 — DIR lands it directly with to-spec)
docs/dev/tickets/  development tickets (DM writes; `{seq}.tck{NN}-…`)
docs/test/plan/   test plan (one YAML with two sections: `readiness` verdict surface + `plan` case table; apdt-tm writes; `{seq}.tp{NN}-…-V{N}.yaml`)
docs/test/report/ test report (apdt-tm writes; `{seq}.tr{NN}`)
docs/dev/evidence/ device and test collection evidence (TM writes directly)
docs/dev/reviews/ per-ticket independent review verdicts (apdt-spec-reviewer writes; `{seq}.tck{NN}.review-…`)
docs/analysisDpt/      research reports (`{seq}.ana{NN}-…`, AM writes) and Proposal
docs/handoff/      role continuation documents (the user explicitly triggers `handoff` before the session ends; only for the **same role** across sessions: where it got to, next step, open items; template in 03-comms.md)
                   ＋ acceptance disposition table (conditional artifact: `{seq}-disposition-*.tsv`; not generated for a straight-through PASS. DM is the single writer, DIR rules, apdt-spec-reviewer checks the evidence)
                   ※ cross-role **communication** does not go here: use `inbox/` + doorbell (ops/comms.md) or the platform-native reporting channel.
inbox/<role>/      runtime messages once the inbox adapter is enabled (init-project --with-comms); not created by default
locks/             lock directory once the file-claim adapter is enabled; not created by default
```

`apdt-dir/scripts/init-project.sh <项目根>` explicitly creates the APDT default directories; it is not a role loading step.
Generic project checks do not require these directories to exist.
