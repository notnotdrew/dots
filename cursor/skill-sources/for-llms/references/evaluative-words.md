# Evaluative words

Load this when the draft is dense with gaps. The SKILL.md table covers the high-frequency words. This file is the longer catalog.

A replacement is valid only when the operational fact is in the draft or the repo. If it is not, ask once or drop the adjective. Do not fabricate a bound to fill the cell.

## Human-relative adjectives

These mean "to me" or "to a person like me". An agent has no such person.

| Gap | If the draft means | If you cannot name that fact |
|-----|--------------------|------------------------------|
| complex, complicated, intricate | complected: name the two things of a different kind sharing a place | drop, or ask which two things share a place |
| simple | one job / unbraided | drop. Do not write "simple" to mean easy |
| easy, straightforward, trivial | near a named caller, or familiar to that caller | drop. Easy is about the person, not the artifact |
| hard, difficult, tricky | name the extra hold, the missing fact, or the braid | drop |
| important, critical, crucial, essential, vital, key | load-bearing: delete it and a named behavior changes; or: do this, skip the rest | ask which behavior changes, or drop |
| nice-to-have, polish if you have time | skip, or may with a named trigger | skip |
| good, better, best, quality | the named check or the named example | drop |
| clean, tidy, neat | the named check (linter, one job, no unused name) | drop |
| proper, right, correct | the named outcome or the named example | drop |
| elegant, nice, beautiful, idiomatic | drop, or name the existing pattern to match | drop |
| robust, resilient, solid | survives named failure X | ask which failure, or drop |
| reliable, stable | named failure it must not produce, or named test that stays green | drop |
| fast, slow, performant, efficient | named bound already in the draft or repo | ask once if the bound is load-bearing; else drop |
| secure | the named check (authz on this id, no secret in logs) | drop |
| user-friendly, intuitive, accessible | the named UI check (fit at 375px, 44px targets) | drop |
| maintainable, extensible, flexible, modular, scalable | the named split, bound, or skip | drop. These almost always hide a missing decision |
| complete, comprehensive, thorough, careful, detailed | the named check before the next act, or the named fields | drop |
| clear, obvious, self-explanatory | name the noun and the act | drop the adverb; keep the fact |
| consistent | the named term, the named pattern, or "match `path`" | drop |
| minimal, small, lightweight | the named bound (files, functions, steps) or "do not add X" | drop |

## Hidden decisions

These look like instructions and are not. Each one is `do`, `may`, or `skip`.

| Gap | Operational |
|-----|-------------|
| should, ought to, need to | do, or may if it is true optionality |
| consider, think about, look into | do, or skip |
| try to, attempt to, best-effort | do, and name the escape if it can fail |
| feel free, you can, you may want to | do, may, or skip |
| if needed, as needed, where appropriate, as appropriate, if necessary | the named condition |
| reasonably, promptly, in a timely manner | named bound, if present; else drop |
| generally, typically, usually, normally | name the default act and the named exception |
| unless otherwise specified | name the exception, or drop |
| etc., and so on, and more, as much as possible | enumerate, or drop |
| at least, up to (with no number) | the number, if present; else ask or drop |

## Vague verbs

The verb names no act and no end state.

| Gap | Operational |
|-----|-------------|
| handle, process, deal with, take care of | the named act and the named outcome |
| manage, support, enable, allow | who does what to which record |
| improve, enhance, optimize, cleanup, polish, refactor | the named split, bound, or skip |
| make sure, ensure, verify (with no check) | the named check and what to do if it fails |
| update, fix, address (with no object) | the named record, field, or file |
| use your judgement, be smart, be careful | the named rule. If judgement is real, stop and ask |

## Minimizers and intensifiers

These hide a missing check or pretend a decision is small.

Delete: just, simply, obviously, clearly, actually, really, very, extremely, basically, essentially, of course, note that, it is important to.

Keep a hedge that reports real uncertainty: "the draft does not say which id wins" is a missing fact, not a minimizer.

## Scales and degrees

A scale is a fork per tick. "Rate 1-10, then fix anything above 7" has eleven valid readings of the score plus an unstated meaning of 7. Write the criterion that would have made it a 7, as yes/no or a named category.

A number that is already a bound is not a scale. `p95 < 200ms` is met or not. Leave it.

