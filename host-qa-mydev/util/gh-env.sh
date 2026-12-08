#
# gh-env.sh - gh's github.com setup on devboxes, for both bash and zsh
#
# Usage
#   Sourced by host.zshenv (every zsh) and by this host's bashrc (every bash,
#   including the non-interactive ones that agents and systemd services run).
#   Keep it to environment variables, in syntax both shells accept.
#

# gh talks to github.com with the personal token that new-remote copies to the
# box, rather than through the GitHub API proxy, and with ~/.config/gh rather
# than the proxy's ~/.config/gh-stripe. Stripe-internal repos use hub.
export GH_CONFIG_DIR="$HOME/.config/gh"
if [ -r ~/.local/state/secrets/github-token ]; then
  export GH_TOKEN="$(cat ~/.local/state/secrets/github-token)"
fi
export GH_HOST=github.com
