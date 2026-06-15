# Design System

Canonical reference for spacing, color, typography, and component tokens.
All values mirror the <PROJECT> `--<TOKEN_PREFIX>-*` design tokens authored in the Framer
"First Minds" project. The full token contract is embedded in that project's
exported SVG — fetch via the Framer MCP `getNodeXml` and grep the `style=`
blob for `--<TOKEN_PREFIX>-`.

---

## Token homes

Every token domain is owned by exactly one file. Never declare a constant
outside its owner file.

| Domain | File |
|---|---|
| Spacing ladder, radii, shadow presets, dialog metrics, page/card margins | `<TOKEN_DIR>/app_spacing.dart` |
| Color primitives + semantic role aliases + opacity constants | `<TOKEN_DIR>/app_colors.dart` |
| Text styles, weight ladder, flat base roles | `<TOKEN_DIR>/app_typography.dart` |
| Standard action button | `<WIDGETS_DIR>/app_button.dart` |
| <!-- Add additional domains here → | `<TOKEN_DIR>/<file>.dart` |

---

## Spacing

`<SpacingTokens>.s1`–`s9` are the only gap values that should appear in layout
code. They map to the `--<TOKEN_PREFIX>-s-*` token ladder:

| Token | Value | Design token |
|---|---|---|
| `<SpacingTokens>.s1` | 4 px | `--<TOKEN_PREFIX>-s-1` |
| `<SpacingTokens>.s2` | 8 px | `--<TOKEN_PREFIX>-s-2` |
| `<SpacingTokens>.s3` | 12 px | `--<TOKEN_PREFIX>-s-3` |
| `<SpacingTokens>.s4` | 16 px | `--<TOKEN_PREFIX>-s-4` |
| `<SpacingTokens>.s5` | 20 px | `--<TOKEN_PREFIX>-s-5` |
| `<SpacingTokens>.s6` | 23 px | `--<TOKEN_PREFIX>-s-6` |
| `<SpacingTokens>.s7` | 24 px | `--<TOKEN_PREFIX>-s-7` |
| `<SpacingTokens>.s8` | 28 px | `--<TOKEN_PREFIX>-s-8` |
| `<SpacingTokens>.s9` | 36 px | `--<TOKEN_PREFIX>-s-9` |

Never use magic-number literals for gaps — pick the nearest step and file a
note if you need an in-between value.

---

## RULE — Two-tier horizontal margin (LOCKED)

The app uses exactly two horizontal margin values for different layout tiers.

| Tier | Value | Dart constant |
|---|---|---|
| Page-level text, headers, list rows, search, entry detail | 24 px (`<SpacingTokens>.s7`) | `kPageHorizontalMargin` |
| Grouped cards (SettingsCard, bento rows, etc.) | 18 px | `kCardHorizontalMargin` |

```dart
// Page-level content
Padding(
  padding: EdgeInsets.symmetric(horizontal: kPageHorizontalMargin),
  child: Text('Entries', style: <TypeTokens>.sectionHeader),
)

// Grouped card inset
Padding(
  padding: EdgeInsets.symmetric(horizontal: kCardHorizontalMargin),
  child: SettingsCard(...),
)
```

**Rationale:** A two-step rhythm makes pages feel structured without forcing
per-screen layout decisions. A third value (20 px, 16 px) breaks the rhythm
and accumulates visual debt across screens.

<!-- Paste any exceptions from DOCUMENTED-EXCEPTIONS here too. -->

---

## Radii

```dart
class <RadiusTokens> {
  static const double xs   = 4;   // tag display chips
  static const double sm   = 8;   // cells, inputs, small pills
  static const double md   = 12;  // grouped cards, buttons
  static const double lg   = 16;  // dialogs, large pills
  static const double xl   = 24;
  static const double full = 999; // pills, toggles
}
```

Quick lookup: cards → `md` (12), dialogs → `lg` (16), inputs/small pills →
`sm` (8), tag chips → `xs` (4).

---

## RULE — Outer radius > inner radius (LOCKED)

The outer corner of a card must always be larger than any inner image or
preview corner it contains. Equal or inverted radii look wrong — the inner
element bleeds past the outer clip visually.

