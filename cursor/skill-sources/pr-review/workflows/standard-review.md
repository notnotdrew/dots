# Initial Standard Review Workflow

Use this workflow for an initial Standard review only. The coordinator owns checkout decisions, scope, readiness, reviewer handoffs, the candidate ledger, canonical artifact content, publication, pending GitHub review drafting, and owned-checkout cleanup.

Apply [review-contracts.md](../references/review-contracts.md) and isolate gathering, planning, discovery, and synthesis with [isolated-jobs.md](../references/isolated-jobs.md). Select reviewers with [reviewer-orchestration.md](../references/reviewer-orchestration.md), synthesize findings with [finding-synthesis.md](../references/finding-synthesis.md), and compile verdicts with [perfect-principles.md](../references/perfect-principles.md). Compile the exact shapes in [context-brief.md](../templates/context-brief.md), [findings-ledger.md](../templates/findings-ledger.md), and [perfect-review.md](../templates/perfect-review.md). Do not open `context-gathering.md` or `language-skill-mapping.md` in this coordinator session.

This file is the initial Standard route and the shared coordinator-stage definition. For an initial Deep review, apply the substitutions in [deep-review.md](deep-review.md). For an existing series, full rebuild, or single-finding revision, use [incremental-review.md](incremental-review.md), which reuses these stages while owning inheritance, recovery, and replacement publication. Do not introduce those update mechanics into this initial route. A Standard review may recommend a later Deep review, but it must not switch modes.

## Coordinator Invariants

- Keep Linear, Git, repository inspection, and all reviewers read-only except for the pending GitHub review step below.
- Never update Linear, mutate PR metadata, edit the reviewed checkout, reply on existing threads, or post issue comments. Never submit or publish a GitHub review unless Drew explicitly asks in a later turn.
- Only the coordinator assigns stable finding IDs, changes ledger dispositions, derives PERFECT verdicts, writes canonical artifacts, publishes them, drafts the pending GitHub review, or removes an owned checkout.
- The gatherer, Deep planner, focused reviewers, synthesis reviewer, comment verifier, and comment readability agent must not delegate, mutate canonical artifacts, call GitHub write APIs, or return a final recommendation.
- Use the same resolved PR identity, `ObservedHead`, mode, mode-selection provenance, readiness, and coverage records in all three artifacts.
- Preserve every unmatched-language limitation and every unexecuted, unavailable, pending, skipped, or failing check. Never convert any of them into passing or reviewed evidence.
- Do not overwrite, merge with, or partially repair an existing review series in this route. Hand it to the incremental workflow.

## 1. Resolve Invocation, Identity, And Initial Artifact Path

Retain the absolute directory in which the workflow was invoked as `INVOCATION_DIR`. Resolve all skill helpers from the skill directory, not from the reviewed repository.

Accept one GitHub PR number or URL and Standard mode only. Omitted mode means:

```text
Mode: Standard
ModeSelection: default
```

An explicit Standard request means `ModeSelection: explicit`. The entry point routes explicit Deep, explicit Quick, existing-series, full-rebuild, and single-finding requests before this workflow begins. If one reaches this route, stop and report the routing mismatch; do not silently run Standard instead.

Run `scripts/gh-pr-parse` against the original reference:

```bash
"<skill-directory>/scripts/gh-pr-parse" "$PR_REF"
```

Keep parsed data as data, never as shell code.

- For a URL, use the parsed owner, repository, and PR number.
- For a numeric reference, run `gh repo view --json nameWithOwner --jq '.nameWithOwner'` from `INVOCATION_DIR`. Require exactly one non-empty `owner/repository` result before continuing.
- Do not infer identity from a checkout path, remote name, branch name, or PR head SHA.

Select the series root before deriving paths. A review is a cloud review only when `CURSOR_AGENT_SOCKET` is set and this command succeeds and its output is exactly `managed`:

```bash
curl -fsS --unix-socket "$CURSOR_AGENT_SOCKET" http://cursor-agent/v1/meta-data/agent/runtime
```

