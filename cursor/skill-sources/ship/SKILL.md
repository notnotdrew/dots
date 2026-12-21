---
name: ship
description: >-
  Builds one draft pull request from a prompt after checking the prompt's
  assumptions and the plan's design, then runs an isolated antagonistic
  test review, a pare, and two simplify passes, and folds that cleanup
  into history with a force-push. Use when the user says "ship it"
  or "build it", invokes /ship or /build, or asks to plan a change and ship
  it through that cleanup.
disable-model-invocation: true
---

# Ship it

You are the coordinator. You do not check assumptions, check design, plan, implement, review, pare, simplify, or edit history.

The user's message after the invocation is the prompt. If there is no prompt, ask for it once and stop.

Each step is one fresh general-purpose subagent. Never resume one. Run the steps in order, and wait for each to finish. If a step fails or returns a question, stop and relay it. A `restart` call from step 2 is not a question: follow that step.

The handoff is the whole instruction. Name the skill, the one artifact for that step, and the limit below. Do not open the plan or the diff, and do not paste the skill body, a previous subagent's reasoning, rejected alternatives, review notes, or your judgment about the code. Steps 4 through 7 return only whether the worktree changed. Step 0 returns only its table and call, and nothing from it goes into a later handoff. Step 2 returns only its table and call. On restart, the smaller job is the new prompt; do not pass the rejected plan, the table, or the old steps into the next loop.

Skills that launch their own subagents keep that inner sequence. Do not flatten it into this list, and do not tell a skill to skip, reorder, or rewrite its own subagents.

Before step 0, note paths that are already dirty. Every subagent leaves those paths, and `plan.md`, untouched and uncommitted. Note whether this ship is already a restart.

## Steps

0. **Check assumptions.** Follow `check-assumptions` on the user's prompt, and the ticket it links. Read-only: it edits, commits, and posts nothing. Return the table and the call. On `proceed`, go to step 1. On `change direction` or `ask`, stop and relay the table and the call, including any query for Drew to run. Do not plan around a false or unknown load-bearing claim.

1. **Plan.** Follow `simple-plans` on the user's prompt. Do not implement. Return the plan path. If that skill needs a load-bearing fact, return the question and stop.

2. **Check design.** Follow `check-design` on that plan path and the user's prompt. Read-only: it edits, commits, and posts nothing. Return the table and the call. On `proceed`, go to step 3. On `ask`, stop and relay the table and the call, including any path or command for Drew to run. On `restart`: if this ship has not already restarted, the original prompt plus the call's smaller job and "do not build" clause is the new prompt. Discard the plan. Start at step 0. If this ship has already restarted once, stop and relay both design tables.

3. **Draft PR.** Follow `draft-pr` on that plan path, through verify and `--force-with-lease`. Do not wait for user review. Return the PR URL, branch, base, commit list, and checkout path. Leave `plan.md` untracked.

4. **Mutation tests.** In that checkout, follow `mutation-tests` on the new and changed examples on that branch. Leave edits unstaged. Do not commit or push.

5. **Pare.** In that checkout, follow `pare-code` on the branch diff, including uncommitted edits. Leave edits unstaged. Do not commit or push.

6. **Simplify.** In that checkout, follow `simplify-code` on the branch diff, including uncommitted edits. Leave edits unstaged. Do not commit or push.

7. **Simplify again.** A new subagent with the same handoff as step 6, and nothing about what step 6 decided.

8. **Fold.** Follow "Fold review fixes into history" in `draft-pr` for the uncommitted cleanup only. Put each change in the commit that introduced the behavior it edits. Do not add a trailing cleanup commit. Re-verify, then force-push that feature branch with `--force-with-lease`. Never force-push `main` or `master`. Update the draft PR title or description if its meaning changed. Do not wait for user review. If the only uncommitted paths are `plan.md` and the pre-existing dirty files, do not rewrite history or push. Return the PR URL and commit list.

## Done

Reply with the PR link and the commit list. Then wait for the user.

## Example

**Input:** `/ship` PRO-1234, accounts with a bad `time_zone` raise in the PDF date helpers

**Output:** No PR. Step 0 returns that the claim "accounts with a bad `time_zone` exist" is unknown, with the production query for Drew to run. The coordinator relays it and stops.

## Example

**Input:** `/ship` stop the billing page from showing the old plan for a minute after upgrade

**Output:** A draft PR whose commits follow the plan. If the cleanup edits changed code, those edits are inside the commits they belong to, and the feature branch is force-pushed with lease. The reply is the PR link and the commit list.

## Example

**Input:** `/ship` PRO-10227, copying a section between articles fails to import images

**Output, first loop:** Step 2 returns `restart`. The work is authorize each foreign article once. Do not build a dest restore, a global queue, or a source/dest split.

**Output, second loop:** A draft PR for that smaller job. One automatic restart. A second `restart` stops and relays both design tables.
