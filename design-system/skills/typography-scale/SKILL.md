---
name: typography-scale
description: >
  Use this skill when you need to replace a sprawl of bespoke per-use-case
  text tokens with a small, flat base scale keyed by information hierarchy —
  and then map each component's fields to a role in that scale. Invoke it
  before touching any type token so you define the scale correctly once and
  adopt it safely without silently resizing text.
metadata:
  version: 1.0.0
  tags: [design-system, typography, design-tokens, refactor]
equipped_by: design-system-engineer
related_skills:
  - design-token-audit      # produces the token inventory this skill consumes
  - token-migration         # executes the actual swap once the map is approved
  - design-system-docs      # records the finalised scale as canonical reference
  - figma-framer-sync       # source of exact px / line-height values per role
---

# typography-scale

## Why this skill exists

Every design system eventually accumulates one token per use-case:
`timestampText`, `justNowCaption`, `linkDomainLabel`, `cardBodyPreview`,
`overlineTag` … and so on. The tokens diverge slowly, their values drift,
and no one can answer "what does a timestamp look like?" without grepping
for every callsite.

The fix is a two-layer model:

1. **Base scale** — a small flat set of roles keyed by *information hierarchy*,
   not by component.  Each role has exactly one font family, weight, size, and
   line-height.
2. **Field→role mapping** — each component declares which base role each of its
   fields uses.  No bespoke tokens; a component either uses `roleBody` or it
   doesn't.

Result: five decisions instead of forty, and a single place to tune each
hierarchy level across every screen at once.

---

## The five base roles

| Role | Family | Weight | Typical size | Purpose |
|---|---|---|---|---|
| `roleDisplay` | Plus Jakarta Sans | 800 | largest on screen | Primary titles, entry headlines, hero text, media captions that act as titles |
| `roleHeading` | Plus Jakarta Sans | 700 | one step below display | Sub-card titles, section headers, preview titles, card-level labels |
| `roleBody` | Inter | 400 | reading size | Description text, body copy, text input content, multi-line secondary content |
| `roleMeta` | Inter | 500 | small | Timestamps, relative times ("just now"), domain labels, status chips, numeric metadata |
| `roleEyebrow` | Inter | 600 | small, uppercase, tracked | Tags, eyebrow labels, overlines, category badges |

Exact px and line-height values come from the design source via
**figma-framer-sync**. Until confirmed, document estimates and mark them
`[ESTIMATE — needs Figma confirm]`.

Weight ladder available: 800 / 700 / 600 / 500 / 400.
- Plus Jakarta Sans: display (800) and heading (700) only.
- Inter: eyebrow (600), meta (500), body (400).

---

## Deriving role sizes from a design

Use one of two methods:

**Method A — Figma source (preferred).** Run **figma-framer-sync** against
the relevant Figma node.  Extract `fontSize`, `fontWeight`, `lineHeight`,
`letterSpacing` for each text element.  Group by visual hierarchy level.
Assign each group to the closest base role.

**Method B — Reference screenshot.** Open a representative screen.
Rank every distinct text element from visually largest/heaviest to
smallest/lightest.  That rank order is your hierarchy.  Map rank 1 →
`roleDisplay`, ranks 2–3 → `roleHeading`, the reading band → `roleBody`,
small informational → `roleMeta`, small all-caps → `roleEyebrow`.
Document your px estimates and flag them for Figma confirmation.

In both cases: if two existing tokens that look the same in screenshots
have *different* values in code, do **not** silently unify them.  See the
safety rule below.

---

## The migration map technique

Run **design-token-audit** first.  It produces a full inventory of every
existing type token with its value.  Then build the migration map:

| Old token | Collapses into |
|---|---|
| `timestamp`, `justNow`, `linkDomain`, `detailMetaLabel` | `roleMeta` |
| `cardCaption` | `roleHeading` |
| `entryBodyDetail`, `captionMediaDetail` | `roleDisplay` |
| `cardBodyPreview`, `bodyInput` | `roleBody` |
| `overline`, `tagDisplay`, `tagEdit` | `roleEyebrow` |

Fill this map using the template in `templates/type-scale-template.md`.

