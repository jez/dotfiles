# multimux

One [tmux] view of agent terminals on many machines. [herdr-core] (`hc`) runs the terminals on each machine and keeps them alive across disconnects and reboots. multimux shows them in a tmux session on the laptop: an agent line with every agent's status, tabs named after the box and agent, a picker to jump to any agent, and keys to open shells on any box.

[tmux]: https://github.com/tmux/tmux
[herdr-core]: https://github.com/herdrdev/herdr-core

```bash
multimux               # open the multimux tmux server (start it if needed)
multimux open demo     # a second one, named multimux-demo
```

Plain `tmux` is unaffected: only tmux _servers_ (e.g., `tmux -L`) named `multimux` or `multimux-<name>` get the setup.

- [User guide](docs/user-guide.md): setup, the status marks, commands and keys, troubleshooting.
- [Architecture](docs/architecture.md): what hc gives us, and what each piece does.

## Install

You need hc 0.1.23 or later on every machine. On the machine you sit at, you also need tmux 3.2 or later, bash, jq and fzf.

1. Put `bin/multimux` on your PATH.
2. Source `tmux/multimux.conf` from your tmux config, after your status line theme. In multimux servers it draws its own status line, in your theme's colors ([user guide](docs/user-guide.md#the-status-lines-look)):

   ```
   if-shell 'command -v hc && command -v multimux' 'source /path/to/multimux/tmux/multimux.conf'
   ```

3. For key bindings, create `~/.config/multimux/tmux.conf`. multimux.conf loads it in multimux servers only. To use the suggested keys, source `tmux/keys.conf` from it:

   ```
   source /path/to/multimux/tmux/keys.conf
   ```

   Your split keys need nothing: in a pane that shows an hc terminal, every split starts an hc shell on the same machine.

4. Set up each machine your agents run on, and add it with `multimux machine add`. The [user guide](docs/user-guide.md#setup) covers both.

## What's here

| Path                  | What it is                                                                           |
|-----------------------|--------------------------------------------------------------------------------------|
| `bin/multimux`        | The script: `open`, `attach`, the status watcher, the pickers, seen/unread, machines |
| `tmux/multimux.conf`  | Hooks, the status line and its watcher; applies only in multimux servers             |
| `tmux/keys.conf`      | Suggested key bindings                                                               |
| `hooks/resume-hook`   | Session-start hook so Claude Code and Codex come back after a reboot                 |
| `docs/`               | The user guide and the architecture overview                                         |

In these dotfiles, rcm skips this folder (`EXCLUDES` in `rcrc`). Relative links put it where rcm links from: `local/bin/multimux`, `config/tmux/multimux.conf` and `config/tmux/multimux-keys.conf`. `config/multimux/tmux.conf` holds my own keys and accent.
