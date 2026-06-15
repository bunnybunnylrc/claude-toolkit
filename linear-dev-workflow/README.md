# linear-dev-workflow (Claude Code plugin)

An issue-driven development loop: plan with an architect, triage and fix issues
test-first, and route each subtask to the right model.

## Contents

| Artifact | Kind | Does |
|---|---|---|
| `architect` | agent | System design / implementation planning (read-only: Read, Grep, Glob). |
| `tdd-workflow` | skill | Enforce write-tests-first, 80%+ coverage (unit + integration + E2E). |
| `take-a-look` | skill | Triage an issue **without** committing to ship a fix; post a diagnosis. |
| `fix-issue` | skill | Fix an issue end-to-end; auto-detects a prior plan, runs a TDD implementer. |
| `to-prd` | skill | Turn the current context into a PRD on the issue tracker. |
| `to-issues` | skill | Break a plan/PRD into independently-grabbable tracer-bullet issues. |
| `linear` | skill | The zero-dependency CLI (`linear_api.py`) every issue skill drives. |
| `linear-setup` | skill | **One-time wizard** to connect Linear — run this first. |
| `model-route` | command | Pick the best model per subtask. |

## Setup (do this first)

The issue skills talk to **Linear** via the bundled `linear` CLI, which needs a
personal API key. Run the wizard once per machine:

```text
/linear-setup
```

It creates/stores the key in `~/.claude/settings.json`, installs the CLI where the
skills expect it, verifies the connection, and finds your team key. See
[`PORTING.md`](PORTING.md) to target a different tracker.

## Typical flow

```text
/take-a-look <TEAM>-123      # diagnose, post a comment, apply a triage label
/fix-issue   <TEAM>-123      # if you decide to ship: TDD implement → "In Review"
```

or, starting from a discussion:

```text
/to-prd                      # context → PRD
/to-issues                   # PRD → issues
```

## Before you use it

This workflow was built for **Linear** as the issue tracker and references a
specific team key, which is now the placeholder `<TEAM>`. **Read
[`PORTING.md`](PORTING.md)** for what to fill in and which optional pieces are not
bundled.
