---
name: for-llms
description: >-
  Rewrites drafts an agent will execute so each word has an operational
  meaning instead of a human-evaluative one. Use when writing or polishing
  skills, AGENTS.md, agent instructions, prompts, specs, plans, tickets, or
  handoffs an agent will follow. Do not use for READMEs, Slack, chat, commit
  messages, PR titles or descriptions, or other prose a human will read.
disable-model-invocation: true
---

# For LLMs

Rewrite a draft so an agent executing it has fewer valid readings.

A word is a gap when two readers can disagree about whether it holds. "Complex" is hard for one person and not for another. "Complected" names a braid: two things of a different kind sharing a place. "Important" is a feeling. "Load-bearing" names a check: delete it and a named behavior changes.

## Quick Start

1. Take the draft (skill, `AGENTS.md`, prompt, plan, ticket, handoff).
2. Underline evaluative words, scales, vague nouns, synonym drift, dangling referents, unfalsifiable rules, and missing escapes.
3. Replace each gap with a check, bound, braid, named category, or example taken from the draft or the repo. If a load-bearing fact is missing, ask once. Do not fabricate a bound.
4. Return only the rewritten text.

## Scope

**Apply to:** Text an agent will execute — skills, `AGENTS.md`, prompts, specs, plans, tickets, handoffs.

**Do not apply to:** Prose a human will read — READMEs, guides, Slack, chat, commit messages, PR titles and descriptions. Dual-audience docs belong to `docs`.

## Integration Pattern

Use this after a draft exists, or while writing text an agent will run. Rewrite the draft, not the underlying source.

```text
Use $for-llms to rewrite the following text.
Return only the rewritten text with no explanations or meta-commentary.

---
[paste draft here]
```

Direct invocation works the same way: supply the draft and return only the rewritten text.

## Core Principles

1. **Evaluative words are gaps.** If the word's meaning depends on the reader's taste, seniority, or feelings, replace it with a check, bound, braid, named category, or example. Do not leave "complex", "important", "clean", "properly", "careful", "robust", "reasonable", or "as needed" as the instruction.
2. **Do not invent the check.** Take the operational meaning from the draft or the repo. Fabricating "p95 < 200ms" for "fast" is the same gap, filled by you. If the bound is load-bearing and missing, ask once.
3. **One term per concept.** Synonym variation is a second concept. If the draft says "request", it is a request in every sentence, not a case, ticket, or submission.
4. **Name the specific noun.** "It" and "this" fork. So do empty nouns: thing, stuff, component, the logic, data, item, aspect, area, functionality, the relevant files, related code. Replace with the type, record, path, or symbol. Dummy adjectives (`specific`, `certain`, `various`, `relevant`) are the same gap. If you cannot name it from the draft or the repo, ask once. Do not invent a symbol.
5. **Force is a decision.** `do` is the default act. `may` is true optionality. `skip` / `never` is a named ban. `should`, `consider`, `try`, and `feel free` are hidden decisions: upgrade to `do` or downgrade to `may` / `skip`.
6. **A rule can fail.** If no output could violate the sentence, it is a wish. Delete it or replace it with a check.
7. **Named category, not a scale.** Yes/no, pass/fail, flag/skip, or a closed label set. A 1-10, a percent, "somewhat", or "high/medium/low" without a check per label is a fork per tick. If more than two states are load-bearing, name each label and the check that puts a case in it. Rank by order ("A before B") or pairwise, not by scoring then sorting. A number that is already a bound (`p95 < 200ms`) stays: the judgment is met or not.
8. **Say the act.** Prefer the positive form. A ban earns its keep when the miss is doing a named thing.
9. **One obligation per sentence.** An "and" that can be half-met is two rules. Split them.
10. **Escape named unknowns.** When a named act needs a fact that may be absent, say ask, skip, or return. Silence on that fact is fabrication later. Do not invent a default for cases the draft or the repo did not name.
11. **Examples close leftover forks.** Add a boundary example only when a remaining sentence still has two valid readings. Do not add examples as decoration.

## Judgment

**Leave it alone** when the draft is already operational: named nouns, one term, checkable rules, named categories, named escapes. Trading "save the order" for "persist the order" is churn.

**Do not mint jargon.** `complected` and `load-bearing` have definitions here. Do not coin another label for the same check. Prefer the check itself over the label: "delete this and `charge` 500s" beats "this is load-bearing".

**Size the pass.** A three-line prompt gets the gaps and the top replacements. A skill or `AGENTS.md` gets the full workflow. Running every checklist over one sentence is ceremony.

