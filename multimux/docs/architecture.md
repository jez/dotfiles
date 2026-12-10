# multimux: Architecture overview

Draft. multimux is a setup for agent terminals across machines: herdr-core (hc) on every machine, with tmux on the laptop as the interface. This explains what each piece does and why it's there. For day-to-day use, see [the user guide](user-guide.md).

## What hc is for

herdr-core (`hc`) is a terminal runtime: it runs terminals as long-lived objects on each machine, independent of whatever is showing them. What it gives us:

1. **Terminals outlive their viewers.** A program runs in an hc terminal on its machine, and a viewer (`hc attach`, here inside a tmux pane) only shows it. Closing the laptop, losing Wi-Fi or quitting tmux doesn't touch the program. That part is like tmux or screen on the box.
2. **One place for every machine.** The laptop's hc knows each machine (`hc machine add`), so `hc ls` lists terminals on all of them. Every terminal has an address like `box1/t1`, and `hc run --on box1` starts one there. By contrast, tmux on a box only sees as far as that box.
3. **A programmatic interface.** Everything is a command with JSON output: start a terminal, read its screen, type into it, wait until it finishes a turn, run a one-off command on a machine (`hc exec`), and follow events. Scripts and agents can drive terminals the way a person does.
4. **Status from the programs themselves.** Agents report working, done, blocked or error over a small escape sequence ([OSC 7501](https://www.superlogical.com/rex/docs/build/program-status)), instead of something guessing from the screen. Claude Code reports it natively. hc stores the last report for each terminal, along with when it came and a count of finished turns, and builds on it:
   - `hc ls` and `hc get` show it, and `hc events` streams every change. That's all multimux uses.
   - `hc wait` blocks until a terminal stops working, or, for an agent's child terminals, until all or any of them do.
   - `hc send` pastes a message and presses Enter. It holds off while a person is typing into that terminal (up to 60 s after their last key, so it never mixes into their draft), and it refuses a terminal that's blocked, so it can't answer a permission prompt by accident. `--if idle` or `--if working` types only in that status, and `--wait` then waits for the turn the message starts.
   - When an agent starts other agents in child terminals, hc can type a short note into the parent when a child finishes, blocks or fails.

   Together, these let one agent hand work to others and follow it without reading their screens.
5. **Coming back after a reboot.** Terminals started with `--keep` come back when the hc server restarts, and a program that announced how to resume itself ([OSC 7577](https://www.superlogical.com/rex/docs/build/program-resume)) is rerun that way, so `claude --resume <id>` comes back in the same folder.

tmux is only the user interface on the laptop: tabs, splits, key bindings, a status line. It holds no state about the agents.

## The pieces

```
 laptop                                            each machine
 ──────                                            ────────────
 tmux server "multimux"
  ├─ panes running `multimux attach box1/t1`
  ├─ status watcher (`hc events`)
  └─ keys: pickers, new shells, unread
        │
        │ hc commands
        ▼
 hc server ──────── one ssh connection each ────────▶ hc server, started at boot
  └─ machines: box1, box2, …                           ├─ t1: zsh → claude
                                                       │   ├─ reports its status (OSC 7501)
                                                       │   └─ announces `claude --resume <id>` (OSC 7577)
                                                       └─ t2: zsh
```

Everything multimux does goes through the laptop's hc, which reaches the other machines' hc servers over ssh. Nothing of multimux runs on the other machines.

<!-- unreviewed: -->

### On each machine

- **hc itself.**
- **Something that starts the hc server at boot**, so kept terminals come back after a reboot. On Linux, that's a systemd user unit running `hc server status`, which starts a stopped server with a clean login environment, plus lingering (`loginctl enable-linger`) so it runs without a login. hc enables lingering itself where it can.
- **A shell setting, if needed.** hc starts terminals in `$SHELL`. If your login shell isn't the one you work in, set `shell = [...]` in `~/.config/herdr-core/config.toml`.
- **Resume hooks for agents that don't announce a resume command themselves.** Claude Code and Codex don't yet. `hooks/resume-hook` is a session-start hook that announces it for them: when a session starts, resumes or is cleared, it tells hc "if this terminal comes back, run `claude --resume <id>`" (or `codex resume <id>`). It finds the agent's terminal through `/proc`, so it needs Linux.

### On the laptop

- **hc**, with each machine added (`multimux machine add`, which also keeps the machine's optional label for tabs). It keeps one connection per machine and reconnects by itself.
- **`multimux`**: the tmux side, one script:
  - `open` starts or reattaches to a multimux tmux server.
  - `attach <address>` shows a terminal in a pane and reattaches after network drops.
  - `style` draws the first status line (host, tabs, date, session) from the theme's colors, once per source of `multimux.conf`.
  - `status --watch` keeps the second status line, the tab names and colors, and each remote pane's accent up to date, on every hc event and every 2 s. There's one per tmux server: a new one stops the one running (its main process, and the process group its pipeline runs in), and any watcher processes left orphaned in the tmux server's process group, and takes over, so sourcing `multimux.conf` again upgrades it.
  - `pick` and `new` back the key bindings.
  - `adopt` runs for every new pane (new session, new window, split) that wasn't given a command of its own, and replaces its plain shell with an hc shell, so that an agent started there is tracked. A split of a pane that shows an hc terminal gets `attach --like`, a new hc shell on that machine, in that terminal's current folder; any other new pane, a shell on this machine, in the pane's folder.
  - `seen`, `unread` and `quiet` track which finished turns you've looked at, or marked as needing nothing, in `~/.local/state/multimux/seen.json`.
  - The status watcher caches, in `~/.local/state/multimux/cleanup.json`, which finished turns agentwork labelled as replies to its cleanup prompt (`aw.cleanup`). `hc ls` has no labels, so it asks `hc get`, once for each turn that would otherwise show as done.
  - `machine add` and `machine label` keep each machine's label in `labels.json`, next to it.
- **`tmux/multimux.conf`**: the hooks (seen, new panes) and the status watcher. It applies only in tmux servers named `multimux` or `multimux-<name>`, and loads your `~/.config/multimux/tmux.conf` for key bindings.

## What happens when…

- **The laptop sleeps or loses the network:** programs on the other machines keep running. Attach panes show "can't reach …; retrying", the agent line shows the machine as unreachable, and both recover when hc reconnects.
- **A machine reboots:** its hc server starts at boot and brings back kept terminals: shells as fresh shells, and agents through their resume command. The laptop's panes reattach. Unsaved state inside a program (an editor buffer, a running build) is lost; the conversation isn't.
- **The laptop reboots:** the agents keep running on their machines, but the laptop's tmux layout is gone. Start `multimux` and open each agent again with `multimux pick`.

## Known gaps

- **Some full-screen programs don't follow a resize under tmux.** Programs that use in-band resize reports (terminal mode 2048), such as Neovim 0.12, rely on the terminal to send them. hc says the terminal supports them, but tmux doesn't send them, so the program keeps its old size until it rereads it (^Z and `fg`). herdr-core [#439](https://github.com/herdrdev/herdr-core/pull/439) would have hc send the reports itself.
- **Codex re-announces its resume command only after its next prompt.** It runs session-start hooks late, so a resumed Codex that's restarted again before you type comes back as a shell.
- **hc can't always see lingering**, and then reports `keeps_running_after_logout: null` even though lingering is on. This is cosmetic.

## Where this is going

Today tabs and the agent line name terminals after their agent or program (`claude`). hc terminals can carry a name, set with `hc run --name`, and multimux prefers it when it's set. So a tool that starts agents can name each terminal after its task (an item ID, say), and the name shows up everywhere without changes here, while sessions started by hand keep working as they do now.
