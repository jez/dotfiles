# multimux: architecture overview

Draft. multimux is Jake's setup for agent terminals across devboxes: herdr-core (hc) on every machine, with tmux on the laptop as the interface. This explains what each piece does and why it's there. For day-to-day use, see [the user guide](user-guide.md).

## What hc is for

herdr-core (`hc`) is a terminal runtime: it runs terminals as long-lived objects on each machine, independent of whatever is showing them. Agent status is one thing it carries, but not the main point. What it gives us:

1. **Terminals outlive their viewers.** A program runs in an hc terminal on its machine, and a viewer (`hc attach`, here inside a tmux pane) only shows it. Closing the laptop, losing Wi-Fi or quitting tmux doesn't touch the program. That part is like tmux or screen on the box.
2. **One place for every machine.** The laptop's hc knows each devbox (`hc machine add`), so `hc ls` lists terminals on all of them. Every terminal has an address like `jez-3/t1`, and `hc run --on jez-3` starts one there. tmux on a box only knows that box.
3. **A programmatic interface.** Everything is a command with JSON output: start a terminal, read its screen, type into it, wait until it finishes a turn, run a one-off command on a machine (`hc exec`), and follow events. Scripts and agents can drive terminals the way a person does. That's what lets an agentwork coordinator start, watch and talk to agents on other boxes, which is the multi-box design in T04.
4. **Status from the programs themselves.** Agents report working, done, blocked or error over a small escape sequence (OSC 7501), instead of something guessing from the screen. Claude Code reports it natively.
5. **Coming back after a reboot.** Terminals started with `--keep` come back when the hc server restarts, and a program that announced how to resume itself (OSC 7577) is rerun that way, so `claude --resume <id>` comes back in the same folder.

tmux is only the user interface on the laptop: tabs, splits, key bindings, a status line. It holds no state about the agents.

## The pieces

```
laptop                                        each devbox
------                                        -----------
tmux                                          hc server (systemd user service)
 ├─ pane: multimux attach jez-3/t1 ──┐   ├─ t1: zsh → claude  ── reports status (OSC 7501)
 ├─ status watcher (hc events)              │   │                    ── resume-hook announces
 └─ keys: picker, new shell, unread         │   │                       `claude --resume <id>` (OSC 7577)
hc (laptop server) ── ssh, one connection ──┘   └─ t2: zsh
 └─ machines: jez-1 … jez-7, export-dsl       herdr-core-start-at-boot.service starts it at boot
```

### On each devbox

Installed and kept up to date by `pay dotfiles apply` from Jake's Stripe dotfiles repo (`~/stripe/dotfiles` on a box):

- **hc itself** (`~/.local/bin/herdr-core`, linked as `hc`), downloaded by `setup.sh` from Stripe's Artifactory mirror at a pinned version and checksum.
- **`herdr-core-start-at-boot.service`**: starts the hc server at boot, so kept terminals come back after a reboot or an overnight suspension. It adds `/deploy/*/current/bin` to PATH, where `claude` and `codex` live, because no login profile does.
- **`~/.config/herdr-core/config.toml`**: makes terminals start in zsh. Devbox accounts must keep slash as their login shell, so hc would otherwise start bash, which then execs zsh and loses the command hc uses to resume a program.
- **`~/.config/herdr-core/resume-hook`**: a session-start hook for Claude Code and Codex. When a session starts, resumes or is cleared, it tells hc "if this terminal comes back, run `claude --resume <id>`" (or `codex resume <id>`). Neither agent speaks OSC 7577 itself yet.

### On the laptop

From the `multimux` folder of Jake's rcm dotfiles (`~/.dotfiles` on a box, `~/stripe/dotfiles` on the laptop):

- **hc**, with each box added as a machine. It keeps one connection per box and reconnects by itself.
- **`multimux`**: the tmux side, one script:
  - `attach <address>` shows a terminal in a pane and reattaches after network drops.
  - `status --watch` keeps the second status line and the tab names up to date, on every hc event and every 2 s.
  - `pick` and `new` back the key bindings.
  - `seen` and `unread` track which finished turns you've looked at, in `~/.local/state/multimux/seen.json`.
- **`~/.config/tmux/multimux.conf`**: the key bindings and hooks. It applies only in tmux servers named `multimux` or `multimux-<name>`, which `multimux open` starts.
- **tmux-resurrect and tmux-continuum** (git submodules): restore the tmux layout, including the attach panes, after the laptop restarts.

## What happens when…

- **The laptop sleeps or loses the network:** programs on the boxes keep running. Attach panes show "can't reach …; retrying", the agent line shows the box as unreachable, and both recover when hc reconnects.
- **A box reboots:** systemd starts the hc server, which brings back kept terminals: shells as fresh shells, and agents through their resume command. The laptop's panes reattach. Unsaved state inside a program (an editor buffer, a running build) is lost; the conversation isn't.
- **The laptop reboots:** continuum restores the tmux session, and resurrect turns each saved `hc attach` back into an attach pane.

## Known gaps

- **nvim doesn't resize in an hc terminal shown through tmux.** hc tells nvim the terminal supports in-band resize reports (mode 2048), but tmux doesn't send them, so nvim ignores the size change until ^Z and `fg`. Reported to herdr (T11).
- **Codex re-announces its resume command only after its next prompt.** It runs session-start hooks late, so a resumed Codex that's restarted again before you type comes back as a shell.
- **hc can't see linger** on boxes with a `jez` account, and reports `keeps_running_after_logout: null`. Linger is on (`loginctl`), so this is cosmetic.

## Where this is going

Today tabs and the agent line name terminals after their agent or program (`claude`). hc terminals can carry a name, set with `hc run --name`, and the scripts prefer it when it's set. So once agentwork starts its workers with `--name <item ID>`, the item shows up everywhere without changes here, and sessions started by hand keep working as they do now.
