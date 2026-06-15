# Search Recipes

Full ripgrep recipes for the design-token audit. Run from the repo root unless a path is specified. All recipes assume Flutter/Dart; adapt path filters for other stacks.

---

## General flags

```bash
# -n     show line numbers (required — inventory rows need file:line)
# -l     list files only (use during scoping, not final audit)
# --type dart  restrict to .dart files (faster than path filters alone)
```

---

## 1. Colors

### 1a. Hex/ARGB color literals

```bash
rg -n "Color\(0x" lib/
```

**What it catches**: every `Color(0xAARRGGBB)` constructor. This is the primary form used in Flutter for design tokens and inline values.

**False positives**:
- `<ColorTokens>.*` definitions themselves — these are in `<TOKEN_DIR>/app_colors.dart`. Allowlist this file: add `--iglob '!<TOKEN_DIR>/app_colors.dart'`.
- `<ShadowTokens>.*` definitions in `app_spacing.dart` — same treatment.
- Generated files (`*.g.dart`, `*.freezed.dart`) — add `--iglob '!**/*.g.dart' --iglob '!**/*.freezed.dart'`.

**Refined recipe** (excludes token definition files and generated files):

```bash
rg -n "Color\(0x" lib/ \
  --iglob '!<TOKEN_DIR>/app_colors.dart' \
  --iglob '!<TOKEN_DIR>/app_spacing.dart' \
  --iglob '!**/*.g.dart' \
  --iglob '!**/*.freezed.dart'
```

### 1b. Material named colors

```bash
rg -n "Colors\." lib/ \
  --iglob '!**/*.g.dart' \
  --iglob '!**/*.freezed.dart'
```

**What it catches**: `Colors.red`, `Colors.grey`, `Colors.grey.shade300`, `Colors.transparent`, `Colors.black`, `Colors.white`.

**False positives**:
- `Colors.transparent` and `Colors.black` / `Colors.white` are common and may be intentional. Treat them as DEFER unless the context is clearly covered by a token (e.g., `<ColorTokens>.background` replaces `Colors.white` in most surfaces).
- `Colors.transparent` in animation or gesture detection code is typically EXCEPTION.

### 1c. Opacity modifiers

```bash
rg -n "\.withOpacity\(|\.withAlpha\(|\.withValues\(alpha:" lib/
```

**What it catches**: callers computing opacity at runtime, which may duplicate a named token that already encodes the alpha. Compare the color + alpha combination against `<ColorTokens>.*` before classifying.

**False positives**:
- `<ColorTokens>.tagTint(color)` is a legitimate runtime tint function — not a hardcoded literal. Skip lines that call `<ColorTokens>.tagTint`.

---

## 2. Spacing and layout

### 2a. EdgeInsets constructors

```bash
rg -n "EdgeInsets\." lib/features <WIDGETS_DIR>
```

**What it catches**: all padding/margin literals including `EdgeInsets.all`, `symmetric`, `only`, `fromLTRB`.

**False positives**:
- `EntryCardMetrics.linkBodyPadding` and similar `*Metrics` class members are themselves `EdgeInsets` constants — fine. The false positive is the definition site; the recipes catch both definitions and usages. Allowlist `<TOKEN_DIR>/app_spacing.dart`.
- `EdgeInsets.zero` is always acceptable; mark as EXCEPTION (intentional, self-documenting).

### 2b. SizedBox gaps

```bash
rg -n "SizedBox\(" lib/features <WIDGETS_DIR>
```

**What it catches**: `SizedBox(height: 16)`, `SizedBox(width: 8)`, `SizedBox.shrink()`.

**False positives**:
- `SizedBox.shrink()` and `SizedBox.expand()` are structural, not spacing — EXCEPTION.
- `SizedBox(height: 0)` / `SizedBox(width: 0)` are EXCEPTION.

### 2c. Padding widget

```bash
rg -n "^\s*Padding\(" lib/features <WIDGETS_DIR>
```

Note: catches only lines where `Padding(` starts after indentation. Misses multi-line calls; follow up with a file-level read when counts are low.

### 2d. Axis spacing props

```bash
rg -n "mainAxisSpacing:|crossAxisSpacing:|itemExtent:|spacing:" lib/features <WIDGETS_DIR>
```

**What it catches**: grid and row/column spacing set as a raw double. These are frequently missed in focused EdgeInsets audits.

---

## 3. Corner radii

### 3a. Circular radius

```bash
rg -n "BorderRadius\.circular\(|Radius\.circular\(" lib/features <WIDGETS_DIR>
```

### 3b. Directional radius

```bash
rg -n "BorderRadius\.only\(|BorderRadius\.all\(" lib/features <WIDGETS_DIR>
```

**What it catches**: rounded containers where only some corners are rounded. Common in bottom sheets and cards docked to an edge.

