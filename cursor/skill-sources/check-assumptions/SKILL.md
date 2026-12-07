---
name: check-assumptions
description: "Use before planning or building from a ticket, bug report, request, or claim, or in a pull request review of a PR that states a problem as its reason, to verify that the problem is real and that the fix fits. Do not use for a task whose premise Drew already verified, or to diagnose a production report (diagnose)."
---

# Check Assumptions

A ticket, a report, a review comment, and Drew's own prompt all state things as fact. Some of them were guessed. Before any plan, find the claims the work rests on, test the ones that would change the work if false, and report what held.

This runs before `simple-plans`. It does not plan, edit code, or post anywhere.

## Quick Start

1. List the claims the task takes for granted.
2. Keep the load-bearing ones: if it were false, the work would change shape or not be needed.
3. Test each with evidence you can observe now. The cheapest test first.
4. Report a verdict per claim, then one of: proceed, change direction, or ask.

## What counts as a claim

Read the prompt, the ticket (comments and links too), and the code it points at. Pull out statements like these:

| Kind | Looks like | Test with |
| --- | --- | --- |
| Occurs | "X breaks", "bad data exists", "users hit Y" | Data, logs, error tracker, a repro |
| Cause | "because of Z" | Read the path; reproduce with Z removed |
| Still open | "X is missing", "nobody handles Y" | Current `main`, `git log`, open PRs, linked tickets |
| Reach | "these four call sites", "only admins" | Search for callers and consumers |
| Fix fits | "add a validation", "fall back to default" | Does it remove the stated problem, or only hide it? |
| Named things | a flag, method, column, or version | Does it exist, and does it do what the text says? |

A claim hides in the title and in the goal sentence too: "so an invalid value cannot raise" assumes invalid values exist.

## Load-bearing

For each claim, ask what changes if it is false.

- Nothing changes: skip it.
- The scope, the fix, or the need changes: test it.
- A reactive fix (handle bad data) becomes a preventative one (stop bad data), or the work is not needed: the claim is load-bearing, and often the premise of the whole ticket.

When the ticket proposes a check, such as "verify in the DB first", that claim is load-bearing by the ticket's own words. Do it.

## Evidence

Evidence is something observed in this session: code you read, output you ran, a result Drew gave you. Not evidence: the ticket saying it, an earlier agent saying it, a plausible story, or your memory of how the code works.

- Read-only. Run no write, migration, or backfill to test a claim.
- Test the claim, not its neighbor. Ask what you would see if it were false, and look for that.
- You usually cannot reach production. When the evidence lives there, write one read-only query or command, give it to Drew, and stop until he returns the output. Write it so it also catches the near-miss cases (blank versus nil, other spellings, soft-deleted rows).
- Local state describes this machine, not production.

## Verdicts

- **Holds**: you saw it.
- **False**: you saw it fail.
- **Unknown**: you could not test it. Say what would settle it.

Unknown and load-bearing is a stop, not a pass.

## Report

Keep it short. A table for the load-bearing claims, then the call:

```markdown
| Claim | Source | Verdict | Evidence |
| --- | --- | --- | --- |

**Call:** proceed | change direction | ask
```

- **Proceed** only when every load-bearing claim holds. If a plan follows, start its "Now" from the verified list.
- **Change direction** when one is false. Say what the work becomes, in one or two sentences, and what in the ticket no longer applies. Do not plan it.
- **Ask** when one is unknown. Give the exact query or question.

Then stop. Drew decides whether the new direction goes to a plan, and whether the ticket needs correcting. Draft any ticket or PR comment in chat; never publish it.

## In a PR review

`pr-review` runs this on the premise of a pull request. The claims come from the PR title and body, the linked ticket as the gatherer recorded it, commit messages, and code comments. Test whether the problem the PR says it fixes is real, and whether the fix addresses it or only hides it. The code and tests are not the subject; another reviewer owns those.

A review runs unattended and writes no comment, so the verdicts return in the review's own shapes:

- **False**: a `CandidateFinding` for Purpose, proposed as blocking. `Evidence` is what you saw. `FixDirection` is what the PR should be instead.
- **Unknown, load-bearing**: a `CoverageGap` for Purpose, `State: unreviewed`, `Material: yes`, `EscalateReadiness: no`. `Remediation` is the exact read-only query or command for Drew to run, then a re-review.
- **Holds**: no record. List the claim under `CompletedCoverage`.

Do not make a candidate out of an unknown claim.

## Example

**Prompt:** "PRO-1234: an account with an unrecognized `time_zone` raises in the PDF date helpers. Add a resolver that falls back to the default."

| Claim | Source | Verdict | Evidence |
| --- | --- | --- | --- |
| Accounts with an unrecognized `time_zone` exist | title | Unknown | Needs production data |
| An unrecognized name raises in the helpers | body | Holds | `TimeZone["Pafific"]` is `nil`; `in_time_zone("Pafific")` raises |
| Nothing already validates `time_zone` on write | implied | Holds | No validation on `Account`; the API permits any string |
| A fallback fixes it | body | Holds, but hides typos | Bad names silently take the default zone |

**Call:** ask. Run `Account.where.not(time_zone: nil).group(:time_zone).count.reject { |n, _| n.present? && ActiveSupport::TimeZone[n] }` in production. If it is empty, no data is broken, and the work is to stop bad names from being saved, not to tolerate them.

## Guidelines

- Check few claims, well. Three load-bearing claims beat fifteen checked boxes.
- Do not turn this into a review of the plan or the code. It is about what the work assumes.
- Skip the whole thing when the claim is already verified in the prompt, and say so.
