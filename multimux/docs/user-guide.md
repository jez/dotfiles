# multimux: user guide

Draft. How to use agent terminals across devboxes from tmux on the laptop. For how it works, see [the architecture overview](architecture.md).

## Setup

On every devbox, `pay dotfiles apply` installs hc, the boot unit and the resume hook. Once per box, start its hc server the same way a reboot would:

```
~/.local/bin/hc server stop; systemctl --user start herdr-core-start-at-boot.service
```

Never start an hc server with `hc server start` from inside an agent's shell: it copies that shell's environment, including the agent's session variables, into every terminal.

On the laptop:

1. Pull the dotfiles and run `rcup`.
2. Add each box once with `hc machine add jez-3`. `hc machine ls` should list them as connected.
3. Run `multimux` to open its tmux server; run it again to reattach. `multimux open <name>` opens another one, `multimux-<name>`. Plain `tmux` is a separate server, unchanged.

The first time a Codex session starts on a box, Codex asks you to trust the new session-start hook. Approve it once; the trust survives later applies.

## Reading the status

The second status line lists every agent on every box, those needing you first:

| Mark | Color  | Meaning                                   |
|------|--------|-------------------------------------------|
| ●    | red    | blocked: it's waiting for you             |
| ✗    | red    | error                                     |
| ✓    | green  | done: finished a turn you haven't seen    |
| ◐    | yellow | working                                   |
| ○    | gray   | idle                                      |

A box that can't be reached shows as a red "unreachable" segment until it's back.

Tabs that show hc terminals are named after them: the box's emoji, the window's most urgent mark, then each terminal's agent or program, like `🍞 ✓ claude, zsh`. The tab number takes the mark's color, so tabs that need you stand out.

A ✓ turns into ○ once you focus its pane. prefix u marks the focused one unread again.

## Keys

| Keys                              | What it does                                                                  |
|-----------------------------------|-------------------------------------------------------------------------------|
| prefix a                          | Pick an agent (folder, status, box, title) and jump to it, or open it         |
| prefix N                          | Pick a box and open a shell there, in its home folder                         |
| prefix C                          | New shell window on this pane's box and folder (the laptop outside hc panes)  |
| prefix % " > < ^ '                | Split as usual; in an hc pane, the new pane is a shell on the same box        |
| prefix u                          | Mark the focused agent's turn unread                                          |

prefix ' is a split to the right where this pane keeps 108 columns.

## Everyday things

- **Start an agent on a box:** prefix N, pick the box, `cd` somewhere, run `claude`. It shows up on the agent line once it reports a status.
- **Leave it:** close the pane or the tab, or detach from tmux. The agent keeps running on the box; prefix a brings it back.
- **When a program exits:** the pane closes if it was a shell or the program exited cleanly. If it failed, the pane offers to run it again (r).
- **After a box reboot:** nothing to do. Agents come back in the same conversation and folder, and panes reattach.
- **Clean up finished terminals:** `hc ls --all` lists them; `hc rm <address>` removes one.

## Troubleshooting

- **nvim doesn't fill a resized pane:** press ^Z and then `fg`. This is a known hc bug with tmux.
- **A pane says "can't reach …":** the box is unreachable. The pane retries every 2 s and needs nothing from you; ctrl-c gives up.
- **An agent didn't come back after a reboot:** check that `systemctl --user is-enabled herdr-core-start-at-boot.service` says `enabled` on that box, and that `hc server status` there reports `version`. A Codex that hadn't taken a prompt since its last restart comes back as a shell; run `codex resume` there.
- **No agent line at all:** check that `command -v hc multimux` finds both, and that you opened tmux with `multimux`, not plain `tmux`.
