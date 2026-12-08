
# hacks to run before everything else

# The environment that programs systemd starts get too: XDG Base Directories,
# the Solarized toggle, and this host's accent color.
for __envd in "$HOME/.config/environment.d/50-dotfiles.conf" \
              "$HOME/.config/environment.d/60-dotfiles-host.conf"; do
  if [ -f "$__envd" ]; then
    set -a
    . "$__envd"
    set +a
  elif [ "${__envd##*/}" = 50-dotfiles.conf ]; then
    echo "before.sh: $__envd is missing; run rcup to link it." >&2
  fi
done
unset __envd
