---
name: forest-for-the-trees
description: >-
  Reviews named work for whether attention is on the forest (the job a
  person completes) or only on trees (local machinery that does not move
  that job). Use when the user asks if a change, plan, or discussion is
  missing the forest, looking beyond the trees, too local, or has lost
  grounding in the whole.
disable-model-invocation: true
---

# Forest for the trees

Review the work the user points at with one question: is this the forest, or only trees?

This is a review. Do not rewrite code unless the user asks to work at the forest.

## Quick Start

1. Read what they named (diff, branch, PR, files, plan, design, or "this change"). If they named nothing, the current discussion is the work. If that discussion is about a change, read that change too.
2. Name the forest in one sentence: the job a person completes. No file, no type, no flag.
3. Judge forest or trees.
4. If it is trees, write that forest sentence and stop. Do not suggest a rewrite.

## The question

A **forest** holds only if you can name the end-to-end job a person completes, in one sentence, without naming a file, a type, or a flag. The person can finish that walk, or they cannot. That is the whole.

A **tree** is local machinery on that walk: a helper, a flag, a preload, a type, a branch, a mapper, a test of internals, a design option that only rearranges those.

**Trees** is the miss. Attention is on a tree, treated as the whole. The named work only moves trees. The person still completes the same job the same way, or still cannot, for a reason the trees do not touch.

**Forest** holds when the named work is that job, or is the local move that job actually requires. The person can complete something they could not, or no longer walks a job they did.

The miss is the forest sentence the trees were hiding. Naming it is the work. A higher place to put code is not the work. If you cannot name the forest, you are in the trees.

Do not invent a forest to fill the line. Do not invent a higher place to fill the suggestion.

## What counts

Trees:

- A debate about where a flag, preload, mapper, or wrapper lives, when none of those options change what the person can complete.
- Extracting a type, helper, or service that leaves the walk the same.
- A thread that has lost the job and is now comparing local shapes.

Forest:

- The work changes what a person can complete, or stops a walk they no longer need.
- The discussion is already about that job, and the local detail is how that job moves.

Not this question:

- A local special case versus the forcing code that already owns the decision. That is `knot-or-untangle`. Do not suggest an untangle.
- Two things of a different kind sharing a place. That is `simple-made-easy`.
- The best simple system for now. That is `bssn`.
- The fact a conversation hangs off. That is `state-the-obvious`. The forest is the job a person completes, not the trunk of the chat.
- Whether a claim is true. That is `check-assumptions`.
- Customer impact and leftover after undo. That is `yolo`.

A correct tree is still the miss when the work is treating it as the forest.

This skill names the forest. It does not hunt knots, braids, or rewrites. Stay on forest versus trees.

## Process

1. **The work.** What they named, or the current discussion if they named nothing. If the discussion is about a change, read that change. Do not invent a change.
2. **The forest.** One sentence: the job a person completes. No file, type, or flag. If you cannot name it from the named work, you are in the trees.
3. **The trees.** What local machinery is the named work about?
4. **Does it move?** If the person still completes the same job the same way, or still cannot for a reason the trees do not touch, it is trees.
5. **Say it.** Write the output below. Do not rewrite. Do not suggest an untangle, a split, or a higher place for the code.

## Output

Use this shape, and nothing else:

```markdown
Judgement:
❌ Trees: why, naming the local thing treated as the whole

Forest:
the end-to-end job in one sentence

Suggestion:

Stop. That job does not move.
```

When Forest holds:

```markdown
Judgement:
✅ Forest: why (the work is that job)

Forest:
the end-to-end job in one sentence

Suggestion:

Nothing to take away.
```

- One line. ✅ Forest or ❌ Trees. Say why in a few plain words, and name the local thing when it is trees.
- Forest is the job a person completes. One sentence. No file, type, or flag. When you cannot name it from the named work, write that on the Forest line. Do not invent one.
- Suggestion on trees starts with “Stop.” The next sentence is that the named job does not move, or that no job is named yet. When Forest holds, write “Nothing to take away.”
- Do not suggest a rewrite, an untangle, a split, or a higher place for the code.
- Say each finding once.

Plain words. Short sentences. No other headings.

## Examples

**Trees.** A thread compares three mapper shapes. Nobody can export yet.

```markdown
Judgement:
❌ Trees: the thread is picking a mapper shape. Nobody can export yet.

Forest:
A person downloads a CSV of their orders.

Suggestion:

Stop. That job does not move.
```

**Trees.** The diff extracts `CardPreloader`. The index still N+1s.

```markdown
Judgement:
❌ Trees: a preloader type moved the load. The index walk is the same.

Forest:
A person opens the index and sees the cards.

Suggestion:

Stop. That job does not move.
```

**Trees.** The thread is where `skip_notifications` lives. Admin still mails, or already does not.

```markdown
Judgement:
❌ Trees: the thread is where skip_notifications lives. The admin walk does not move.

Forest:
An admin updates a member without sending mail.

Suggestion:

Stop. That job does not move.
```

**Forest.** Empty state versus a nav link. Both change whether a person finds the export.

```markdown
Judgement:
✅ Forest: empty state versus a nav link is how a person finds the export.

Forest:
A person finds and downloads their export.

Suggestion:

Nothing to take away.
```

**Forest.** The diff deletes the unused index. Nobody walks that page.

```markdown
Judgement:
✅ Forest: the page is gone, so the walk is gone.

Forest:
A person opens the index and sees the cards.

Suggestion:

Nothing to take away.
```

**No job named.** The thread is helper versus presenter, and nothing says what a person gets.

```markdown
Judgement:
❌ Trees: the thread is helper versus presenter, and no end-to-end job is named.

Forest:
Not yet. No person-completes-this in the thread.

Suggestion:

Stop. Name the job a person completes, then look again.
```
