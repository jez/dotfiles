# multimux

One tmux view of agent terminals on many machines. herdr-core (`hc`) runs the terminals on each devbox and keeps them alive across disconnects and reboots. multimux shows them in tmux on the laptop: an agent line with every agent's status, tabs named after the box and agent, a picker to jump to any agent, and keys to open shells on any box.

```
multimux               # open the multimux tmux server (start it if needed)
multimux open demo     # a second one, named multimux-demo
```

Plain `tmux` is unaffected: only servers named `multimux` or `multimux-<name>` get the setup.

- [User guide](docs/user-guide.md): setup, the status marks, keys, troubleshooting.
- [Architecture](docs/architecture.md): what hc gives us, and what each piece does.

## What's here

| Path                 | What it is                                                                 |
|----------------------|----------------------------------------------------------------------------|
| `bin/multimux`       | The script: `open`, `attach`, the status watcher, the pickers, seen/unread |
| `tmux/multimux.conf` | Key bindings and hooks; applies only in multimux servers                   |
| `docs/`              | The user guide and the architecture overview                              |

## How it's wired into these dotfiles

rcm skips this folder (`EXCLUDES` in `rcrc`). Two relative links put it where rcm links things from: `local/bin/multimux` (to `~/.local/bin`) and `config/tmux/multimux.conf` (to `~/.config/tmux`). `config/tmux/tmux.conf` sources `multimux.conf` where `hc` and `multimux` are installed.

The devbox side lives in the Stripe dotfiles repo, because `pay dotfiles apply` installs it: hc itself, its boot unit, its `config.toml` and the agents' resume hook. See [the architecture overview](docs/architecture.md#on-each-devbox).