If `CURSOR_AGENT_SOCKET` is set but the command fails or the output is anything else, stop. Do not fall back to the local series root. `self_hosted` is not a cloud review. A local review does not set `CURSOR_AGENT_SOCKET`.

```text
Local SERIES_ROOT = ~/.cdx-artifacts/pr-reviews
Cloud SERIES_ROOT = $CURSOR_AGENT_STORE_FILES_DIR/pr-reviews
SERIES_PARENT     = <SERIES_ROOT>/<OWNER>--<REPOSITORY>
SERIES_DIR        = <SERIES_PARENT>/pr-<PR_NUMBER>
```

On a cloud review, `CURSOR_AGENT_STORE_FILES_DIR` must be an absolute path of an existing directory. If it is missing, relative, or not a directory, stop. Do not write a cloud series under `~/.cdx-artifacts`.

Expand `~` in the local root to an absolute home-directory path before invoking tools. The series identity is owner, repository, and PR number; revisions are evidence only. Read same-head no-op, epoch, and readiness from `SERIES_DIR/perfect-review.md` under this root only. A ready series that exists only under the other root is not a no-op and is not this review's series.

`scripts/resolve-review-checkout` selects this root and prints `SERIES_ROOT`. Use that value. Series writes, staging directories, and `WORK_DIR` stay under the selected `SERIES_PARENT`.

This workflow is initial-review-only. Before creating a checkout or staging directory:

1. If `SERIES_DIR` contains any canonical artifact, stop without changing it and route the request through the incremental workflow.
2. If `SERIES_DIR` exists in any other form, including an empty directory or partial/noncanonical content, stop without changing it. Report the collision and require the user to resolve it.
3. Do not create `SERIES_DIR` yet. It must remain absent until publication.

If identity cannot be resolved, no stable artifact path exists. Report the identity blocker and stop; do not publish artifacts under a guessed path.

## 2. Resolve Checkout Ownership

Query the PR explicitly as `OWNER/REPOSITORY` and obtain its full `headRefOid` before selecting a checkout.

For an initial review the epoch is `R1`. `CHECKOUT_BRANCH` is:

```text
CHECKOUT_BRANCH = pr-<PR_NUMBER>-R1
```

A local review uses a disposable epoch checkout whose git branch is `CHECKOUT_BRANCH`. Never select, switch, reset, or otherwise mutate the user's PR branch worktree (including a WorkTrunk `pr:<number>` checkout of that branch).

A cloud review uses the project clone at the observed head. Ignore the epoch branch-name requirement. Never call WorkTrunk. Never create a `pr-<PR_NUMBER>-R<epoch>` worktree or branch. Never remove the clone. `CHECKOUT_BRANCH` is only the epoch label.

Prefer launcher-provided values when present and consistent:

- `PR_REVIEW_EPOCH` / `PR_REVIEW_CHECKOUT_BRANCH` naming `pr-<PR_NUMBER>-R1` (the git branch on a local review; the epoch label on a cloud review);
- `PR_REVIEW_OBSERVED_HEAD` equal to the queried `headRefOid`;
- `PR_REVIEW_CHECKOUT_CREATED` as `yes` or `no`. The hand-started local launcher is the source of `yes`. A cloud review stays `no`.

The hand-started launcher is local: it requires `wt` and passes `~/.cdx-artifacts/pr-reviews/<OWNER>--<REPOSITORY>` to the review. It does not select the cloud series root or the project-clone checkout.

First inspect `INVOCATION_DIR`.

On a local review it is a usable checkout only when all of these are true:

- it is a Git worktree for `OWNER/REPOSITORY`;
- its branch or WorkTrunk name is exactly `pr-<PR_NUMBER>-R1` (or matches `PR_REVIEW_CHECKOUT_BRANCH`);
- its current `HEAD` is exactly the observed GitHub `headRefOid`;
- it is clean enough for read-only review; and
- it contains the PR files needed for the comparison.

On a cloud review it is a usable checkout only when all of these are true:

- its git toplevel is the project clone;
- `gh repo view --json nameWithOwner` from that clone equals `OWNER/REPOSITORY`;
- its current `HEAD` is exactly the observed GitHub `headRefOid`;
- it is clean enough for read-only review; and
- it contains the PR files needed for the comparison.

