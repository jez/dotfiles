# multimux: User guide

Draft. How to use agent terminals across machines from tmux on a laptop. For how it works, see [the architecture overview](architecture.md).

## Setup

### Each machine your agents run on

1. Install hc 0.1.23 or later.
2. Start its server at boot. On Linux with systemd, a user unit like this one does it:

   ```ini
   # ~/.config/systemd/user/hc-at-boot.service
   [Unit]
   Description=Start the herdr-core server so kept terminals come back

   [Service]
   Type=oneshot
   ExecStart=%h/.local/bin/hc server status

   [Install]
   WantedBy=default.target
   ```

   Enable it with `systemctl --user enable hc-at-boot.service`. Use `hc server status`, not `hc server start`: it starts a stopped server with a clean login environment, where `start` copies the environment of whatever runs it.

   If hc's server was already running before you added the unit, restart it through the unit once, so that it has the same environment it will have after a reboot: `hc server stop; systemctl --user start hc-at-boot.service`.
3. If your login shell isn't the shell you work in, tell hc which one to start, in `~/.config/herdr-core/config.toml`:

   ```toml
   shell = ["/usr/bin/zsh"]
   ```

4. For agents to come back in the same conversation after a reboot, they need to announce how to resume (OSC 7577). Claude Code and Codex don't yet, so register [`hooks/resume-hook`](../hooks/resume-hook) as a session-start hook, which does it for them. It needs Linux and jq. In `~/.claude/settings.json`:

   ```json
   "hooks": {
     "SessionStart": [
       { "hooks": [{ "type": "command", "command": "/path/to/multimux/hooks/resume-hook claude" }] }
     ]
   }
   ```

   And in `~/.codex/hooks.json`, the same with `codex` in place of `claude`. Codex asks you to trust a new hook once.

### The laptop

1. Install hc and [multimux](../README.md#install). hc starts its own server the first time you use it, so the laptop doesn't need a boot unit.
2. Add each machine once with `multimux machine add box1`, which runs `hc machine add` and takes the same arguments (any ssh destination works). `hc machine ls` should list them as connected. To show a short label in its tabs, such as an emoji or a number, add `--label 🍞` before the machine, or later run `multimux machine label box1 🍞`. Labels are kept on the laptop, in `~/.local/state/multimux/labels.json`, and needn't be unique.
3. Run `multimux` to open a tmux server that shows these machines' terminals. Run it again to reattach. `multimux open <name>` opens another one, named `multimux-<name>`.

The session is called `multimux`. Plain `tmux` invocations remain separate: only tmux servers named `multimux` or `multimux-<name>` are affected.

## Commands and keys

multimux binds no keys of its own. These are the commands to bind, with the keys `tmux/keys.conf` suggests:

| Command                           | What it does                                                                     | Suggested key                      |
|-----------------------------------|----------------------------------------------------------------------------------|------------------------------------|
| `multimux pick`                   | Pick an agent (status, box, title) and jump to it, or open it                    | `prefix a`                         |
| `multimux new --pick-machine`     | Pick a machine and open a shell window there, in its home folder                 | `prefix N`                         |
| `multimux new`                    | New shell window on this pane's machine and folder (the laptop outside hc panes) | `prefix C`                         |
| `multimux unread`                 | Mark the focused agent's turn unread                                             | `prefix u`                         |
| `multimux seen --terminal <t>`    | Mark terminal `<t>`'s finished turn read (like `box1/t3`), without focusing it   | `ctrl-r` in the picker             |
| `multimux seen --all-done`        | Mark every done agent's finished turn read                                       | `alt-r` in the picker              |
| `multimux quiet [--terminal <t>]` | Mark the focused agent's (or `<t>`'s) finished turn as needing nothing           | `prefix Q`, `ctrl-x` in the picker |
| `multimux machine add`, `label`   | Add a machine to hc, or set the label its tabs show                              |                                    |

Run `pick` and `new --pick-machine` in a popup (`display-popup -E`), since they need a terminal for fzf. `prefix C` replaces tmux's customize-mode; the other keys are unbound in plain tmux.

