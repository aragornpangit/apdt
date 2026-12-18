# Structure checks

Single entry point (`apdt-dir/bin/apdt`, the only CLI after the 2026-12-12 W3 entry convergence):

```bash
bash apdt-dir/bin/apdt verify <项目根>              # 全部门（默认档）
bash apdt-dir/bin/apdt verify --verbose <项目根>    # 显示每个 OK 项
bash apdt-dir/bin/apdt verify --runtime <项目根>    # 只跑开工门（日常快循环）
bash apdt-dir/bin/apdt verify --full <项目根>       # 全部门 + 单测 + 负控（合流前）
bash apdt-dir/scripts/check-apdt.sh <项目根>        # 兼容转发壳，等价 apdt verify；不含判据
```

No dual speed: the default profile is all gates, `--full` only adds the unit-test and negative-control segments, and speed
is never gained by running fewer gates.

When maintaining this repository:

```bash
APDT_SKILLS_DIR="$PWD" bash apdt-dir/bin/apdt verify "$PWD"
```

The checks are driven by the contract and the matrix and cover versions, scripts, budgets, harness, permissions and links.
When installed by profile or combination, A2 / A6f / A6i / A6m
validate only the roles actually installed: prefer reading `<target>/apdt-dir/.apdt-roles` (or `APDT_ROLES`), then fall
back to `.apdt-profile`; a maintenance repo with no install marker = everything. The standalone apdt toolkit has only the
lean six-role profile, and the install marker is only used to confirm which roles are actually installed. A6i validates the
AC user-confirmation chain, the research chain, DIR landing the SPEC directly → DM, and DM's four powers of
merge/push/rollback/release plus the Android conditional dependency.
The former A6k (test-line plan hierarchy / case closure / report SHA) was retired when the test line moved out on
2026-11-26; TM-only historical artifacts were deleted. After `apdt-tm` became resident on 2026-12-07, **A6k is not
restored**: the test line's naming segments (`tp`/`tr`; `tc` and `vrg` were retired the same day — the case table is
merged into the plan body and readiness into section 1 of the testplan), artifact directory ownership and the dispatch
edge (DIR→TM, TM executes the collection directly) are guarded by A6i items such as "naming document docs/test",
"ownership docs/test/*" and "TM testplan three-state verdict"; the substantive acceptance of report content still relies
on TM closing and DIR signing off, and no fixed Chinese sentence assertion is defined.
A format check does not replace substantive acceptance; final AC closure responsibility is still ruled by DIR, and a
disposition table is written only for exceptions or audit needs.

The gates themselves must also be checked: `apdt-dir/checks/run-negative.sh` injects a violation into a copy of the
repository one by one and requires that gate to **fail in the declared way** — the rc form + every `expect_token` (the
failure identifier that gate prints for the injected rule) being hit + the injection really having changed the copy; if
any of the three is missing it is FAIL; "red but not hit" is listed separately as `blind`. Sample declarations are
enforced by A10 (`29-a-neg-tokens.sh`), and the self-evidence is in `tests/test_negative_expect_token.sh`.

By default only failures and the final summary are printed, to avoid injecting a large amount of machine-check output into
the model context. Relative links must be resolved from the source file's directory, never patched by deleting `../` or by
guessing another root directory.

Run the checks after modifying public skills, script interfaces, the contract, the platform matrix or documentation links.
Whether the content is correct is verified by review and tests; do not use a fixed Chinese sentence in place of a
behavioural assertion.
