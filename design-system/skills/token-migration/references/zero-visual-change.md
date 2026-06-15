# Zero Visual Change — Proving a Swap Is Byte-Identical

A Slice A commit is only valid if every adoption in it produces zero rendered change. This document explains how to verify that claim and how to classify literals before deciding which slice they belong in.

---

## The Core Test

A swap is byte-identical when:

> `old_literal == token_constant` — confirmed numerically, not assumed by name.

Steps:

1. Find the constant definition: `grep -r 'kPageHorizontalMargin\s*=' <TOKEN_DIR>/`
2. Read the numeric value from the definition, not the token name.
3. Compare it to the literal being replaced. If they are equal (including type — `16` vs `16.0` both resolve to the same Flutter `double`), the swap is byte-identical.
4. Record the check in your branch plan so a reviewer can confirm it without running the app.

```
AppFeedCardMetrics.outerRadius = 16.0
Replacing: BorderRadius.circular(16)
16 == 16.0 ✓  → Slice A
```

---

## Classify-Before-Replace Buckets

Run every literal through this classification before touching any code. The bucket determines which slice the swap belongs in.

### Bucket 1: REPLACE (Slice A — byte-identical)

The token resolves to exactly the same value as the literal.

| Example old literal | Example token | Resolved value | Equal? |
|---------------------|---------------|----------------|--------|
| `EdgeInsets.all(16)` | `<SpacingTokens>.md` (= 16.0) | 16.0 | ✓ |
| `BorderRadius.circular(16)` | `AppFeedCardMetrics.outerRadius` (= 16.0) | 16.0 | ✓ |
| `Color(0xFF2D9B4E)` | `<ColorTokens>.actionPrimary` (= 0xFF2D9B4E) | same hex | ✓ |
| `SizedBox(height: 24)` | `SizedBox(height: <SpacingTokens>.xl)` where xl = 24.0 | 24.0 | ✓ |

Swap immediately in Slice A. No screenshot needed.

### Bucket 2: METRIC (Slice B — value changes)

The token resolves to a *different* value. The migration is correct design intent, but it is a visual change.

| Example old literal | Example token | Old value | New value | Delta |
|---------------------|---------------|-----------|-----------|-------|
| `BorderRadius.circular(8)` | `AppFeedCardMetrics.innerMediaRadius` | 8 | 12 | +4 |
| `fontSize: 14` | `AppTextStyles.bodySmall` | 14 | 13 | −1 |
| `BoxShadow(blurRadius: 6)` | `<ShadowTokens>.feedCard` | blur 6 | blur 8 | +2 |
| `EdgeInsets.symmetric(horizontal: 20)` | `kCardHorizontalMargin` | 20 | 18 | −2 |

Move to Slice B. Requires before/after screenshots. Never include in a Slice A commit.

### Bucket 3: EXCEPTION (human review required)

The token is close but the context makes the swap non-trivial — a different part of the component hierarchy, a platform-specific override, a conditional.

Examples:
- A `16` padding that appears in three different widgets but should map to different tokens in each (`kPageHorizontalMargin` for one, `kCardHorizontalMargin` for another, `<SpacingTokens>.md` for a third utility spacing)
- A `Color(0xFF2D9B4E)` that appears in two places — one is a foreground role (`actionPrimary`), one is a background tint that should map to a different token
- Any literal inside a `Platform.isIOS ? ... : ...` guard

Flag with a comment and file a <ISSUE_TRACKER> ticket. Do not guess — the wrong token in an exception case introduces a design inconsistency that is invisible in tests.

### Bucket 4: DEFER (out of scope for this migration)

The literal has no matching token yet. The token needs to be designed before the literal can be adopted. Do not invent a token on the fly.

Examples:
- A one-off `BorderRadius.circular(4)` used only for a chip that has no metric class yet
- A `TextStyle(fontSize: 11, letterSpacing: 0.5)` for a badge label that the `typography-scale` skill has not addressed yet

Log in the defer list in `slice-plan-template.md`. Schedule the token definition for a future Slice A.

---

## Verification Commands

### Confirm a constant's resolved value

```bash
grep -r '<SpacingTokens>\.md\s*=' <TOKEN_DIR>/ --include='*.dart'
# → static const double md = 16.0;
```

### Check for duplicate constants (same value, different names)

```bash
grep -r '= 16\.0' <TOKEN_DIR>/ --include='*.dart'
# Review output — if two constants have the same value, ensure they represent the same semantic meaning before using them interchangeably.
```

### Confirm a literal appears only in Bucket 1 files (no exceptions)

```bash
grep -rn 'EdgeInsets\.all(16)' lib/ --include='*.dart'
# Review every occurrence — each must map to the same token with the same resolved value.
```

### Analyze after swap (required for every Slice A commit)

```bash
<LINT_CMD>
# Must be clean. Any new lint warning in a Slice A commit means a regression was introduced.
```

---

## What "Byte-Identical" Does Not Mean

- It does not mean "looks the same on my device." Devices differ in pixel density; a 1-pixel shift on a 3x screen is invisible during manual QA.
- It does not mean "the test passes." Tests may not cover the exact path that changed.
- It means: the computed layout value after the swap is mathematically identical to the value before the swap — provable by reading the constant definition.

If you cannot prove it by reading the constant definition, the swap is not byte-identical. Move it to Slice B.

---

## Screenshot Protocol for Slice B

When a Slice B swap is ready:

1. Build and run on the iOS simulator at the current HEAD (before the edit).
2. Navigate to the affected surface.
3. Take a screenshot: `xcrun simctl io booted screenshot .claude/plan/screenshots/sliceB-<surface>-before.png`
4. Apply the swap.
5. Hot-reload or rebuild.
6. Take a screenshot: `xcrun simctl io booted screenshot .claude/plan/screenshots/sliceB-<surface>-after.png`
7. Diff the screenshots visually — the change must match the intended delta (e.g., a slightly larger corner radius, not an unintended color shift).
8. Attach both to the <ISSUE_TRACKER> issue comment before requesting review.

Do not skip the before screenshot. Without it, a reviewer cannot confirm what changed.
