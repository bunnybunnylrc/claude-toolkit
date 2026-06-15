# Typography Scale Checklist

_Work through this top to bottom.  Do not proceed to the next phase until all
items in the current phase are checked._

---

## Phase 0 — Prerequisites

- [ ] **design-token-audit** has been run and the full token inventory exists
      (file: `.claude/plan/token-audit.md` or equivalent)
- [ ] **figma-framer-sync** is configured (Figma MCP at <FIGMA_MCP_HOST> is
      reachable via `curl http://<FIGMA_MCP_HOST>/status`)
- [ ] Relevant Figma node IDs are recorded for the screens in scope
- [ ] `git status` is clean — no unrelated uncommitted changes in this worktree
- [ ] `git worktree list` checked — no other agent is touching `app_typography.dart`

---

## Phase 1 — Scale definition

- [ ] `templates/type-scale-template.md` copied to `.claude/plan/type-scale.md`
- [ ] Part 1 filled in: all five base roles have at least an ESTIMATE value
- [ ] **figma-framer-sync** run against representative Figma nodes
- [ ] All ESTIMATE tags replaced with confirmed values (or re-flagged as
      "unconfirmable — using screenshot estimate" with <REVIEWER>'s sign-off)
- [ ] Font-by-role rule satisfied:
      - Plus Jakarta Sans used only for `roleDisplay` and `roleHeading`
      - Inter used only for `roleBody`, `roleMeta`, `roleEyebrow`
- [ ] Weight ladder satisfied: 800 / 700 / 600 / 500 / 400 (no gaps, no repeats)
- [ ] `roleEyebrow` has non-zero `letterSpacing` and uppercase convention recorded

---

## Phase 2 — Migration map

- [ ] Part 2 of the template filled in — one row per existing token from the audit
- [ ] Each row has its current value populated (not left blank)
- [ ] Every row has "Visual change?" answered (YES / NO)
- [ ] All YES rows are listed in Part 4 (visual-change handoff)
- [ ] **Safety rule verified:** no two tokens with different values are being
      collapsed onto one role in the same additive pass

---

## Phase 3 — Additive definition in code

- [ ] Five `static const TextStyle role*` constants added to `<TypeTokens>`
      in `<TOKEN_DIR>/app_typography.dart`
- [ ] Existing tokens left completely unchanged (no deletions, no value edits)
- [ ] `<LINT_CMD>` passes with no new warnings
- [ ] PR is labelled "additive — zero visual change"
- [ ] Screenshot diff not required (additive pass; no callsite changes yet)

---

## Phase 4 — Component field→role mapping

For each component in scope:

- [ ] Field→role assignment block documented in Part 3 of the template
- [ ] Widget updated to use `<TypeTokens>.roleX` at each text callsite
- [ ] `.copyWith(color: …)` used for colour/opacity overrides — no inline
      `fontFamily`, `fontWeight`, or `fontSize` at the callsite
- [ ] The old per-use-case token is no longer referenced by this component
- [ ] `<LINT_CMD>` passes
- [ ] Screenshot taken before and after for this component (or screen)
- [ ] Screenshot diff reviewed — no unintended size or weight changes visible

---

## Phase 5 — Visual-change rows (if any)

_Only required if Part 4 of the template has rows with YES._

- [ ] Handed off to **token-migration** with the Part 4 table
- [ ] Before screenshots captured for each affected screen
- [ ] Migration applied
- [ ] After screenshots captured
- [ ] Diff reviewed and approved by <REVIEWER> before merge

---

## Phase 6 — Cleanup

- [ ] All per-use-case tokens that have zero remaining callsites are deleted
      from `<TypeTokens>` (check with `grep -r "<TypeTokens>\.<tokenName>"`)
- [ ] `<LINT_CMD>` passes on the final tree
- [ ] Handed off to **design-system-docs** — final scale recorded
- [ ] <ISSUE_TRACKER> issue marked In Review

---

## Quick anti-pattern reference

| Anti-pattern | Correct action |
|---|---|
| Collapsing two tokens with different sizes in one no-op pass | Additive pass first; visual-change pass second (separate PR) |
| Inline `TextStyle(fontFamily: 'Inter', …)` at callsite | Use `<TypeTokens>.roleBody` (or appropriate role) |
| Mixing Plus Jakarta Sans into `roleBody` | Inter only for body/meta/eyebrow |
| Skipping screenshot diff after a "just rename" change | Always diff when any token value changes at a callsite |
| Deleting old tokens before all callsites are migrated | Delete only after grep confirms zero references |
