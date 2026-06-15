# Design-System Docs Sync Checklist

Run this before any PR that touches `<TOKEN_DIR>/`, `<WIDGETS_DIR>/`,
or any file that introduces a new spacing value, color, typography style,
component metric, or LOCKED-rule exception.

The question this checklist answers: **Is `docs/design-system.md` and
`.claude/rules/design-system.md` in sync with the code I just changed?**

---

## 1. Token homes table

- [ ] If I added a new Dart file under `<TOKEN_DIR>/`, did I add a row
      to the token-homes table in `docs/design-system.md`?
- [ ] If I renamed or deleted a theme file, did I update the table?
- [ ] Does every domain in the table map to exactly one file (no duplicates)?

---

## 2. Spacing

- [ ] If I added a new `<SpacingTokens>.sN` constant, is it in the spacing table
      in `docs/design-system.md` with value and design token alias?
- [ ] If I removed a step from the ladder, did I confirm no call site still
      uses the old constant, and did I remove it from the doc?

---

## 3. Radii

- [ ] If I added or changed a value in `<RadiusTokens>`, is the table in the doc
      updated?
- [ ] If I added a new component with concentric radii, does the outer value
      exceed the inner value? Is the pair recorded in `AppFeedCardMetrics` or
      an equivalent metrics class?

---

## 4. Shadows

- [ ] If I added a new `<ShadowTokens>.*` constant, is it documented with its
      exact CSS-equivalent spec (color, blur, spread, offset)?
- [ ] Are all three existing shadow roles (`card`, `menu`, `feedCard`) still
      accurate?

---

## 5. Colors

- [ ] If I added a new color primitive, did I also add a semantic role alias
      for it (or explicitly note it should not be aliased)?
- [ ] If I added a new semantic role, is it in the correct role group (text /
      surface / border / feedback)?
- [ ] Are the three LOCKED greens (`actionPrimary`, `actionAccent`,
      `actionMedia`) still accurately described with their exact hex values?
- [ ] Did I check the DOCUMENTED-EXCEPTIONS table before using any color value
      that looks like a "fourth green" or a raw hex literal?

---

## 6. Opacity

- [ ] If I introduced a bare `0.xx` opacity value, did I add it to
      `AppOpacity` and document it in the table?
- [ ] Does every `AppOpacity` constant in the doc match the value in
      `app_colors.dart`?

---

## 7. Typography

- [ ] If I added a new `<TypeTokens>.*` token, is it in the doc with font,
      size, weight, and color columns filled in?
- [ ] If I changed an existing token, did I update both the named-token table
      and the flat base-role table if affected?
- [ ] Is the font-by-role rule (Plus Jakarta Sans / Inter split) still accurate
      for every new token I added?
- [ ] Are dialog typography tokens (`dialogTitle`, `dialogSubtitle`, etc.)
      still current?

---

## 8. Component metrics

- [ ] If I added a new metrics class (like `AppFeedCardMetrics`), is it in the
      doc with a complete token table?
- [ ] If I changed a metric value, did I update the table and check whether
      the `outer radius > inner radius` invariant still holds?

---

## 9. Dialogs and bottom sheets

- [ ] If I added a new dialog, does it use `AppDialog.*` constants? Did I
      note any deviations?
- [ ] Are dialog metrics in the doc still current (`cardRadius`,
      `insetHorizontal`, `contentPadding`, `scrim`)?
- [ ] Is the bottom-sheet/dialog distinction still clearly stated?

---

## 10. Buttons

- [ ] If I added a new `AppButtonIntent` or `AppButtonSize` variant, is it
      documented with the correct ink color and intended use?
- [ ] Does the doc still accurately say "never use raw TextButton /
      ElevatedButton"?

---

## 11. LOCKED rules

- [ ] For each LOCKED rule that my change touches, did I verify the invariant
      still holds in code?
- [ ] If I introduced a deviation from a LOCKED rule, did I add it to the
      DOCUMENTED-EXCEPTIONS table in `docs/design-system.md` with:
      - exception name
      - which rule it violates
      - exact value
      - structural reason it cannot be tokenized away
- [ ] Does the LOCKED rule in the doc still have a rationale that accurately
      describes why the rule exists?

---

## 12. DOCUMENTED-EXCEPTIONS

- [ ] Is every intentional deviation in the code named in the
      DOCUMENTED-EXCEPTIONS section?
- [ ] Does each exception include: exception name, rule violated, exact value,
      structural reason?
- [ ] Are there any exceptions in the doc that are now obsolete (the deviation
      was resolved or tokenized properly)? If so, remove them.

---

## 13. Agent-facing rules file

- [ ] Does `.claude/rules/design-system.md` reflect all the changes above?
      The rule file and the doc must never diverge.
- [ ] Are the imperative do/don't statements in the rule file still accurate?
- [ ] If I added a new LOCKED rule, did I translate it into a concise do/don't
      statement in the rule file?

---

## 14. CLAUDE.md pointer

- [ ] Does the "Design System" section in `CLAUDE.md` still accurately name
      the three headline rules?
- [ ] If a headline rule was added or modified, is the pointer updated?
- [ ] Is the pointer still ≤ 3 lines? (Expand only into the rule file, not here.)

---

## 15. ADR

- [ ] If this change represents a significant token decision (introducing a
      new token family, locking a new invariant, changing a LOCKED rule),
      did I create `docs/adr/NNNN-<slug>.md` with context / decision /
      consequences filled in?

---

## Final gate

If any box is unchecked, the PR is **not ready to merge**. Stale design docs
are worse than none — they cause subsequent agents to deliberately violate the
correct behavior because the doc told them to.
