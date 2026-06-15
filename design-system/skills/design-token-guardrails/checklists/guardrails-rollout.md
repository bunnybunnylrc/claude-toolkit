# Guardrails Rollout Checklist

Advisory → blocking in three phases. Do not skip phases — promoting to blocking on a dirty codebase will block every PR until the backlog is clear, which creates pressure to revert the gate entirely.

---

## Phase 0: Baseline (before installing the script)

- [ ] Run `design-token-audit` to produce the violation inventory.
- [ ] Record the total violation count per rule (R1–R6) in a comment on the migration <ISSUE_TRACKER> ticket.
- [ ] Confirm ripgrep is available in CI (`rg --version`).
- [ ] Add ripgrep to the CI image or install step if missing:
      ```yaml
      - run: brew install ripgrep       # macOS runners
      - run: sudo apt-get install -y ripgrep  # Ubuntu runners
      ```

---

## Phase 1: Advisory (week 1+)

**Goal:** Violations are visible but builds do not fail. Engineers learn the rules without being blocked.

- [ ] Copy `templates/check-design-tokens.sh` to `.claude/scripts/check-design-tokens.sh` in the repo.
- [ ] Make it executable: `chmod +x .claude/scripts/check-design-tokens.sh`.
- [ ] Add the advisory CI step (no `BLOCKING=true`):
      ```yaml
      - name: Design token guardrails (advisory)
        run: bash .claude/scripts/check-design-tokens.sh
      ```
- [ ] (Optional) Add the advisory pre-commit hook so engineers see violations locally:
      ```bash
      #!/usr/bin/env bash
      bash .claude/scripts/check-design-tokens.sh
      ```
      Install via `.git/hooks/pre-commit` or your hook manager (lefthook / husky).
- [ ] Merge this setup PR. Every subsequent PR will now print a violation report in CI logs.
- [ ] Monitor the violation count in each PR's CI log. Do not require authors to fix violations yet — observe which rules fire most.

---

## Phase 2: Cleanup PR

**Goal:** Drive violation count to zero before enabling blocking mode.

- [ ] Create a dedicated cleanup PR (or a series of small PRs if the count is large).
  - Fix R1–R3 violations first — they have the highest design-drift risk.
  - Fix R4 violations next (radius).
  - Fix R5 violations (raw button widgets).
  - Hold R6 (opacity literals) until the most-common values are tokenised; then fix.
- [ ] Use the advisory script output (`bash .claude/scripts/check-design-tokens.sh`) as your work list.
- [ ] For each fixed file, re-run the script to confirm the count drops.
- [ ] Do not mix cleanup with feature work in the same PR — reviewers cannot tell which changes are intentional.
- [ ] Before merging the cleanup PR, run the script in blocking mode locally to confirm zero exits:
      ```bash
      BLOCKING=true bash .claude/scripts/check-design-tokens.sh
      echo $?   # must be 0
      ```
- [ ] Merge cleanup PR. Violation count is now 0.

---

## Phase 3: Blocking (permanent)

**Goal:** Any new violation fails CI immediately, before it can accumulate into a backlog.

- [ ] Update the CI step to use blocking mode:
      ```yaml
      - name: Design token guardrails
        run: BLOCKING=true bash .claude/scripts/check-design-tokens.sh
      ```
- [ ] Merge. CI is now a hard gate.
- [ ] Announce to the team: violations in feature PRs will fail CI. Engineers must fix violations in the same PR that introduces them.
- [ ] Update `CLAUDE.md` or the design-system section in project docs to note that the check is active.

---

## Maintaining the gates

**When to add a new rule:**
- A pattern that was not caught before starts appearing in PRs.
- Run the new rule in advisory mode (add it without `BLOCKING=true`) for one sprint.
- Confirm zero violations in `main` before promoting to blocking.

**When to modify the allowlist:**
- A legitimate new leaf widget in `<WIDGETS_DIR>/` needs to use a raw value as part of its contract.
- Add the file path to the `ALLOWLIST` array in `check-design-tokens.sh` and document why in a comment.
- Do not add feature-layer files to the allowlist — that defeats the purpose.

**When a rule produces false positives:**
- Narrow the regex before widening the allowlist.
- If the false positive is structural (a legitimate pattern the regex cannot distinguish), add a `# design-token-ok` inline comment convention and filter it with `--glob` or a `grep -v` pipe in the script.

---

## Rollback

If blocking mode must be reverted temporarily:

```yaml
# CI: flip back to advisory
- name: Design token guardrails (advisory)
  run: bash .claude/scripts/check-design-tokens.sh
```

File a ticket (`<triage-label>`) explaining why the gate was reverted and what must happen before re-enabling it.
