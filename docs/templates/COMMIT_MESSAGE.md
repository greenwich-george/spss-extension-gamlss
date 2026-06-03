# Commit message template

Smartfire uses [Conventional Commits](https://www.conventionalcommits.org/)
with a small, fixed vocabulary of types and sub-project scopes. Keep
messages short, factual, and written in the imperative mood.

## Format

```
<type>(<scope>): <subject>

<body — optional, wrapped at 72 columns, explains the *why*>

<footer — optional: issue refs, breaking-change notes, Co-Authored-By>
```

- **Subject line**: ≤ 72 characters, imperative ("fix X", not "fixes X"
  or "fixed X"), lowercase, no trailing period.
- **Body**: separated from subject by one blank line. Explain *why* the
  change is needed and what trade-offs were made — not *what* it does
  (the diff already says that).
- **Footer**: blank line, then references (`Refs #123`, `Closes #456`)
  and `BREAKING CHANGE:` notes.
- **No coding-agent signatures.** Do not add `Co-Authored-By: Claude …`,
  `🤖 Generated with [Claude Code]`, or any equivalent trailer. Human
  co-authors *may* be credited with a `Co-Authored-By:` trailer when
  they materially contributed — but by default, omit trailers.

## Types

| Type       | When to use                                                   |
|------------|---------------------------------------------------------------|
| `feat`     | User-visible new capability                                   |
| `fix`      | Bug fix — changes observable behaviour toward correctness     |
| `refactor` | Internal restructure with no behavioural change               |
| `perf`     | Performance improvement (use when that's the primary intent)  |
| `test`     | Adding or correcting tests only                               |
| `docs`     | Documentation only (`.md`, Doxygen, comments, doc-site)       |
| `build`    | Build system, CMake, dependencies, presets                    |
| `ci`       | CI pipelines, GitHub Actions, Azure Pipelines                 |
| `chore`    | Housekeeping with no source-behaviour impact (deps, warnings) |

## Scopes

Scopes are normally one or more of the sub-project roots:

`core`, `gui`, `api`, `converter`, `web`, `chat`, `legacy`

Tooling / cross-cutting scopes:

`site` (docs-site), `tooling`, `cmake`, `licensing`, `ci`

Combine with `+` when a change genuinely touches multiple sub-projects:
`fix(web+core)`, `feat(api+web)`.

Prefer a single scope when possible. If nothing fits, omit the scope:
`docs: sync repo docs with chat sub-project`.

## Subject guidelines

- Start with a verb: *add*, *remove*, *fix*, *guard*, *rename*,
  *simplify*, *extract*, *inline*, *wire*, *ship*, *harden*.
- Say what the change achieves, not what files were touched.
- Avoid vague words: *update*, *improve*, *tweak*, *cleanup*. If that's
  all you can say, the subject probably needs to be narrower.
- Don't tag the branch or PR number in the subject.

## Body guidelines

Include a body when any of these are true:

- The motivation isn't obvious from the diff (a bug report, a design
  constraint, an incident).
- The change has non-obvious trade-offs a reviewer should know about.
- The fix picks one of several possible approaches and the choice
  matters.
- The change is large enough that a summary helps a future bisect.

Keep the body terse. Two tight paragraphs beats ten bullet points.

## Examples from this repo

```
fix(gui): avoid -0.0 in Fit Domain axis coordinates
```

```
feat(api): per-user identity + quota enforcement
```

```
refactor(gui): harden floor plan tools, extract shared helpers, add 16 tests
```

```
chore: clean up resolvable build warnings across core/gui/converter

Removes unused variables/parameters, adds missing aggregate initializers
for SourceVolume fire-timeline fields, replaces deprecated Qt5
QButtonGroup::buttonClicked with idClicked, and renames the C++20-keyword
co_yield field to yield_co. Also checks the return value of system()
in run_sprinkler_case and fixes size_t sign-compare in WorkspaceManager.

All 559 core + 234 converter + 184 gui tests pass.
```

## Clean history on feature branches

Feature branches (`phase-N-*`, `dev-*`, `refactor-*`) should land as a
tight, logical commit series — not a timeline of every fix-up.

Before opening a PR:

- Squash `wip:`, `fixup!`, `typo`, and false-start commits into the
  commit they belong to (`git rebase -i` with `squash` / `fixup`).
- Split commits that mix unrelated changes.
- Each commit should build and pass Tier 1 tests on its own where
  practical — a reviewer should be able to `git log --oneline` and
  see a coherent story.
- Don't merge `main` back into the branch as a periodic sync. Only
  merge for a genuine conflict resolution, and squash it out before
  review when possible.

## Anti-patterns to avoid

| Don't                                | Do                                           |
|--------------------------------------|----------------------------------------------|
| `updated stuff`                      | `fix(core): reset AP=1e10 at gas-solid NO_SLIP faces` |
| `added dxf example`                  | `docs: add dread0 DXF example for converter tests` |
| `Fix Bug #123`                       | `fix(api): return 413 when payload exceeds quota`  |
| `WIP — don't merge`                  | Don't land WIP commits on `main`; squash locally first. |
| `fix(core): update FlowSolver.cpp`   | `fix(core): correct face flux sign in Rhie-Chow interpolation` |

## Using this as a git template

Configure once (per clone):

```bash
git config commit.template docs/templates/COMMIT_MESSAGE.md
```

Then `git commit` (without `-m`) opens your editor with this file as a
starting point — delete the guidance and write the real message.
