# Advanced discipline (on demand)

> This page is the on-demand expansion of [`07-discipline.md`](07-discipline.md): lifecycle hooks, severity grading,
> superpowers isomorphic criteria.
> Read it only when configuring hooks, reading graded gate output, or when claudecode has superpowers installed; do not
> load this page for everyday work.

## Isomorphic criteria with the superpowers methodology (built into apdt)

The criteria below are isomorphic to the core superpowers principles and are already built into this discipline,
**without depending on any external plugin**; only when claudecode has superpowers installed do you additionally name the
matching skill per [`../ops/optional-skills.md`](../ops/optional-skills.md).

- **Find the root cause before changing anything** (`systematic-debugging`): for a bug / regression, locate the root cause
  first instead of patching symptoms.
- **Probe existing isolation first** (`using-git-worktrees`): on entering a workspace, look at the isolation that already
  exists instead of fighting the harness's own mechanism.
- **Dispatch precisely with an independent context** (`dispatching-parallel-agents`): a subagent receives only the
  instructions and context its own unit needs and does not inherit the dispatching session's history.
- The three items above, together with item 1 of "Parallelism and dispatch" in
  [`07-discipline.md`](07-discipline.md) and item 3 of this section, form apdt's methodological base; external skills are
  only an optional implementation of that base on a given harness, and when they are absent you keep working with the
  criteria of this section.

## Lifecycle hooks (turning "remember to run it" into "it runs when due")

Checks scattered everywhere and left to human memory equal no checks at all. Put `.apdt/hooks.yml` at the project root
(template in `apdt-dir/templates/apdt-hooks.example.yml`); the four phases are executed uniformly by `hook-run.sh`:

| Phase | When it runs | Typical hooks |
|---|---|---|
| `before_claim` | before claiming a message | bulletin board continuity, environment self-check |
| `before_done` | before closing | `check-apdt.sh`, bulletin board bookkeeping |
| `before_merge` | before dm merges (**dm only**) | sentinel silence check, pre-merge prerequisites |
| `after_review` | after independent review | severity summary, evidence archiving |

Discipline:

- **A mandatory hook (`optional: false`) failing = blocking**, the exit code is passed through and must not be swallowed.
- **An optional hook failing = continue, but a `block` entry must be written to the bulletin board**; otherwise it equals
  not being installed.
- **`condition` is not handed to the shell**: only `role=` / `status=` are recognized, anything else is "cannot decide ⇒
  skip and warn".
- **Hooks must not replace `check-apdt.sh`**: the gate must run once independently after the hooks — to prevent "turning
  red into green with a hook".
- **Only in-repo scripts are executed**: `.apdt/hooks/*` are project-owned artifacts; referencing a skill-repo script
  requires it to be already registered in the contract, otherwise rc=2.

## Severity grading (no longer only PASS/FAIL)

Gate output is handed to `severity-classify.sh` and split into four tiers; **the merge gate looks only at CRITICAL**:

| Level | Meaning | Handling |
|---|---|---|
| `CRITICAL` | unauthorized write, changed criteria, fabrication, broken evidence chain (`TRACE-LOST`) | must be 0 at merge |
| `HIGH` | criteria not closed, cannot go red, evidence gap under strict | needs a waiver ticket + user ruling |
| `MEDIUM` | documentation misplacement, naming, unregistered, over budget | may be fixed with the next commit |
| `INFO` | PASS/SKIP reason | record only |

**A line that cannot be classified is recorded as `UNCLASSIFIED` with rc=3** — it must never be silently counted as INFO,
otherwise that equals "anything we cannot see is let through".

### Current wiring status

- **Wired**: `msg-take.sh` runs `before_claim` before claiming; `msg-done.sh` runs `before_done` before closing.
  A mandatory hook failing ⇒ **neither claim nor close happens** (the message stays in place and can be retried), and the
  exit code is passed through.
- **No `.apdt/hooks.yml` configured ⇒ rc=0, behaviour identical to the old version** (compatibility first, old projects run
  as usual without installing it).
- `before_merge` / `after_review` are still called explicitly by `apdt-dm` — merging is an exclusive action and is never
  triggered implicitly.

### Gate severity (check-apdt output)

| Output marker | Meaning | Blocking |
|---|---|---|
| `[CRITICAL]` | a real failure (it ran as it should and did not pass) | yes (GATE FAIL) |
| `[HIGH]` | SKIP under strict: an evidence gap (it should have run but did not) | yes (strict judges FAIL, but it is distinguishable from a real failure) |
| `[INFO]` | PASS / non-strict SKIP / N/A | no |

Every gate output ends with `SEVERITY CRITICAL=n HIGH=n MEDIUM=0 INFO=n`; in `--json` it is the `severity` section.
**Grading only adds information and never changes the judgment wording** — the exit code and the GATE PASS/FAIL semantics
are untouched (pinned by self-evidence).

### Project-level gate configuration `.apdt/gate.yml`

A missing tool should not be worked around by "remembering to add a flag" — that gets forgotten. Write the waivers into
the project and into git:

```yaml
allow_skip: [typecheck, lint]   # 只对这些段的 SKIP 生效
# strict: false                 # 整门放宽（等价 --no-strict，能不用就不用）
```

| Rule | Explanation |
|---|---|
| Precedence | **command line > project config > built-in default (strict)**; `--strict` overrides `strict: false` in the file |
| Scope | `allow_skip` **only lets SKIP through**; a real FAIL of that segment is still `[CRITICAL]` + `GATE FAIL` |
| Auditable | every gate run prints `CONFIG <path>（strict=…，allow_skip=…）`, and the waived segments leave a trace in the note |
| A typo is an error | an unknown key (such as `strcit`) or an unknown segment name ⇒ **rc=2**; the gate must never be silently switched off |

Template: `apdt-dir/templates/apdt-gate.example.yml`.
