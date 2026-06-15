# Token Reconciliation Table

<!-- 
  Produced by: figma-framer-sync skill
  Source: Figma desktop MCP (get_variable_defs) and/or Framer MCP (getProjectXml grep)
  Date: <ISO-8601 date>
  Figma file last-modified: <from get_metadata>
  Framer project: First Minds

  ACTION legend:
    match        — source and code agree; no change needed
    update-code  — design source has a different value; update the Dart constant
    flag-drift   — values differ but reason unclear; surface for human review
    needs-reverif — MCP was offline; value taken from docs/design-system.md
-->

## Spacing (`--<TOKEN_PREFIX>-s-*` → `<SpacingTokens>`)

| token | source_value | code_value | code_symbol | action | notes |
|-------|-------------|-----------|------------|--------|-------|
| `--<TOKEN_PREFIX>-s-1` | | | `<SpacingTokens>.s1` | | |
| `--<TOKEN_PREFIX>-s-2` | | | `<SpacingTokens>.s2` | | |
| `--<TOKEN_PREFIX>-s-3` | | | `<SpacingTokens>.s3` | | |
| `--<TOKEN_PREFIX>-s-4` | | | `<SpacingTokens>.s4` | | |
| `--<TOKEN_PREFIX>-s-5` | | | `<SpacingTokens>.s5` | | |
| `--<TOKEN_PREFIX>-s-6` | | | `<SpacingTokens>.s6` | | |
| `--<TOKEN_PREFIX>-s-7` | | | `<SpacingTokens>.s7` | kPageHorizontalMargin | |
| `--<TOKEN_PREFIX>-s-8` | | | `<SpacingTokens>.s8` | | |
| `--<TOKEN_PREFIX>-s-9` | | | `<SpacingTokens>.s9` | | |

## Radii (`--<TOKEN_PREFIX>-r-*` → `<RadiusTokens>`)

| token | source_value | code_value | code_symbol | action | notes |
|-------|-------------|-----------|------------|--------|-------|
| `--<TOKEN_PREFIX>-r-xs` | | | `<RadiusTokens>.xs` | | |
| `--<TOKEN_PREFIX>-r-sm` | | | `<RadiusTokens>.sm` | | |
| `--<TOKEN_PREFIX>-r-md` | | | `<RadiusTokens>.md` | | |
| `--<TOKEN_PREFIX>-r-lg` | | | `<RadiusTokens>.lg` | | |
| `--<TOKEN_PREFIX>-r-xl` | | | `<RadiusTokens>.xl` | | |
| `--<TOKEN_PREFIX>-r-full` | | | `<RadiusTokens>.full` | | |

## Shadows (`--<TOKEN_PREFIX>-shadow-*` → `<ShadowTokens>`)

| token | source_value | code_value | code_symbol | action | notes |
|-------|-------------|-----------|------------|--------|-------|
| `--<TOKEN_PREFIX>-shadow-card` | | | `<ShadowTokens>.card` | | blur 50, 0x0A000000 |
| `--<TOKEN_PREFIX>-shadow-menu` | | | `<ShadowTokens>.menu` | | blur 12, 0x1A000000 |
| `--<TOKEN_PREFIX>-shadow-feed-card` | | | `<ShadowTokens>.feedCard` | | blur 2, 0x0D000000 |

## Scrim

| token | source_value | code_value | code_symbol | action | notes |
|-------|-------------|-----------|------------|--------|-------|
| `--<TOKEN_PREFIX>-scrim` | | | `<ColorTokens>.scrim` | | rgba overlay |

## Button metrics (`--<TOKEN_PREFIX>-btn-*` → `app_button.dart`)

| token | source_value | code_value | code_symbol | action | notes |
|-------|-------------|-----------|------------|--------|-------|
| `--<TOKEN_PREFIX>-btn-height` | | | `kButtonHeight` | | |
| `--<TOKEN_PREFIX>-btn-radius` | | | `kButtonRadius` | | |
| `--<TOKEN_PREFIX>-btn-label-size` | | | `kButtonLabelSize` | | |

## Colors (semantic roles → `<ColorTokens>`)

| design name | source_hex | code_hex | code_symbol | action | notes |
|-------------|-----------|---------|------------|--------|-------|
| `actionPrimary` / `saveGreen` | | `#006D34` | `<ColorTokens>.actionPrimary` | | |
| `actionAccent` / `accentGreen` | | `#6C7B6C` | `<ColorTokens>.actionAccent` | | |
| `actionMedia` / `patina` | | `#5D8D7E` | `<ColorTokens>.actionMedia` | | |
| `textPrimary` | | `#1A1C1C` | `<ColorTokens>.textPrimary` | | |
| `textBody` | | `#3C4A3D` | `<ColorTokens>.textBody` | | |
| `textSecondary` | | `#636E72` | `<ColorTokens>.textSecondary` | | |
| `surfacePage` / `background` | | `#F9F9F9` | `<ColorTokens>.surfacePage` | | |
| `surfaceCard` / `cardBg` | | `#FFFFFF` | `<ColorTokens>.surfaceCard` | | |
| `surfaceRaised` / `bentoContainer` | | `#F3F3F3` | `<ColorTokens>.surfaceRaised` | | |
| `borderDivider` / `divider` | | `#EFEFEF` | `<ColorTokens>.borderDivider` | | |
| `feedbackError` / `error` | | `#FF3B30` | `<ColorTokens>.feedbackError` | | |

## Typography (from Framer `manageTextStyle`)

| style name | source font | source size | source weight | source line-height | code symbol | action |
|-----------|------------|------------|--------------|-------------------|------------|--------|
| (fill after running manageTextStyle) | | | | | | |

---

## Summary

```
Tokens checked:   0
Matches:          0
Update-code:      0
Flag-drift:       0
Needs-reverif:    0
```

### Update-code items
<!-- List each token that needs a Dart constant edit, with old and new value -->

### Flag-drift items (surface for human review)
<!-- List each token where source vs code diverges and reason is unknown -->
