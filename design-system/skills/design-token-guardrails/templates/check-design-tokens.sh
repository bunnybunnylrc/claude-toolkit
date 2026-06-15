#!/usr/bin/env bash
# check-design-tokens.sh — Design token guardrails for Flutter/Dart projects
#
# Usage:
#   bash check-design-tokens.sh              # advisory — always exits 0
#   BLOCKING=true bash check-design-tokens.sh  # blocking — exits 1 on violations
#
# Requirements: ripgrep (rg) must be on PATH
#
# Place this file at .claude/scripts/check-design-tokens.sh in your project.

set -euo pipefail

BLOCKING="${BLOCKING:-false}"
VIOLATIONS=0
ERRORS=()

# ---------------------------------------------------------------------------
# Allowlisted files — raw values are legitimate here.
# Paths are relative to the repo root. Adjust if your token layer lives elsewhere.
# ---------------------------------------------------------------------------
ALLOWLIST=(
  "<TOKEN_DIR>/app_colors.dart"
  "<TOKEN_DIR>/app_typography.dart"
  "<TOKEN_DIR>/app_spacing.dart"
  "<TOKEN_DIR>/app_theme.dart"
  "<TOKEN_DIR>/oklch.dart"
  "<WIDGETS_DIR>/app_button.dart"
)

# Build a ripgrep glob to exclude allowlisted files.
# We exclude them with --glob '!path' flags.
build_excludes() {
  local flags=()
  for f in "${ALLOWLIST[@]}"; do
    flags+=("--glob" "!${f}")
  done
  echo "${flags[@]}"
}

EXCLUDES=($(build_excludes))

# ---------------------------------------------------------------------------
# Helper: run one rg check, collect file:line output, accumulate count
# ---------------------------------------------------------------------------
check() {
  local rule_id="$1"
  local description="$2"
  local pattern="$3"
  shift 3
  # Remaining args are extra rg flags (e.g. extra --glob excludes)
  local extra_flags=("$@")

  local results
  results=$(rg --line-number --no-heading --color never \
    "${EXCLUDES[@]}" \
    "${extra_flags[@]}" \
    "$pattern" \
    lib/ 2>/dev/null || true)

  if [[ -n "$results" ]]; then
    local count
    count=$(echo "$results" | wc -l | tr -d ' ')
    VIOLATIONS=$(( VIOLATIONS + count ))
    ERRORS+=("[$rule_id] $description ($count violation(s))")
    echo ""
    echo "[$rule_id] $description"
    echo "$results" | sed 's/^/  /'
  fi
}

# ---------------------------------------------------------------------------
# R1 — Raw Color(0x…) hex values in feature code
#
# Rationale: Bypasses the semantic color contract defined in app_colors.dart.
#            Feature code must use <ColorTokens>.* named tokens.
# Allowlist:  <TOKEN_DIR>/ files (see ALLOWLIST above)
# ---------------------------------------------------------------------------
check "R1" \
  "Raw Color(0x…) hex literal outside token files" \
  "Color\(0x[0-9A-Fa-f]"

# ---------------------------------------------------------------------------
# R2 — Flutter static Colors.* constants in feature code
#
# Rationale: Colors.red, Colors.black, Colors.white, Colors.transparent are
#            semantic choices that must flow through <ColorTokens> to stay on-brand.
# Allowlist:  <TOKEN_DIR>/ and <WIDGETS_DIR>/app_button.dart
# Note:       Colors.grey.shade* and Colors.primaries are also common offenders;
#             add them to the pattern if they appear in your codebase.
# ---------------------------------------------------------------------------
check "R2" \
  "Static Flutter Colors.* constant outside token files" \
  "Colors\.(red|black|white|transparent|grey|blue|green|yellow|orange|purple|pink|teal|cyan|amber|lime|indigo|brown|deepOrange|deepPurple|lightBlue|lightGreen|blueGrey)\b"

# ---------------------------------------------------------------------------
# R3 — Inline TextStyle( outside app_typography.dart
#
# Rationale: Every text style must go through the type scale in app_typography.dart.
#            Inline TextStyle breaks the single-source-of-truth and makes
#            a global type-scale change require hunting every call site.
# Allowlist:  <TOKEN_DIR>/app_typography.dart (via ALLOWLIST)
#             <WIDGETS_DIR>/ leaf widgets that compose styles are also exempt —
#             add them to ALLOWLIST if needed.
# ---------------------------------------------------------------------------
check "R3" \
  "Inline TextStyle( outside app_typography.dart" \
  "TextStyle\s*\("

# ---------------------------------------------------------------------------
# R4 — Literal radius numbers outside metric/token files
#
# Rationale: BorderRadius.circular(12) means nothing semantically; 12 will
#            drift from the design spec. Use AppMetrics.radiusCard (or the
#            named constant that matches) instead.
# Allowlist:  <TOKEN_DIR>/ files
# ---------------------------------------------------------------------------
check "R4" \
  "Literal BorderRadius.circular(N) or Radius.circular(N) outside token files" \
  "(BorderRadius|Radius)\.circular\([0-9]"

# ---------------------------------------------------------------------------
# R5 — Raw Flutter button widgets in feature code
#
# Rationale: ElevatedButton, OutlinedButton, and TextButton must be wrapped
#            by AppButton, which owns all visual state (color, radius, padding,
#            typography). Direct use bypasses that contract.
# Allowlist:  <WIDGETS_DIR>/app_button.dart (via ALLOWLIST)
# ---------------------------------------------------------------------------
check "R5" \
  "Raw Flutter button widget (use AppButton instead)" \
  "(ElevatedButton|OutlinedButton|TextButton)\s*\("

# ---------------------------------------------------------------------------
# R6 — Repeated opacity literals that should be named tokens
#
# Rationale: .withOpacity(0.54) scattered across 12 files is a maintenance
#            hazard. Any value used more than once becomes a token candidate.
#            This check flags every occurrence; a human decides which to promote.
# Allowlist:  <TOKEN_DIR>/ files
# Note:       This rule is informational on first run — do not promote to
#             blocking until the most-repeated values are tokenised.
# ---------------------------------------------------------------------------
check "R6" \
  "Inline opacity literal (.withOpacity) — consider a named token" \
  "\.withOpacity\(0\.[0-9]"

# ---------------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------------
echo ""
echo "========================================"
if [[ ${#ERRORS[@]} -eq 0 ]]; then
  echo "Design token guardrails: CLEAN (0 violations)"
  echo "========================================"
  exit 0
fi

echo "Design token guardrails: $VIOLATIONS violation(s) across ${#ERRORS[@]} rule(s)"
echo "========================================"
for err in "${ERRORS[@]}"; do
  echo "  $err"
done
echo ""

if [[ "$BLOCKING" == "true" ]]; then
  echo "BLOCKING mode is ON — failing with exit code 1."
  echo "To run in advisory mode: unset BLOCKING or set BLOCKING=false"
  exit 1
else
  echo "Advisory mode — violations printed but build not failed."
  echo "To enforce: BLOCKING=true bash $0"
  exit 0
fi
