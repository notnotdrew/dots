---
name: train-skill
description: >-
  Use when the user wants to train or refine a skill against examples, PRs,
  gold answers, or other training material. Do not use to author a skill from
  scratch (author-skills), or to run the skill on live work.
---

# Train Skill

A skill can be right in the abstract and still miss the cases it should catch, or fire on cases it should leave. Given a skill and some training material, run it on inputs in the shape it actually reads, and patch until the gold holds.

This does not rewrite the skill in the abstract. It does not dump the training stories into `SKILL.md`.

## Quick Start

1. Read the skill. Name what it consumes and what a good call looks like.
2. Turn the material into those inputs, each with gold. Tailor the shape to the skill.
3. Run the skill on each input without leaking the gold.
4. On a miss, patch `SKILL.md` with a check, not a war story. Re-run so the patch did not swallow a real hit or invent a false one.
5. Stop when gold holds, or when the skill already names it. Report what changed, or that nothing needed to.

## Material

Whatever Drew points at: PRs, reviews, invented overbuilds, tight shipped work, a notes file.

- Reconstruct at the snapshot the skill would have seen, not today's HEAD.
- Gold is the known good output for that skill, not a rewrite of the input.
- If the material is tight shipped work, invent the fat input the skill should reject; gold is what shipped.
- Include cases that should not fire.

Keep those reconstructions out of the skill, and untracked unless Drew asks to keep them.

## Patch

Edit `~/.cursor/skill-sources/<name>/SKILL.md`. Then `mirror-cursor-skills`.

A miss earns a kind, a test, or a guard — not another example. A check that does not change a run is noise. Do not fold neighboring skills into this one. Commit the skill when Drew asks; do not commit working notes.

## Loop

Run, patch, re-run. Fresh eyes each time. When gold already holds, do not patch. Then stop. Do not start live work with the skill unless Drew asks.