The epoch branch name is not required on a cloud review.

When those conditions hold:

```text
REVIEW_DIR = <INVOCATION_DIR on a local review; the clone's absolute git toplevel on a cloud review>
CHECKOUT_CREATED_BY_THIS_INVOCATION = <yes only when a local review has PR_REVIEW_CHECKOUT_CREATED=yes; otherwise no>
```

A local launcher-created disposable epoch checkout that matches the rules above is usable. Record ownership from `PR_REVIEW_CHECKOUT_CREATED` when the launcher exported it; otherwise treat a pre-existing matching epoch checkout as not owned by this invocation. A cloud review does not own the project clone, so `CHECKOUT_CREATED_BY_THIS_INVOCATION` stays `no`.

If `INVOCATION_DIR` is not a usable checkout, create or reuse it with the skill helper:

```bash
"<skill-directory>/scripts/resolve-review-checkout" --ensure "$PR_REF"
```

Require the helper's `CHECKOUT_BRANCH`, absolute `CHECKOUT_PATH`, `HEAD_SHA`, `SERIES_ROOT`, and `CHECKOUT_CREATED`. Set `REVIEW_DIR` to `CHECKOUT_PATH`. On a local review, set `CHECKOUT_CREATED_BY_THIS_INVOCATION=yes` when the helper reports `CHECKOUT_CREATED=yes` or when this workflow itself created the epoch checkout. Reuse of an already-matching `pr-<PR_NUMBER>-R1` checkout is `no`. On a cloud review the helper reports `CHECKOUT_CREATED=no`; keep that value. Do not create a cloud checkout with WorkTrunk.

On a local review, equivalent direct WorkTrunk creation when the helper is unavailable: create `pr-<PR_NUMBER>-R1` from the observed `headRefOid` (fetch `pull/<PR_NUMBER>/head` first if needed), not from a possibly stale local `pr:<number>` branch tip. After creation, require `HEAD` equals the observed full head SHA; reset that disposable epoch branch to the SHA when it does not. Never reset or otherwise mutate the user's PR branch worktree.

On a cloud review, do not replace the helper with WorkTrunk. The checkout is the git toplevel of the current directory. Confirm `gh repo view --json nameWithOwner` equals `OWNER/REPOSITORY`. If `HEAD` already equals the observed `headRefOid`, keep the clone. If `HEAD` differs and `git status --porcelain` is empty, fetch `pull/<PR_NUMBER>/head` when that SHA is not already local, then `git checkout --detach` the observed SHA. If the clone is dirty, stop without checking out or resetting. Never `git reset --hard` the project clone. Never create a `pr-<PR_NUMBER>-R<epoch>` worktree or branch. `CHECKOUT_PATH` is that clone's absolute toplevel. `CHECKOUT_CREATED` stays `no`.

After selection, require `git -C "$REVIEW_DIR" rev-parse HEAD` to equal the observed full head SHA. A mismatch is a readiness blocker. On a local review, never repair a mismatch by mutating a non-epoch or otherwise pre-existing checkout; only recreate or pin a disposable epoch checkout owned by this review flow. On a cloud review, never repair a mismatch with `git reset --hard`. A dirty clone is a blocker.

Record checkout ownership separately from readiness. Setup failure does not grant permission to remove a checkout. Never remove the user's PR branch worktree, any non-epoch checkout, or the cloud project clone.

## 3. Gather The Context Brief

Create `WORK_DIR` under `SERIES_PARENT` as defined in `isolated-jobs.md`. Launch exactly one context gatherer with that file's handoff. Wait for `GathererResult` and `WORK_DIR/context-brief.md`.

Read the brief and the return contract. Do not gather GitHub, Git, repository, test, or Linear evidence in this session. Do not read changed source files in full. Do not load stack skill bodies. Reopen a named path only when a readiness field in the brief is incomplete.

Require the returned `ObservedHead` to match the handoff. Preserve `MatchedStackSkills` for later reviewer handoffs. Preserve `UnmatchedLanguages` and unexecuted, unavailable, pending, skipped, or failing checks as coverage or known gaps. If gathering fails or reports a material limitation, keep the partial brief when present and continue to readiness.

