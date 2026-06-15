---
name: token-migration
description: Use this skill when replacing hardcoded spacing, color, typography, or radius values with design tokens in a phased, provably safe migration. Handles the mechanics of token adoption without hiding visual changes inside refactors. Equipped by the design-system-engineer agent.
metadata:
  version: 1.0.0
  tags: [design-system, design-tokens, migration, refactor]
---

# Token Migration

Replace hardcoded values with design tokens safely and in phases. The central discipline: **separate the mechanical pass from the design pass**. Provable zero-visual-change comes first. Value-changing swaps come later, gated behind screenshots.

Siblings: `design-token-audit` (input inventory) · `typography-scale` (text roles) · `ui-component-extraction` (reuse) · `design-token-guardrails` (protect invariants) · `design-system-docs` (record decisions).

---

## The Governing Doctrine

A migration that conflates "swap the literal" with "change the value" is untraceable when a regression surfaces three screens later. Split them.

- **Slice A** is byte-identical only. Every swap is provably a rename — the rendered pixel does not move. Gate: `<LINT_CMD>` clean, no screenshots needed.
- **Slice B** adopts metrics and roles where the value actually changes (size 14→16, radius 8→12, a color role swap). Gate: analyze + widget tests + before/after simulator screenshots, one surface at a time.
- **Slice C** merges divergent implementations into one reused structure. Gate: analyze + full relevant test group + screenshots.

Never smuggle a size, color, or radius change into a Slice A commit. If a reviewer cannot verify the claim "zero visual change" without running the app, the commit belongs in Slice B.

---

## The Phase Ladder

### Slice A — Foundation (additive, no-op)

**What lands here:**
- New token constants, metric classes (`AppFeedCardMetrics`), named shadow objects (`<ShadowTokens>.feedCard`), base type-role aliases — all additive, no deletions yet.
- Byte-identical swaps only: `EdgeInsets.all(16)` → `EdgeInsets.all(<SpacingTokens>.md)` where `<SpacingTokens>.md == 16`. Confirm with `grep -r '<SpacingTokens>.md' <TOKEN_DIR>/` before committing.
- Dead-code deletion that is verified across both `lib` AND `test` (see dead-code rule below).

**Gate:** `<LINT_CMD>` clean. No simulator run required. Commit with explicit pathspecs — never `git add .` on a no-op slice.

**Parallelization:** Token definitions land first in a single commit; everything else depends on them. Once that commit is merged, adoption can fan out across **disjoint files only** — never two agents touching the same file.

### Slice B — Adoption (visual)

**What lands here:**
- Adopt tokens where the value changes (a spacing step up, a radius change, a color role that differs from the raw hex it replaces).
- One surface at a time. A "surface" is a single screen widget and its direct children.

**Gate:** `<LINT_CMD>` + relevant widget tests + before/after screenshots from the iOS simulator. Screenshots go in `.claude/plan/screenshots/sliceB-<surface>-before.png` and `-after.png`. Attach to the <ISSUE_TRACKER> issue.

### Slice C — Structural Unify

**What lands here:**
- Merge two divergent card implementations into one `AppFeedCard` widget.
- Collapse duplicated padding constants into a single metrics class.

**Gate:** `<LINT_CMD>` + full widget test group for the unified component + screenshots. Regression risk is highest here — run the full test group, not just the changed file's tests.

---

## Invariants to Enforce

Encode these in `design-token-guardrails` before Slice B starts:

- **Concentric-radius rule:** outer card radius > inner media/image radius always. Example: card `borderRadius: 16`, inner image `borderRadius: 12`. A swap that makes them equal or inverts them is a design regression even if the token name looks correct.
- **Two-tier horizontal margin:** page text/headers use `kPageHorizontalMargin` (24), grouped cards use `kCardHorizontalMargin` (18). These must not converge.
- **Green-by-role:** `actionPrimary` (saveGreen), `actionAccent` (accentGreen), `actionMedia` (patina) are not interchangeable. A Slice B adoption that assigns the wrong green role to a button must be caught before it merges.

---

## Dead-Code Rule

A widget with **no app caller** but a **live test** is not dead. Deleting the widget without deleting its test leaves a broken test suite on the next `<TEST_CMD>` run. The correct step:

