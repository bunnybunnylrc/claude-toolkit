# Audit Checklist

Use this before starting and after finishing a design-token audit. The pre-audit gates prevent wasted work; the post-audit gates ensure the inventory is ready to hand off.

---

## Pre-audit

### Scope
- [ ] Audit scope is defined: full tree, feature path, or PR diff
- [ ] Branch confirmed: auditing against the correct branch (not a stale local base)
- [ ] `git status` checked — no uncommitted changes that would confuse file:line references
- [ ] Allowlist confirmed: generated files (`*.g.dart`, `*.freezed.dart`, `test/`) will be excluded

### Token reference loaded
- [ ] `<TOKEN_DIR>/app_colors.dart` open — know the full `<ColorTokens>` namespace
- [ ] `<TOKEN_DIR>/app_spacing.dart` open — know `<SpacingTokens>.s1–s9`, `<RadiusTokens>`, `<ShadowTokens>`, `*Metrics` classes
- [ ] `<TOKEN_DIR>/app_typography.dart` open — know `<TypeTokens>.*` entries
- [ ] `<WIDGETS_DIR>/app_button.dart` open — know `AppButton` variants

### Search environment
- [ ] `rg` (ripgrep) available: `rg --version`
- [ ] Working directory is repo root
- [ ] Combined recipe in `references/search-recipes.md` ready to run

---

## During audit

### Classification discipline
- [ ] Every hit is assigned exactly one bucket (REPLACE / METRIC / EXCEPTION / DEFER)
- [ ] REPLACE is only assigned when the value is byte-identical to an existing token — not "close enough"
- [ ] DEFER is used whenever value-change would be a visual delta (even a small one)
- [ ] file:line is recorded before the file is edited (edits shift line numbers)

### Nested radius rule
- [ ] For every card or container with a nested child that also has a radius: outer radius > inner radius confirmed
- [ ] Violations are flagged (not silently promoted to the outer value) and classified EXCEPTION + filed for fix

### Shadow check
- [ ] Every `BoxShadow(` is compared against `<ShadowTokens>.card`, `<ShadowTokens>.menu`, `<ShadowTokens>.feedCard`
- [ ] Same `(color, blurRadius, offset)` triple = REPLACE, even if spread or elevation differ

### Typography check
- [ ] Every `TextStyle(` is compared against the full `<TypeTokens>.*` surface
- [ ] `fontFamily`, `fontSize`, `fontWeight`, `color` must all match for REPLACE — partial match = DEFER

---

## Post-audit

### Inventory completeness
- [ ] All six recipe groups ran: colors, spacing, radii, shadows, typography, stock buttons
- [ ] Every hit is in the inventory table (no skipped lines)
- [ ] Summary counts filled in (REPLACE / METRIC / EXCEPTION / DEFER totals)
- [ ] Deferred items have a ticket filed (<ISSUE_TRACKER>, or equivalent)

### Hand-off readiness
- [ ] REPLACE rows: no value-change risk confirmed for each
- [ ] METRIC rows: a `*Metrics` class location is proposed (new class name or existing class to extend)
- [ ] EXCEPTION rows: `// --<TOKEN_PREFIX>-exception: <reason>` comment drafted
- [ ] DEFER rows: ticket number recorded in the deferred items table

### Cross-skill
- [ ] `token-migration` briefed with the inventory file path and the REPLACE row count
- [ ] `typography-scale` briefed if any typography REPLACE or METRIC rows exist
- [ ] `design-token-guardrails` notified of EXCEPTION rows so they can be pre-allowlisted before the lint gate activates
- [ ] `ui-component-extraction` briefed if any METRIC rows propose a new `*Metrics` class

---

## Quick-check: did this audit catch the known high-value patterns?

| Pattern | Caught? |
|---|---|
| Inline `BoxShadow` identical to `<ShadowTokens>.feedCard` | [ ] |
| `TextStyle` byte-identical to an `<TypeTokens>.*` token | [ ] |
| `EdgeInsets.all(16)` where `EdgeInsets.all(<SpacingTokens>.s4)` applies | [ ] |
| `Color(0x0D000000)` where `<ColorTokens>.shadowSubtle` applies | [ ] |
| `BorderRadius.circular(12)` where `<RadiusTokens>.md` applies | [ ] |
| Stock `ElevatedButton`, `TextButton`, `OutlinedButton` usages | [ ] |
| Nested card with outer radius == inner radius | [ ] |