The brief on disk is the working context brief. Later stages update it in `WORK_DIR`; they do not reconstruct it from coordinator tool output.

## 4. Assess Initial Readiness

Apply the readiness gate in `review-contracts.md` to the gatherer's brief after gathering returns and before finding discovery. Write the initial decision and reasons into `Readiness` and `ReadinessHistory` on that working brief.

Readiness is `ready` only when Standard can defensibly review changed behavior and its immediate boundaries with the available intent, required evidence, stable scope, supported technology, and reviewer capability.

For `UNABLE TO REVIEW`, record all of:

- `Blocker`;
- `GatheredEvidence`;
- `AffectedCoverage`; and
- concrete `Remediation`.

Missing optional evidence is a named gap, not automatically a failure. Unsupported technology, unstable revisions, inaccessible required evidence, unreasonable Standard scope, or purpose that cannot otherwise be established is a failure.

### Failed-Readiness Path

When initial readiness fails:

1. Launch no focused or synthesis reviewer.
2. Keep the gatherer's partial brief when present, or write a truthful stub from the gatherer return if the brief file is missing. Fill readiness metadata on the working brief.
3. Build an empty terminal findings ledger containing `No findings.`, readiness metadata, `UnresolvedMaterialDecisions`, and coverage.
4. Build a final PERFECT artifact with `UnableToReview`, not `Recommendation`.
5. If no review occurred, add coverage affecting all six evaluable principles with `State: unable-to-review` and `Material: yes`; derive all six verdicts as `UNREVIEWED` and Taste as `N/A`.
6. Continue to staging, validation, and initial publication. A readiness failure is a review outcome, not a publication failure.

Do not clean up an owned checkout until these three artifacts have been published successfully and the pending GitHub review step has finished or been skipped.

## 5. Select And Launch Focused Reviewers

Proceed only while readiness is `ready`.

Apply every matching selection rule in `reviewer-orchestration.md`: security, data integrity, boundary integration, test evidence, and correctness and edge cases. If none applies, select one general changed-behavior reviewer. Combine coherent overlapping scopes; do not add a fixed roster or one reviewer per PERFECT principle.

Before launch:

- create a coverage target for every selected or known concern;
- enumerate each changed or relationship-affected cross-subsystem behavior;
- assign each boundary one primary owner and name both sides and the invariant;
- ensure unmatched-language and check-execution gaps remain represented; and
- create the complete bounded handoff required by `reviewer-orchestration.md`, including `MatchedStackSkills` from the gatherer.

Launch every independent focused reviewer in one concurrent batch under the concurrency rule in `reviewer-orchestration.md`. Start an assignment that needs another reviewer's result only after that result returns. Concurrency does not justify duplicate reviewers or Deep-style intentional overlap.

Use Bugbot or Security Review only when it fits a selected bounded assignment. Follow its strict target, branch-diff, and one-retry contract. Tool absence is not a gap when another capable reviewer covers the concern.

Wait for every launched discovery reviewer to return before synthesis. Convert a repeated tool failure, incomplete promised scope, head mismatch, or unavailable capability into an explicit coverage gap. A no-finding result must still name evidence examined and completed coverage.

## 6. Build The Candidate Ledger And Renew Readiness

Validate each reviewer result against its assignment and observed head. Preserve all concrete candidates, completed coverage, gaps, evidence, source-reviewer identity, and retained raw-output references.

Build the candidate ledger as follows:

1. Ingest every returned candidate; do not discard weak, duplicated, disputed, or apparently misclassified reports.
2. Normalize each into one falsifiable behavioral claim without inventing evidence.
3. Collect the complete batch before assigning IDs.
4. Sort by proposed PERFECT priority, affected behavior, normalized claim, scope, and reviewer identifier.
5. Assign stable PR-scoped IDs `F01`, `F02`, and so on.
6. Give every record an initial `candidate` disposition and provenance-rich history.
7. Convert completed promised scope to `reviewed` only after checking the return against the handoff. Preserve all incomplete scope as coverage gaps.

