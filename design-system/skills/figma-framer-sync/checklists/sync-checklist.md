# figma-framer-sync — Run Checklist

Work through this in order. Check each item before moving to the next step.

---

## Pre-flight

- [ ] `git status` — confirm working tree is clean before making any code edits
- [ ] `git worktree list` — confirm you are in the correct worktree
- [ ] Note today's date and the <ISSUE_TRACKER> issue (if any) driving this sync

---

## Step 1 — Probe MCPs

- [ ] Curl `http://<FIGMA_MCP_HOST>/health` (or `get_metadata`) → Figma MCP status: **online / offline**
- [ ] Call `getProjectXml` → Framer MCP status: **online / offline**
- [ ] If **both offline** → switch to offline fallback path (see SKILL.md); stop here and note in output

---

## Step 2 — Figma variables

- [ ] Call `get_variable_defs` (NOT `get_design_context` — it is broken)
- [ ] Parse `FLOAT` variables → record px values for all `--<TOKEN_PREFIX>-s-*`, `--<TOKEN_PREFIX>-r-*`, and any numeric tokens
- [ ] Parse `COLOR` variables → convert `{ r, g, b, a }` (0–1) to `#RRGGBB` hex
- [ ] Record Figma file last-modified date (from `get_metadata`) in the reconciliation table header

---

## Step 3 — Framer XML

- [ ] Call `getProjectXml` (or `getNodeXml` for a specific frame)
- [ ] Grep output for `--<TOKEN_PREFIX>-[a-zA-Z0-9_-]+:` to extract all token values
- [ ] Cross-check Figma and Framer values for the same token — if they disagree, flag as `flag-drift`
- [ ] Call `manageTextStyle` → capture font-family, font-size, font-weight, line-height per role
- [ ] Call `searchFonts` → confirm exact registered name for Plus Jakarta Sans and Inter

---

## Step 4 — Read code layer

- [ ] Read `<TOKEN_DIR>/app_spacing.dart` → extract all `<SpacingTokens>.s*` and `<RadiusTokens>.*` literals
- [ ] Read `<TOKEN_DIR>/app_spacing.dart` → extract `<ShadowTokens>.*` box shadow values
- [ ] Read `<TOKEN_DIR>/app_colors.dart` → extract all semantic role hex values
- [ ] Read `<WIDGETS_DIR>/app_button.dart` → extract button height, radius, label-size constants
- [ ] Read `<TOKEN_DIR>/app_typography.dart` → extract text style size/weight/line-height per role

---

## Step 5 — Fill reconciliation table

- [ ] Copy `templates/token-reconciliation.md` to `.claude/plan/token-reconciliation-<date>.md`
- [ ] Fill `source_value` column from Figma/Framer data (Steps 2–3)
- [ ] Fill `code_value` column from Dart files (Step 4)
- [ ] Assign `action` for each row: `match` / `update-code` / `flag-drift`
- [ ] Preserve known intentional exceptions:
  - [ ] `kPageHorizontalMargin = 24` (two-tier margin rule, locked)
  - [ ] `kCardHorizontalMargin = 18` (two-tier margin rule, locked)
  - [ ] Home tagline / QC `horizontal: 36` (S1→S2 morph exception, do not tokenize)

---

## Step 6 — Report and hand off

- [ ] Write summary counts (checked / matches / update-code / flag-drift)
- [ ] For each `update-code` row: note old value → new value in plain language
- [ ] For each `flag-drift` row: create a <ISSUE_TRACKER> ticket (Todo + `<triage-label>`) before editing anything
- [ ] Pass reconciliation table path to `design-token-audit` as its input
- [ ] Pass typography rows to `typography-scale`
- [ ] `update-code` rows → queue for `token-migration`
- [ ] Record final reconciled values in `docs/design-system.md` via `design-system-docs` skill

---

## Done criteria

- Reconciliation table is complete (no empty `source_value` cells)
- Zero `update-code` items left unresolved
- All `flag-drift` items have a <ISSUE_TRACKER> ticket
- `docs/design-system.md` reflects any values changed by `update-code` items
