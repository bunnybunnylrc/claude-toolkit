---
name: figma-framer-sync
description: >
  Use this skill when you need to read the Figma and Framer design sources,
  extract exact token values from the `--<TOKEN_PREFIX>-*` contract, and reconcile them
  against the Flutter code token layer in `<TOKEN_DIR>/` — so that no
  spacing, color, radius, or shadow value is hardcoded when it could be read
  directly from the authoritative design source.
metadata:
  version: 1.0.0
  tags: [design-system, design-tokens, figma, framer, mcp]
equipped_by: design-system-engineer
related_skills:
  - design-token-audit      # consumes the reconciliation table this skill produces
  - typography-scale        # receives exact px / line-height values per role
  - token-migration         # executes code updates once drifts are approved
  - design-system-docs      # records provenance of every reconciled value
---

# figma-framer-sync

## Why this skill exists

The <PROJECT> design token contract (`--<TOKEN_PREFIX>-*`) lives in two authoritative sources:
the Framer "First Minds" project (exported SVG/XML, readable via `getNodeXml`)
and the Figma desktop file (variable definitions, readable via `get_variable_defs`).
The code layer in `<TOKEN_DIR>/` should mirror those sources exactly — but
drift accumulates silently whenever a token is typed from memory instead of
read from the source. This skill closes that loop: probe the MCP servers, pull
the ground-truth values, diff them against the Dart files, and produce a
reconciliation table that downstream skills can act on.

Canonical design doc: `docs/design-system.md`.

---

## Token families and their code homes

| `--<TOKEN_PREFIX>-*` family | Code location | Dart class / constants |
|---|---|---|
| `--<TOKEN_PREFIX>-s-1` … `--<TOKEN_PREFIX>-s-9` | `<TOKEN_DIR>/app_spacing.dart` | `<SpacingTokens>.s1`–`s9` |
| `--<TOKEN_PREFIX>-r-xs` … `--<TOKEN_PREFIX>-r-full` | `<TOKEN_DIR>/app_spacing.dart` | `<RadiusTokens>.xs`–`full` |
| `--<TOKEN_PREFIX>-shadow-card`, `--<TOKEN_PREFIX>-shadow-menu`, `--<TOKEN_PREFIX>-shadow-feed-card` | `<TOKEN_DIR>/app_spacing.dart` | `<ShadowTokens>.card`, `.menu`, `.feedCard` |
| `--<TOKEN_PREFIX>-scrim` | `<TOKEN_DIR>/app_colors.dart` | `<ColorTokens>.scrim` |
| `--<TOKEN_PREFIX>-btn-height`, `--<TOKEN_PREFIX>-btn-radius`, `--<TOKEN_PREFIX>-btn-label-size` | `<WIDGETS_DIR>/app_button.dart` | button metrics |
| Color variables (role names) | `<TOKEN_DIR>/app_colors.dart` | `<ColorTokens>.*` semantic roles |

---

## Step-by-step procedure

### Step 1 — Probe MCP availability

Before pulling anything, verify both servers respond.

**Figma desktop MCP** (no token needed, server at `http://<FIGMA_MCP_HOST>`):
```bash
curl -s --max-time 3 http://<FIGMA_MCP_HOST>/health || echo "FIGMA MCP OFFLINE"
```
If the health endpoint is absent, try any valid tool call; a JSON response
(even an error body) confirms the server is up.

**Framer MCP**: attempt `getProjectXml` with no arguments. A non-empty XML body
confirms it is live.

If **neither** MCP responds → fall back to `docs/design-system.md` (see
"Offline fallback" below). Do not invent or estimate token values.

---

### Step 2 — Pull Figma variable definitions

Use `get_variable_defs` to retrieve all design variables. This returns the
canonical `--<TOKEN_PREFIX>-*` values as defined in the Figma token set, including
primitive values (px numbers, hex colors, opacity floats).

Do **not** use `get_design_context` — it is known-broken in this setup and
returns incomplete or malformed output. Use `get_variable_defs` for token
values, `get_metadata` for file/frame information, and `get_screenshot` for
visual reference only.

Parse the returned JSON:
- Spacing variables: keys matching `/^--<TOKEN_PREFIX>-s-/`
- Radius variables: keys matching `/^--<TOKEN_PREFIX>-r-/`
- Shadow variables: keys matching `/^--<TOKEN_PREFIX>-shadow-/`
- Color variables: everything else under the `--<TOKEN_PREFIX>-` namespace

---

### Step 3 — Pull Framer XML and extract `--<TOKEN_PREFIX>-*`

