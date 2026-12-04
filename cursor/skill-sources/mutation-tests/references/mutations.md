# Mutations

Load this with the skill. Each item is a mutation plus the tell that the named examples did not catch it. Prefer running the mutation. The examples are shapes, not scripts to paste into a foreign repo.

## 1. Setup already holds the production result

**Mutation:** Delete the callback, generator, or assignment under test.

**Tell:** Examples still pass because FactoryBot/`let`/`before` set the field before `save`. FactoryBot assigns declared attributes first; a `return if field.present?` guard then no-ops.

**Variant:** The factory value uses the same generator as production (`SecureRandom.uuid`), so a format regex is satisfied either way. Changing production to `SecureRandom.hex(8)` also stays green.

**Fix shape:** In the example that claims generation, leave the field nil (or drop the factory line if nothing else needs it). Re-run the deletion: the example must fail with `expected nil to match …`.

**Analog that is not this mutation:** A factory assignment *is* load-bearing when `to_create` skips validations and production generates from `validate … on: :create`. Check the persistence path before calling the factory line redundant.

## 2. Incidental-only coverage

**Mutation:** Same as (1), then run the named file *and* neighbors.

**Tell:** Named examples pass. A different spec fails because it happens to need the field, duplicate path, or callback.

**Why it matters:** The neighboring path can be deleted in an ordinary cleanup (two duplication methods become one; a clone merge that nulled the field goes away). The suite stays green and the callback has zero coverage.

**Fix shape:** Make a named example fail on the mutation. Do not rely on the neighbor.

## 3. Natural zero / empty collaborator

**Mutation:** Replace the computed payload with a constant zero, empty array, or `nil` (`{ mau: 0 }`, `[]`).

**Tell:** The example already expected that value because `build_stubbed` / missing stub sent a real query that matches nothing, or never stubbed the collaborator at all.

**Fix shape:** Stub the boundary and return a distinctive value (not 0, not `[]`). Assert `with` that value. Sociable alternative: persist enough real data that a wrong computation cannot land on the default.

## 4. Clock and zone coincidence

**Mutation:** Swap `all_month` for `all_day`, or `'Eastern Time (US & Canada)'` for `'UTC'`.

**Tell:** `travel_to` is noon UTC on a mid-month day, so UTC and Eastern agree on date and month. The assertion recomputes `as_of.to_date` with the same hardcoded zone as production, so it cannot disagree.

**Fix shape:** Freeze a clock where the zones straddle a date or month boundary. Assert the range and timezone arguments, not a date derived from the implementation's own zone constant.

## 5. Received, but not `with`

**Mutation:** Change the payload, prefix, status string, or keyword args. Leave the method name alone.

**Tell:** `have_received(:bulk_upsert)` / `have_received(:sync)` passes because the example never constrained arguments. Skipping `with` "because a lower layer covers it" means this layer cannot catch a wrong mapping.

**Fix shape:** `with` the distinctive arguments that would be wrong, or drop the example if the lower layer already pins this exact call.

## 6. Dual-layer copy

**Mutation:** None required if both examples arrange the same two records and assert the same error.

**Tell:** Request spec only confirms the error reached JSON:API, and a sibling field already established that shape. Unit spec already names the particular error class. Both the request spec and the unit spec already exist.

**Fix shape:** Keep the layer that names a distinct defect class. Trim the other.

**Analog that is not this mutation:** The request spec, job spec, or presenter spec is the only copy, or the policy spec, service spec, or model spec does not pin this branch. That is mutation 13: move. Never keep both.

## 7. Tests heavier than the code

**Mutation:** Imagine deleting the production method; the remaining body is a parameter-to-collaborator map with no branches.

**Tell:** Spec file stubs a gateway, skips `with`, uses `build_stubbed`, stubs collaborators the class never touches. Author and reviewer agree the tests are more complex than the code.

**Fix shape:** Delete the spec file. Do not add more stubs to make it "sociable."

## 8. Mock theater

**Mutation:** Change a branch in production that the mocks never execute (retry vs notify, iframe vs HTML, scroll-id present vs absent).

**Tell:** Nearly every collaborator is a double. The example proves messages were sent, not that the job does the work. Or a spec asserts `Honeybadger.notify` was not called directly while an Active Job callback still notifies.

**Fix shape:** Move one boundary back to real (job + real objects, request spec for the format branch). If the seam is HTTP, stub HTTP, not the code under test.

## 9. Missing negative path

