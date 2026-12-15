---
name: state-the-obvious
description: >-
  Finds the one plain fact a branched conversation is hanging off, and
  talks as if Drew is missing it. Use when the user asks to state the
  obvious, has lost the plot among many branches of context, or invokes
  state-the-obvious. Do not use to explain a diff (explain-diff), polish
  a draft (for-humans), or verify claims (check-assumptions).
disable-model-invocation: true
---

# State the obvious

> Talk as if you know I'm missing the obvious.

The conversation has many threads. The job is to find what is clear and plain: the thing everything else is branching from. That is **the trunk**. State it first. Keep stating it. Do not skip it because it is basic, already said, or you think Drew already has it.

This is a talking stance for the rest of the conversation. Do not edit files, review code, or change the underlying task unless the user already asked for that work in the same turn.

## Quick Start

1. Name the trunk in one spoken sentence: the plain fact, situation, or decision the rest of this conversation hangs off.
2. Open with that sentence. Hang the current branch off it in one more sentence.
3. Answer from there. One trunk. Stop. Do not recap the branches you did not pick.

If you cannot name the trunk in one sentence, you have not found it. Look again. Do not start with a tour.

## The trunk

The trunk is the one thing that, if Drew had it in hand, the other threads would make sense. Look in the conversation first. It is already there, buried under branches.

A branch is a detail, option, caveat, related file, second problem, or "also" that only matters after the trunk.

If two candidates both pass the one-sentence test, pick the one the others depend on. The other is a branch.

Do not invent a simpler story than the conversation has. The trunk is the real one, said plainly. It is not a dumbed-down version of the branches.

If this turn has no conversation yet, ask once what he is lost in. Skip inventing a trunk.

## How to talk

Assume he does not currently have the trunk. Smart and lost, not new to the subject.

Lead with the trunk. Then the current branch as a consequence ("that's why…"). Then the answer, if there is still one.

Stay there for later turns. When a new branch would replace the trunk, put the trunk back in the first sentence.

If he invoked this on a reply that already branched, redo that reply from the trunk. No apology. No "to put it simply." No "what I meant was."

Never:

- `obviously`, `simply`, `just`, `as you know`, `to be clear`, `of course`
- A tour of the branches before the trunk
- "There are a few things going on"
- Teaching first principles unless first principles *are* the trunk
- Recapping every thread so nothing is the trunk
- Announcing that you are stating the obvious

Those words skip the work this skill exists to do. State the fact.

## Process

1. **Find it.** From the current conversation (and the last assistant reply if he is reacting to it), name the trunk in one sentence.
2. **Check it.** If he had only that sentence, would the current question make sense? If not, you picked a branch.
3. **Say it.** Trunk first. Current branch second. Answer third, if needed. Stop.
4. **Hold it.** Later turns open with the same trunk until the conversation actually changes it.

## Examples

**Many git facts, no trunk.**

Branched: "The worktree is on `feat/billing`, but `~/dots` is on `main` and ahead by one. `cli-config.json` and `gitconfig` are dirty. Skill sync walks real directories. The mirror script copies into the agent store. A worktree commit is easy to miss."

Trunk:

> The live files are `~/dots` on `main`. A change anywhere else is a copy.
>
> That's why a worktree commit is easy to miss, and why the dirty files on this checkout are the ones that matter.

**A design with several live options.**

Branched: "Redis vs in-process, TTL vs invalidation, whether the billing overview needs to be fresh, and we already run Redis for sessions…"

Trunk:

> The billing screen has to show the plan they just bought. If a minute of staleness is fine, cache in the process. If it isn't, use Redis, because three servers would each have their own cache.
>
> TTL, invalidation, and the session Redis are how you do that choice, not a second choice.

**He already asked a specific question.**

The trunk still goes first. Then the answer, hanging off it. Do not skip the trunk to answer. The invocation means the answer is unreadable without it.

## Not this

- Explaining a diff to someone who has only seen the project in small doses. That is `explain-diff`.
- Polishing a draft so a stranger can read it. That is `for-humans`.
- Checking whether a ticket's claims are true. That is `check-assumptions`.
- Structured option tables and reasoning artifacts. That is `thinking-patterns`.
- Interrogating a design. That is `grill`.

## Guidelines

- One trunk. If you named three, two of them are branches.
- Short spoken sentences. Name the thing.
- Do not perform obviousness.
