# How to author a LOCKED rule

A LOCKED rule is a design-system invariant that no agent may silently violate.
It is different from a guideline (follow when convenient) or a preference
(team default but overridable). LOCKED means: if you need to deviate, you must
name the deviation in DOCUMENTED-EXCEPTIONS first, with a structural reason.

---

## The five-part structure

Every LOCKED rule needs all five parts. Missing any one of them causes agents
to misread the rule — either overriding it silently or applying it too broadly.

```
### RULE — <Name> (LOCKED)

<One sentence stating what the invariant IS. Present tense, declarative.>

<Optional: a table showing exact values per surface/use-case.>

<Optional: a Dart code snippet showing the correct and incorrect pattern.>

**Rationale:** <Why this rule exists. What degrades or breaks if violated.
Be specific — vague rationale ("looks better") gives agents no signal about
when an exception is justified.>

**Exception — <Exception name>:** <Exact deviation (value + location) +
the structural reason it cannot be tokenized away.> Do not tokenize these away.
```

If there are no known exceptions yet, write:

```
**No current exceptions.** If you believe one is warranted, add it to
DOCUMENTED-EXCEPTIONS in `docs/design-system.md` before writing code.
```

---

## Worked examples

### Example 1 — Two-tier horizontal margin

```markdown
### RULE — Two-tier horizontal margin (LOCKED)

The app uses exactly two horizontal margin values for different layout tiers.

| Tier | Value | Dart constant |
|---|---|---|
| Page-level text, headers, list rows, search, entry detail | 24 px (`<SpacingTokens>.s7`) | `kPageHorizontalMargin` |
| Grouped cards (SettingsCard, Home bento row, etc.) | 18 px | `kCardHorizontalMargin` |

```dart
// Correct — page-level content
Padding(
  padding: EdgeInsets.symmetric(horizontal: kPageHorizontalMargin),
  child: Text('Entries', style: <TypeTokens>.sectionHeader),
)

// Correct — grouped card inset
Padding(
  padding: EdgeInsets.symmetric(horizontal: kCardHorizontalMargin),
  child: SettingsCard(...),
)

// Wrong — magic number
Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: ...)
```

**Rationale:** A two-step rhythm makes pages feel structured without requiring
per-screen layout decisions. A third margin value (20 px, 16 px) breaks the
rhythm and accumulates visual debt across screens. The two-step split is also
load-bearing for the Quick Capture sheet layout where the inner card and its
outer background share a predictable relationship.

**Exception — Home/QC tagline 36 px:** The Home tagline and Quick Capture body
both use `horizontal: 36` (`<SpacingTokens>.s9`). The S1→S2 morph crossfade
requires the text and its container to share that exact dimension. Tokenizing
it away would break the animation math. Do not tokenize these away.
```

---

### Example 2 — Green-by-role

```markdown
### RULE — Green-by-role (LOCKED)

The app has three greens with distinct, non-interchangeable semantic jobs.

| Role constant | Raw color | Hex | Semantic job |
|---|---|---|---|
| `<ColorTokens>.actionPrimary` | `saveGreen` | `#006D34` | Affirmative / save / success / primary CTA |
| `<ColorTokens>.actionAccent` | `accentGreen` | `#6C7B6C` | Brand accent + selected state |
| `<ColorTokens>.actionMedia` | `patina` / `seekGreen` | `#5D8D7E` | Interactive media (waveform seek, teaching links) |

```dart
// Correct — saving an entry
AppButton(
  label: 'Save',
  intent: AppButtonIntent.primary, // resolves to actionPrimary
)

// Wrong — using actionAccent for a save action
Text('Save', style: TextStyle(color: <ColorTokens>.actionAccent))
```

**Rationale:** Using the wrong green introduces visual inconsistency that is
hard to spot at code-review time but immediately visible in the app. Three
greens with locked semantics also prevents the palette from quietly expanding
to four, five, or six near-identical greens over time.

**No current exceptions.** If a design introduces a fourth green, file an ADR
before implementing.
```

---

### Example 3 — Outer radius > inner radius

```markdown
### RULE — Outer radius > inner radius (LOCKED)

The outer corner of a card must always be larger than any inner image or
preview corner it contains.

| Surface | Radius | Constant |
|---|---|---|
| Card outer corner | 12 px (`<RadiusTokens>.md`) | `AppFeedCardMetrics.radius` |
| Inner media / preview corner | 8 px (`<RadiusTokens>.sm`) | `AppFeedCardMetrics.mediaRadius` |

```dart
// Correct
ClipRRect(
  borderRadius: BorderRadius.circular(AppFeedCardMetrics.radius), // 12
  child: ClipRRect(
    borderRadius: BorderRadius.circular(AppFeedCardMetrics.mediaRadius), // 8
    child: Image(...),
  ),
)

// Wrong — equal radii; inner bleeds past outer clip visually
ClipRRect(
  borderRadius: BorderRadius.circular(12),
  child: ClipRRect(
    borderRadius: BorderRadius.circular(12), // ← equal
    child: Image(...),
  ),
)
```

**Rationale:** Concentric rounded corners with equal or inverted radii produce
a visual artifact where the inner element's corner appears to poke outside the
outer clip. The outer radius must strictly exceed the inner radius to create
the expected nested-card appearance.

**No current exceptions.** Any surface that needs different values must add an
explicit entry to DOCUMENTED-EXCEPTIONS with a structural reason.
```

---

### Example 4 — Font-by-role

```markdown
### RULE — Font-by-role (LOCKED)

Plus Jakarta Sans is for display/identity; Inter is for information.

| Font | Role | Examples |
|---|---|---|
| **Plus Jakarta Sans** | Display, titles, headings, CTAs, taglines | `pageTitle`, `cardCaption`, `dialogTitle`, `AppButton` labels |
| **Inter** | Body, labels, values, captions, timestamps, all informational text | `cardBodyPreview`, `bodyInput`, `timestamp`, `settingsRowTitle` |

**Rationale:** The two-font pairing draws a clear hierarchy between identity
(display, action) and content (information). Mixing fonts outside their roles
flattens that hierarchy and makes screens feel visually inconsistent. The rule
also prevents font proliferation — without it, individual screens quietly
introduce a third or fourth font family.

**No current exceptions.** If a new component needs a third font, file an ADR
and add it to the token-homes table.
```

---

## Common mistakes to avoid when authoring LOCKED rules

**Vague rationale:** "looks better" or "design asked for it" gives agents no
signal about when a deviation is justified. State the visual or structural
consequence of violating the rule.

**Missing values:** "use the standard margin" without the exact pixel value and
constant name causes agents to guess. Every LOCKED rule must specify the exact
value and the exact Dart constant.

**Unlisted exceptions:** If an exception exists in the code but is not listed
in the rule, agents will (correctly) flag it as a violation and "fix" it,
breaking the intentional deviation. Always record exceptions.

**Overlapping scope:** Each LOCKED rule should cover exactly one invariant.
Combining "use the right margin" and "use the right green" into one rule makes
it harder to cite in a review comment and harder for agents to check
mechanically.

**Wrong file location:** LOCKED rules live in `docs/design-system.md` (human
reference) and are translated into imperative form in
`.claude/rules/design-system.md` (agent rules). They do not live only in
comments inside Dart files — comments don't survive `/clear` or context resets.
