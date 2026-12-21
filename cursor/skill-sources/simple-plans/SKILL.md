---
name: simple-plans
description: "Use when the user asks for a simple plan, plan.md, \"plan it like grug\", or a default implementation plan. Do not use for a TDD plan, carpaccio slices, or a grilling session."
---

# Simple Plans

Turn a goal into a short `plan.md`: grug judgment, human plan. The plan is an ordered list of isolated decisions, each sized like a coherent commit, that reach a named end state.

This is the default “how do we get there” skill. It is not a review, not a grill, and not a TDD cycle catalog.

## Quick Start

1. Take what the user gave. Read the repo for what is true now.
2. Ask only if a load-bearing fact is missing. One short ask.
3. Write `plan.md` with Now, Done when, Not doing, and ordered Steps.
4. Check grain: each step is one meaningful slice a reviewer could read in the log, not a tiny chore.
5. Loop a fresh `simplify-code` subagent on the implementation `plan.md` describes. Follow **Simplify the planned implementation**.

If the user named a path, write there. Otherwise write `plan.md` in the workspace root.

## When To Use

Use this skill when:

- the user asks for a simple plan, `plan.md`, or “plan it like grug”
- they want a sequenced implementation plan and did not ask for TDD, carpaccio, or grilling
- the end state is knowable, or one short ask would make it knowable

Hand off instead of stretching this skill:

| Need | Skill |
|---|---|
| Tests as the unit of progress | `tdd-plan` |
| Idea still mush; pressure-test decisions | `grill` |
| Ultra-thin vertical slices (minutes–hours) | `elephant-carpaccio` |
| Review existing code as grug / BSSN | `grug-brain` or `bssn` |
| Plan exists; is the design more machinery than the hole | `check-design` |

Do not invent a plan when the idea is still mush. Say so and offer `grill`.

## Intake

Greedy. If the user already named the end state, write the plan.

Read the repo for “what is true now.” Do not ask what the code can answer.

Ask only when a load-bearing fact is missing: the end state, a hard constraint, or a fork that would produce two different plans. One short ask, batched. Not a questionnaire. Not one-question grilling.

If they dumped enough, proceed.

## Judgment

Each word holds unless you can point at a miss on `plan.md`. A story, a feeling, or a future caller is not a miss. Empty “this is the plan” is allowed.

- **Now** holds unless you can point at a step, seam, later job, or extra section the user did not name and the repo’s callers and tests do not have. Do not sequence speculative architecture, extra seams, or “we might need this later.”
- **Simple** holds unless you can delete a step (or split two decisions sharing a step) and still reach **Done when**. Length is not a miss until a candidate passes that test.
- **Best** holds unless a must-stay path is silent-dropped, swallowed, or the same decision is sequenced twice.
- **System** holds unless a step is a shell or TODO that does not move **Done when**.

Write in plain human prose. Do not write the plan in grug voice.

No code in the plan. No RED recipes. No phase theater. Name files only when the decision is “touch this, not that.”

## Grain

Each step is one isolated decision that could land as a commit (or a small PR) and leave the system coherent. Thin slices are the default when they are meaningful: they tell the story to reviewers, one beat per commit.

- Too small: a chore you would not name in a commit message (`add types`, then `add function`, then `add test`).
- Too big: a reviewer would say this is three decisions, or the log would hide a beat (domain object, job, trigger bundled as “the feature”).
- A behavior change and the tests that cover it are the same decision. Do not sequence "make the change" then "add tests." Covering the change is part of doing the step, not a listed follow-up. Split only when tests pin today's behavior so a later step can change structure without changing those tests.
- Sequence by dependency of decisions. Layers are fine when the layer *is* the beat.
- After each step **System** holds: working, not a shell later steps must unwind.

If a step hides two decisions, split it. If two adjacent steps are the same decision, merge them.

## Output

```markdown
# <end state in one line>

## Now
- What is true today.

## Done when
Observable end state. Not a file list.

## Not doing
The tempting extras this plan refuses.

## Steps
1. Isolated decision. Why this before the next.
2. Next isolated decision.
```

Keep Now and Not doing short. The Steps list is the plan. Number them. One thought per step.

Omit a section only when it would be empty theater. Do not add Overview, TDD Strategy, Phases, or Risk Matrices.

## Simplify the planned implementation

After `plan.md` is written, this session is the orchestrator. Loop a simplify pass on that file. Do not skip it. Do not execute the plan.

Each iteration:

1. Spawn a **fresh** subagent. Do not reuse or continue a prior simplify session.
2. Tell it to follow `simplify-code` and nothing else about how to simplify. Name the target: the implementation described in `plan.md`. The file to change is `plan.md`. Behavior is **Done when** and the user's goal. **Not doing** stays out. Do not add "leave it alone," "do nothing is valid," "earn every edit," or "already simple enough." Do not add a look-for list, a harder bar, or a second protocol. `simplify-code` is the standard.
3. When it returns, stop if it left the plan unchanged. That is `simplify-code`'s do-nothing outcome. Do not ask for that outcome in the prompt.
4. If it rewrites the plan, inspect. Keep the prior `plan.md` until you accept. Accept and loop again. Reject only when the rewrite is not desirable: it drops **Done when**, does something in **Not doing**, or turns steps into chores. That stop is rare. On reject, restore the previous `plan.md` and stop.

## Examples

**Input:** “simple plan: stop the billing page from showing the old plan for a minute after upgrade”

**Output shape:**

```markdown
# Billing page shows the new plan as soon as upgrade succeeds

## Now
- Upgrade writes the new plan to the account record.
- Billing overview reads a 60s in-process cache, so a refresh can still show the old plan.

## Done when
- After a successful upgrade, the billing overview shows the new plan on the next render without waiting for a TTL.

## Not doing
- A new cache product.
- Changing upgrade pricing or the checkout flow.

## Steps
1. Stop reading the billing overview through the 60s in-process cache so the page uses the account record that upgrade just wrote.
```

**Input:** “plan.md for extracting session checks out of legacy, no behavior change”

**Output shape:**

```markdown
# Session checks live in auth; legacy calls in; behavior unchanged

## Now
- `legacy/gatekeeper` validates sessions and `auth` imports that path.

## Done when
- Session validation lives in `auth`. `legacy` calls `auth`. Same allow/deny. `auth` does not import `legacy`.

## Not doing
- Token format, password hashing, or `authenticate()` signature changes.

## Steps
1. Pin current allow/deny with characterization tests around the gatekeeper path so the move cannot silently change who gets in.
2. Move session validation into `auth` and point `legacy` at it, leaving public signatures and allow/deny alone.
3. Cut `auth` → `legacy` imports.
```

## Guidelines

- End state first; steps exist to reach it.
- Ask once, then write. Do not stall for nice-to-have context.
- Prefer a short list of story-shaped steps over a complete-looking document. Prefer a thin meaningful slice over bundling beats so the list looks smaller.
- After writing `plan.md`, run the `simplify-code` loop. That pass preserves the design. `check-design` is the gate that can reject it. Do not fold that gate into this skill.
- If the user asked for TDD, stop and use `tdd-plan` instead of smuggling cycles into this template.
- Do not execute the plan unless the user asks.