**Mutation:** Invent a record the production filter should ignore (asset with someone else's `external_id`, feature key on an exclude list).

**Tell:** Happy-path upsert/delete specs pass. There is no example that the unrelated record is left unchanged. A too-wide filter is therefore untested.

**Fix shape:** One example with an outsider record and an assertion it was not written/deleted.

## 10. Spec claims a switch production never reads

**Mutation:** Delete the ENV/config branch the spec names, or hardcode the default.

**Tell:** The spec expects `START_DATE` (or similar) to shrink a window; production never reads it. Inspection is enough if the identifier appears only in the spec.

**Fix shape:** Either read the switch in production or delete the example.

## 11. Library-owned behavior

**Mutation:** None. Ask whose suite already covers it.

**Tell:** Specs restate Doorkeeper, Rails validations, or client-library semantics this app did not wrap with extra behavior.

**Fix shape:** Drop the examples. Keep only this app's wrap (copy scroll id off our exception, map our error to JSON:API).

## 12. Same outcome, two exceptions

**Mutation:** None if both examples rescue into the same user-visible result.

**Tell:** Two examples, two exception classes, identical assertion, double runtime.

**Fix shape:** Keep one unless a branch *does* something different (copy an id when present, skip cleanup when absent). If the branch differs, say so in the example name and assert the difference.

## 13. Wrong layer

**Mutation:** No-op or delete authorize, param transform, or rescue in the request, job, or presenter. If those methods are absent, skip the no-op. If the example fails after the no-op, skip this item. Then mutate the lower seam (policy, service, or model). If you cannot name that policy, service, or model, ask which one the request, job, or presenter calls.

**Tell:** The example is in a request spec, job spec, or presenter spec. The example stays green after the no-op and fails after the lower-seam mutation. Assertions are status, forbidden, or created, with none of: permit list, rescue title, audit context, query overlay.

**Why it matters:** The example fails the lower-seam mutation, so the classification table calls it genuine coverage. The cost is HTTP, auth, or Elasticsearch setup for a branch on the policy, service, or model. Genuine coverage is not a reason to keep the example in the request spec, job spec, or presenter spec.

**Fix shape:** If the policy spec, service spec, or model spec already pins this branch, delete the example from the request spec, job spec, or presenter spec (mutation 6). If this example is the only pin, move it to that spec. If that spec file is missing, create it with this example. Do not drop the only pin. Never keep both "for confidence." Do not add a permit list, rescue title, audit context, or query overlay assertion to keep the example in the request spec, job spec, or presenter spec.

**Analog that is not this mutation:** A request spec that asserts `create_params` persisted through the permit list stays in the request spec. A request spec that only asserts 403 for a policy the service calls is wrong layer. Named examples stay green while a neighbor fails: that is mutation 2.

## Removals

Run these even when the named example fails its mutation. A red example can still be the wrong one to keep. File one reason, the sharpest. Cite `path:line`. Name the defect class that disappears.

Mutations 6, 7, 11, 12, and 13 are removals. The tells below cover the cases those five miss.

### R1. Redundant

**Tell:** Two or more examples in the same file fail together. They do not name different branches, boundaries, or user-visible outcomes. Copy-pasted examples with a different label, id, or fixture count.

**Also:** Mutation 6 (dual-layer copy) and mutation 12 (same outcome, two exceptions). A broader example that already arranges the same records and asserts the same outcome makes the narrower one redundant.

**Fix shape:** Keep the example closest to the seam. Delete the others.

### R2. Copy-locked

**Tell:** The expected value repeats a string production already contains: a label, heading, button, error sentence, snapshot of rendered text, or a source literal with no transformation between them. Editing that text fails the example. Status, role, error class, navigation, and the field under test stay the same.

**Keep the words when** an external contract, a published error code, a wire format, or the ticket names that exact text. Otherwise assert the behavior (status, role, error class, field, presence). If the string is the whole example, delete it.

### R3. Setup costs more than the claim

**Tell:** The arrange is factories, stubs, `travel_to`, auth, or several records. The production behavior is a constant, a getter, a one-line delegation, or a branch with no interesting wrong answer. The setup is longer than the code it protects.

**Also:** Mutation 7 (tests heavier than the code).

**Fix shape:** Delete the example. Do not add setup to rescue it.

### R4. More hassle than the defect

**Tell:** The example fails on incidental edits (wording, markup wrapper, key order, timestamp formatting) or restates framework or library behavior (mutation 11). Deleting it lets no product bug through that another example does not already catch. A trivial delegation or getter whose only failure mode is "the literal changed in one place" belongs here.

**Fix shape:** Delete it. If a real behavior is buried under the incidental assertion, keep one assertion on that behavior and drop the rest.

**Not a removal:** the example is the only one that fails when a real branch, boundary, filter, security check, or reported bug is broken. Narrow it.

### R5. Wrong layer

**Tell:** The example is in a request spec, job spec, or presenter spec. Assertions are status, forbidden, or created, with none of: permit list, rescue title, audit context, query overlay. The branch lives on a policy, service, or model. Cite `path:line`. Name the policy spec, service spec, or model spec the example moves to.

**Also:** Mutation 13 (wrong layer). Dual-layer copy (mutation 6) is the special case: that spec already pins this branch.

**Fix shape:** If that spec already pins this branch, delete the example (mutation 6). If this example is the only pin, move it to that spec. If that spec file is missing, create it with this example. Do not drop the only pin. Never keep both "for confidence." Do not narrow the example in the request spec, job spec, or presenter spec.

**Not a removal of the check:** If this example is the only pin of a security check or real branch, move it. Do not drop it. HTTP, auth, or Elasticsearch cost on the request spec, job spec, or presenter spec does not make the check optional.

## Mutation order

When time is limited, run in this order:

1. No-op the production method or callback.
2. Change one distinctive literal (generator, timezone, payload, prefix).
3. Check factory/`let` pre-assignment and `build_stubbed`.
4. Check clock coincidence and natural zeros.
5. Check dual-layer copies, wrong layer, library-owned specs, and missing negatives.
6. Walk every example for the removal tells even when it failed: redundant, copy-locked, setup heavier than the claim, hassle, wrong layer.
