---
name: check-design
description: >-
  Use after a plan exists and before implementation, to test whether the
  planned design is more machinery than the hole needs. Use when the user
  asks to check the design or the plan's size, or as the ship step between
  plan and build. Do not use to verify ticket claims (check-assumptions),
  to rewrite plan wording (simple-plans), or to review shipped code
  (pare-code, simplify-code, grug-brain, bssn).
---

# Check Design

A plan can be faithful to a real problem and still be an order of magnitude bigger than the hole. Before anyone builds, name the hole, name the machinery, and test whether the extra pieces are required.

This runs after `simple-plans` and before `draft-pr`. It does not plan, edit code, rewrite `plan.md`, or post anywhere.

## Quick Start

1. Read the plan. Name the hole in one sentence: what is missing today for **Done when**.
2. List the machinery the plan adds (new types, queues, restores, locks, splits, trackers).
3. For each piece, try to delete it. If **Done when** still holds, it does not fit.
4. Report a verdict per piece, then one of: proceed, restart, or ask.

## What counts

Read the plan, the code it names, and the write site of any resource it coordinates. Pull out statements like these:

| Kind | Looks like | Test with |
| --- | --- | --- |
| Hole size | a missing call, a missing authorize, a missing guard | One sentence: what is absent today. Not the technique. |
| Contention | a queue, lock, restore, idle-wait, or source/dest split around a "shared" resource | Read the **write site**. Is the resource exclusive? Cookies: Path, Domain, Name. CORS, cache, CSP, auth: the service that sets the header. |
| Already there | the plan protects or re-solves a path that already works | Read that path on `main`. If it already survives the new work, the plan should not wrap it. |
| Extra failure | a coordinator that can fail in a way `main` cannot | Delete it on paper. If `main` already survives that case, the coordinator is new risk, not a fix. |
| One-shot | a reconstruct, replay, or restore engine for one customer, one incident, that comes out after it runs | If the operations can be named as a list (known rows to move or fix) and that list still hits **Done when**, the engine does not fit. Write the list from the log or a dump; do not ship a walker. A series you still have to compute is not that list. |
| Extra type | a new type, shell, or builder so two existing paths share construction | If pointing one path at the other still hits **Done when**, the new type does not fit. Prefer the existing service or type, not a new shell. |

A queue, restore, or phase split is a contention claim. Do not take exclusivity from a 403, a timeout, or a plausible story. Read the setter. The setter is often another repo. Restore there means putting a swapped resource back, not a data restore.

`simple-plans` already looped `simplify-code` on this file. That pass preserves the design. This skill can reject the design.

## Load-bearing

For each piece of machinery, ask what happens if it is gone.

- **Done when** still holds: it does not fit. Name the smaller job.
- **Done when** fails: it fits. Keep it.
- You cannot tell: unknown.

A feeling that the plan is "large" is not a miss. **Doesn't fit** only when you can name a smaller job that still hits **Done when**.

## Evidence

Evidence is something observed in this session: the plan, code you read, output you ran, a result Drew gave you. Not evidence: the plan saying the resource is shared, an earlier agent saying it, a plausible story.

- Read-only. Do not edit `plan.md`.
- Test the piece, not its neighbor. Ask what you would see if it were unnecessary, and look for that.
- When the write site is another service, read that setter. If you cannot, **Unknown**, and give the exact path or command.

## Verdicts

- **Fits**: deleting it would miss **Done when**, and any contention you tested holds.
- **Doesn't fit**: you named a smaller job that still hits **Done when**.
- **Unknown**: you could not test it. Say what would settle it.

Unknown and load-bearing is a stop, not a pass.

## Report

Keep it short. The hole in one sentence, a table for the load-bearing pieces, then the call:

```markdown
**Hole:** one sentence. What is missing today.

| Piece | Source | Verdict | Evidence |
| --- | --- | --- | --- |

**Call:** proceed | restart | ask
```

- **Proceed** only when every load-bearing piece fits. Build may start.
- **Restart** when one doesn't fit. The call line names the smaller job in one or two sentences, and names the rejected machinery in one clause. Do not write the new plan.
- **Ask** when one is unknown. Give the exact path, query, or command.

Then stop. Do not rewrite `plan.md`. Do not start `ship` or `draft-pr`. `ship` is the caller that restarts. Standalone, Drew decides.

## Example

**Plan:** authorize the source article cookie, restore the destination cookie, queue overlapping pastes, and split fetch vs destination upload, because authorizing the source replaces the destination cookie.

**Hole:** pasted images from another article 403 because that article was never authorized.

| Piece | Source | Verdict | Evidence |
| --- | --- | --- | --- |
| Restore dest after source authorize | Now | Doesn't fit | `authorize-cookie.js` sets `Path=/assets/<account>/<lessonRootId>/`; cookies coexist |
| Queue overlapping pastes | step 2 | Doesn't fit | no exclusive resource; dest images already load during a foreign fetch |
| Split fetch vs dest upload | step 3 | Doesn't fit | dest cookie never left; split is new failure surface |

**Call:** restart. The work is: authorize each distinct foreign article once, in parallel, at the start of image migration, and remember successes. Do not build: dest restore, a global queue, or a source/dest pipeline split.

## Guidelines

- Check few pieces, well. The extras that a 50-line version would drop beat a tour of every step.
- Do not re-check the ticket. That is `check-assumptions`. Do not sample whether a log or dump has a field.
- Do not polish wording or merge steps. That is `simple-plans`.
- A new name or flag that splits two meanings of an existing option is not a miss.
- Restart when the smaller job is a different shape: no engine, no extra type, no queue or restore, no custom enqueue. Do not restart to drop a helper extract, a flag name, a spec, or a cap on a one-off.
- Skip the whole thing when the plan is already the smaller job, and say so.
