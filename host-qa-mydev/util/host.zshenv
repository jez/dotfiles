#
# host.zshenv - Host-specific environment for every zsh on devboxes
#
# Author
#   Jake Zimmerman <jake@zimmerman.io>
#
# Usage
#   Sourced by ~/.zshenv, so it applies to every zsh invocation: interactive,
#   login (zsh -lc, as systemd services run), and zsh -c over SSH or hc.
#   Keep it to environment variables.
#

# gh's github.com setup, shared with bash.
[ -f ~/.util/gh-env.sh ] && source ~/.util/gh-env.sh

# Environment that every shell needs, shared with bash.
[ -f ~/.util/host-env.sh ] && source ~/.util/host-env.sh
