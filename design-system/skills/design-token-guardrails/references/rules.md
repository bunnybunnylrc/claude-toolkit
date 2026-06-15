# Design Token Guardrail Rules

Each rule has: the problem it prevents, the regex used to detect it, the files that are allowlisted (exempt), and the rationale for that allowlist.

Regex flavour: PCRE (ripgrep default). All rules scan `lib/` recursively, then filter out the allowlist with `--glob '!path'` flags.

---

## R1 — Raw hex Color literal

**Pattern:** `Color\(0x[0-9A-Fa-f]`

**Catches:** `Color(0xFF2D2D2D)`, `Color(0xFFFFFFFF)`, any `Color(0x…)` constructor.

**Does NOT catch:** `Color.fromRGBO(…)` — flag separately if needed.

**Allowlisted files:**
```
<TOKEN_DIR>/app_colors.dart   ← the only legitimate home for raw hex
<TOKEN_DIR>/app_theme.dart    ← may define ThemeData with hex values
<TOKEN_DIR>/oklch.dart        ← OKLCH ↔ hex conversion helpers
```

**Rationale:** `app_colors.dart` converts raw hex into named semantic tokens (`<ColorTokens>.backgroundPrimary`, `<ColorTokens>.actionPrimary`, etc.). Feature code that calls `Color(0xFF…)` directly bypasses this naming and will silently diverge when the hex changes in the design.

**Correct pattern:**
```dart
// Feature code
Container(color: <ColorTokens>.backgroundPrimary)

// NOT
Container(color: Color(0xFF1A1A1A))
```

---

## R2 — Flutter static Colors.* constant

**Pattern:** `Colors\.(red|black|white|transparent|grey|blue|green|yellow|orange|purple|pink|teal|cyan|amber|lime|indigo|brown|deepOrange|deepPurple|lightBlue|lightGreen|blueGrey)\b`

**Catches:** `Colors.white`, `Colors.black`, `Colors.transparent`, `Colors.red`, and all other named Flutter material colors.

**Does NOT catch:** `Colors.primaries` (palette list) — flag separately if used structurally.

**Allowlisted files:**
```
<TOKEN_DIR>/app_colors.dart   ← may alias Colors.transparent as <ColorTokens>.transparent
<TOKEN_DIR>/app_theme.dart
<TOKEN_DIR>/oklch.dart
<WIDGETS_DIR>/app_button.dart ← disabled-state treatment
```

**Rationale:** `Colors.white` is not "white" in the design system — it's one of three surface colours depending on context (card, sheet, background). Using the static constant hardcodes the wrong semantic meaning and breaks dark-mode readiness.

**Correct pattern:**
```dart
// Feature code
Text('label', style: <TypeTokens>.bodyMedium.copyWith(color: <ColorTokens>.contentPrimary))

// NOT
Text('label', style: TextStyle(color: Colors.black))
```

---

## R3 — Inline TextStyle constructor

**Pattern:** `TextStyle\s*\(`

**Catches:** `TextStyle(fontSize: 14, fontWeight: FontWeight.w500)` — any inline style definition.

**Allowlisted files:**
```
<TOKEN_DIR>/app_typography.dart  ← defines the type scale
<TOKEN_DIR>/app_theme.dart       ← wires TextTheme into MaterialApp
```

**Optional additional allowlist:** Low-level leaf widgets in `<WIDGETS_DIR>/` that programmatically compose styles (e.g., a `HighlightText` widget that merges two styles) may be added. Document the reason in a comment adjacent to the `TextStyle(` usage.

**Rationale:** Every text style in the product must trace back to one of the named roles in `app_typography.dart` (e.g., `<TypeTokens>.displayLarge`, `<TypeTokens>.bodyMedium`). Inline `TextStyle` calls scatter style decisions across the codebase and make a global type-scale change require editing dozens of files rather than one.

**Correct pattern:**
```dart
// Feature code
Text(entry.title, style: <TypeTokens>.titleLarge)

// With a one-off modification (still starts from a token)
Text(entry.title, style: <TypeTokens>.titleLarge.copyWith(color: <ColorTokens>.contentSecondary))

// NOT
Text(entry.title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600))
```

---

## R4 — Literal radius number

**Pattern:** `(BorderRadius|Radius)\.circular\([0-9]`

**Catches:** `BorderRadius.circular(12)`, `Radius.circular(8)`.

**Does NOT catch:** `BorderRadius.only(…)` with `Radius.circular(N)` embedded — the pattern catches the inner `Radius.circular(N)` regardless.

**Allowlisted files:**
```
<TOKEN_DIR>/app_theme.dart    ← ThemeData shape definitions
<TOKEN_DIR>/app_spacing.dart  ← if radius constants live here
<WIDGETS_DIR>/app_button.dart ← button shape contract owner
```

**Rationale:** A radius value such as `12` is meaningless without context. The design system names radii by role (`AppMetrics.radiusCard`, `AppMetrics.radiusSheet`, `AppMetrics.radiusTag`). When the design adjusts card corner rounding from 12 to 16, only the token file should change — not every feature widget.

**Correct pattern:**
```dart
// Feature code
decoration: BoxDecoration(borderRadius: BorderRadius.circular(AppMetrics.radiusCard))

// NOT
decoration: BoxDecoration(borderRadius: BorderRadius.circular(12))
```

---

## R5 — Raw Flutter button widget

**Pattern:** `(ElevatedButton|OutlinedButton|TextButton)\s*\(`

**Catches:** `ElevatedButton(onPressed: …)`, `OutlinedButton.icon(…)`, `TextButton(child: …)`.

**Allowlisted files:**
```
<WIDGETS_DIR>/app_button.dart  ← the implementation of AppButton wraps these
```

**Rationale:** `AppButton` is the single-entry-point for all button needs. It enforces the correct colour role (`actionPrimary` / `actionAccent` / `actionMedia`), border radius, padding, and typography. A raw `ElevatedButton` in feature code means an engineer has bypassed all of that and is making ad-hoc style decisions.

**Correct pattern:**
```dart
// Feature code
AppButton(label: 'Save', onPressed: _save, role: AppButtonRole.primary)

// NOT
ElevatedButton(onPressed: _save, child: Text('Save'))
```

---

## R6 — Repeated opacity literal

**Pattern:** `\.withOpacity\(0\.[0-9]`

**Catches:** `.withOpacity(0.54)`, `.withOpacity(0.08)`, `.withOpacity(0.3)`.

**Does NOT catch:** `.withOpacity(1.0)` or `.withOpacity(0)` — those are identity/full-transparent and rarely benefit from a token.

**Allowlisted files:**
```
<TOKEN_DIR>/app_colors.dart   ← opacity-derived palette definitions
<TOKEN_DIR>/app_theme.dart
```

**Rollout note:** R6 is informational on first run. Do not promote to blocking until the three or four most-used opacity values have been tokenised as named constants (`<ColorTokens>.overlayScrim`, `<ColorTokens>.disabledAlpha`, etc.). The check report is the input to that tokenisation decision.

**Correct pattern:**
```dart
// Feature code
Container(color: <ColorTokens>.overlayScrim)      // token = Colors.black.withOpacity(0.54)

// NOT
Container(color: Colors.black.withOpacity(0.54))
```

---

## Extending the ruleset

To add a rule:
1. Assign the next ID (`R7`, `R8`, …).
2. Write the pattern, allowlist, and rationale here.
3. Add the `check "R7" …` call to `check-design-tokens.sh`.
4. Run in advisory mode for one sprint (or until the violation count is stable) before promoting to blocking.
