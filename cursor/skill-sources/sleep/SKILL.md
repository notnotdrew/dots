---
name: sleep
description: "Use when the user wants the computer kept awake for a long task, or wants sleep restored. Do not use for anything other than macOS idle sleep."
disable-model-invocation: true
---

# Sleep

Use this when a task must keep running on this Mac without idle sleep. Prefer the bundled script over changing `pmset` (no sudo, easy undo). Closing the lid still sleeps the machine.

## Toggle (humans)

`stay-awake` is on PATH. With no args it toggles: if the stay-awake launchd job is loaded, it stops it and says it will sleep now; if it is not, it starts it and says it will stay awake.

Do not call the no-arg toggle from an agent. Infer enable / disable / status and pass that subcommand.

## Script

Run from this skill directory, or as `stay-awake` on PATH:

```bash
scripts/stay-awake enable
scripts/stay-awake disable
scripts/stay-awake status
```

`enable` loads a launchd agent (`local.stay-awake`) that runs `caffeinate -dims`. `disable` unloads it. Display sleep, idle sleep, disk sleep, and AC system sleep are asserted until disable.

launchd owns the process so it outlives the shell and agent session that started it. A plain backgrounded `caffeinate` does not: it is killed with the calling command's process group, which used to end stay-awake about five seconds after `enable`. The agent is bootstrapped from the state dir rather than `~/Library/LaunchAgents`, so it does not come back after a logout or reboot.

Verify with `pmset -g assertions | grep caffeinate` if a sleep is reported despite `status` saying on.

## Agent steps

1. Infer intent: keep awake → `enable`; restore sleep / undo → `disable`; check → `status`.
2. Run the matching command. Use the skill path `~/.cursor/skills/sleep/scripts/stay-awake`.
3. Tell the user the result (on/off and pid if on).
4. If they asked to keep a *specific* command alive, `enable` is still enough; do not wrap their task unless they ask.

## Do not

- Change `pmset` or System Settings unless `caffeinate` is unavailable.
- Leave stay-awake on after the user asks to undo.
- Claim lid-closed sleep is prevented.
- Call `stay-awake` with no args; that toggle is for a human at a terminal.