Use `getProjectXml` (or `getNodeXml` for a specific frame, or
`getSelectedNodesXml` for the active selection) to retrieve the exported SVG/XML
from the Framer "First Minds" project.

The full token contract is embedded in `style=` attributes. Extract it:
```bash
# From saved XML output:
grep -oE '--<TOKEN_PREFIX>-[a-z0-9-]+:\s*[^;\"]+' framer-export.xml | sort -u
```

This produces lines like:
```
--<TOKEN_PREFIX>-btn-height: 48px
--<TOKEN_PREFIX>-btn-radius: 12px
--<TOKEN_PREFIX>-r-md: 12px
--<TOKEN_PREFIX>-s-4: 16px
```

Also check `manageColorStyle` and `manageTextStyle` for any named styles that
augment the raw variable export. `searchFonts` is useful for confirming the
exact font family name used in a text style before diffing against
`<TypeTokens>`.

---

### Step 4 — Read the code token layer

For each family, read the relevant Dart file directly:

```dart
// <TOKEN_DIR>/app_spacing.dart
class <SpacingTokens> {
  static const double s1 = 4;
  static const double s2 = 8;
  // …
}
```

Extract the literal values. You are looking for any mismatch against what the
design sources returned in Steps 2–3.

---

### Step 5 — Produce the reconciliation table

Populate the template at `templates/token-reconciliation.md`. For each token:

| Column | Meaning |
|---|---|
| `token` | The `--<TOKEN_PREFIX>-*` variable name (design-source canonical name) |
| `source_value` | Value from Figma/Framer (ground truth) |
| `code_value` | Literal value in the Dart constant |
| `code_symbol` | The Dart symbol (`<SpacingTokens>.s4`, `<RadiusTokens>.md`, …) |
| `action` | `match` / `update-code` / `flag-drift` |

**Reconciliation rules:**
- The **design source wins** on exact px / hex values.
- The **code layer wins** on naming, structure, and semantic roles (never rename
  `actionPrimary` to match a Framer layer name).
- `match` — values agree, no action needed.
- `update-code` — design source has a different value; update the Dart constant
  and note the delta.
- `flag-drift` — values differ but the reason is unclear (e.g. intentional
  exception documented in `docs/design-system.md`); surface for human review.
  Do **not** silently resolve these.

Known intentional exceptions to preserve:
- `kPageHorizontalMargin = 24` and `kCardHorizontalMargin = 18` — two-tier
  margin rule, locked.
- Home tagline / Quick Capture `horizontal: 36` — S1→S2 morph crossfade
  requirement; do not tokenize away.

---

### Step 6 — Report drifts

After producing the table, output a summary:
```
Tokens checked:   N
Matches:          N
Update-code:      N  (list each)
Flag-drift:       N  (list each, reason unknown)
```

Hand the complete table to `design-token-audit` and `typography-scale` as their
primary input. Flag any `flag-drift` rows as `<triage-label>` in <ISSUE_TRACKER> before
updating any code.

---

## Offline fallback

If both MCP servers are unavailable, state this explicitly:

> "Neither the Figma desktop MCP (<FIGMA_MCP_HOST>) nor the Framer MCP responded.
> Falling back to `docs/design-system.md` for token values. These values were
> last verified at the time that document was written and may not reflect the
> latest design intent."

Then use the table in `docs/design-system.md` as the source column. Mark every
row action as `needs-reverification` and do not mark any `update-code` without
a live source read.

---

## Example reconciliation (spacing family)

```
token         source_value  code_value  code_symbol      action
--<TOKEN_PREFIX>-s-1      4px           4.0         <SpacingTokens>.s1    match
--<TOKEN_PREFIX>-s-2      8px           8.0         <SpacingTokens>.s2    match
--<TOKEN_PREFIX>-s-6      23px          23.0        <SpacingTokens>.s6    match
--<TOKEN_PREFIX>-s-7      24px          24.0        <SpacingTokens>.s7    match
--<TOKEN_PREFIX>-btn-height  48px       44.0        kButtonHeight     update-code
```

---

## Feeding downstream skills

After this skill runs:
- Pass the full reconciliation table to **`design-token-audit`** as its token
  inventory input.
- Pass typography token rows to **`typography-scale`** with exact px and
  line-height values per role.
- **`token-migration`** consumes the `update-code` rows to apply Dart constant
  edits.
- **`design-system-docs`** records the reconciled values and their provenance
  (Figma variable ID or Framer XML frame reference).
