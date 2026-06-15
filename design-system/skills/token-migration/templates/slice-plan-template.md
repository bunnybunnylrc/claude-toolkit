# Slice Plan — [Feature / Component Name]

Copy this template for each migration. Fill in every section before writing a line of code.

---

## Context

**<ISSUE_TRACKER> issue:** PRI-XXX
**Audit source:** Link to `design-token-audit` output or comment
**Target files:** List every file this slice will touch

---

## Slice A — Foundation

### Token definitions to add

| Constant | Value | File | Notes |
|----------|-------|------|-------|
| `AppFeedCardMetrics.outerRadius` | `16.0` | `<TOKEN_DIR>/app_feed_card_metrics.dart` | matches current literal |
| `<ShadowTokens>.feedCard` | `BoxShadow(blurRadius: 8, offset: Offset(0,2), ...)` | `<TOKEN_DIR>/app_shadows.dart` | additive |

### Byte-identical adoptions

Fill the classify-before-replace table from `references/zero-visual-change.md` before listing swaps here.

| File | Old literal | New token | Token value | Equal? |
|------|-------------|-----------|-------------|--------|
| `lib/features/feed/feed_card.dart` | `16` (radius) | `AppFeedCardMetrics.outerRadius` | `16.0` | ✓ |
| `lib/features/entries/entry_list_tile.dart` | `EdgeInsets.symmetric(horizontal: 18, vertical: 14)` | `contentPaddingH / contentPaddingV` | `18.0 / 14.0` | ✓ |

### Deferred to Slice B

| File | Old literal | New token | Old value | New value | Delta |
|------|-------------|-----------|-----------|-----------|-------|
| `lib/features/feed/feed_card.dart` | `8` (inner radius) | `AppFeedCardMetrics.innerMediaRadius` | `8` | `12` | +4 |
| `lib/features/entries/entry_list_tile.dart` | `fontSize: 14` | `AppTextStyles.bodySmall` | `14` | `13` | −1 |

### Dead code to remove (if any)

| Widget file | Test file | Confirmed zero callers? |
|-------------|-----------|------------------------|
| `lib/features/feed/legacy_card.dart` | `test/features/feed/legacy_card_test.dart` | [ ] run grep first |

### Slice A gate

- [ ] `<LINT_CMD>` clean
- [ ] No value-changing swaps included
- [ ] Deferred list documented above

---

## Slice B — Adoption

### Surfaces to adopt (one PR per surface)

Order by risk — lowest visual impact first.

| Surface | File | Tokens changing | Value delta | PR order |
|---------|------|-----------------|-------------|----------|
| FeedCard inner media | `feed_card.dart` | `innerMediaRadius` | 8→12 | 1 |
| EntryListTile body text | `entry_list_tile.dart` | `AppTextStyles.bodySmall` | 14→13 | 2 |

### Per-surface plan (repeat per row above)

#### Surface: FeedCard inner media

**Before state:** `borderRadius: BorderRadius.circular(8)` on `ClipRRect` wrapping the thumbnail.

**After state:** `borderRadius: BorderRadius.circular(AppFeedCardMetrics.innerMediaRadius)` — resolves to 12.

**Invariant check:** `outerRadius (16) > innerMediaRadius (12)` ✓ — concentric-radius rule satisfied.

**Screenshot targets:**
- `sliceB-feed-card-inner-radius-before.png` — capture before editing
- `sliceB-feed-card-inner-radius-after.png` — capture after editing

**Tests to run:** `<TEST_CMD> test/features/feed/`

**Slice B gate:**
- [ ] Before screenshot captured
- [ ] Swap applied
- [ ] `<LINT_CMD>` clean
- [ ] `<TEST_CMD> test/features/feed/` green
- [ ] After screenshot captured
- [ ] Invariants verified

---

## Slice C — Structural Unify (if applicable)

### What is being unified

**Implementation A:** `lib/features/feed/feed_card.dart` — inline padding + decoration
**Implementation B:** `lib/features/search/search_result_card.dart` — duplicated padding + decoration

**Divergences:**
- `feed_card.dart`: `outerRadius: 16`, `elevation: 2`
- `search_result_card.dart`: `outerRadius: 14`, `elevation: 1` ← these deltas belong in Slice B first

**Unified target:** `<WIDGETS_DIR>/app_card.dart` with `AppCardVariant` enum

### Migration of callers

| Old caller | New call | File |
|------------|----------|------|
| `FeedCard(...)` | `AppCard(variant: AppCardVariant.feed, ...)` | 3 call sites |
| `SearchResultCard(...)` | `AppCard(variant: AppCardVariant.search, ...)` | 2 call sites |

### Slice C gate

- [ ] Before screenshots of both implementations
- [ ] All callers migrated in same PR
- [ ] Full widget test group passes
- [ ] `<LINT_CMD>` clean
- [ ] After screenshot confirms visual parity
- [ ] Invariants verified on unified structure

---

## Commit sequence

```
feat: add AppFeedCardMetrics + <ShadowTokens>.feedCard (Slice A step 1)
refactor: adopt AppFeedCardMetrics in feed_card.dart (byte-identical)
refactor: adopt AppFeedCardMetrics in entry_list_tile.dart (byte-identical)
feat(visual): adopt innerMediaRadius in feed_card.dart [screenshots attached] (Slice B)
feat(visual): adopt AppTextStyles.bodySmall in entry_list_tile.dart [screenshots attached] (Slice B)
refactor: unify FeedCard + SearchResultCard into AppCard [screenshots attached] (Slice C)
```

---

## Risk notes

_Fill in any invariants at risk, unusual callers, or surfaces that need extra screenshot coverage._
