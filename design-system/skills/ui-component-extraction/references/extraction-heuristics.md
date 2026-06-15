# Extraction Heuristics

Reference for the three core decisions in UI component extraction: when to promote, what to extract, and how to shape the API.

---

## 1. The Promote-on-Second Rule

Extract nothing from a single use site. The second real, independent use is the trigger.

"Real and independent" means:
- Two different screens or feature modules (not two instances of the same screen)
- Two different widget trees with no shared parent that already owns the pattern
- A second use that would require copy-pasting the first — not a loop rendering the same widget N times

The first time you write a card, write it inline. The moment you reach for Cmd-C on that card's chrome for a second screen, stop and extract.

**Exception — extract immediately if:**
- The value comes directly from a design file token (e.g. `--<TOKEN_PREFIX>-r-md = 12`). Name it before it spreads.
- The pattern enforces a fragile multi-property contract (e.g. outer-radius must exceed inner-radius by 4px). Name the contract before the two values drift apart.

---

## 2. Widget vs Metric Class Decision

These are independent decisions. Both can apply to the same pattern.

```
Does the STRUCTURE (layout + slot arrangement) repeat?
  YES → Extract a widget
  NO  → Keep inline; consider a metric class for the numbers

Do the NUMBERS repeat at ≥ 2 sites, or are they design-derived?
  YES → Extract a metric class
  NO  → Inline literals are fine until a second use site appears
```

**Widget** — encapsulates layout + decoration + children slot(s). Call sites pass only content, not geometry. Lives in `<WIDGETS_DIR>/`.

**Metric class** — a `final class` with a private constructor and `static const` members. No methods, no state, no Flutter imports required (unless it holds `EdgeInsets` or `Color`). Lives in `<TOKEN_DIR>/app_spacing.dart` alongside `EntryCardMetrics` and `AppFeedCardMetrics`.

Both together is the normal outcome for non-trivial components: the widget uses the metric class internally, and any external code that needs to size or align against the card can read from the metric class without importing the widget.

---

## 3. Variant vs Flag

**Use a named variant (factory constructor or enum) when:**
- Two uses differ in layout direction or slot arrangement
- Two uses differ in the emphasis tier (e.g. primary vs ghost)
- The intended meaning is clear from the name alone: `AppCard.feed` vs `AppCard.grouped`

**Use a parameter when:**
- The option is genuinely orthogonal and not mutually exclusive with any other option
- The option has a sensible default and is rarely overridden
- Fewer than 4 such parameters exist on the component

**Refactor to variants when:**
- You have more than 3–4 boolean parameters
- Two boolean parameters are mutually exclusive (only one can be true)
- Reading a call site with `isCompact: true, isExpanded: false, hasMedia: true` requires counting flags to understand intent

**Flag ceiling: 3.** A component that needs a 4th boolean should be reviewed for split or variant redesign.

---

## 4. Structure-vs-Appearance Test

When two things seem similar, apply this test before merging them:

> If a flag would change the widget's **layout direction** (row vs column) or **slot count/arrangement** (one slot vs two), they are **different components**. Keep them separate.
>
> If a flag would change only **visual weight** (shadow, border, background color), a **variant** is fine.

Example:
- Horizontal compact link preview (thumbnail | title + domain) → `LinkPreviewCompact`
- Stacked full-width link preview (image / title / domain) → `LinkPreviewExpanded`

Same domain, different structure — different components. A shared `LinkPreviewMetrics` class for shared numbers (border radius, typography scale) is fine.

---

## 5. Naming Conventions

| Kind | Convention | Example |
|---|---|---|
| Widget | `App` prefix, noun | `AppFeedCard`, `AppListRow`, `AppSectionHeader` |
| Metric class | `App` + noun + `Metrics` | `AppFeedCardMetrics`, `EntryCardMetrics` |
| Named variant | descriptive lowercase | `AppCard.feed`, `AppCard.ghost`, `AppCard.grouped` |
| Intent enum | `App` + component + `Intent` | `AppButtonIntent`, `AppListRowIntent` |