Splits and new windows need no bindings of their own: every new pane is an hc shell, so whatever you start in it, an agent above all, is on the agent line. In a pane that shows an hc terminal, any `split-window` (whatever key runs it, with whatever size and direction) starts the new pane as an hc shell on the same machine, in the folder that terminal is in now. Any other new pane, including multimux's first window, tmux's own `prefix c` and a split of a plain pane, starts as an hc shell on this machine, in the folder tmux gave the pane. A window or split that names a command of its own (`new-window htop`, `split-window zsh`) runs it as a plain tmux pane, as usual, so that's the way to get a shell that hc doesn't track.

Put your bindings in `~/.config/multimux/tmux.conf`, which loads only in multimux servers.

Bindings that act differently in some programs, like [vim-tmux-navigator]'s ctrl-h/j/k/l in Vim, can't find the program the usual way (`ps` on `#{pane_tty}`, or `#{pane_current_command}`): a pane that shows an hc terminal runs only the viewer. Its `@hc_program` pane option names the terminal's foreground program instead (`nvim`, `zsh`, `claude`), and the status watcher keeps it up to date. For the other direction, a program in an hc terminal can ask multimux to move to the next pane, as vim-tmux-navigator does at the edge of Vim's splits, by setting a label on its own terminal: `hc label "$HC_TERMINAL_ID" multimux.select-pane=L.<anything new>` (`L`, `D`, `U` or `R`) runs `select-pane -L` from the focused pane that shows it. multimux acts on each value once, so make it new every time (a pid and a count will do).

[vim-tmux-navigator]: https://github.com/christoomey/vim-tmux-navigator

## Everyday things