| Surface | Radius | Constant |
|---|---|---|
| Card outer corner | 12 px (`<RadiusTokens>.md`) | `AppFeedCardMetrics.radius` |
| Inner media/preview corner | 8 px (`<RadiusTokens>.sm`) | `AppFeedCardMetrics.mediaRadius` |

**Rationale:** Concentric rounded corners require the inner radius to be
strictly smaller than the outer. Visual correctness degrades the moment they
are equal.

---

## `AppFeedCardMetrics`

Unified layout metric token for entry feed and list cards. Lives in
`<TOKEN_DIR>/app_spacing.dart`.

| Token | Value | Purpose |
|---|---|---|
| `radius` | 12 px (`<RadiusTokens>.md`) | Card outer corner radius |
| `mediaRadius` | 8 px (`<RadiusTokens>.sm`) | Inner image/preview corner radius |
| `padding` | 16 px | Internal card padding |
| `sectionGap` | 10 px | Gap between major content sections |
| `captionGap` | 6 px | Gap between caption and supporting text |
| `borderWidth` | 1 px | Card border stroke |

---

## Shadows

```dart
// Card / bento surfaces — 0 px 20 px 50 px black @ 4 %
decoration: BoxDecoration(boxShadow: <ShadowTokens>.card)

// Context menus / popovers — 0 px 4 px 12 px black @ 10 %
decoration: BoxDecoration(boxShadow: <ShadowTokens>.menu)

// Feed-card drop shadow — 0 px 1 px 2 px black @ 5 %
decoration: BoxDecoration(boxShadow: <ShadowTokens>.feedCard)
```

---

## Colors

### RULE — Green-by-role (LOCKED)

The app has three greens with distinct, non-interchangeable jobs.

| Role constant | Raw color | Hex | Job |
|---|---|---|---|
| `<ColorTokens>.actionPrimary` | `saveGreen` | `#006D34` | Affirmative / save / success / primary CTA |
| `<ColorTokens>.actionAccent` | `accentGreen` | `#6C7B6C` | Brand accent + selected state |
| `<ColorTokens>.actionMedia` | `patina` / `seekGreen` | `#5D8D7E` | Interactive media (waveform seek, teaching links) |

**Rationale:** Using the wrong green introduces visual inconsistency that is
hard to spot at code-review time but immediately visible in the app. Identify
the semantic job first, then pick the constant.

### Semantic text roles

| Role | Raw token | Notes |
|---|---|---|
| `textPrimary` | `#1A1C1C` | Primary labels, headings |
| `textBody` | `#3C4A3D` | Card body, sheet headers |
| `textSecondary` | `#636E72` | Supporting copy, subtitles |
| `textHint` | `rgba(187,203,186, 0.5)` | Placeholder text |
| `textDisabled` | `#B0B0B0` | Disabled interactive text |
| `textOnAccent` | `#FFFFFF` | Text on filled/selected chips |

### Semantic surface roles

| Role | Raw token | Notes |
|---|---|---|
| `surfacePage` | `background` `#F9F9F9` | Screen background |
| `surfaceCard` | `cardBg` `#FFFFFF` | Card backgrounds |
| `surfaceRaised` | `bentoContainer` `#F3F3F3` | Bento / elevated surfaces |

### Semantic border roles

| Role | Raw token | Notes |
|---|---|---|
| `borderDivider` | `divider` `#EFEFEF` | Hairline separators |
| `borderCard` | `detailCardBorder` `#EFEFEF` | Detail card border (rest) |
| `borderActive` | `detailCardBorderActive` `#D6D6D6` | Detail card border (focused) |

### Semantic feedback roles

| Role | Raw token | Notes |
|---|---|---|
| `feedbackError` | `error` `#FF3B30` | Destructive actions, error states |
| `feedbackSuccess` | `saveGreen` `#006D34` | Confirmation / success |
| `feedbackRecording` | `recordingRed` `#FF3B30` | Recording indicator |

### Semantic aliases (v1.3+)

Prefer these at call sites where the primitive name is ambiguous:

| Alias | Maps to | When to use |
|---|---|---|
| `textBodyInput` | `textPrimary` | Body copy and text-input fields |
| `textOnDark` | `textOnAccent` | Text on any dark or filled surface |
| `iconOnAccent` | `textOnAccent` | Icons on an accent/filled surface |
| `destructive` | `feedbackError` | Destructive actions or error-state text |

---

## Opacity — `AppOpacity`

Use named constants instead of bare `0.xx` literals. Lives in
`<TOKEN_DIR>/app_colors.dart`.

| Token | Value | When to use |
|---|---|---|
| `AppOpacity.disabled` | 0.35 | Disabled interactive elements |
| `AppOpacity.muted` | 0.45 | Muted / secondary emphasis |
| `AppOpacity.subtle` | 0.20 | Subtle tint or ghost elements |
| `AppOpacity.pressedOverlay` | 0.08 | Pressed ripple / ink overlay |
| `AppOpacity.hoveredOverlay` | 0.04 | Hovered overlay |
| `AppOpacity.captureScrim` | 0.35 | Capture-screen scrim |
| `AppOpacity.entryScrim` | 0.24 | Entry-detail media overlay scrim |

---

## Typography

### RULE — Font-by-role (LOCKED)

| Font | Role |
|---|---|
| **Plus Jakarta Sans** | Titles, headings, primary CTAs, taglines, display labels |
| **Inter** | All informational text — body, labels, values, captions, timestamps |

Weight ladder: 800 hero · 700 title · 600 label/button/eyebrow · 500 row/meta · 400 body.

**Rationale:** Two-font pairing draws a clear hierarchy between identity
(display, action) and content (information). Mixing fonts outside their roles
flattens that hierarchy and makes screens feel inconsistent.

### Flat base-role layer (v1.3)

Keyed by information hierarchy. Component fields declare which base role they
map to rather than owning one bespoke token per use-case.

| Base role | Font | Size | Weight | Color | Use |
|---|---|---|---|---|---|
| `roleDisplay` | Plus Jakarta Sans | 22 | 700 | `textPrimary` | Entry primary / title |
| `roleHeading` | Plus Jakarta Sans | 16 | 600 | `textPrimary` | Sub-card / preview title |
| `roleBody` | Inter | 16 | 400 | `textBody` | Description / secondary body |
| `roleMeta` | Inter | 13 | 500 | `textSecondary` | Timestamp, domain, status |
| `roleEyebrow` | Inter | 11 | 600 (uppercase, tracking 0.8) | `textSecondary` | Tags, eyebrow labels |

### Key named tokens (component-specific)

| Token | Font | Size | Weight | Color |
|---|---|---|---|---|
| `taglineMain` | Plus Jakarta Sans | 36 | 800 | `textPrimary` |
| `pageTitle` | Plus Jakarta Sans | 22 | 700 | `textPrimary` |
| `sectionHeader` | Plus Jakarta Sans | 20 | 700 | `textMutedDark` |
| `cardCaption` | Plus Jakarta Sans | 16 | 600 | `textPrimary` |
| `cardBodyPreview` | Inter | 14 | 400 | `textBody` |
| `entryBodyDetail` | Plus Jakarta Sans | 20 | 600 | `textPrimary` |
| `bodyInput` | Inter | 16 | 400 | black |
| `settingsTitle` | Plus Jakarta Sans | 22 | 700 | `textPrimary` |
| `settingsRowTitle` | Inter | 15 | 500 | `textPrimary` |
| `timestamp` | Inter | 10 | 500 | `textBody` |
| `overline` | Inter SemiBold | 10 | 600 (uppercase, tracking 0.8) | — |

### Dialog typography tokens

| Token | Spec | Use |
|---|---|---|
| `dialogTitle` | Plus Jakarta Sans Bold 24 px, tracking −0.6 | Dialog heading |
| `dialogTitleAccent` | Same + `accentGreen` | Highlighted span in title |
| `dialogSubtitle` | Inter Regular 16 px, `textSecondary` | Supporting copy under title |
| `dialogButton` | Plus Jakarta Sans SemiBold 16 px, `textBody` | Cancel / secondary action |
| `dialogButtonPrimary` | Plus Jakarta Sans SemiBold 16 px, `saveGreen` | Confirm / primary action |
| `dialogButtonDisabled` | Plus Jakarta Sans SemiBold 16 px, `saveButtonDisabled` | Disabled primary |

