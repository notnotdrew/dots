# Implement boundary

After discover selects a find, the coordinator runs a thin-check in the
registered checkout. A thin find opens a visible Herdr workspace and prompts
that agent to follow `ship`. The LaunchAgent does not implement, push, open a
draft, review, fix, ping, or clean up the checkout.

## Thin-check first

- Run the existing thin-check in the registered checkout, not in a worktree
- A fresh agent writes `.inchworm/plan.md` or `not_thin`. It does not follow
  `simple-plans`. It does not implement
- `not_thin` marks the find `too_large` and stops: no workspace, day unstamped
- A planner that exits non-zero or writes neither file is `deferred`, not
  `too_large`

## Herdr workspace

- Create the checkout with herdr (`worktree create --path --no-focus`), not
  Worktrunk and not the workspace skill
- Branch name: `<branch_prefix>/<slug>-<YYYYMMDD>` (see [authored-output](authored-output.md); date from `INCHWORM_NOW` / today)
- Path is beside the registered checkout: `<repo>.<branch>` with `/` in the
  branch name replaced by `-`
- Base from the freshly fetched trunk, `origin/<base_branch>`
- Trust the checkout, start a cursor agent (`--kind cursor --approve-mcps`),
  and prompt it to follow `ship` with the find
- Stamp `last_run_date` when that prompt lands. A failed open does not stamp;
  a later tick retries
- Never pass `--yolo`, `--force`, or `--trust`

`origin` missing, `git fetch origin --prune` failing, herdr missing, or the
trunk unresolvable is caught by preflight before progress is recorded (see
[discover-boundary](discover-boundary.md)).

## Deterministic fixtures (`INCHWORM_IMPLEMENT_FIXTURE`)

| Value | Behavior |
| --- | --- |
| `success` | Skip the thin-check, open the Herdr workspace, stamp when the prompt lands |
| `fail` | Do not open a workspace; leave the find open; do not stamp |
| `too_large` | Mark find `too_large`; no workspace |
| unset | Fresh thin-check in the registered checkout, then a Herdr ship handoff |

## Failure / no second pick

`too_large` is a correct result, not a fallback: if you cannot bound who inherits the retry, fail, or report policy, or the safe version needs that seam moved first, end the day without a workspace (see [shared-seam](shared-seam.md)).

On failure (planner non-zero, missing plan, `too_large`, or a Herdr open that
does not land the prompt):

- Do **not** stamp `last_run_date`
- Do **not** pick a second find in this process. Clear progress so a later tick can pick again
- A failed Herdr open leaves the find `open` so a later tick retries the workspace
- Alert the human for a judged thin-check failure (planner non-zero or missing plan). A failed open is retryable and does not alert

Whether the find keeps its place depends on who failed, because the next tidy drops `deferred`:

| Failure | Find status | Why |
| --- | --- | --- |
| Agent non-zero or missing plan | `deferred` | The attempt reached the selected find but did not complete |
| `too_large` / `not_thin` | `too_large` | A correct result (see [shared-seam](shared-seam.md)) |
| Herdr open failed | `open` | The workspace never landed; a later tick retries |
| No herdr / no origin / no trunk | `open` | Preflight failed before the find was judged |

## Forbidden

- Never pass `--yolo`, `--force`, or `--trust` to the agent
- Never invoke the workspace skill
- Do not implement, leftover-commit, squash, push, draft PR, Standard-review, fix, ping, or clean up the checkout from the LaunchAgent