- **Start an agent on a machine:** pick the machine (prefix N), `cd` somewhere, run `claude`. It shows up on the agent line as soon as it starts. On this machine, any new window or split will do.
- **Leave it:** close the pane or the tab (tmux's prefix x or prefix &), or detach from tmux. That closes only the view: the agent keeps running on its machine, and the agent picker (prefix a) brings it back. There's no separate detach command.
- **When a program exits:** the pane closes if it was a shell or the program exited cleanly. If it failed, the pane offers to run it again (r). It also closes without asking when its terminal was removed, or when agentwork ended the worker on purpose (the terminal carries the `aw.closed` label); the status line says which.
- **After a machine reboots:** nothing to do. Agents come back in the same conversation and folder, and panes reattach.
- **After updating multimux:** source your tmux config again in each multimux server, e.g. `tmux -L multimux source-file ~/.tmux.conf`. That restarts the status watcher with the new code: it would otherwise keep running the old one until its tmux server exits. Panes already open keep their old `attach` loop until you reopen them.
- **Clean up finished terminals:** `hc ls --all` lists them; `hc rm <address>` removes one.

## Reading the status

The second status line lists every agent on every machine, those needing you first, each in its status's color:

| Mark | Color             | Meaning                                                              |
|------|-------------------|----------------------------------------------------------------------|
| ●    | red               | blocked: it needs you, at a permission prompt, a question or a login |
| ✗    | red               | error: its turn failed                                               |
|      | green             | done: finished a turn you haven't seen                               |
|      | yellow            | idle, including an agent that hasn't had a prompt yet                |
|      | like a tab        | working                                                              |
|      | like a tab        | closing: its reply was to agentwork's cleanup prompt (below)         |
|      | like a tab        | quiet: you marked its finished turn as needing nothing (below)       |

An agent that hasn't reported any status yet also shows as blocked. Agents report through hooks, and Claude Code runs none until you answer its "trust this folder?" prompt, so this is usually that prompt. multimux recognizes agents by program name: `claude`, `codex`, `pi`, `gemini`, `opencode`, `amp`, `cursor-agent` and `droid`.

A machine that can't be reached shows as a red "unreachable" segment until it's back.

The status watcher follows hc through `hc events`. When the core closes that stream, as it does on every restart (`hc update` restarts it), `hc events` exits with status 0 and the watcher starts another, noting it in a log in `~/.local/state/multimux/`. If it exits any other way, or exits three times in a row within a minute of starting, a red "hc events exited" segment says when and with what status, and names that log, which also has what it printed to stderr. Until then the agent line redraws only every 2 s instead of on every change. Once you've looked, restart the watcher by sourcing your tmux config again (see "After updating multimux" above).

A coordinator, any agent named `*-coord` (like agentwork's `aw-coord`), always comes first, set apart from the rest by a gap. A coordinator is idle most of the time, waiting for you to ask it something, so idle it stays quiet everywhere: on the agent line it takes the accent of its machine (see below), so it's easy to find, or an unfocused tab's colors if that accent is a yellow; its tab number stays plain; and the picker shows it plain and lists it with the working agents rather than the idle ones. Blocked, errored or done, it takes its status's colors like any other agent.

Tabs that show hc terminals are named after them: the machine's label (from `multimux machine label`), the mark of the window's most urgent status (if it has one), then each terminal's agent or program, like `🍞 ● claude, zsh`. The tab number takes that status's color, so tabs that need you stand out.

A done agent turns idle once you focus its pane. `multimux unread` (prefix u) marks the focused one unread again. In the agent picker (prefix a), ctrl-r marks the highlighted agent's turn read without going to it, and alt-r marks every done agent's.

Idle yellow means an agent may be waiting on you. When you know its finished turn needs nothing more, `multimux quiet` (prefix Q) marks the focused agent's turn quiet, and ctrl-x in the picker the highlighted one's: it shows plain, last, like a working agent, and stays quiet when you look at it. Its next turn shows as usual, and prefix u still marks it unread.

When agentwork sends a worker its cleanup prompt, it labels the worker's terminal `aw.cleanup=<turn>`, the turn the worker's reply ends. That reply is for agentwork, which closes the terminal the next time it runs, so the turn shows as closing (plain, last) rather than done. If you come back to the worker, its next turn shows as usual, and prefix u still marks it unread. `hc ls` doesn't list labels, so the status watcher asks `hc get` about each turn that would otherwise show as done, once, and keeps the answer in `~/.local/state/multimux/cleanup.json`. Until it has asked (a moment after the turn ends), the turn shows as done.

### The status line's look

In multimux servers, multimux draws the whole status line, as powerline segments: the host, the tabs, the date and the session name on the first line, and the agent line on the second. `multimux style`, which `multimux.conf` runs after your theme and your `~/.config/multimux/tmux.conf`, takes its colors from standard tmux options, so your theme needs nothing for multimux, and plain tmux servers keep the theme's own look:

| Option                        | What it colors                                                                                  |
|-------------------------------|-------------------------------------------------------------------------------------------------|
| `window-status-style`         | the bar, unfocused tabs, and working agents                                                     |
| `window-status-current-style` | the focused tab and the date                                                                    |
| `@multimux-accent`            | the host, the session name and the active pane's border (default: the focused tab's background) |

Set `@multimux-accent` in `~/.config/multimux/tmux.conf`, for example `set -g @multimux-accent colour13`.

A tab's number takes the colors of its window's most urgent agent status. On the agent line, the agents that the focused tab shows are in bold and underlined. The host in the top-right corner is the active pane's machine (`box1/t3` → `box1`), or this machine's for its own terminals and plain panes.

**An accent per machine.** If your shell sets the accent in an environment variable on every machine, name it in `@multimux-accent-env`, for example `set -g @multimux-accent-env TMUXLINE_ACCENT_COLOR`. Then a pane on another machine takes that machine's accent, as if you'd started tmux there. multimux asks each machine once, through an interactive zsh there (or `$SHELL`), and keeps the answers in `~/.local/state/multimux/accents.json`; delete a machine's entry to ask again. It keeps only a real answer: a machine that's unreachable, still booting or doesn't set the variable is asked again later, first after a minute, then less and less often, at most an hour apart, and its panes take this machine's accent meanwhile.

## Troubleshooting

- **A full-screen program doesn't fill a resized pane:** some programs, such as Neovim 0.12, wait for the terminal to report its new size, and tmux doesn't. Press ^Z and then `fg`, or restart the program. See [Known gaps](architecture.md#known-gaps).
- **A pane says "can't reach …":** the machine is unreachable. The pane retries every 2 s and needs nothing from you; ctrl-c gives up.
- **An agent didn't come back after a reboot:** check that the boot unit is enabled on that machine, and that `hc server status` there reports a `version`. Check that the agent announces a resume command. A Codex that hadn't taken a prompt since its last restart comes back as a shell; run `codex resume` there.
- **No agent line at all:** check that `command -v hc multimux` finds both, and that you opened tmux with `multimux`, not plain `tmux`.

Never start an hc server with `hc server start` from inside an agent's shell: it copies that shell's environment, including the agent's session variables, into every terminal.
