# Inchworm

One small change per weekday. It hands a thin find to a visible workspace and then stops.

## Why it exists

- Small cleanups never earn a ticket, so they sit in the repo for years.
- An agent can do one a day without needing attention.
- Every PR has to be small and leave behavior alone. That cap is the point.

> Make the change easy, then make the easy change. —Kent Beck

- Inchworm only does the second half.
- If a find needs a refactor first, it marks the find `too_large` and quits for the day.
- Lots of days it makes nothing. Good. The other option is a 600-line PR nobody reads.
- The scary day is the one where it thinks something big is small. So far it stops.
- Doing the refactor as its own daily PR is not built yet.

## How a day runs

- A LaunchAgent runs gated `inchworm run` every 30 minutes, weekdays 8:00 to 15:30. `inchworm now` is the same core without those gates.
- Each repo gets a gitignored `.inchworm.yml`: notes the agents have to follow, the last run date, the open draft URL.
- One find a day, one open draft. Miss a day and it stays missed.

1. **Scout.** Four agents go looking: code smells, lint, production errors, the backlog.
2. **Curate.** Fold the duplicates into `finds.md`, rank them, keep 20.
3. **Pick.** The top one, or none.
4. **Thin-check.** In the registered checkout. Not thin becomes `too_large` and gets no workspace.
5. **Hand off.** A visible Herdr workspace, prompted to follow ship with the find. The day stamps when that prompt lands.

Two early mistakes:

- Record progress while a run is alive, and stamp the day when the ship prompt lands. A tick that arrives during the run does not start a second one. A run that finishes without a prompt leaves the day open, so the next tick can pick again.
- Keep the tool's name out of the branch. Commits and PR copy belong to ship.

## Things it won't do

- Plan, implement, push, or open the draft from the LaunchAgent. Ship does that.
- Merge, or mark a draft ready. A human does that.
- Open a second draft while one is still out.
- Pass `--yolo`, `--force`, or `--trust` to any agent.
- Invoke the workspace skill.
- Make the change bigger to fit the find.

---

Built over a few evenings. Runs on a laptop against a couple of repos.