| Gap | Operational |
|-----|-------------|
| 1-10, 1-5, 0-100, percent, stars, /10, /5 | yes/no, pass/fail, flag/skip, or a closed label set |
| high / medium / low, P0/P1/P2 (no check per label) | a check per label, or collapse to flag/skip |
| severity, priority, impact (as a score) | the named leftover state, or flag/skip |
| somewhat, fairly, relatively, kinda, partial, mixed | met or not. If a leftover state is load-bearing, name that state as its own label |
| how important, how complex, how good | load-bearing or skip; complected or one job; the named check or skip |
| confidence, certainty, probability (as a score) | drop. If unknown is a real state, the named escape |
| score then sort, rank 1-N by quality | A before B, or pairwise: which of the two meets the check |
| at least 7/10, above a 3, passing grade | the criterion behind that tick, as met or not |

If more than two states are load-bearing, use a small closed set, each with a check, not a longer scale:

```text
pass: existing specs in spec/billing/ stay green
fail: a spec in spec/billing/ is red
ask: the spec file is missing
```

`pass` / `minor` / `major` / `fail` is allowed only when each label has a check in the draft or the repo. Do not invent the four checks to keep a severity rainbow.

Pairwise order ("A before B") is the ranking form. Do not score each item and then sort.

## Vague nouns

An empty noun is a fork: the agent guesses which record, file, or type. Replace it with the type, record, path, or symbol from the draft or the repo. If that name is load-bearing and missing, ask once. Do not invent a class, file, or field.

Dummy adjectives (`relevant`, `specific`, `certain`, `various`) are the same gap wearing a modifier. Drop the adjective and name the set.

| Gap | Operational |
|-----|-------------|
| thing, stuff, piece, bit, part, item, element | the type, record, path, or symbol |
| logic, code, functionality, behavior, handling, processing | the named method, class, or act |
| data, information, content, payload, details | the named record or field (`Order#total`, `params[:user_id]`) |
| component, module, service, layer, helper, util, utility | the named class, file, or service |
| the system, the app, the backend, the pipeline, the flow | the named process, class, or job |
| area, aspect, side, piece of, around | the named file, method, or record |
| changes, updates, fixes | the named files and the named act |
| relevant X, related X, associated X, necessary X, corresponding X | name the files, records, or cases; or skip |
| specific, certain, various, particular (dummy) | drop; name the set |
| the usual place, the right spot, where it belongs | the named path or class |
| leftovers, the rest, everything else | enumerate, or name the skip bound |

Leave a generic word when it *is* the type (`ActiveRecord::Base`, `params`, `payload` as the HTTP body the draft already named). Do not replace a domain term the repo already uses.

A pronoun with one possible antecedent can stay. A pronoun that could be the request, the user, or the status cannot.

## Quantifiers and pronouns

| Gap | Operational |
|-----|-------------|
| some, several, a few, many, most | a number, or all / any / each / none |
| this, that, it, they, the change, the issue | the named noun |
| the usual way, as before, as above | name the pattern or the path |

## Force words

Do not dress every line as MUST. A wall of MUST forks when two MUSTs collide.

| Word in the draft | Meaning to write |
|-------------------|------------------|
| must, always, never, do not | keep as do / skip / never when it is an invariant |
| should | do, or may. Do not leave should |
| may, optionally | may, with the named trigger, or skip |
| can (ability) | the named check ("returns 200 when X") |
| can (permission) | may |

## Words this skill licenses

Use these when a short label is the whole point of the sentence. Prefer the check itself when the sentence can carry it.

| Label | Definition in this skill |
|-------|--------------------------|
| complected | two things of a different kind sharing a place (Hickey). Same meaning as `simple-made-easy`. |
| load-bearing | delete it and a named behavior changes |
| one job | unbraided: one kind of thing in this place |
| near | easy in Hickey's sense: close to a named caller |
| fork | two valid next acts from the same sentence |
| named category | closed label; each label has a check |
| scale | gap: 1-10, percent, high/medium/low without a check per label |
| escape | the act when a named fact is missing |
| gap | a word whose meaning depends on the reader |
| empty noun | thing / stuff / logic / the relevant files: no type, record, path, or symbol |

Do not mint another label for the same check.