**Do not smash the fence.** A hedge that reports real uncertainty stays. A term of art the repo already uses stays, even if it is evaluative in the abstract (`simple-made-easy` means Hickey's simple). Work out why the word is there before replacing it.

**Do not invent work.** No new sections, XML wrappers, few-shot blocks, or MUST/SHOULD/MAY theater the draft did not need.

## Quick Diagnostic Checklist

Mark the top 3 gaps before rewriting.

### Evaluative lexicon
- [ ] Human-relative adjectives: complex, complicated, simple (as easy), easy, important, critical, good, clean, proper, right, robust, fast, slow, careful, thorough, appropriate, reasonable
- [ ] Hidden decisions: should, consider, try to, feel free, you can, if needed, as needed, where appropriate, best-effort
- [ ] Intensifiers and minimizers that hide a missing check: just, simply, obviously, clearly, really
- [ ] Unbounded chores: cleanup, improve, refactor, polish, handle, process, deal with

### Reference and force
- [ ] Two names for one concept
- [ ] Pronouns with more than one possible antecedent
- [ ] Vague nouns: thing, stuff, piece, logic, data, component, helper, area, functionality, the system
- [ ] Dummy adjectives: relevant, related, necessary, corresponding, specific, certain, various
- [ ] "and" joining two obligations
- [ ] A sentence no output could fail

### Leftover forks
- [ ] Quantifiers without scope: some, several, a few, as many as possible, etc.
- [ ] Scales: 1-5, 1-10, percent, stars, high/medium/low, severity without a check per label
- [ ] Degrees: somewhat, fairly, relatively, partial, confidence score
- [ ] No ask, skip, or return when a named act needs a fact that may be absent, or a default invented for cases the draft or the repo did not name
- [ ] A rule that still has two readings and no boundary example

## Rewriting Workflow

### Phase 1: Diagnosis

Using the diagnostic checklist, underline every hit. Rank the top 3. Do not rewrite yet.

### Phase 2: Lexical rewrite

For each gap, in order:

1. Name the operational fact the author meant (braid, check, bound, named category, act).
2. If that fact is in the draft or the repo, write it. Use the short label (`complected`, `load-bearing`) only when a label is the whole point of the sentence.
3. If the fact is load-bearing and missing, ask once. Do not fabricate a number, a braid, a scale, or a failure mode.

### Phase 3: Structural rewrite

1. **One term** — pick the draft's primary name for each concept and use it everywhere.
2. **Name the noun** — replace "it" / "this" / "the change" / thing / stuff / the logic / the relevant files with the type, record, path, or symbol.
3. **Force** — `should`/`consider`/`try` become `do`, `may`, or `skip`.
4. **Split** — one obligation per sentence.
5. **Collapse scales** — 1-10, percent, high/medium/low become yes/no or a closed label set with a check per label. "Score then if >7" becomes the criterion that would have made it a 7.
6. **Escape** — if the next act needs a fact that may be absent, say skip / ask / return.
7. **Shape** — if the draft asked for output, pin the fields or the exact shape. Do not add a template the draft did not ask for.

Default rule sentence: **If \<condition\>, do \<act\>. If \<missing fact\>, \<escape\>.**

### Phase 4: Close leftover forks

If two agents could still take different next acts, add the smallest closer from the draft or the repo: a bound, a named condition, or one boundary example. Do not invent a default for cases the draft or the repo did not name. Stop when another closer would only restate.

### Phase 5: Validation

- [ ] Two agents, same next act
- [ ] No evaluative adjective left without a check, bound, braid, or condition
- [ ] No leftover scale, percent, or unanchored high/medium/low
- [ ] One term per concept
- [ ] Every noun is a type, record, path, or symbol, not thing / stuff / logic / the relevant files
- [ ] No fabricated bounds or criteria
- [ ] Every remaining hedge reports real uncertainty
- [ ] No new sections the draft did not need

## Evaluative → operational

Replace the gap with the check. The right-hand column is the meaning, not a mandatory word.

| Gap | Operational meaning |
|-----|---------------------|
| complex, complicated | complected: two things of a different kind sharing a place. Name the two. If you cannot, there is no braid. |
| simple | one job / unbraided. Not "easy for me". |
| easy | near a named caller, or familiar to that caller. Relative, not a verdict. |
| important, critical | load-bearing: delete it and a named behavior changes. Or: do this; skip the rest. |
| nice-to-have, optional (unstated) | skip, or may with a named trigger |
| good, clean, proper, right | the named check or example |
| robust | survives named failure X |
| fast, slow | named bound, if the draft or repo has one |
| careful, thorough | the named check before the next act |
| appropriate, reasonable, as needed, where appropriate | the named condition |
| should, consider, try, feel free, you can | do, may, or skip |
| just, simply, obviously | delete |
| some, several, a few | a number, or all / any / each |
| as much as possible, etc., and so on | enumerate, or drop |
| this, it, the change | the named noun |
| thing, stuff, piece, bit, part | the type, record, path, or symbol |
| logic, code, functionality, handling | the named method, class, or act |
| data, information, content | the named record or field |
| component, module, helper, layer, the system | the named class, file, or service |
| relevant, related, necessary, corresponding, specific, certain, various | drop the adjective; name the files, records, or cases |
| handle, process, deal with | the named act and outcome |
| cleanup, improve, refactor, polish | the named split, or skip |
| 1-10, 1-5, percent, stars, score | yes/no, pass/fail, or a closed label set with a check per label |
| high / medium / low, severity (unanchored) | named categories with a check each, or binary |
| somewhat, fairly, relatively, partial | met or not. If a leftover state is load-bearing, name that state |
| confidence, certainty | drop, or the named escape when unknown |

Load the full catalog only when the draft is dense with gaps: [evaluative-words.md](references/evaluative-words.md).

## Before/After Examples

### Example 1: Skill instruction

**Before:**

> Keep the implementation simple. This is important. Handle edge cases carefully. The code should be clean and robust.

**After:**

> One job per function. If two things of a different kind share a place, split them. This save path is load-bearing: existing specs in `spec/billing/` stay green. If `user_id` is missing, return 404. Do not raise. Do not edit files outside `app/billing/` and `spec/billing/`.

**What changed:** "simple" became one job / unbraided. "important" became the load-bearing check (existing specs). "carefully" / "clean" / "robust" became the missing-id outcome and the file bound. No invented latency number.

### Example 2: Plan step

**Before:**

> Consider refactoring the billing module if needed. Try to make it more maintainable. You can also update related docs.

**After:**

> Split `Billing#charge` so capture and the receipt email are separate calls. Do not edit files outside `app/billing/` and `spec/billing/`. Skip README.

**What changed:** "consider" / "try" / "you can" became do or skip. "maintainable" was a gap with no check in the draft, so it was dropped rather than replaced with a fabricated metric.

### Example 3: Request handling

**Before:**

> When the user submits a request, process it promptly. If it's invalid, handle it appropriately. The ticket and the case should be updated.

**After:**

> When the user submits a request, enqueue the request. If the request is missing `account_id`, return 422 and do not enqueue. Write the new status on the request. Do not write a second record.

**What changed:** one term (`request`). Named the noun. "promptly" had no bound in the draft, so it was dropped rather than given a fake deadline. "invalid" / "appropriately" became the missing-`account_id` rule. "should" became do / do not.

### Example 4: Scale as a hidden threshold

**Before:**

> Rate each finding 1-10 for importance. Fix anything above 7. Give a confidence score. Severity can be high, medium, or low.

**After:**

> Flag a finding only when the claimed behavior contradicts the code. Fix flagged findings. Skip style nits. If you cannot tell whether the claim contradicts the code, ask once.

**What changed:** "1-10" and "above 7" were one unstated criterion. That criterion became flag/skip. "high/medium/low" had no check per label, so it was dropped rather than given three invented definitions. Confidence scores dropped.

### Example 5: Vague nouns

**Before:**

> Update the relevant files. Put the billing stuff and any related helpers in the usual place. The logic should handle the data correctly.

**After:**

> Edit `app/billing/charge.rb` and `spec/billing/charge_spec.rb`. Put capture in `Billing::Capture.call`. Do not edit `app/billing/receipt.rb`. If `user_id` is missing, return 404.

**What changed:** "relevant files" / "billing stuff" / "related helpers" / "the usual place" became paths and a class. "the logic" / "the data" / "correctly" became the missing-`user_id` outcome. No invented extra files.

## Output Format

Return **only** the rewritten text. Do not include:

- Explanations of what you changed
- Before/after comparisons
- Meta-commentary about the rewrite
- Confidence scores

If the original text is already operational, return it unchanged with no comment.

If a load-bearing bound, braid, or outcome is missing and cannot be read from the draft or repo, ask once, then rewrite.

## Relationship to Other Skills

- `for-humans` is the opposite pass: prose a human will read. Do not run `for-humans` on this output; it will swap operational words for easier ones and reopen the gaps.
- `conversational-language` is Drew's spoken voice. Do not apply it here.
- `docs` writes dual-audience documentation. Do not use this skill to rewrite a README.
- `agent-instructions` owns the AGENTS.md file split (root + `guidelines/`). After that structure exists, this skill rewrites the wording.
- `simple-made-easy` reviews code for braid. This skill uses `complected` with the same meaning, on prose.
- `simple-plans` writes a human-readable `plan.md`. Run this skill on a plan only when an agent will execute that plan.

## Success Criteria

- Two agents would take the same next act
- Every remaining adjective names a check, bound, braid, or condition
- Judgments are yes/no or a closed label set with a check per label, not a scale
- Every noun is a type, record, path, or symbol
- One term per concept
- No fabricated bounds
- Hedges that remain report real uncertainty
- No sections the draft did not need