---

## Dialogs

All dialogs share these metrics (all from `AppDialog` constants,
`<TOKEN_DIR>/app_spacing.dart`):

| Token | Value |
|---|---|
| `AppDialog.cardRadius` | 16 px (`<RadiusTokens>.lg`) |
| `AppDialog.scrim` | `<ColorTokens>.scrim` — rgba(26,28,28, 0.20) |
| `AppDialog.insetHorizontal` | 24 px (`<SpacingTokens>.s7`) |
| `AppDialog.contentPadding` | `EdgeInsets.fromLTRB(24, 24, 24, 20)` |

**Adding a dialog — checklist:**
1. Centered-card pattern, radius = `AppDialog.cardRadius`.
2. Scrim = `AppDialog.scrim`. Never hand-coded rgba.
3. Title → `dialogTitle` style.
4. Supporting copy → `dialogSubtitle` style.
5. Horizontal inset → `AppDialog.insetHorizontal`.
6. Primary action → `AppButton(intent: AppButtonIntent.primary)`.
7. Canonical reference implementation: `lib/features/capture/link/link_capture_sheet.dart`.

**Bottom sheets are a separate component family.** They use sheet handle /
border tokens (`<ColorTokens>.sheetHandle`, `<ColorTokens>.sheetBorder`) and are not
centered-card dialogs.

---

## Buttons — `AppButton`

The standard action button. Use it for all tappable actions instead of
hand-styling `TextButton` or `OutlinedButton`.

```dart
AppButton(
  label: 'Save',
  onPressed: _onSave,          // null → disabled state
  intent: AppButtonIntent.primary,
  size: AppButtonSize.md,
  icon: Icons.check,           // optional leading icon
  iconTrailing: false,         // true → trailing icon
)
```

**Adding a button — checklist:**
1. Always use `AppButton`, never raw `TextButton` / `ElevatedButton`.
2. Match `intent` to the semantic job (primary/neutral/destructive).
3. Pass `onPressed: null` for disabled state — do not manually apply opacity.
4. Use `AppButtonSize.md` unless the context specifically calls for `sm` or `lg`.

### Intent reference

| `intent` | Ink color | When to use |
|---|---|---|
| `neutral` (default) | `textBody` | Secondary / cancel actions |
| `primary` | `actionPrimary` (saveGreen) | Affirmative / save / confirm |
| `destructive` | `feedbackError` | Delete / irreversible actions |

---

## Adding a new screen

1. Background: `surfacePage` (`#F9F9F9`). Never `Colors.white`.
2. Page header: `<TypeTokens>.pageTitle` at `kPageHorizontalMargin` (24 px).
3. Grouped sections: `kCardHorizontalMargin` (18 px) for card wrappers.
4. Gaps between sections: `<SpacingTokens>` ladder only — no magic numbers.
5. Any action CTA: `AppButton` with the correct `intent`.
6. Check DOCUMENTED-EXCEPTIONS before introducing any value outside the ladder.

---

## DOCUMENTED-EXCEPTIONS

Intentional deviations from LOCKED rules. Named here at the token layer, not
hidden in widget code.

| Exception | Violates rule | Value | Structural reason |
|---|---|---|---|
| Home/QC tagline horizontal padding | Two-tier horizontal margin | 36 px (`<SpacingTokens>.s9`) | S1→S2 morph crossfade ties the text and its container to this dimension. Tokenizing it would break animation math. |
| <!-- Add new exceptions here → | … | … | … |

---

<!-- ADR LINKS (update when new ADRs are added) -->
<!-- - [ADR-0001 — Flat typography base-role layer](adr/0001-flat-typography-base-roles.md) -->
<!-- - [ADR-0002 — AppFeedCardMetrics unification](adr/0002-feed-card-metrics.md) -->
