# Commit message template

This project uses [Conventional Commits](https://www.conventionalcommits.org/)
with a small, fixed vocabulary of types and scopes. Keep messages short,
factual, and in the imperative mood.

## Format

```
<type>(<scope>): <subject>

<body — optional, wrapped at 72 columns, explains the *why*>

<footer — optional: issue refs, breaking-change notes>
```

- **Subject line**: ≤ 72 characters, imperative ("fix X", not "fixes"/"fixed"),
  lowercase, no trailing period.
- **Body**: separated by a blank line. Explain *why* — the motivation and any
  trade-offs — not *what* (the diff shows that).
- **Footer**: blank line, then references (`Refs #123`, `Closes #456`) and
  `BREAKING CHANGE:` notes.
- **No coding-agent signatures.** Do not add `Co-Authored-By: Claude …`,
  `🤖 Generated with [Claude Code]`, or any equivalent trailer. Human
  co-authors *may* be credited with `Co-Authored-By:` when they materially
  contributed.

## Types

| Type | When to use |
|------|-------------|
| `feat` | User-visible new capability |
| `fix` | Bug fix — changes observable behaviour toward correctness |
| `refactor` | Internal restructure with no behavioural change |
| `perf` | Performance improvement (primary intent) |
| `test` | Tests / validation harness only |
| `docs` | Documentation only |
| `build` | Bundle/packaging, dependencies |
| `ci` | CI pipelines |
| `chore` | Housekeeping with no source-behaviour impact |

## Scopes

Optional; use one of the sub-areas when a change is clearly localized:

`worker` (`src/STATS_GAMLSS.R`), `syntax` (`src/STATS_GAMLSS.xml`), `dialog`,
`validation`, `docs`.

Omit the scope when nothing fits or the change is cross-cutting
(`docs: …`, `chore: …`).

## Subject guidelines

- Start with a verb: *add, remove, fix, guard, rename, simplify, wire, ship*.
- Say what the change achieves, not which files were touched.
- Avoid vague words (*update, improve, tweak, cleanup*); if that's all you can
  say, narrow the subject.

## Body guidelines

Include a body when the motivation isn't obvious from the diff, the change has
non-obvious trade-offs, it picks one of several approaches, or it's large enough
that a summary helps a future bisect. Keep it terse — two tight paragraphs beat
ten bullets.

## Examples

```
fix(syntax): lower-case keyword value lists for SPSS parsing
```

```
feat(worker): wrap continuous terms in pb() when SMOOTH=PB
```

```
test: add Windows round-trip harness and test plan
```

```
fix(worker): bind data by name so vcov() can re-evaluate the fit

gamlss's vcov()/term.plot() look up `data` by name from the stored call,
so passing a data frame by value breaks them. Bind it in the global env
under a unique name for the duration of the fit and reference it as a
symbol; remove it on exit.
```

## Clean history on feature branches

Land a tight, logical commit series — not a timeline of every fix-up.
Before opening a PR: squash `wip`/`fixup`/typo commits into where they belong,
split commits that mix unrelated changes, and make sure each commit's worker
unit test (`validation/test_worker_local.R`) passes where practical.

## Anti-patterns

| Don't | Do |
|-------|----|
| `updated stuff` | `fix(worker): skip sigma.formula for 1-parameter families` |
| `added test` | `test: complete R reference for examples 2-4` |
| `Fix bug` | `fix(syntax): accept lower-cased DIST keyword values` |
| `WIP — don't merge` | Squash WIP locally before review. |

## Using this as a git template

```bash
git config commit.template docs/templates/COMMIT_MESSAGE.md
```

Then `git commit` (without `-m`) opens your editor pre-filled — delete the
guidance and write the real message.
