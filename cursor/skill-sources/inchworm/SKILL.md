---
name: inchworm
description: Coordinator-first daily create-window runner for inchworm finds (scouts → curator → pick → thin-check → Herdr ship handoff). Use when running inchworm, curating finds.md, or picking the next open find.
disable-model-invocation: true
---

# Inchworm

Coordinator skill for the inchworm daily create-window runner.

## North star

When a find is not an easy change, inchworm's job is to notice that. The destination is Kent Beck's sequence: make the change easy (caution: this may be hard), then make the easy change — one thin, behavior-preserving PR per day until the original find *is* the easy change. Today's runner cannot park the original and pick only the next extract slice (identity would collapse them; tidy drops `too_large`; pick has no "blocked on"), so the stop is `too_large`. This paragraph is not permission to extract and ship policy in one sitting, to keep a seam-move find in the open backlog, or to spend the day on a leftover-write cleanup inside a region the tree already marked provisional.

## Keep the coordinator small

Run `inchworm run` or `inchworm now`; do not reproduce the pipeline in the
current agent session. The shell process owns orchestration and durable state.
Each scout and thin-check starts in a fresh agent context and returns through
files. The coordinator keeps only the selected find, the thin-check result, and
the Herdr handoff.

After a find is selected:

1. A fresh agent runs a short thin-check prompt in the registered checkout and
   writes `.inchworm/plan.md` or `not_thin`. It does not follow
   `simple-plans`. It does not implement.
2. `not_thin` marks the find `too_large` and stops: no workspace.
3. A thin find opens a visible Herdr workspace the way fallout does (`--path`,
   `--no-focus`), starts a cursor agent there, and prompts it to follow `ship`
   with the find. The day stamps when that prompt lands. A failed open does
   not stamp.

The LaunchAgent does not itself plan (beyond the thin-check), implement,
leftover-commit, squash, push, draft PR, Standard-review, fix, ping, or clean
up the checkout. It never invokes the workspace skill.

## Scope (discover → thin-check → Herdr ship handoff → schedule)

LaunchAgent ticks call gated `inchworm run`. `inchworm now` is the same core without the weekday / create-window / same-day / blocking-draft gates.

On an eligible `inchworm run`:

1. Preflight before spending anything: `herdr`, `origin`, a successful `git fetch origin --prune`, a resolvable trunk (`origin/<base_branch>`, default `main`). A failure here is a day that never started — no progress, no stamp, no scouts, no find touched, alert the human, and the next tick in the window retries (see [discover-boundary](references/discover-boundary.md))
2. Record progress (`state.progress`, find, date, pid). A later tick skips while that pid is alive. A dead pid or a previous day is cleared. `last_run_date` is set when the ship prompt lands, or when discover selects nothing
3. Ensure the finds directory for the repo path hash
4. Run today's scout. Weekdays rotate one source: Monday smell, Tuesday backlog, Wednesday lint, Thursday errors, Friday slow. Skip it when `finds.md` already has an open find from that source, then pick the best open find from any source. A weekend `inchworm now` uses smell. Fixtures (`INCHWORM_SCOUT_FIXTURE_DIR`) still load every source file. The slow scout uses `pup` against Datadog APM.
5. Curator merges candidates into `finds.md`, then tidies (drop `deferred`/`too_large`; cap open at 20)
6. Pick the highest-priority open find (lowest rank)
7. If none: **stop** — no thin-check, no workspace
8. If selected: run a fresh thin-check in the registered checkout. The short prompt writes `.inchworm/plan.md` or `not_thin`. It does not follow `simple-plans`. `not_thin` marks the find `too_large` and does not open a workspace.
9. A thin find opens a visible Herdr workspace on branch `<branch_prefix>/<slug>-<YYYYMMDD>` based on the freshly fetched trunk (`herdr worktree create --path --no-focus`). Trust the checkout, start a cursor agent, and prompt it to follow `ship` with the find. Stamp the day when the prompt lands. A failed open does not stamp; a later tick retries.
10. On thin-check failure: the same process does not pick a second find. Clear progress, do not stamp the day, and alert the human. A later tick may pick again. A `not_thin` plan marks the find `too_large` and also leaves the day unstamped.

Never pass `--yolo`, `--force`, or `--trust` to any agent. Never invoke the workspace skill.

## Everything a reviewer sees is the author's own work

Branch names the coordinator creates carry no trace of the runner. Commits and PR copy belong to the ship agent. See [authored-output](references/authored-output.md).

## Schedule (LaunchAgent)

LaunchAgent `com.inchworm` owns the weekday create-window schedule (hours 8–15, every 30 minutes; no work at or after 16:00). See [launchd-install](references/launchd-install.md).

## Roles

- **Scout** — propose candidates (see [scout-prompts](references/scout-prompts.md))
- **Curator** — merge/dedupe into durable `finds.md` (see [curator-prompt](references/curator-prompt.md))
- **Pick** — choose one open find or report none (see [discover-boundary](references/discover-boundary.md))
- **Planner** — short thin-check prompt in the registered checkout; writes `.inchworm/plan.md` or `not_thin`. It does not follow `simple-plans`. `not_thin` skips the workspace and marks `too_large`
- **Ship workspace** — a visible Herdr agent follows `ship` with the find (see [implementer-prompt](references/implementer-prompt.md))
- **Coordinator** — owns thin-check, Herdr open, ship prompt, and the day stamp (see [implement-boundary](references/implement-boundary.md))
- **Human review** — `inchworm review` sits on a Worktrunk checkout of an open draft for discussion after a relic sweep, a pass that removes Rails loading and N+1 specs, and an adequacy check (did the change go far enough, or is it a nibble in dead code?) (see [human-review](references/human-review.md))

## References

- [authored-output](references/authored-output.md)
- [candidate-schema](references/candidate-schema.md)
- [finds-format](references/finds-format.md)
- [repo-config](references/repo-config.md)
- [shared-seam](references/shared-seam.md)
- [scout-prompts](references/scout-prompts.md)
- [curator-prompt](references/curator-prompt.md)
- [discover-boundary](references/discover-boundary.md)
- [implement-boundary](references/implement-boundary.md)
- [human-review](references/human-review.md)
- [launchd-install](references/launchd-install.md)
