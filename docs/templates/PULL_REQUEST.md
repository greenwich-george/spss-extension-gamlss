# Pull request template

Smartfire PRs follow a consistent shape so reviewers can orient quickly
and future readers can reconstruct the *why* from the git log alone.

## Title

Same format as a commit subject: `type(scope): subject`, ≤ 70
characters. The title is often the same as the single commit (or lead
commit) of the branch.

Examples:

- `feat(gui): add storey creation from 2D floor plan designer`
- `fix(web+core): unwrap WASM errors and surface them in the Viewer`
- `docs: audit gap analysis, restructure roadmap, add test tracker`

## Body — required sections

```markdown
## Summary

- 1–4 bullets describing what changed and, where non-obvious, why.
- Lead with the user- or developer-visible outcome, not the file list.
- Link to the sub-project `CLAUDE.md`, roadmap, or design doc if the
  change lands a numbered phase or follows a documented plan.

## Roster delta

- One line per affected subsystem, e.g.:
  - `Mesh: I 47 → 38 g_WS reads (mesh/exosign.cpp)`
  - `Lifts: K state K0-design → K1-headers`
- If no subsystem state changed (pure docs / infra PR), write
  `- (none)`.
- The corresponding row in
  `exodus-core-v5/docs/status/SUBSYSTEM_ROSTER.md` is updated
  in the same PR.

## Test plan

- [ ] Tier 1 tests pass for every sub-project touched
- [ ] New behaviour has a unit or integration test (name it)
- [ ] Manual checks for UI / cross-process flows (list the exact clicks
      or commands a reviewer should run)
- [ ] Docs / CHANGELOG updated where user-visible behaviour changed
```

## Body — optional sections (use only when they earn their keep)

Use these when they add real information. A PR that doesn't need them
shouldn't carry empty headers.

```markdown
## Why

One or two paragraphs for motivation that isn't obvious from the
diff: the incident that triggered the fix, the constraint that ruled
out a simpler approach, the deadline driving the scope cut.

## What's in the branch

A per-area table or bullet list when the PR spans multiple
sub-projects or touches 15+ files. Useful for reviewers deciding
where to start.

## Stats

Commit count, files changed, test delta — only if the reader benefits
from the scale signal (typically: large feature branches, big
refactors).

## Deferred / Follow-ups

Explicit list of work intentionally left out, with a pointer to where
it's tracked (roadmap phase, issue, TODO in the code). Keeps reviewers
from asking about scope you've already decided to defer.

## Deploy state

For changes that are already live when the PR opens (API / web / docs
site): URLs, env-var changes, and what was verified end-to-end.
```

## Guidelines

- **Write for a reader arriving cold.** Don't assume the reviewer read
  yesterday's thread. Name files, symbols, and numbers directly.
- **Prefer specifics over adjectives.** "Test count 32 → 88" beats
  "many new tests". "Cuts Tier 1 wall 17 %" beats "significantly
  faster".
- **Check the boxes honestly.** A `## Test plan` with unchecked items
  that never get ticked is worse than a shorter, checked plan.
- **Keep the description self-contained.** Don't force reviewers to
  read linked docs to understand the change — summarise the relevant
  bits inline.
- **Don't paste compiler output or full logs.** Quote the load-bearing
  lines and link to the full log (CI run, gist) if needed.
- **No coding-agent signatures.** Don't append
  `🤖 Generated with [Claude Code]`, `Co-Authored-By: Claude …`, or any
  equivalent marker to the PR body or to commits. The PR stands on its
  content.
- **Land a clean commit series.** Before requesting review, rebase the
  branch so the history is a tight sequence of logical commits — see
  the [Clean history](COMMIT_MESSAGE.md#clean-history-on-feature-branches)
  section of the commit template.

## Examples from this repo

Good concise PR (PR #88):

```
## Summary

- Robustness fixes: guard dragIndex_ bounds in SelectTool (crash
  prevention), replace views().value(0) null pattern with
  event->widget(), add activate()/deactivate() to SelectTool for
  preview cleanup on tool switch
- DRY refactoring: extract FloorPlanConstants.hpp (15 named constants
  replacing magic numbers), shared snappedPos()/createPreview()/
  destroyPreview() helpers in IFloorPlanTool — net -17 lines across
  5 tools
- +16 tests (161 → 177): test_floor_plan_tools.cpp (11), test_wall_
  item.cpp (5)
- Docs updated: test counts in CLAUDE.md and gui/CLAUDE.md

## Test plan

- [x] gui_tests — 177 tests pass (16 new)
- [x] Build clean (no errors, no new warnings)
- [ ] Manual: load template, draw walls, test PiP swap, resize handles
```

Good long PR with `Why` + deferred list (PR #91 abridged):

```
## Summary

- api: per-user identity + quota + wall-clock watchdog + invite-token
  stopgap for SWA-less deploys. Test count 32 → 88.
- web: LoginGate + QuotaBanner + invite flow, archiveStore for
  tab-switch-resilient Viewer state, streaming archive download.
- Live: deployed to https://smartfireweb.z1.web.core.windows.net/

## Why invite tokens instead of SWA

Azure for Students' region policy blocks every SWA-supported region —
confirmed via az staticwebapp create returning RequestDisallowedByAzure
on each region the dropdown offers. The invite-token flow was built as
a stopgap with the same UX goal (per-customer access, per-user quota,
revocable) without the subscription constraint.

## Deploy state

Already live and verified end-to-end in a browser:
- Invite URL: https://smartfireweb.z1.web.core.windows.net/?invite=<uuid>
- Env vars on the Container App: SMARTFIRE_REQUIRE_IDENTITY=1, …

## Test plan

- [ ] api/build/linux-release/api_tests — all 88 green
- [ ] web/ && npm run typecheck && npm run test:unit — 57 green
- [ ] Visit invite URL, submit a default case, …
```

## Using with `gh pr create`

To make `gh pr create` pre-populate with the scaffold above, either:

1. Copy (not symlink — GitHub reads the file literally) this template
   into `.github/PULL_REQUEST_TEMPLATE.md` when the team wants GitHub
   to auto-open it in the web UI.
2. Or paste the scaffold below into the `--body` flag when creating a
   PR from the CLI.

Minimal scaffold (copy + fill in):

```markdown
## Summary

-

## Roster delta

- (none)

## Test plan

- [ ]
```
