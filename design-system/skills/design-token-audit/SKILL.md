---
name: design-token-audit
description: Use this skill when you need to scan a codebase for hardcoded UI values — raw color hex literals, magic spacing numbers, inline shadows, bare TextStyle constructors, stock Flutter buttons — and classify each finding so a migration can follow. Run this before any token-migration pass or design-system integration to know exactly what you are migrating and why.
metadata:
  version: 1.0.0
  tags: [design-system, design-tokens, audit, refactor]
---

# design-token-audit

Scan. Classify. Hand off to migration. This skill does no writing — it produces an inventory that feeds `token-migration` (spacing/color/radii/shadows) and `typography-scale` (text styles). It is the mandatory first phase of any design-system refactor.

Sibling skills in the `design-system-engineer` toolkit: `figma-framer-sync`, `typography-scale`, `token-migration`, `ui-component-extraction`, `design-token-guardrails`, `design-system-docs`.

---

## When to run this skill

| Trigger | Signal |
|---|---|
| Starting a v-next design-system milestone | You need a baseline before any token work |
| Merging a feature branch into the design-system branch | Check for regressions introduced by the feature author |
| Reviewing a PR that touches UI files | Quick targeted audit of changed files only |
| A component ships a visual inconsistency bug | Audit that component's file to find the stray literal |
| Before any `token-migration` pass | Migration needs a classified inventory, not a raw grep log |

---

## Step 0 — scope the run

Decide full-tree vs. targeted:
- **Full audit**: run all recipes from the repo root, output to `inventory-full.md`.
- **Targeted audit** (PR or component): pass explicit paths, e.g. `lib/features/feed/`.
- **Allowlist** these in every run: `<TOKEN_DIR>/app_*.dart` (token definitions), `**/*.g.dart`, `**/*.freezed.dart`, `test/`.

---

## Step 1 — run the structural search recipes

Run all six recipe groups. Collect raw hits, then classify in Step 2. Full recipes with false-positive notes and a combined one-shot script are in `references/search-recipes.md`.

| Category | Core recipe |
|---|---|
| Colors | `rg -n "Color\(0x\|Colors\." lib/` |
| Spacing / layout | `rg -n "EdgeInsets\.\|SizedBox\(\|mainAxisSpacing:" lib/features <WIDGETS_DIR>` |
| Radii | `rg -n "BorderRadius\.circular\(\|Radius\.circular\(" lib/features <WIDGETS_DIR>` |
| Shadows | `rg -n "BoxShadow\(" lib/features <WIDGETS_DIR>` |
| Typography | `rg -n "TextStyle\(\|fontSize:" lib/features <WIDGETS_DIR>` |
| Stock buttons | `rg -n "ElevatedButton\(\|OutlinedButton\(\|TextButton\(\|FilledButton\(" lib/` |

---

## Step 2 — classify every hit into four buckets

For each file:line hit, apply this decision tree. The bucket drives what happens next.

```
Is the value byte-identical to an existing token
(<ColorTokens>.*, <SpacingTokens>.s1–s9, <RadiusTokens>.*, <ShadowTokens>.*, <TypeTokens>.*)?
  └─ YES → REPLACE   highest-value find; swap in the token name, zero visual delta
  └─ NO ↓

Is this the exact design-spec value for THIS component
(not a global scale step, but an intentional component-specific dimension)?
  └─ YES → METRIC    name it in a component-metric class (EntryCardMetrics, etc.)
  └─ NO ↓

Is this a documented, intentional deviation from the token scale
(e.g., the 36px home/QC transition, the 74px nav-bar tap target)?
  └─ YES → EXCEPTION keep the literal; add a named constant + // --<TOKEN_PREFIX>-exception: <reason>
  └─ NO ↓

Default → DEFER      value-change disguised as a swap; schedule into a visual slice
```

### Bucket definitions

| Bucket | Meaning | Next step |
|---|---|---|
| **REPLACE** | Byte-identical duplicate of an existing token | Swap in `token-migration`; zero design risk |
| **METRIC** | Component-specific exact value, not on global scale | Name in a `*Metrics` class; feed `ui-component-extraction` |
| **EXCEPTION** | Intentional deviation, already reviewed | Keep + `// --<TOKEN_PREFIX>-exception: <reason>`; register in `design-token-guardrails` |
| **DEFER** | Needs design sign-off before migrating | File a ticket; move to a visual review slice |

