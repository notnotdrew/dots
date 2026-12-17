# Authored output

Branches, commits, and pull requests are the author's own work. A reviewer opening the PR should see a change someone made, with a reason.

The name `inchworm` never appears as a word in a branch name the coordinator creates, a commit message, or a PR title. Bare `inchworm`, `inchworm:`, and `by inchworm` count; path-shaped mentions do not (`.inchworm/…`, `.inchworm.yml`, `bin/inchworm`, `…/inchworm` as a path component). `inchworm/…` at the start of a branch name still counts. Console logs may say `inchworm:`.

The LaunchAgent opens a Herdr workspace and prompts `ship`. Commits and PR copy belong to that agent.

## Branch names

`<branch_prefix>/<slug>-<YYYYMMDD>`, e.g. `drew/export-500s-retryable-20260819`.

The prefix comes from `.inchworm.yml` `branch_prefix`, else `git config user.name`, else the local part of `user.email`. `INCHWORM_BRANCH_PREFIX` overrides both. The test harness unsets it unless a test exported it.

The date suffix does real work: it keeps a rerun on its own branch, and it is how the draft gate tells a generated branch from one the human cut by hand.

## Commits and pull requests

`ship` owns the commits and the draft PR. Write as the engineer making the change. Never mention the daily runner, prompts, agents, or automation in the commit, the title, or the body.
