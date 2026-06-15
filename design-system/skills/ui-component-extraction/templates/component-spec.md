# Component Spec Template

Copy this template when proposing a new widget or metric class extraction. Fill every section before writing any code. An incomplete spec is a signal to pause and gather more information, not to proceed with assumptions.

---

## Component Spec: [ComponentName]

**Proposed by:** [agent or session]
**Date:** [YYYY-MM-DD]
**Related issue:** [PRI-XXX]

---

### What it is

One sentence. What does this component render and what problem does it solve?

> Example: A decorated card shell (border, shadow, padding, radius) shared by all four feed-entry types, so chrome changes require editing one widget instead of four.

---

### Kind

- [ ] Widget (structure + layout repeats)
- [ ] Metric class (numbers repeat; structure may differ)
- [ ] Both

**Widget location:** `<WIDGETS_DIR>/[file_name].dart`
**Metric class location:** `<TOKEN_DIR>/app_spacing.dart` (append below existing classes)

---

### Variants

List each named variant with its distinguishing property. If there is only one form, write "none — single form."

| Variant | Constructor / factory | Distinguishing property |
|---|---|---|
| `AppCard.feed` | `AppCard.feed({required Widget body})` | standard shadow + border |
| `AppCard.grouped` | `AppCard.grouped({required Widget body})` | grouped inset, no shadow |
| `AppCard.ghost` | `AppCard.ghost({required Widget body})` | transparent border, no shadow |
| `AppCard.detail` | `AppCard.detail({required Widget body})` | larger padding, hairline border only |

---

### Metrics

List every numeric constant this component formalizes. Map each to its token or explain the source if token doesn't exist yet.

| Constant | Value | Token / source |
|---|---|---|
| `radius` | 12 | `<RadiusTokens>.md` |
| `mediaRadius` | 8 | `<RadiusTokens>.sm` |
| `padding` | `EdgeInsets.all(16)` | `<SpacingTokens>.s4` |
| `sectionGap` | 10 | design file: `--<TOKEN_PREFIX>-gap-section` |
| `borderWidth` | 1 | design file: hairline |

---

### Call sites it replaces

List the exact file paths and rough line ranges that contain the duplicated chrome this component will remove. Verify these before writing code.

- `lib/features/entries/widgets/text_entry_card.dart` — lines 34–58
- `lib/features/entries/widgets/audio_entry_card.dart` — lines 29–53
- `lib/features/entries/widgets/photo_entry_card.dart` — lines 41–65
- `lib/features/entries/widgets/link_entry_card.dart` — lines 38–62

**Total sites:** 4

---

### Slots / parameters

Document the public API surface — the minimum required for all call sites, nothing more.

```dart
// Widget API (draft — confirm against call sites before implementing)
class AppFeedCard extends StatelessWidget {
  const AppFeedCard({
    super.key,
    required this.body,
    this.header,               // optional — not all feed cards have a header row
    this.onTap,
  });

  final Widget body;
  final Widget? header;
  final VoidCallback? onTap;
}
```

---

### What stays at the call site

Each call site retains full control of its content — only chrome moves into the widget. List what stays local.

- Entry-type body (text field, waveform, photo grid, link preview)
- Any call-site-specific gesture overrides
- Screen-level context (e.g. edit mode, selection state)

---

### What to NOT merge here

Explicitly name any superficially similar thing that should remain a separate component, and explain why.

> `LinkPreviewCompact` (horizontal, 48 px tall) is **not** a variant of this card — it has a different slot arrangement. It gets its own widget.

---

### Sequencing note

- [ ] All call sites have been migrated to tokens (`token-migration` complete) before this extraction begins.
- [ ] After extraction, `design-token-audit` will verify no raw literals leaked into the new widget.
- [ ] After extraction, `design-system-docs` will be updated to document the new component.
