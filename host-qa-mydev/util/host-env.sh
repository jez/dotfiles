#
# host-env.sh - Environment for every shell on devboxes, bash and zsh
#
# Author
#   Jake Zimmerman <jake@zimmerman.io>
#
# Usage
#   Sourced by host.zshenv (every zsh) and by this host's bashrc (every bash,
#   including the non-interactive login bash whose exports become the
#   environment of programs that daemons start, like agents). Anything only
#   interactive shells set (host.sh) never reaches those programs, so
#   environment that commands need goes here instead. Keep it to environment,
#   in syntax both shells accept.
#

# /etc/profile.d sets the git identity to the Stripe username in every login
# shell, overriding ~/.gitconfig's.
unset GIT_AUTHOR_NAME
unset GIT_COMMITTER_NAME
unset GIT_AUTHOR_EMAIL
unset GIT_COMMITTER_EMAIL

# ~/.local/bin holds tools installed by hand (nvim, fd), then
# diff-highlight from Git contrib, then Rust. Appended only if missing:
# shells that agents start inherit a PATH that already has them.
for __dir in "$HOME/.local/bin" \
             /home/linuxbrew/.linuxbrew/opt/git/share/git-core/contrib/diff-highlight \
             "$HOME/.cargo/bin"; do
  case ":$PATH:" in
    *":$__dir:"*) ;;
    *) PATH="$PATH:$__dir" ;;
  esac
done
unset __dir
export PATH
