# Pull request template

PRs follow a consistent shape so reviewers can orient quickly and future readers
can reconstruct the *why* from the git log alone.

## Title

Same format as a commit subject: `type(scope): subject`, ≤ 70 characters —
often the same as the branch's lead commit.

Examples:
- `feat(dialog): add custom dialog for STATS GAMLSS`
- `fix(worker): silence gamlss singular-Hessian noise in the Viewer log`
- `docs: restructure docs and add install/usage guides`

## Body — required sections

```markdown
## Summary

- 1–4 bullets: what changed and, where non-obvious, why.
- Lead with the user- or developer-visible outcome, not the file list.

## Test plan

- [ ] `Rscript validation/test_worker_local.R` passes (for worker changes)
- [ ] New behaviour has a test or a validation example (name it)
- [ ] SPSS round-trip confirmed where behaviour changed (which examples)
- [ ] Docs updated where user-visible behaviour changed
```

## Body — optional sections (only when they earn their keep)

```markdown
## Why

Motivation that isn't obvious from the diff: the bug report, the constraint
that ruled out a simpler approach, the decision being made.

## Deferred / Follow-ups

Work intentionally left out, with a pointer to where it's tracked (a ROADMAP
phase, an issue, a TODO).
```

## Guidelines

- **Write for a reader arriving cold.** Name files, symbols, and numbers
  directly; don't assume the reviewer read yesterday's thread.
- **Prefer specifics over adjectives.** "deviance 4770.99 matches the R
  reference" beats "results look right".
- **Check the boxes honestly.** An unchecked plan that never gets ticked is
  worse than a shorter, honest one.
- **Keep it self-contained.** Summarize the relevant bits inline rather than
  forcing reviewers to read linked docs.
- **No coding-agent signatures** in the PR body or commits.
- **Land a clean commit series** — see
  [COMMIT_MESSAGE.md](COMMIT_MESSAGE.md#clean-history-on-feature-branches).

## Example

```markdown
## Summary

- Fixes `Invalid value for keyword: DIST:ga` on Windows: SPSS lower-cases
  keyword values, but the spsspkg value lists were upper-case, so every
  family/smoother keyword was rejected and the run halted.
- Value lists made lower-case; the worker upper-cases them back for gamlss.

## Test plan

- [x] Worker fits with lower-case inputs (`bct`/`pb`/`ga`) → reference deviances
- [x] Upper-case unit suite still passes
- [ ] Confirmed on the next Windows run
```

## Auto-populating `gh pr create`

To have GitHub pre-fill this scaffold, copy the **Required sections** block into
`.github/PULL_REQUEST_TEMPLATE.md`, or paste it into the `--body` flag when
creating a PR from the CLI.