If any reviewer reports a material limitation or `EscalateReadiness: yes`, return to the readiness gate before synthesis. Append the renewed decision and reason to `ReadinessHistory`.

- Narrow only a genuinely non-material gap, retain it explicitly in coverage and verification gaps, and continue while readiness remains `ready`.
- If the limitation prevents a defensible Standard recommendation, set final readiness to `UNABLE TO REVIEW`. Do not manufacture, dismiss, or weaken a finding to avoid that result, and do not switch to Deep.

For renewed `UNABLE TO REVIEW`, retain all gathered evidence and provenance, ensure every candidate that can be adjudicated has an evidence-supported terminal disposition, and represent evidence that cannot support a finding as coverage rather than a fabricated claim. A candidate blocked from adjudication by the same material evidence gap may remain `candidate` only when its failed verification and qualifying coverage or readiness escalation are recorded and the final outcome is `UnableToReview`.

## 7. Run Bounded Synthesis

When candidates exist and readiness permits synthesis, launch exactly one synthesis reviewer after discovery completes. Give it only the bounded packet defined in `finding-synthesis.md`: the working brief path, compact relevant context, complete candidate records, verification reasons, directly available scope, permitted evidence, exclusions, and known gaps. Do not paste gatherer or reviewer transcripts.

The synthesis reviewer must:

- compare semantic behavior and claims rather than wording or line anchors;
- merge provenance into one representative while preserving duplicate records;
- select the earliest applicable PERFECT principle;
- record and resolve disagreements from evidence, not votes;
- perform additional Standard verification for every blocking, disputed, or weakly evidenced candidate;
- personally reopen decisive evidence before retaining a material claim; and
- return one normalized update for every candidate plus coverage, verification, unresolved-decision, and readiness updates.

It must not mutate artifacts, derive the recommendation, broaden into Deep context, or delegate.

If there are no candidates, do not launch synthesis merely to confirm an empty ledger. The coordinator still finalizes coverage and outcome.

Validate the synthesis response before applying it:

- every input ID has exactly one update;
- representatives, duplicates, and supersession links resolve;
- merged provenance is not lost;
- Purpose findings are blocking;
- Clarity and Taste findings are advisory;
- required verification is evidenced; and
- no `candidate` remains when the final outcome can be a definitive recommendation.

Apply normalized updates and append, never replace, disposition history. Keep dismissed, duplicate, and superseded records in the ledger. Only verified records are retained in the final review.

If synthesis escalates a new material limitation, renew readiness again using the rules above. Append the decision, preserve the limitation as coverage, and produce `UNABLE TO REVIEW` when it remains material. Do not convert inability to verify into an advisory concern or an automatic Deep run.

## 8. Compile The Three Artifacts

Derive final coverage first. Preserve the same complete coverage records in all three artifacts, including unmatched-language and unexecuted-check gaps.

Then derive, in order:

1. final readiness;
2. `UnresolvedMaterialDecisions`;
3. retained verified blocking and advisory findings;
4. ordered PERFECT verdicts under `review-contracts.md`; and
5. exactly one outcome.

Use `UNABLE TO REVIEW` when readiness failed, a material scoped gap could change the recommendation, or Purpose coverage is unresolved. Otherwise use `REQUEST CHANGES` for any retained verified blocker, `NEEDS DISCUSSION` for an unresolved material decision without a blocker, and `APPROVE` in all other cases.

Place every retained verified finding exactly once under its earliest applicable principle. Omit empty finding sections. Keep all non-retained records in the ledger. Put explicit missing evidence and unexecuted checks in verification gaps even when they are non-material.

Create `SERIES_PARENT`, but keep `SERIES_DIR` absent. Create a uniquely named temporary staging directory as a sibling of `SERIES_DIR` on the same filesystem, for example:

```text
<SERIES_PARENT>/.pr-<PR_NUMBER>.standard-review-staging.<unique-suffix>
```

Copy the working `context-brief.md` from `WORK_DIR` into staging after applying final readiness, coverage, and identity fields. Write `findings-ledger.md` and `perfect-review.md` from the ledger and compilation results. Do not reconstruct the brief from coordinator tool output.

