---
name: fix-issue
description: Fix a Linear issue end-to-end. DEFAULT (no flag) is fast-path — reuse the existing fix-plan comment if present; otherwise, when the issue body itself contains an actionable bug/fix description or acceptance criteria, treat the issue body as the implementation plan and go straight to implementation without a user pause. PASS `--plan` to force a fresh architect plan and pause for human review before implementing. Only fall back to architect + pause when no actionable plan/spec exists. Phase 2 always re-fetches comments to pick up scope changes, picks an implementation model via /model-route, dispatches a TDD-style implementer subagent that commits per phase, and sets status to "In Review" when tests + linter are green. TRIGGER on phrases like "fix issue <TEAM>-NNN", "fix <TEAM>-NNN", "take a look at <TEAM>-NNN and fix it", or explicit `/fix-issue <TEAM>-NNN` (optionally with `--plan`). The issue identifier is required (any TEAMKEY-NUMBER pattern works — <TEAM>, ENG, BACK, etc.).
---

# fix-issue

End-to-end workflow for taking a Linear issue from "Todo" to "In Review". Two routing modes:

- **Default (no flag):** if a recent fix-plan comment exists in the issue thread, reuse it as the spec and jump straight to implementation; otherwise, if the issue body itself is actionable, use that body as the plan and implement immediately — no pause, no architect dispatch.
- **`--plan` flag:** always dispatch the architect to produce a fresh plan, post it, label, set "In Progress", and STOP for human review. Use this when the existing plan is stale, wrong, or missing context.
- **Fallback:** if no `--plan` flag is passed and neither a recent plan comment nor an actionable issue body exists, behave as if `--plan` was passed (architect + pause). Never implement against an unknown spec.

## Required: Linear CLI

Locate the linear skill's CLI once at the start of every invocation:

```bash
SCRIPT=$(find ~/.claude/skills/linear/scripts/linear_api.py 2>/dev/null | head -1)
```

Use this CLI for all issue **state** — reading issues/comments, posting comments, status, labels. Use `mcp__linear-server__*` **only** for content the CLI can't reach: embedded screenshots/images (`extract_images`) and attachments (`get_attachment`). **Never mutate issue state via the MCP.** (Run the `linear-setup` wizard first if either is unconfigured.)

---

## Phase 1 — Routing: pick a plan source

**Run when the user first invokes this skill with an issue identifier.**

1. **Parse the user's invocation.**
   - Extract the issue identifier (e.g. `<TEAM>-145`). The team key is the prefix before the hyphen. Reject if no valid `[A-Z]+-[0-9]+` identifier is found.
   - Detect the `--plan` flag anywhere in the invocation (`/fix-issue <TEAM>-145 --plan`, `fix <TEAM>-145 with --plan`, `--plan fix <TEAM>-145`, etc.). Call this `FORCE_PLAN` (boolean).

2. **Fetch the issue:**
   ```bash
   python3 "$SCRIPT" get-issue <IDENT>
   ```
   Read title, description, acceptance criteria, blockers, and the project name. Note the issue's UUID (top-level `id` field) — needed later for label mutations.

3. **Check blockers.** If the description contains a `## Blocked by` section, query the status of each blocker and surface unfinished ones to the user before proceeding. Do not silently work on a blocked issue.

4. **Detect an existing fix plan in the comment thread.** Scan `comments.nodes` from the `get-issue` response. A comment counts as an existing plan when ALL three hold:
   - `user` is `null` (= posted by us via the linear CLI; user comments have a populated `user` field)
   - `createdAt` is within the last 7 days (older plans are likely stale)
   - body contains at least two of: `Fix plan`, `Root cause`, `Proposed fix`, `Order of operations`, `## Order of operations`, `### `

   Call this `EXISTING_PLAN` (the comment object, or null if none found).

5. **Decide whether the issue body is actionable.** Call this `ISSUE_BODY_PLAN` (the issue title + description + acceptance criteria, or null). It is actionable when it identifies the desired fix/behavior clearly enough to implement without new product/design decisions. Concrete file paths, repro steps, acceptance criteria, or a short embedded fix plan all qualify. Do not require a separate comment plan when the issue body already says what to change.

6. **Route to one of three branches** based on `FORCE_PLAN`, `EXISTING_PLAN`, and `ISSUE_BODY_PLAN`:

   | `FORCE_PLAN` | `EXISTING_PLAN` | `ISSUE_BODY_PLAN` | Branch |
   |---|---|---|---|
   | false | present | any | **A — Fast-path** (reuse existing plan, skip pause) |
   | false | absent | present | **A — Fast-path** (use issue body as plan, skip pause) |
   | true  | any | any | **B — Architect + pause** (force fresh plan, even if one exists) |
   | false | absent | absent | **B — Architect + pause** (safety fallback) |

---

### Branch A — Fast-path (use available plan/spec, no pause)

The common case. The user invoked `fix-issue` without `--plan`, so they want implementation. Use the best available spec: first a recent plan comment, otherwise the actionable issue body.