**REPLACE is the primary deliverable.** Finding that `Color(0x0D000000)` appears inline in four feed card files — and `<ColorTokens>.shadowSubtle` is byte-identical — means four files collapse to one token reference with zero visual change.

---

## Step 3 — produce the inventory

Use `templates/inventory-template.md`. Group rows by surface (screen or component), one table per surface.

Required columns: `file:line | observed value | bucket | proposed token / action`

```
lib/features/feed/text_card.dart:42   | Color(0x0D000000)             | REPLACE   | <ColorTokens>.shadowSubtle
lib/features/feed/text_card.dart:58   | EdgeInsets.all(16)            | REPLACE   | EdgeInsets.all(<SpacingTokens>.s4)
lib/features/feed/audio_card.dart:91  | BorderRadius.circular(8)      | REPLACE   | <RadiusTokens>.sm
lib/features/feed/link_card.dart:33   | fontSize: 11                  | METRIC    | LinkCardMetrics.domainFontSize
<WIDGETS_DIR>/tag_chip.dart:17     | EdgeInsets.fromLTRB(14,12,14,10) | METRIC | EntryCardMetrics.linkBodyPadding
lib/features/home/capture_fab.dart:5  | BorderRadius.circular(36)     | EXCEPTION | 36px home/QC transition
```

Hand the completed inventory to `token-migration` for REPLACE rows, `typography-scale` for typography rows.

---

## Worked example — what a real audit finds

These five findings came from auditing the four feed cards (text / audio / photo / link) before the `AppFeedCardMetrics` consolidation.

**Finding 1 — shadow duplication (REPLACE × 4)**
`BoxShadow(color: Color(0x0D000000), blurRadius: 2, offset: Offset(0,1))` appeared byte-for-byte in all four card files. `<ShadowTokens>.feedCard` wraps this value exactly. All four collapsed to `boxShadow: <ShadowTokens>.feedCard` — zero visual change, one future-change point.

**Finding 2 — three different card paddings (DEFER → METRIC)**
`text_card` had `EdgeInsets.all(16)`, `audio_card` had `EdgeInsets.symmetric(horizontal:16, vertical:14)`, `photo_card` had `EdgeInsets.fromLTRB(16,12,16,14)`. None matched the canonical design value. Design confirmed `EdgeInsets.all(<SpacingTokens>.s4)`; all three became `AppFeedCardMetrics.padding` in a visual-review slice.

**Finding 3 — TextStyle byte-identical to an existing token (REPLACE)**
`TextStyle(fontFamily: 'Inter', fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFF636E72))` in `link_card.dart` matched `<TypeTokens>.captionMeta` exactly. Single-line replacement.

**Finding 4 — "small grey meta" role split across near-identical styles (DEFER)**
Four feed cards had slightly different secondary-caption TextStyles: same fontFamily and weight, but fontSize 11–13 and color alternating between `0xFF636E72` and `0xFF6B7280`. Could not be collapsed without design sign-off. Fed into `typography-scale` in the next visual slice.

**Finding 5 — outer-radius equals inner-radius (EXCEPTION → fix)**
`LinkCard` outer container: `BorderRadius.circular(12)` (`<RadiusTokens>.md` — correct). Inner link-preview sub-card: also `BorderRadius.circular(12)`. Nested containers must satisfy outer > inner; the sub-card radius should be `<RadiusTokens>.sm` (8). Corrected after visual review; violation type registered in `design-token-guardrails`.

---

## Output hand-off

| Bucket | Hand to |
|---|---|
| REPLACE (color, spacing, radii, shadows) | `token-migration` |
| REPLACE or METRIC (typography) | `typography-scale` |
| METRIC (component geometry) | `ui-component-extraction` |
| EXCEPTION | `design-token-guardrails` (pre-allowlist before lint gate activates) |
| DEFER | <ISSUE_TRACKER> ticket; visual slice planning |

The inventory is the single source of truth for what `token-migration` will touch. Do not begin migration without it.

---

## Supporting files

- `references/search-recipes.md` — full ripgrep recipes, false-positive notes, allowlist patterns, and a combined one-shot script
- `templates/inventory-template.md` — copy-paste table format for the inventory
- `checklists/audit-checklist.md` — pre- and post-audit checklist