Staging must contain exactly:

```text
context-brief.md
findings-ledger.md
perfect-review.md
```

Do not write raw output, logs, markers, backups, epochs, `WORK_DIR` contents other than the brief, or temporary fragments into the staging directory. Before validation, require that the staging directory contains exactly those three regular files and no other entry.

## 9. Validate And Publish The Initial Review

Run the validator against staging:

```bash
"<skill-directory>/scripts/validate-review-artifacts" "$STAGING_DIR"
```

The templates are the format; the validator only confirms the three files agree and the finding IDs line up. If it fails, fix the field it names from the template and rerun. Do not open the script to learn the format. Do not publish an invalid set. If the defects cannot be corrected without inventing evidence or violating a contract, report the blocker, leave `SERIES_DIR` untouched, and do not clean up an owned checkout.

Immediately before publication, require again that `SERIES_DIR` does not exist and staging contains exactly the three validated canonical files. If the destination appeared, stop without overwriting or merging it.

Publish the initial review by renaming the entire same-filesystem staging directory to `SERIES_DIR` in one operation. Do not copy or move the three canonical files one at a time. This initial-only publication relies on an absent destination and directory rename; do not add the incremental workflow's backup or `.publish-in-progress` marker behavior.

After the rename:

1. require that `SERIES_DIR` contains exactly the three canonical files and no other entry;
2. rerun `validate-review-artifacts` against `SERIES_DIR`; and
3. treat publication as successful only if both checks pass.

Never replace an existing canonical file. A publication collision or post-publication validation failure is a blocker requiring manual inspection; do not improvise an update or cleanup protocol.

## 10. Draft Pending GitHub Review

After successful artifact publication, follow [pending-github-review.md](../references/pending-github-review.md) before checkout cleanup.

Select only comments worth making from the published ledger and `perfect-review.md`. Verify every selected comment in one batch of isolated subagents (run code when claiming a regression or similar code issue) and do not imply the PR introduced a pre-existing issue (no `Pre-existing:` lead). Then rewrite every confirmed comment in one batch of independent readability subagents, each seeing only its own verified claim, anchor, and evidence, in plain, simple, clear language. After that batch, create or extend an unpublished (`PENDING`) GitHub review with those inline comments. Leave the review body empty unless a one-line closer is needed; never rehash the comments there. Never submit or publish the review.

Skip this step when there are no surviving comments, when readiness published `UNABLE TO REVIEW` with no comment candidates, or when this invocation is otherwise barred by that reference. A GitHub draft failure after successful artifact publication is reported but does not roll back the series.

## 11. Cleanup And Return

Only after successful publication and after the pending GitHub review step has finished or been skipped, remove the checkout when it is a local disposable epoch checkout and:

```text
CHECKOUT_CREATED_BY_THIS_INVOCATION = yes
```

Use:

```bash
wt remove --yes --foreground "$REVIEW_DIR"
```

Never remove a checkout unless `CHECKOUT_CREATED_BY_THIS_INVOCATION=yes` and it is the disposable epoch checkout for this local review. Never remove the user's PR branch worktree. Never remove the cloud project clone. Never call WorkTrunk on a cloud review. Never remove any checkout after failed identity resolution, failed readiness publication, staging failure, validation failure, or publication failure. Failed readiness with successfully published artifacts is successful publication and therefore permits the pending-review step and cleanup of a directly owned local epoch checkout.

After successful publication and the pending-review step, remove `WORK_DIR`. On any earlier failure, leave `WORK_DIR` in place.

Return:

- the final recommendation or concrete `UNABLE TO REVIEW` details;
- the absolute canonical artifact directory and the three filenames;
- the observed head, epoch label (`CHECKOUT_BRANCH`), and Standard mode-selection provenance;
- material coverage and verification gaps, including unmatched languages and unexecuted checks;
- whether a later Deep review is recommended, without claiming it ran;
- pending GitHub review status (skipped, drafted unpublished with review id and comments, or failed), noting that it was not published; and
- checkout cleanup status, distinguishing a removed owned local epoch checkout, a preserved local checkout, and a cloud project clone left in place.
