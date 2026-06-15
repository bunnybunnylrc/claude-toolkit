---
name: take-a-look
description: Triage a Linear issue WITHOUT committing to ship a fix. Fetches the issue + acceptance criteria + existing comment thread, dispatches an architect to diagnose (the conclusion can legitimately be "real bug + fix plan", "expected behavior", "duplicate", "needs more info", or "wontfix"), posts the diagnosis/plan as a Linear comment, and applies the `ready-for-human` triage label so the issue surfaces in the human review queue. Does NOT change the issue's status — that lives in the fix-issue skill, which is the commitment-to-ship workflow. TRIGGER on phrases like "take a look at <TEAM>-NNN", "examine <TEAM>-NNN", "look at issue <TEAM>-NNN", "what's going on with <TEAM>-NNN", or explicit `/take-a-look <TEAM>-NNN`. If after reading the diagnosis the user decides to ship a fix, they'll invoke `/fix-issue <TEAM>-NNN` — that skill auto-detects this skill's plan comment and skips straight to implementation.
---

# take-a-look

Triage workflow: examine, diagnose, comment, label. **No status change. No code changes. No implementation.**

The complement to this skill is `fix-issue`, which IS the commitment workflow. Keep this skill conservative — its whole point is that it doesn't promise to ship.

## Required: Linear CLI

```bash
SCRIPT=$(find ~/.claude/skills/linear/scripts/linear_api.py 2>/dev/null | head -1)
```

Use this CLI for all issue **state** — reading the issue/comments, posting the diagnosis comment, applying the triage label. Use `mcp__linear-server__*` **only** to view embedded media the CLI can't reach (`extract_images`, `get_attachment`). **Never mutate issue state via the MCP.** (Run the `linear-setup` wizard first if either is unconfigured.)

## Workflow

1. **Parse the identifier** from the user's prompt (e.g. `<TEAM>-148`, `ENG-42`). The team key is the prefix. Reject if no valid `[A-Z]+-[0-9]+` pattern is found.

2. **Fetch the issue + ALL existing comments:**
   ```bash
   python3 "$SCRIPT" get-issue <IDENT>
   ```
   Read title, description, acceptance criteria, blockers, and every existing comment — prior comments may contain user-supplied context, earlier agent analysis, or scope notes that change the diagnosis.

3. **Check blockers.** If the description has `## Blocked by` with unfinished entries, surface that to the user before going further — a blocked issue may not need triage right now.

4. **Dispatch the architect subagent.**
   - Preferred: `architect` (built-in). If the project's CLAUDE.md prefers a plugin-prefixed variant (e.g. `everything-claude-code:architect`), use that.
   - Brief contents:
     - Full issue body (title + description + ACs)
     - The existing comment thread
     - Working directory + a one-sentence project hint (read from CLAUDE.md `## Architecture` section if present)
     - Explicit task: *"Diagnose Linear issue <IDENT>. This is **triage**, not a commitment to ship — your conclusion can legitimately be any of: (a) **real bug** — produce a fix plan; (b) **expected behavior** — explain why and recommend close; (c) **duplicate** of another known issue — point to it; (d) **needs more info** from the reporter — list the specific questions; (e) **wontfix** — explain the tradeoff. If (a), format the plan like fix-issue expects: per-problem file:line root causes, proposed fixes naming existing tokens/widgets/helpers to reuse, risk/scope notes, and an order-of-operations. Use codegraph before grep/read. Keep under ~400 words total. Output as Markdown ready to paste into a Linear comment — no preamble, no sign-off."*

5. **Post the diagnosis as a Linear comment.** Use a HEREDOC to preserve markdown:
   ```bash
   python3 "$SCRIPT" add-comment <IDENT> "$BODY"
   ```

6. **Apply the `ready-for-human` label** (preserve existing labels with `addedLabelIds`):
   - Project-local helper if available: `bash .claude/hooks/label-ready-for-human.sh <IDENT>`
   - Otherwise look up the label id and apply via raw GraphQL — see `~/.claude/skills/fix-issue/SKILL.md` for the exact mutation.

7. **DO NOT change the issue status.** No `update-status` call. Status stays whatever it was (typically `Todo`). Triage doesn't commit to anything.

8. **Report to the user:**
   - The Linear issue URL
   - A 2–3 sentence summary of the architect's conclusion: *"diagnosis: real bug — fix plan posted"* / *"expected behavior — recommend close"* / *"duplicate of <TEAM>-XXX"* / *"needs more info — see comment for questions"* / *"wontfix — see comment for reasoning"*
   - If a fix plan was produced (case a): exactly this line — *"If you want to ship the fix, run `/fix-issue <IDENT>` — it'll auto-detect this plan and go straight to implementation."*

## Boundaries

- **Architect only.** Never dispatch `tdd-guide` or any implementer from this skill. Triage is read-only on the code side.
- **No status changes.** Setting `In Progress` is a commitment-to-ship signal — that belongs in fix-issue, not here.
- **Don't add commits or push.** This skill never touches the working tree.

## Why this is separate from fix-issue

| | take-a-look | fix-issue |
|---|---|---|
| Commitment level | None — could end in wontfix | Full — will ship code |
| Linear status | Unchanged | `In Progress` → `In Review` |
| Architect brief | Diagnose (5 possible conclusions) | Produce a fix plan (1 conclusion) |
| Implementer dispatched? | No | Yes (in Phase 2) |
| End state | Plan posted + `ready-for-human` | Commits landed + `In Review` |
| Composes with | fix-issue consumes its plan | — |

If the user runs take-a-look then later decides to ship, fix-issue's Phase 1 auto-detects the plan comment this skill posted and skips straight to implementation — no redundant re-planning.
