# Agent Rules Template

This file contains two fill-in templates:
1. The `CLAUDE.md` "Design System" section pointer (concise, fast-path)
2. The `.claude/rules/design-system.md` full rule file (agent-facing do/don't)

Copy and adapt each to the project. Keep them in sync with
`docs/design-system.md` — they should never diverge.

---

## Template A — CLAUDE.md "Design System" section

Paste this into the `CLAUDE.md` "Design System" section. Three headline rules
max; link to the full doc for everything else.

```markdown
## Design System

Spacing, color, typography, and button tokens live in `<TOKEN_DIR>/`
(`app_spacing.dart`, `app_colors.dart`, `app_typography.dart`) and
`<WIDGETS_DIR>/app_button.dart`. Three headline rules:
(1) **two-tier horizontal margin** — page text/headers use
`kPageHorizontalMargin` (24 px), grouped cards use `kCardHorizontalMargin`
(18 px); (2) **green-by-role** — `actionPrimary` / `actionAccent` /
`actionMedia` are never interchangeable; (3) **font-by-role** — Plus Jakarta
Sans for display/titles/CTAs, Inter for all informational text. See
`docs/design-system.md`.
```

Guidance: The pointer in CLAUDE.md is a fast-path summary — it must fit in
~3 lines so fresh sessions can orient without reading the full doc. Do not
expand it with token tables or examples; those belong in the rule file.

---

## Template B — `.claude/rules/design-system.md`

Full agent-facing rule file. Each rule is imperative (do/don't), references
the exact Dart constant, and states the consequence of violation.

```markdown
# Design System Rules

> Agent-facing rules derived from `docs/design-system.md`. Rules say WHAT;
> the skill `design-system-docs` and the full doc explain HOW and WHY.
> Update this file in the same PR as any token or invariant change.

---

## Token homes — where to find constants

NEVER declare a new color, spacing, or typography constant outside its owner
file. Look here first:

| Domain | File |
|---|---|
| Spacing, radii, shadows, dialog metrics, margins | `<TOKEN_DIR>/app_spacing.dart` |
| Colors, semantic roles, opacity | `<TOKEN_DIR>/app_colors.dart` |
| Text styles, weight ladder, base roles | `<TOKEN_DIR>/app_typography.dart` |
| Standard action button | `<WIDGETS_DIR>/app_button.dart` |

---

## LOCKED rules — invariants you must not silently violate

### Horizontal margins

- Page-level text, headers, list rows, search → `kPageHorizontalMargin` (24 px).
- Grouped cards (SettingsCard, bento rows) → `kCardHorizontalMargin` (18 px).
- NEVER introduce a third margin value. If a design calls for one, raise it
  with the team first and record it in `docs/design-system.md`
  DOCUMENTED-EXCEPTIONS before writing code.
- Exception already recorded: Home/QC tagline uses 36 px for animation reasons.
  See `docs/design-system.md` DOCUMENTED-EXCEPTIONS.

### Greens

- `actionPrimary` (`saveGreen` `#006D34`) → affirmative / save / success CTA only.
- `actionAccent` (`accentGreen` `#6C7B6C`) → brand accent + selected state only.
- `actionMedia` (`patina` `#5D8D7E`) → interactive media (waveform, links) only.
- NEVER substitute one green for another. Identify the semantic job first.

### Typography fonts

- Plus Jakarta Sans → display, titles, CTAs, taglines, dialog headings.
- Inter → ALL informational text: body, labels, captions, timestamps, values.
- NEVER use Plus Jakarta Sans for body or informational copy.
- NEVER use Inter for a primary CTA or page heading.

### Concentric radii

- Card outer corner MUST be larger than any inner media/preview corner.
- Feed cards: outer = `AppFeedCardMetrics.radius` (12 px), inner =
  `AppFeedCardMetrics.mediaRadius` (8 px).
- NEVER set inner radius ≥ outer radius.

---

## Spacing

- Use `<SpacingTokens>.s1`–`s9` for ALL gap values.
- NEVER use a magic-number gap literal (4, 8, 12, 16, 20, 24, 28, 36 written
  inline without the constant name).
- If you need a value not on the ladder, use the nearest step and add a comment
  explaining why.

---

## Shadows

- Card/bento surfaces → `<ShadowTokens>.card`.
- Context menus/popovers → `<ShadowTokens>.menu`.
- Feed-card elevation → `<ShadowTokens>.feedCard`.
- NEVER hand-write a `BoxShadow(...)` when one of the above constants applies.

---

## Colors — general

- Reference semantic roles, not raw primitives, at call sites:
  `<ColorTokens>.textPrimary` not `const Color(0xFF1A1C1C)`.
- Disabled state: use `AppOpacity.disabled` (0.35) via `Opacity` widget or
  `withOpacity()` — do not hand-write `0.35`.
- Scrim: `<ColorTokens>.scrim` — never hand-coded rgba.

---

## Buttons

- Use `AppButton` for every tappable action.
- NEVER use raw `TextButton`, `ElevatedButton`, or `OutlinedButton`.
- Disabled state: pass `onPressed: null`. Do not manually apply opacity.
- Match `intent` to the semantic job:
  - Affirmative/save/confirm → `AppButtonIntent.primary`
  - Secondary/cancel → `AppButtonIntent.neutral`
  - Delete/irreversible → `AppButtonIntent.destructive`

---

## Dialogs

- Centered-card pattern only. Radius = `AppDialog.cardRadius` (16 px).
- Scrim = `AppDialog.scrim`. Never hand-coded.
- Horizontal inset = `AppDialog.insetHorizontal` (24 px).
- Title style = `<TypeTokens>.dialogTitle`.
- Supporting copy = `<TypeTokens>.dialogSubtitle`.
- Primary action = `AppButton(intent: AppButtonIntent.primary)`.
- Bottom sheets are a separate family — use `<ColorTokens>.sheetHandle` /
  `<ColorTokens>.sheetBorder`; do not apply dialog metrics to a sheet.

---

## New screens

1. Background: `surfacePage`. NEVER `Colors.white` or `Colors.black`.
2. Header: `<TypeTokens>.pageTitle` at `kPageHorizontalMargin`.
3. Grouped sections: `kCardHorizontalMargin` for card wrappers.
4. Section gaps: `<SpacingTokens>` ladder. No magic numbers.
5. Any CTA: `AppButton` with correct `intent`.
6. Check DOCUMENTED-EXCEPTIONS in `docs/design-system.md` before introducing
   any value not on the token ladder.

---

## When the rule doesn't cover your case

1. Check `docs/design-system.md` — the full doc has more context.
2. If still unclear, add a comment in your PR and apply the `<triage-label>`
   label on the <ISSUE_TRACKER> ticket.
3. Do NOT invent a new constant or value without recording it.
```
