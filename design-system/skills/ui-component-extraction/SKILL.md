---
name: ui-component-extraction
description: Use this skill when you need to promote repeated container, row, or card patterns into reusable widgets and named component-metric classes — without premature abstraction. Invoke it after tokens have landed (see token-migration) and before or during any screen-level refactor that surfaces duplicated layout chrome.
metadata:
  version: 1.0.0
  tags: [design-system, components, refactor, reuse]
---

# UI Component Extraction

Promote repeated layout patterns into named widgets and metric classes. The goal is eliminating duplicated chrome while keeping each use site in full control of its own content.

---

## The Promotion Rule

**Never abstract from a single use site. Promote on the second real use.**

A value or pattern earns a name when at least one of these is true:

1. **It appears at two or more independent call sites** — the second use is the trigger.
2. **It is design-derived** — a token or measurement from the design file that must match exactly and should never drift independently.
3. **It protects a fragile layout contract** — e.g. outer-radius > inner-radius, or a shadow that must be synchronized with a border.

A pattern that exists in only one place stays inline. Extracting it early creates indirection without benefit and makes the next design change touch two files instead of one.

---

## Widget vs Metric Class

These are separate decisions. Apply both where warranted.

| Extract a **widget** when… | Extract a **metric class** when… |
|---|---|
| The same structure (layout + children slot) repeats at ≥ 2 sites | The same numbers repeat at ≥ 2 sites but the structure differs |
| The chrome is non-trivial (padding + border + shadow + radius) | Values are design-derived and must stay in sync |
| The widget hides a fragile multi-property contract | You want named constants searchable by grep and autocomplete |

Often both. A feed card produces `AppFeedCard` (widget, provides the shell) *and* `AppFeedCardMetrics` (metric class, documents the numbers so the shell and any overlay code agree). In `<TOKEN_DIR>/app_spacing.dart`:

```dart
class AppFeedCardMetrics {
  AppFeedCardMetrics._();

  static const double radius     = <RadiusTokens>.md;   // 12 — outer card corner
  static const double mediaRadius = <RadiusTokens>.sm;  // 8  — inner image corner
  static const EdgeInsets padding = EdgeInsets.all(<SpacingTokens>.s4); // 16
  static const double sectionGap = 10;
  static const double borderWidth = 1;
}
```

Metric classes live in `<TOKEN_DIR>/app_spacing.dart` alongside `EntryCardMetrics` and `AppFeedCardMetrics`. Widgets live in `<WIDGETS_DIR>/`.

---

## Variant API Design

Prefer a small set of **named variants** over many boolean flags.

```dart
// GOOD — named factory constructors, one clear read at call site
AppCard.grouped(child: ...)
AppCard.feed(child: ...)
AppCard.detail(child: ...)
AppCard.ghost(child: ...)   // transparent border, no shadow

// BAD — combinatorial flag explosion, intent is ambiguous
AppCard(
  hasBorder: true,
  hasShadow: false,
  isGrouped: true,
  isFeed: false,
  isTransparent: false,
  child: ...,
)
```

For row-style components, prefer a flat explicit parameter list over flags:

```dart
AppListRow(
  title: 'Export',
  subtitle: 'Share as PDF',
  leading: const Icon(AppIcons.export),
  trailing: const Icon(AppIcons.chevronRight),
  onTap: _handleExport,
  showDivider: true,
  intent: AppListRowIntent.neutral,
)
```

The rule of thumb: if two boolean flags could both be `true` in a way that makes no sense, replace them with a named variant or an enum.

---

## Sequencing: Tokens First

**Always run `token-migration` before extracting components.**

Component extraction from already-tokenized call sites produces a clean diff: the new widget references `AppFeedCardMetrics.padding` and `<RadiusTokens>.md`, not raw `16.0` and `12.0`. If you extract first, you bake raw literals into the widget and then have to migrate them again.

Correct order:
1. `token-migration` — replace raw literals with token references across all call sites.
2. `ui-component-extraction` (this skill) — lift the tokenized chrome into a shared widget + metric class.
3. `design-token-audit` — verify no raw literals crept back in.

---

## Worked Example: Feed Card Extraction

**The situation.** Four entry types — text, audio, photo, link — each render a feed card. All four share identical chrome: `BorderRadius.circular(<RadiusTokens>.md)`, `EdgeInsets.all(<SpacingTokens>.s4)` padding, a `1px` hairline border in `<ColorTokens>.borderSubtle`, and a `BoxShadow` from `<ShadowTokens>.card`. Only the body content differs.

**What to extract.**

```
AppFeedCardMetrics  (metric class in app_spacing.dart)
  → radius, mediaRadius, padding, sectionGap, borderWidth

AppFeedCard         (widget in <WIDGETS_DIR>/app_feed_card.dart)
  → provides the decorated Container shell + optional header slot
  → accepts a Widget body — each entry type passes only its body
```

Each entry card becomes:

```dart
AppFeedCard(
  body: _TextBody(entry: entry),
)
```

The chrome is gone from all four; `AppFeedCard` owns it once.

**When NOT to merge.** A horizontal compact link preview (thumbnail left, title + domain right, 48 px tall) and a stacked full-width link preview (image top, text below, variable height) are both "link previews" but they are different components. Merging them forces a boolean `isCompact` flag that controls layout direction — the very structure that makes them different. Keep them separate: `LinkPreviewCompact` and `LinkPreviewExpanded`.

The test: if the variant flag would change the widget's layout *direction* or *slot arrangement*, they are different components. If it changes only visual weight (color, shadow, border), a variant is fine.

---

## Anti-Patterns

**Metric class as dumping ground.** A metric class should document the geometry of one component type. Do not add every number you encounter to `AppFeedCardMetrics` — if the number is not part of the feed-card shell, it belongs in its own class or inline.

**Flag explosion.** A component with more than 3–4 boolean parameters is a smell. Audit whether the flags represent genuinely orthogonal concerns or whether they are encoding 2–3 distinct components that should be split.

**Premature extraction.** The first time you write a card, write it inline. The second time, extract. This is the entire rule.

---

## Related Skills

- **`token-migration`** — run this first; extraction from tokenized code is always cleaner.
- **`design-token-audit`** — run after extraction to confirm no raw literals leaked into the new widget.
- **`design-system-docs`** — document the new component's variants, metrics, and call-site contract once it lands.

This skill is equipped by the **`design-system-engineer`** agent.

---

## Supporting Files

| File | Purpose |
|---|---|
| `references/extraction-heuristics.md` | Promote-on-second rule, widget-vs-metric decision tree, variant-vs-flag guidance |
| `templates/component-spec.md` | Spec template for a proposed component |
| `checklists/extraction-checklist.md` | Pre-commit gate for extraction PRs |
