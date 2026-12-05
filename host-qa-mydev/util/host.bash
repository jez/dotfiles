source ~/.util/fzf.bash

# gh's github.com setup, as in host.zshenv (which bash doesn't read): the
# personal token that new-remote copies to the box, not the GitHub API proxy.
export GH_CONFIG_DIR="$HOME/.config/gh"
if [[ -r ~/.local/state/secrets/github-token ]]; then
  export GH_TOKEN="$(< ~/.local/state/secrets/github-token)"
fi
export GH_HOST=github.com
