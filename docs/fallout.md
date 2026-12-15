# Fallout

Twice a weekday, look for production issues that may be fallout from this repo's recent trunk commits. Init sets that up.

## Init

From the repo, run `fallout init`.

It writes:

- `fallout/guide.md`. A short placeholder for the procedure a scan follows.
- `fallout/config.yml`. Version 1. `trunk` is blank, which means main.
- `fallout/log.md`. A one-line heading.
- `fallout/notes/`. An empty directory.

It appends `fallout/` to the global gitignore (`~/.gitignore_global`). It registers the absolute path of the current directory in `~/.config/fallout/config.yml` (or `$XDG_CONFIG_HOME/fallout/config.yml` when that is set).

The registry is version 1. The defaults are runtime `cursor-cli`, weekdays (`mon` through `fri`), window `08:00-16:00`, and `catch_up_missed_days` false. Repos are a list of absolute paths.

Init is idempotent. A second init keeps a single registry entry and a single gitignore line. It does not replace guide, log, or config contents that are already there. Notes already in the directory stay.

## Run

`fallout run` considers each registered repository on weekdays. The morning slot is 10:00 until 12:00. The afternoon slot is 14:00 until 16:00. 10:00 and 14:00 are inside their slots. 12:00 and 16:00 are outside. A weekday hour that is not a slot skips the repo and does not query. A weekend skips the repo.

`fallout/notes/<yymmdd>-<slot>.md` is the slot stamp. `yymmdd` is the local date as six digits. `slot` is `am` or `pm`. When a quiet note exists, the slot is skipped. A live `progress_pid` in `fallout/config.yml` blocks another run. A pid whose process is gone is cleared, and the tick continues. If preflight or the fetch fails, the note is not written, so the slot stays unstamped and a later tick in the same slot can retry.

An eligible scan fetches the configured trunk (`trunk` blank means main). After the fetch, an empty 14-day author log is a quiet stamp from the coordinator: no query and no agent. Repos that have author commits share one query pass per `fallout run`. That pass snapshots Datadog error counts, Honeybadger faults, and Linear issues created in the last 14 days. The mapper runs only when the snapshot has a candidate for that repo's `signals`; a missing or empty `signals` key means the repo is always a candidate. The mapper is `agent -p --trust` in the registered checkout. It does not open Herdr. It is `agent -p` with `--trust`, so a headless run can write the note. Without `--trust` the agent stops on workspace trust and the slot stays unstamped. The mapper follows the registered guide, and it writes the log and the slot note itself.

The coordinator keeps a note only when it opens with `quiet` or `suspicious`. A quiet note stamps the slot. A suspicious note stamps the scan. A rejected note is deleted and the slot stays unstamped.

A suspicious note whose diagnosis workspace is not yet recorded opens `drew/fallout-<yymmdd>-<slot>` with herdr. The checkout is the registered directory plus `.drew-fallout-<yymmdd>-<slot>`. The create passes `--path` and `--no-focus`. The worktree's `fallout/` entry becomes a symlink to the registered checkout's directory. The coordinator starts a cursor agent in that workspace and prompts it to `/diagnose /delegate` the claim in the note. There is no Linear ticket. If the fetch or the Herdr open fails, `open_diagnosis` is not recorded, so a later tick in the slot retries the workspace and does not run the scan again.

When a diagnosis workspace opens, the note is shown in the worktree pane with `bat --paging=never`, or with `cat` when `bat` is not on that pane's PATH. A quiet slot is not shown.

## LaunchAgent

`fallout launchd-setup` installs a LaunchAgent that ticks `fallout run` on weekdays from 10:00–11:30 and 14:00–15:30, every 30 minutes.

The LaunchAgent does not inherit the interactive shell, so `fallout run` loads unset `HONEYBADGER_*` exports from `~/dots/zsh/secrets.zsh` without sourcing the rest of that file.

Grant Full Disk Access only to the runner path that command prints. A rebuilt runner needs the grant added again.

## After init

Move `fallout/` into `~/dots-private` and replace the checkout path with a symlink. Same kind of step as inchworm. The script does not do it.
