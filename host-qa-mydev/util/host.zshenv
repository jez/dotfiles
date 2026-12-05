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

# gh talks to github.com with the personal token that new-remote copies to the
# box, rather than through the GitHub API proxy, and with ~/.config/gh rather
# than the proxy's ~/.config/gh-stripe. Stripe-internal repos use hub.
export GH_CONFIG_DIR="$HOME/.config/gh"
if [[ -r ~/.local/state/secrets/github-token ]]; then
  export GH_TOKEN="$(< ~/.local/state/secrets/github-token)"
fi
export GH_HOST=github.com