1. Confirm zero callers in `lib/` via `grep -r 'WidgetName' lib/ --include='*.dart'`.
2. Confirm the test exists via `grep -r 'WidgetName' test/ --include='*.dart'`.
3. Delete widget file **and** test file in the same commit, same PR.
4. Never delete in a Slice A commit if any uncertainty remains — flag for human review instead.

---

## Worked Example: A Complete Slice A Run

**Context:** `design-token-audit` surfaced ~40 hardcoded literals across `feed_card.dart`, `entry_list_tile.dart`, and `home_screen.dart`. A new flat type scale, `AppFeedCardMetrics`, and `<ShadowTokens>.feedCard` need to land before adoption can begin.

**Step 1 — Token definitions (single commit, no adoption yet):**

```dart
// <TOKEN_DIR>/app_feed_card_metrics.dart
class AppFeedCardMetrics {
  static const double outerRadius = 16.0;
  static const double innerMediaRadius = 12.0;
  static const double contentPaddingH = 18.0;
  static const double contentPaddingV = 14.0;
  static const double thumbnailSize = 72.0;
}

// <TOKEN_DIR>/app_shadows.dart (additive)
class <ShadowTokens> {
  static const BoxShadow feedCard = BoxShadow(
    color: Color(0x14000000),
    blurRadius: 8,
    offset: Offset(0, 2),
  );
}
```

`<LINT_CMD>` → clean. Zero rendered change because nothing consumes these yet.

**Step 2 — Three parallel byte-identical adopters (disjoint files):**

Agent 1 targets `feed_card.dart`:
```dart
// Before
borderRadius: BorderRadius.circular(16),
// After
borderRadius: BorderRadius.circular(AppFeedCardMetrics.outerRadius),
// Verified: AppFeedCardMetrics.outerRadius == 16.0 ✓
```

Agent 2 targets `entry_list_tile.dart`:
```dart
// Before
padding: EdgeInsets.symmetric(horizontal: 18, vertical: 14),
// After
padding: EdgeInsets.symmetric(
  horizontal: AppFeedCardMetrics.contentPaddingH,
  vertical: AppFeedCardMetrics.contentPaddingV,
),
// Verified: 18 == 18.0, 14 == 14.0 ✓
```

Agent 3 targets `home_screen.dart`:
```dart
// Before
Padding(padding: EdgeInsets.symmetric(horizontal: 24, ...))
// After
Padding(padding: EdgeInsets.symmetric(horizontal: kPageHorizontalMargin, ...))
// Verified: kPageHorizontalMargin == 24 ✓
```

All three PRs merge independently. `<LINT_CMD>` clean on each. No simulator run needed.

**Deliberately deferred to Slice B:**
- `borderRadius: 8` on media thumbnails → `AppFeedCardMetrics.innerMediaRadius` (12) — **value changes**, radius 8→12.
- Body text `fontSize: 14` → `AppTextStyles.bodySmall` — **value changes** if the flat type scale defines `bodySmall` at 13 or 15.
- Any shadow currently set to `BoxShadow(blurRadius: 6)` adopting `<ShadowTokens>.feedCard` (blurRadius 8) — **value changes**.

---

## Commit Phasing

```
Slice A, step 1:  feat: add AppFeedCardMetrics, <ShadowTokens>.feedCard, flat type roles
Slice A, step 2a: refactor: adopt AppFeedCardMetrics in feed_card.dart (byte-identical)
Slice A, step 2b: refactor: adopt AppFeedCardMetrics in entry_list_tile.dart (byte-identical)
Slice A, step 2c: refactor: adopt kPageHorizontalMargin in home_screen.dart (byte-identical)
Slice B, surface: feat(visual): adopt AppFeedCardMetrics.innerMediaRadius in feed_card.dart [screenshots attached]
```

Always use explicit pathspecs on Slice A commits: `git add <TOKEN_DIR>/app_feed_card_metrics.dart <TOKEN_DIR>/app_shadows.dart`.

---

## Supporting Files

- `checklists/migration-checklist.md` — per-slice done checklist
- `templates/slice-plan-template.md` — Slice A / B / C plan skeleton with gates
- `references/zero-visual-change.md` — how to prove a swap is byte-identical; classify-before-replace buckets