**Key rule to enforce during classification**: when a component has nested containers, outer radius must be larger than inner radius. If both are the same value, flag as EXCEPTION and file for visual correction. Example: a card with `<RadiusTokens>.md` (12) outer containing a media thumbnail — the thumbnail must use `<RadiusTokens>.sm` (8), not 12.

---

## 4. Shadows

```bash
rg -n "BoxShadow\(" lib/features <WIDGETS_DIR>
```

**What it catches**: every inline shadow. Compare each `BoxShadow` against `<ShadowTokens>.card`, `<ShadowTokens>.menu`, and `<ShadowTokens>.feedCard`. If the color, blurRadius, and offset all match, it is a REPLACE.

**Worked example that drives this recipe**: `BoxShadow(color: Color(0x0D000000), blurRadius: 2, offset: Offset(0,1))` appeared in all four feed card files. `<ShadowTokens>.feedCard` is byte-identical. All four became REPLACE — one token name change per file, zero visual delta.

**False positives**: none known. Every `BoxShadow(` in feature code is worth reviewing.

---

## 5. Typography

### 5a. Inline TextStyle

```bash
rg -n "TextStyle\(" lib/features <WIDGETS_DIR>
```

**What it catches**: every inline text style definition. Cross-reference each against `<TypeTokens>.*` — a surprising number are byte-identical to an existing token.

**False positives**:
- `<TypeTokens>` definition file itself (`<TOKEN_DIR>/app_typography.dart`) — allowlist it.
- `DefaultTextStyle.merge(style: TextStyle(...))` in test harnesses — typically EXCEPTION.

### 5b. Raw fontSize

```bash
rg -n "fontSize:" lib/features <WIDGETS_DIR> \
  --iglob '!<TOKEN_DIR>/app_typography.dart'
```

**What it catches**: fontSize values that may not follow the type scale. A fontSize that is not a value in `<TypeTokens>`'s scale is a candidate for DEFER until `typography-scale` sets the canonical hierarchy.

**False positives**:
- Lines inside a `DefaultTextStyle` or a theme override for a third-party widget.

---

## 6. Stock Flutter buttons

```bash
rg -n "ElevatedButton\(|OutlinedButton\(|TextButton\(|FilledButton\(" lib/features <WIDGETS_DIR>
```

**What it catches**: any use of a stock Material button that should be replaced with `AppButton`. Stock buttons do not enforce brand typography, color role, or sizing tokens.

**False positives**: none. Any hit is a REPLACE → `AppButton` with the appropriate `variant`.

---

## Allowlist (always exclude from all recipes)

Add these to every recipe via `--iglob '!<pattern>'`:

```
<TOKEN_DIR>/app_colors.dart      # token definitions
<TOKEN_DIR>/app_spacing.dart     # spacing/radii/shadow token definitions
<TOKEN_DIR>/app_typography.dart  # typography token definitions
**/*.g.dart                         # generated code
**/*.freezed.dart                   # generated code
**/*.mocks.dart                     # test mocks
test/                               # test files (audit separately if needed)
```

---

## Combining recipes into a single pass

For a full-tree audit, chain all recipes and redirect to a scratch file:

```bash
{
  echo "=== COLORS ==="
  rg -n "Color\(0x" lib/ --iglob '!<TOKEN_DIR>/app_colors.dart' --iglob '!<TOKEN_DIR>/app_spacing.dart' --iglob '!**/*.g.dart'
  echo ""
  echo "=== MATERIAL COLORS ==="
  rg -n "Colors\." lib/ --iglob '!**/*.g.dart'
  echo ""
  echo "=== EDGE INSETS ==="
  rg -n "EdgeInsets\." lib/features <WIDGETS_DIR>
  echo ""
  echo "=== SIZEDBOX ==="
  rg -n "SizedBox\(" lib/features <WIDGETS_DIR>
  echo ""
  echo "=== BORDER RADIUS ==="
  rg -n "BorderRadius\.circular\(|Radius\.circular\(" lib/features <WIDGETS_DIR>
  echo ""
  echo "=== BOX SHADOW ==="
  rg -n "BoxShadow\(" lib/features <WIDGETS_DIR>
  echo ""
  echo "=== TEXT STYLE ==="
  rg -n "TextStyle\(" lib/features <WIDGETS_DIR> --iglob '!<TOKEN_DIR>/app_typography.dart'
  echo ""
  echo "=== STOCK BUTTONS ==="
  rg -n "ElevatedButton\(|OutlinedButton\(|TextButton\(|FilledButton\(" lib/features <WIDGETS_DIR>
} > /tmp/token-audit-raw.txt 2>&1

wc -l /tmp/token-audit-raw.txt
```

Then open `token-audit-raw.txt` and work through it section by section to fill the inventory table.