A1. **DO NOT re-dispatch the architect.** The plan/spec already exists and the user has had a chance to add scope-change comments.

A2. **DO NOT post a new plan comment.** If using the issue body, the ticket itself is the plan. If using a comment plan, the plan is already in the thread.

A3. **DO NOT apply the `ready-for-human` label for the default fast path.** That label is for deliverables that hand work back for human review, not for a ticket the user asked you to implement now.

A4. **Set status to "In Progress":**
   ```bash
   python3 "$SCRIPT" update-status <IDENT> "In Progress"
   ```

A5. **Jump straight into Phase 2 in the same turn — no STOP, no pause.** Phase 2's re-fetch step picks up any user comments added after the selected plan/spec. Briefly mention whether you are using the existing plan from `<EXISTING_PLAN.createdAt>` or the issue body as the plan, and note you're implementing now.

---

### Branch B — Architect + pause (force fresh plan)

Fires when `--plan` is passed, OR as the safety fallback when neither an existing plan nor an actionable issue body is found.

B1. **Dispatch the architect subagent.**
   - Preferred agent name: `architect` (built-in). If the project's CLAUDE.md prefers a plugin-prefixed variant (e.g. `everything-claude-code:architect`), use that instead.
   - Brief contents:
     - The full issue body (title + description + ACs)
     - The repo's working directory and a one-sentence project hint (read from CLAUDE.md `## Architecture` section if present)
     - If an `EXISTING_PLAN` is being overridden (i.e. `FORCE_PLAN=true` AND `EXISTING_PLAN` was present): include the existing plan's body and a note that the user is asking for a fresh take — the architect should explicitly call out where it agrees or disagrees with the prior plan
     - Explicit task: *"Produce a fix plan for Linear issue <IDENT>. For EACH problem listed: root cause with file:line citations, proposed fix naming existing tokens / widgets / helpers to reuse, risk / scope note. End with an order-of-operations (1–N sequenced bullets). Keep under ~400 words. Output as Markdown ready to paste into a Linear comment — no preamble, no sign-off. Use codegraph aggressively before grep/read."*
   - The architect has Read/Grep/Glob only (plus codegraph) — it cannot edit. That is intentional.

B2. **Post the plan as a Linear comment.** Pass the architect's output verbatim:
   ```bash
   python3 "$SCRIPT" add-comment <IDENT> "$BODY"
   ```
   Use a HEREDOC (`cat <<'EOF' … EOF`) when calling from bash to preserve markdown formatting.

B3. **Apply the `ready-for-human` label** (preserve existing labels with `addedLabelIds`):
   - If a project-local helper exists at `.claude/hooks/label-ready-for-human.sh`, prefer it: `bash .claude/hooks/label-ready-for-human.sh <IDENT>`
   - Otherwise, look up the label id for this team and apply directly:
     ```bash
     python3 "$SCRIPT" raw 'query($key: String!) { team(id: $key) { labels(first: 100) { nodes { id name } } } }' --vars '{"key": "<TEAM_KEY>"}'
     # Find the node where name == "ready-for-human", extract its id, then:
     python3 "$SCRIPT" raw 'mutation($id: String!, $labels: [String!]) { issueUpdate(id: $id, input: { addedLabelIds: $labels }) { success } }' --vars '{"id": "<UUID>", "labels": ["<LABEL_ID>"]}'
     ```

B4. **Set status to "In Progress":**
   ```bash
   python3 "$SCRIPT" update-status <IDENT> "In Progress"
   ```

B5. **STOP HERE.** Report to the user:
   - The Linear issue URL
   - A 2–3 sentence summary of what the architect planned (high-level — they can read the comment for the detail)
   - Why this branch fired (e.g. *"You passed `--plan`, so the architect drafted a fresh plan."* or *"No existing plan comment found, so I dispatched the architect."*)
   - This exact line: *"Type **go**, **continue**, **implement**, or **proceed** when you're ready for the implementer. You can also add Linear comments to adjust scope before continuing — they'll be picked up automatically."*

Do **not** call any implementer subagent in Branch B. The pause is the entire point — it gives the user a chance to add scope-changing comments (which the implementer will read).

---

## Phase 2 — Implement + commit + In Review

**Two ways Phase 2 fires:**

- **Auto-jump from Branch A** — fast-path; runs in the same turn as Phase 1 without waiting for "go". The user already implicitly approved by invoking `fix-issue` without `--plan` on a ticket that already had a plan or actionable issue body.
- **Continuation after a Branch B pause** — in the same session as a completed Branch B, the user says any of: "go", "continue", "implement", "proceed", "do it", "ship it". Tie the resumption to the issue identifier from Phase 1; if the user names a different issue, start a fresh Phase 1 instead.

### Steps

