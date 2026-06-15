# Hierarchy Guide — Reading Information Hierarchy off a Design

_Reference material for the `typography-scale` skill._

---

## What information hierarchy is

Information hierarchy is the visual order in which a user's eye is meant to
travel across a screen.  Primary information must be legible before secondary
information; secondary before tertiary.  Typography enforces that order through
three levers: **size**, **weight**, and **family**.

A typography scale works correctly only when each role occupies a distinct
position in that hierarchy.  Two roles that look the same in a design are
either the same role, or a design error.

---

## Step-by-step: reading hierarchy off a design

### 1. Screenshot or open the design

Work from a real screen, not from a list of tokens.  Open the Figma frame via
**figma-framer-sync** or take a representative screenshot of the screen in its
most data-rich state (a card list is better than an empty state).

### 2. List every distinct text element

Scan top to bottom and list every text element you can see.  Include:
- Card titles, section headers, page titles
- Body paragraphs, descriptions, preview text
- Timestamps, domain labels, status chips
- Tags, overlines, category badges
- Button labels, CTA text (map separately — they often share `roleDisplay`
  weight but are not informational)

### 3. Sort by visual weight

Sort your list from heaviest/largest to lightest/smallest.  Do this by eye
first, then confirm with Figma font-size values.  The sort order is your
hierarchy.

### 4. Map to the five base roles

| Hierarchy level | Characteristic | Base role |
|---|---|---|
| Primary / headline | Largest, heaviest, first thing read | `roleDisplay` |
| Sub-title / preview | Second level; often card or section header | `roleHeading` |
| Reading text | Comfortable paragraph size; longest strings | `roleBody` |
| Small info | Smallest regular text; metadata, times, labels | `roleMeta` |
| Categorical label | Small, uppercase, tracked; never sentence-case | `roleEyebrow` |

If your sorted list has more than five distinct visual levels, look for levels
that serve the same *purpose* (e.g., two sizes of metadata) — they may both
map to `roleMeta` once values are confirmed.  If they have different values,
follow the safety rule in SKILL.md before collapsing them.

### 5. Confirm family + weight match the rules

**Font-by-role rule (non-negotiable):**
- Plus Jakarta Sans → `roleDisplay`, `roleHeading` only
- Inter → `roleBody`, `roleMeta`, `roleEyebrow` only

**Weight ladder:**
- 800 → `roleDisplay`
- 700 → `roleHeading`
- 600 → `roleEyebrow`
- 500 → `roleMeta`
- 400 → `roleBody`

If a Figma element uses Plus Jakarta Sans at weight 400 for body copy, that is
a design inconsistency.  Flag it to <REVIEWER> before implementing — do not silently
switch family.

### 6. Record estimates and flag for confirmation

For every role, write down your estimated px and line-height with the tag
`[ESTIMATE — needs Figma confirm]`.  Replace estimates with confirmed values
after running **figma-framer-sync**.

---

## Common misreadings

**"This looks like a heading but it's small."**
Size and hierarchy are separate.  A small sub-section label inside a card can
still be `roleHeading` if it introduces a group of content.  Ask: what does
this text *do*, not how big is it.

**"These two things look the same but have different token names."**
They might genuinely be `roleMeta` and `roleMeta`.  Check their Figma values.
If identical, they are the same role.  If different by even 1px, do not
collapse them without a confirmed visual-change slice.

**"There's a button label — which role is that?"**
Button labels are CTAs, not informational text.  Map them to `roleDisplay`
weight and family (Plus Jakarta Sans, heavy) but track them separately.
`app_button.dart` owns button typography; the base scale does not.

**"The overline is sentence-case in this screen."**
Eyebrow labels are uppercase-and-tracked by role definition.  If a design uses
sentence-case for what appears to be a tag or badge, confirm with <REVIEWER> whether
this is intentional variation or a design oversight before creating a variant.

---

## Quick reference card

```
FAMILY        WEIGHT    ROLE          USE CASES
─────────────────────────────────────────────────────────────
Plus Jakarta  w800      roleDisplay   Entry headline, hero,
  Sans                                media caption-as-title
Plus Jakarta  w700      roleHeading   Card title, sub-section,
  Sans                                preview title
Inter         w400      roleBody      Description, body copy,
                                      text input
Inter         w500      roleMeta      Timestamp, "just now",
                                      domain label, status chip
Inter         w600      roleEyebrow   Tag, overline, eyebrow
              uppercase  (tracked)    label, category badge
```
