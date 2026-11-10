[[ -o interactive ]] || return

# Login shells have already read this; also support non-login shells.
if [[ ! -o login ]]; then
  source "$ZDOTDIR/.zprofile"
fi

alias e='exit'
alias g='git'

HISTFILE="$HOME/.zsh_history"
HISTSIZE=100000
SAVEHIST=100000
setopt SHARE_HISTORY HIST_IGNORE_ALL_DUPS HIST_SAVE_NO_DUPS
setopt HIST_VERIFY HIST_IGNORE_SPACE
setopt AUTO_CD INTERACTIVE_COMMENTS

bindkey -e

typeset -U fpath
fpath=("$ZDOTDIR/functions" /opt/homebrew/share/zsh/site-functions $fpath)
autoload -Uz git scratch
# Initialize completion on first use, including the normal security checks.
_main_complete() {
  autoload -Uz compinit
  if [[ ! -d "${XDG_CACHE_HOME:-$HOME/.cache}/zsh" ]]; then
    mkdir -p "${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
  fi
  compinit -d "${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump-$HOST-$ZSH_VERSION" || return
  if [[ -f "$_comp_dumpfile" && ( ! -f "$_comp_dumpfile.zwc" || "$_comp_dumpfile" -nt "$_comp_dumpfile.zwc" ) ]]; then
    zcompile "$_comp_dumpfile"
  fi
  unfunction _main_complete
  autoload -Uz _main_complete
  _main_complete "$@"
}
for _completion_widget in complete-word delete-char-or-list expand-or-complete \
  expand-or-complete-prefix list-choices menu-complete \
  menu-expand-or-complete reverse-menu-complete; do
  zle -C $_completion_widget .$_completion_widget _main_complete
done
unset _completion_widget
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list '' 'm:{a-zA-Z}={A-Za-z}'

autoload -Uz prompt-init
prompt-init

# Activate after PATH setup. Keep directory/command updates, but do no external
# work for an empty Enter. Activation already applies the initial environment.
eval "$(mise activate zsh)"
# The first actual command must not take mise's unchanged-startup shortcut.
__MISE_ZSH_PRECMD_RUN=1
_mise_refresh=0
_mise_preexec() { _mise_refresh=1 }
_mise_precmd() {
  (( _mise_refresh )) || return 0
  _mise_refresh=0
  [[ -n $MISE_SHELL ]] || return 0
  _mise_hook_precmd
}
add-zsh-hook -d precmd _mise_hook_precmd
add-zsh-hook preexec _mise_preexec
add-zsh-hook precmd _mise_precmd