1. **Re-fetch the issue** to pick up any new comments:
   ```bash
   python3 "$SCRIPT" get-issue <IDENT>
   ```
   Identify the **plan/spec** the implementer will follow: either the one Branch B just posted, the `EXISTING_PLAN` comment Branch A reused, or the `ISSUE_BODY_PLAN` Branch A selected. Look at all comments with `createdAt` AFTER that plan/spec was created (for issue-body plans, after the issue's `updatedAt`/latest relevant description change). Treat them as scope adjustments. If any of them materially change the plan, summarize the changes to the user in one line before dispatching the implementer.

2. **Pick a model via `/model-route`.** Invoke the `model-route` skill, passing a one-line description of the implementation task (e.g. "5 multi-file Flutter UI fixes with a signature change and widget tests, plan already specified down to file:line"). Use the recommended model for the implementer dispatch.

3. **Dispatch the implementer subagent.**
   - Preferred agent: `tdd-guide` (built-in). If the project prefers `everything-claude-code:tdd-guide`, use that instead.
   - Pass `model: "<recommended>"` (sonnet / opus / haiku) from step 2.
   - Brief contents:
     - The plan/spec body (paste it in verbatim — whether it came from a comment plan, Branch B, or the issue body)
     - Any scope adjustments from new comments (paste them in too — don't paraphrase)
     - The issue identifier and a reminder to set status to "In Review" when done via `python3 "$SCRIPT" update-status <IDENT> "In Review"`
     - Order: follow the architect's order-of-operations
     - TDD: failing test first for each fix, then implementation
     - Commit boundaries: separate commit per fix in the order-of-operations, message format `fix: <one-line summary> (<IDENT>)`
     - Run the project's test runner + linter between phases (the project's CLAUDE.md or PostToolUse hooks will name the commands)
     - **Forbidden:** push to remote, post Linear comments, apply triage labels. Implementation and status update only.
     - **Allowed:** local commits, file edits, test runs, status update.

4. **Verify when the agent reports back:**
   - `git log --oneline -10` shows the new commits
   - All tests pass (the agent's final test count is honest)
   - Linter clean
   - `python3 "$SCRIPT" get-issue <IDENT>` shows state `In Review`

5. **Report to the user:**
   - Commit shas + one-line messages
   - Final test pass count + linter state
   - Linear issue URL
   - Any deviation from the plan the implementer reported

6. **Issue-tracker housekeeping — act, don't ask.** When the work makes routine tracker bookkeeping obvious, just do it via the `linear` CLI and report it in step 5 — do NOT pause to confirm. This covers: closing the worked issue's **duplicates/superseded** tickets (mark Done or Duplicate), creating/changing **issue relations/links** (duplicate/related/blocks — relations via `raw` + `issueRelationCreate`), editing **blocked-by**, changing **priority**, and applying/removing **labels**. Leave a one-line traceability comment when closing/linking. Reserve user confirmation for genuinely ambiguous *product/design* decisions, never for bookkeeping.

---

## Edge cases

- **Issue is already "In Progress" or "In Review" when the user invokes the skill.** Ask the user whether they want to (a) re-plan from scratch (equivalent to `--plan`), (b) jump to Phase 2 against the existing comment plan (equivalent to Branch A), or (c) abort.
- **`--plan` passed but architect produces a plan nearly identical to the existing one.** Post it anyway — the user explicitly asked for a fresh take. Optionally note in the reply that the architect didn't find meaningful divergence from the prior plan.
- **No fix plan comment exists yet but status is "In Progress".** If the issue body is actionable, Branch A fires and the issue body defines the work. If not, Branch B fires automatically (the safety fallback) so the architect's plan defines the work.
- **Architect can't find the relevant code** (e.g. issue refers to something not in the repo). Surface the gap to the user before posting a half-formed plan as a comment.
- **User adds a Linear comment between Branch B's pause and "go" that changes scope so much the architect's plan is now wrong.** Re-dispatch the architect with the new comment context before going to the implementer. This is rare but worth detecting (look for words like "actually", "instead", "deprecate", "scope change").
- **Branch A — existing plan looks stale or off-topic but matches the detection heuristic.** Surface this to the user with a one-line summary of the plan and ask whether to re-invoke with `--plan` instead of blindly implementing. Do not auto-implement against a plan that obviously doesn't match the current issue body.
- **Project doesn't use Linear** or uses a different tracker. This skill is Linear-specific — politely decline and suggest the user adapt it.
- **Project has no test runner.** Skip the test-pass verification step; warn the user that you couldn't confirm green.

## Why this is a skill, not a hook

Hooks fire at tool-call lifecycle events and run shell commands outside Claude's reasoning loop — they can inject context or block tools, but they can't orchestrate a multi-phase workflow that dispatches subagents and pauses for user input. Skills are exactly the right primitive for "user says X → Claude runs this workflow."

The companion hook `~/Local/<project>/.claude/hooks/remind-ready-for-human.sh` complements this skill — it fires on every `linear_api.py add-comment` to remind Claude to apply the label even when this skill isn't being used (e.g. ad-hoc plan comments).
