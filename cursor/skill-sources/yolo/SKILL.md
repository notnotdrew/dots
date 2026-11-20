---
name: yolo
description: >-
  Judges a named change on two binary axes: customer impact (hits or
  misses) and leftover after undo (leftover or clean), then sets
  Attention to yolo, why, look, or stop. Use when the user asks
  whether a change is yolo, how much human attention a PR review or
  design decision needs, or about customer impact, reverse,
  reversibility, or leftover. Do not use to review correctness, explain
  the diff, or merge.
disable-model-invocation: true
---

# Yolo

Judge the named change with one question: which Attention label holds?

`yolo` is `misses` and `clean`. This skill writes Impact, Reverse, Attention, and Act. Skip merge, undo, and rewrite unless the user names that work as a separate ask.

The named job is the outcome the named change is for, in one sentence. Not the technique.

## Quick Start

1. Read only the named input: a diff, branch, PR, files, design, or the phrase "this change". If the user named none of those, read the current branch diff against the trunk merge-base.
2. Label Impact `hits` or `misses`. Label Reverse `leftover` or `clean`. Write one Impact and one Reverse for the whole named change. Skip labeling file by file.
3. Set Attention from What counts. Write the output shape.

## The question

Impact and Reverse are independent. Attention is their AND. Skip ranking Attention labels. Skip ranking the glyphs.

**Impact** is `hits` or `misses`.

Impact is `hits` only when you name both (a) a person who uses the UI, API, or contract the named change can alter, and (b) a behavior that person can observe that the named change can alter. Observable means that person can see, receive, pay, authenticate, lose or gain data they own, or get a different API or contract result.

Impact is `misses` when you cannot name that person and that behavior. Tests, CI, comments, dead code, internal-only logging, and refactors with no observable behavior are `misses`. If the product has no external customers, the person who uses the changed UI, API, or contract still counts. If you cannot name the person who observes a behavior, Impact is `misses`.

If the named change contains at least one observable behavior, Impact is `hits`.

**Reverse** is `leftover` or `clean`.

Undo means restore the prior commit, or roll back the deploy, so the source and the running system match the pre-change state.

Reverse is `clean` only when undo restores the prior state and no leftover effect remains.

Reverse is `leftover` when you can name an effect that remains after undo.

Leftover-class effects: a migration already applied, a backfill, a sent email or notification, a third-party write, deleted unrecoverable data, a published event, a secret rotation, a data rewrite the person can observe that undo does not unwrite.

Restoring the source tree is not enough when a leftover effect remains.

If the named change contains at least one leftover effect, Reverse is `leftover`.

If the named change includes a leftover-class effect and you cannot tell whether that effect remains after undo, ask once. If the leftover fact is still missing after that ask, write the missing fact. Skip picking Reverse. Skip filling Attention.

If you cannot name a leftover effect, Reverse is `clean`.

## What counts

| Impact | Reverse | Attention | Act |
| --- | --- | --- | --- |
| misses | clean | 🟢 yolo | proceed; skip waiting for the user before merge |
| misses | leftover | ❓ why | write the worth-reason; skip waiting for a named decision |
| hits | clean | 👀 look | name the observable behavior and the undo; do not merge until the user has seen that behavior |
| hits | leftover | 🛑 stop | do not merge until the user names a decision |

The glyph is bound to that Attention label. Write both on the Attention line. Skip a glyph that is not in this table. Skip reading 🟢 ❓ 👀 🛑 as a severity order.

`why` and `look` are different labels. For `why`, write the worth-reason, then skip waiting for a named decision. The worth-reason is why the named job is worth the leftover effect. For `look`, name the observable behavior and the undo. Skip treating `why` as `stop`.

Not this question:

- Correctness. That is `review-code` / `pr-review`.
- What the named change does. That is `explain-diff`.
- Braid versus knot. That is `simple-made-easy` / `knot-or-untangle`.
- Training a design against stressors. That is `residuality`.

## Process

1. **The named change.** If the user named no diff, branch, PR, files, design, or "this change", and the current branch has no diff against the trunk merge-base, ask once. Skip inventing a change. If the named input is a design with no diff, read that design as the named change.
2. **Impact.** Name the person and the observable behavior, or write `none`. If at least one observable behavior exists, Impact is `hits`.
3. **Reverse.** Name the leftover effect, or write `undo restores prior state`. If at least one leftover effect exists, Reverse is `leftover`. If a leftover-class effect is present and you cannot tell whether it remains after undo, ask once. Skip guessing leftover.
4. **Attention.** AND the two labels. Write the output shape. For `why`, write the worth-reason. If that worth-reason is missing, ask once. Skip inventing a job. Skip a worth-reason that only restates that the leftover effect is how the named job works.

## Output

Use this shape, and nothing else:

```markdown
Impact: misses — none
Reverse: clean — undo restores prior state
Attention: 🟢 yolo
Act: proceed; skip waiting for the user before merge
```

If an escape fired, write the missing fact. Skip filling Attention.

- Impact is `hits` or `misses`. After the em dash: the named observable behavior, or `none`.
- Reverse is `leftover` or `clean`. After the em dash: the named leftover effect, or `undo restores prior state`.
- Attention is `🟢 yolo`, `❓ why`, `👀 look`, or `🛑 stop`. Glyph then label.
- Act is that Attention row's act. For `why`, include the worth-reason. For `look`, name the observable behavior and the undo. For `stop`, name the decision the user must make before merge.
- Say each finding once. No other headings.

## Examples

**yolo.** Comment-only change.

```markdown
Impact: misses — none
Reverse: clean — undo restores prior state
Attention: 🟢 yolo
Act: proceed; skip waiting for the user before merge
```

**why.** One-way analytics event to a third party. No observable behavior.

```markdown
Impact: misses — none
Reverse: leftover — the third-party write stays after undo
Attention: ❓ why
Act: keep signup counts in the vendor after a rollback; skip waiting for a named decision
```

**look.** Checkout button copy. Undo restores the old string.

```markdown
Impact: hits — a buyer sees different checkout button copy
Reverse: clean — undo restores prior state
Attention: 👀 look
Act: do not merge until the user has seen the checkout button copy; undo restores the old string
```

**stop.** Invoice backfill rewrites billed totals.

```markdown
Impact: hits — a billed user sees a different invoice total
Reverse: leftover — the backfill does not unwrite after undo
Attention: 🛑 stop
Act: do not merge until the user names a decision on whether billed totals may be rewritten
```

**Mixed, stop.** Checkout copy (`hits`, `clean`) and a one-way third-party write (`misses`, `leftover`). Attention is `stop`.

```markdown
Impact: hits — a buyer sees different checkout button copy
Reverse: leftover — the third-party write stays after undo
Attention: 🛑 stop
Act: do not merge until the user names a decision on merging the third-party write with the copy change
```

## Relationship

- `review-code` / `pr-review` review correctness and run the PR workflow. This skill only writes the Attention label.
- `explain-diff` explains the named change. This skill skips explaining.
- `residuality` trains a design against stressors. This skill skips training.
- `simple-made-easy` / `knot-or-untangle` judge braid versus knot. This skill skips braid and knot.