> **CRITICAL safety rule:**
> Never alias two tokens with *different values* onto one base role in a
> no-op pass.  If `timestamp` is 12/400 and `linkDomain` is 13/400, mapping
> both to `roleMeta = 12/400` silently resizes `linkDomain` callsites.
> That is a *visual change*, not a refactor.
>
> Two paths forward:
> - **Additive path (zero visual change):** Define all five base roles as new
>   constants alongside existing tokens.  Ship that.  In a later slice, each
>   component opts in by swapping its per-use-case reference to the base role.
>   Each opt-in is independently reviewable with a screenshot diff.
> - **Consolidating path (intentional visual change):** Hand off to
>   **token-migration** with an explicit list of the tokens whose values will
>   change, screenshots before and after, and sign-off from <REVIEWER> before merge.
>
> Never combine both paths in one PR.

---

## Defining the base scale in code

Add the five roles to `<TOKEN_DIR>/app_typography.dart` inside
`<TypeTokens>` as top-level static `TextStyle` constants.  Keep all
existing per-use-case tokens in place — this is additive.

```dart
// <TOKEN_DIR>/app_typography.dart  (additive — existing tokens unchanged)

class <TypeTokens> {
  // ── Base scale ──────────────────────────────────────────────────────────
  static const TextStyle roleDisplay = TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontWeight: FontWeight.w800,
    fontSize: 22,        // [ESTIMATE — confirm via figma-framer-sync]
    height: 1.2,
  );

  static const TextStyle roleHeading = TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontWeight: FontWeight.w700,
    fontSize: 17,        // [ESTIMATE]
    height: 1.3,
  );

  static const TextStyle roleBody = TextStyle(
    fontFamily: 'Inter',
    fontWeight: FontWeight.w400,
    fontSize: 15,        // [ESTIMATE]
    height: 1.5,
  );

  static const TextStyle roleMeta = TextStyle(
    fontFamily: 'Inter',
    fontWeight: FontWeight.w500,
    fontSize: 12,        // [ESTIMATE]
    height: 1.4,
  );

  static const TextStyle roleEyebrow = TextStyle(
    fontFamily: 'Inter',
    fontWeight: FontWeight.w600,
    fontSize: 11,        // [ESTIMATE]
    height: 1.4,
    letterSpacing: 0.8,
  );

  // ── Existing per-use-case tokens (unchanged) ─────────────────────────
  // ... keep everything that was here before ...
}
```

Do not remove any existing constant until every callsite has been migrated
and screenshot-diffed.

---

## How a component maps fields to roles

Each component widget declares its field→role mapping as a brief comment
block at the top, then uses `<TypeTokens>.roleX` directly — no local
`TextStyle` variable.

```dart
// EntryCard — field→role mapping
//   eyebrow label  → <TypeTokens>.roleEyebrow
//   relative time  → <TypeTokens>.roleMeta
//   media title    → <TypeTokens>.roleHeading
//   entry headline → <TypeTokens>.roleDisplay
//   body preview   → <TypeTokens>.roleBody

class EntryCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(entry.tag,       style: <TypeTokens>.roleEyebrow),
        Text(entry.timestamp, style: <TypeTokens>.roleMeta),
        Text(entry.mediaTitle,style: <TypeTokens>.roleHeading),
        Text(entry.headline,  style: <TypeTokens>.roleDisplay),
        Text(entry.preview,   style: <TypeTokens>.roleBody),
      ],
    );
  }
}
```

If a component needs a colour or opacity override, use `.copyWith(color: …)`
on the base role — never redeclare font, weight, or size inline.

---

## Handoff sequence

1. **design-token-audit** → full token inventory with values.
2. **typography-scale** (this skill) → base scale defined additively; migration
   map drafted and reviewed.
3. **figma-framer-sync** → exact px/line-height confirmed for each role.
4. Update `app_typography.dart` base roles with confirmed values.
5. **token-migration** → component-by-component field→role swap, one PR per
   component, screenshot diff required.
6. **design-system-docs** → records the final scale as canonical reference.

---

## Checklist

See `checklists/typography-checklist.md`.
