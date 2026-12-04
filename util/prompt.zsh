#
# prompt.zsh - My prompt-specific configuration for zsh
#
# Author
#   Jake Zimmerman <jake@zimmerman.io>
#
# Usage
#   Source this file.
#
# Notes
#   I use a 3rd-party prompt called 'pure' by sindresorhus. A while back I
#   forked it to add features related to configuring the colors of various
#   elements of the prompt, as well as to modify bits related to how the Git
#   statuses are reported.
#
#   You can find the source code online here[1], and the original fork here[2].
#
#   For this to work, you'll have to make sure that the 'pure' prompt plugin is
#   in your zsh 'fpath' somewhere. In particular, I set my fpath (in ~/.zshenv)
#   to include the folder ~/.zfunctions/, which is the folder where the clone
#   of [1] resides.
#
#   [1]: https://github.com/jez/pure
#   [2]: https://github.com/sindresorhus/pure
#
# TODOs
#   - n/a

# These are all jez/pure-specific configuration options
[ -z "$PROMPT_PURE_SUCCESS_COLOR" ] && PROMPT_PURE_SUCCESS_COLOR="%F{cyan}"
[ -z "$PROMPT_PURE_NO_SUBMODULES" ] && PROMPT_PURE_NO_SUBMODULES="--ignore-submodules"
[ -z "$PROMPT_PURE_DIR_COLOR" ] && PROMPT_PURE_DIR_COLOR="%F{red}"
[ -z "$PURE_NO_SSH_USERNAME" ] && PURE_NO_SSH_USERNAME=1
# This is a sindresorhus/pure configuration option
[ -z "$PURE_GIT_PULL" ] && PURE_GIT_PULL=0

# Using ^L by default will hide the first line of my prompt (with the pwd).
# Also, in tmux, ^L means "move to pane to the left"
# We rebind ^Y here so that it just runs both clear and prompt_pure_precmd.
clear-screen() { echoti clear; prompt_pure_precmd; zle redisplay; }
zle -N clear-screen
bindkey '^Y' clear-screen

prompt pure

# Hosts can set PROMPT_PURE_HOSTNAME to show something other than %m over SSH
# (e.g., a devbox's friendly name instead of its machine hostname). Show it in
# herdr-core (hc) terminals too: on a devbox they're as remote as SSH, but have
# no $SSH_CONNECTION for pure to notice.
if [ -n "$PROMPT_PURE_HOSTNAME" ] && { [ -n "$prompt_pure_username" ] || [ -n "$HC_TERMINAL_ID" ]; }; then
  prompt_pure_username="%n@${PROMPT_PURE_HOSTNAME//\%/%%} "
fi
