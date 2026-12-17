# Ship workspace prompt

Live runs: a short thin-check prompt in the registered checkout writes
`.inchworm/plan.md` or `not_thin`. It does not follow `simple-plans`.
`not_thin` marks the find `too_large`; there is no workspace.
A thin find opens a visible Herdr workspace and prompts that agent to follow
`ship` with the find. See [implement-boundary](implement-boundary.md).

The **workspace agent** follows `ship`. The LaunchAgent does not implement.

## Inputs

- The find's title, summary, and evidence (the coordinator passes the text, not the find id), including a `Work item:` line
- Working directory: the Herdr checkout on branch `<branch_prefix>/<slug>-<YYYYMMDD>`
- Optional **Repo guidance** from `.inchworm.yml` `guidance` (injected by the coordinator)

## Do

- Follow `ship` with the find
- Make the smallest change that addresses it **and preserves every other caller's semantics** — smallest means smallest blast radius, not smallest diff
- If retry, discard, notify, or error classification already lives in a shared module, stop unless the patch stays next to the code that already owns that policy. If you cannot tell who else would inherit a different retry, fail, or report meaning, that is too large (see [shared-seam](shared-seam.md))
- If the selected find is a defect, lint, or leftover inside unused or otherwise dead code, delete that code instead of patching it when the deletion is still a thin PR. If deletion is too large, or the find is a leftover write inside a block comments already mark undocumented, temporary, or "maybe remove," stop. A nibble does not make the real deletion easier

## Do not

- Do not treat a unit spec that the client no longer notifies as proof the noise is gone
- Do not push a retry, discard, or classification predicate into a shared client as a stand-in for moving the seam
- Do not implement a micro-cleanup nested under an unresolved removal or product question
- Do not patch unused or dead code as a stand-in for deleting it
- Do not name the tooling, the prompt, automation, or agents in the commit, title, or body — see [authored-output](authored-output.md)
- Do not pass or request `--yolo`, `--force`, or `--trust`

## Outcomes the coordinator expects

- Ship prompt landed → day stamped; find stays open for the draft gate to see later
- Planner `not_thin` → find marked `too_large`; no workspace
- Planner non-zero or missing plan → find marked `deferred`; progress cleared; day not stamped
- Herdr open or prompt failed → find stays open; day not stamped; a later tick retries
