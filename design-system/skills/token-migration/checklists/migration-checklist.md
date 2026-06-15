# Migration Checklist

Per-slice "done" criteria. Complete every item before marking the slice ready for review.

---

## Slice A — Foundation (additive, no-op)

### Token definitions
- [ ] New token constants, metric classes, and shadow objects are in `<TOKEN_DIR>/` only (no feature code touched yet)
- [ ] Every new constant name follows the project naming convention (`AppFeedCardMetrics`, `<ShadowTokens>`, `kPageHorizontalMargin`, etc.)
- [ ] No constant value duplicates an existing constant at a different name — check with `grep -r '<SpacingTokens>\.' <TOKEN_DIR>/` before adding a new alias
- [ ] `<LINT_CMD>` clean after adding definitions

### Byte-identical adoption
- [ ] Every swap has been verified numerically — document the check: `AppFeedCardMetrics.outerRadius == 16.0 ✓`
- [ ] Classify-before-replace table filled (see `references/zero-visual-change.md`)
- [ ] No value-changing swaps have been included — radius, size, color, or shadow value changes are all moved to the Slice B defer list
- [ ] Adoption commits touch **disjoint files only** — no two agents on the same file
- [ ] `<LINT_CMD>` clean on every adoption commit

### Dead-code deletion (if any)
- [ ] Zero callers confirmed: `grep -r 'WidgetName' lib/ --include='*.dart'` returns nothing
- [ ] Test file identified and included in the same deletion commit
- [ ] Widget and test deleted together, not separately

### Commit hygiene
- [ ] Staged with explicit pathspecs (no `git add .`)
- [ ] Commit message prefix: `refactor:` for adoptions, `feat:` for new token definitions, `chore:` for dead-code removal
- [ ] No `// TODO` or WIP markers left in committed code

---

## Slice B — Adoption (visual)

### Pre-adoption
- [ ] Slice A is merged and CI is green
- [ ] The token being adopted is defined in `<TOKEN_DIR>/` (do not define tokens inside Slice B commits)
- [ ] The value delta is documented: old value → new token → new resolved value (e.g., `radius 8 → AppFeedCardMetrics.innerMediaRadius → 12`)

### Per surface (repeat for each surface)
- [ ] Surface scoped to one screen widget and its direct children — no cross-surface changes in a single PR
- [ ] Before screenshot captured from iOS simulator at the current HEAD (before the swap)
- [ ] After screenshot captured from iOS simulator after the swap
- [ ] Screenshots named `sliceB-<surface>-before.png` and `sliceB-<surface>-after.png`, stored in `.claude/plan/screenshots/`
- [ ] Screenshots attached to the <ISSUE_TRACKER> issue
- [ ] Widget tests for this surface pass: `<TEST_CMD> test/features/<surface>/`
- [ ] `<LINT_CMD>` clean

### Invariant checks (run after each surface)
- [ ] Concentric-radius rule: outer card radius > inner media radius (check `AppFeedCardMetrics.outerRadius` vs `AppFeedCardMetrics.innerMediaRadius`)
- [ ] Two-tier horizontal margin rule: page margin (24) and card margin (18) have not converged
- [ ] Green-by-role: `actionPrimary`, `actionAccent`, `actionMedia` are not used interchangeably

### Commit hygiene
- [ ] Commit message prefix: `feat(visual):` with surface name and `[screenshots attached]` in body
- [ ] Before/after screenshot paths noted in the commit body

---

## Slice C — Structural Unify

### Pre-unification
- [ ] Slices A and B are merged and CI is green
- [ ] The two divergent implementations are inventoried: file paths, prop interfaces, differences documented
- [ ] A unified interface is designed before any code moves

### Unification
- [ ] All callers of the old implementations are updated in the same PR (no orphaned references)
- [ ] Before screenshots captured for both divergent implementations
- [ ] After screenshot captured for the unified implementation (same visual states)
- [ ] Full widget test group passes: `<TEST_CMD> test/features/<component>/`
- [ ] `<LINT_CMD>` clean

### Invariant checks
- [ ] All invariants from Slice B checklist re-verified on the unified structure

### Commit hygiene
- [ ] Commit message prefix: `refactor:` with component name and `[screenshots attached]` in body
- [ ] PR description explains what was unified and why

---

## Final sign-off (all slices merged)

- [ ] `<LINT_CMD>` clean on the merged branch
- [ ] `design-token-guardrails` lint passes (no hardcoded values reintroduced)
- [ ] `design-system-docs` updated with any new token decisions or invariants
- [ ] <ISSUE_TRACKER> issue marked In Review
