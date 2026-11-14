# Every fish reads this, scripts included, so keep the part above the
# interactive check small.
set -gx EDITOR vim
set -gx VISUAL vim
set -gx SSH_SK_PROVIDER /usr/lib/ssh-keychain.dylib
# Resolve this file's symlink to find bin in the checkout.
set -l dotfiles (path resolve (status filename) | path dirname | path dirname | path dirname | path dirname)
fish_add_path --global --move --path ~/.local/bin $dotfiles/bin /opt/homebrew/bin /opt/homebrew/sbin

status is-interactive; or return

set -g fish_greeting

function cat --wraps bat
    bat $argv
end
function e
    exit $argv
end
function g --wraps git
    git $argv
end
function ls --wraps eza
    eza $argv
end
function l --wraps eza
    eza -l $argv
end
function ll --wraps eza
    eza -la $argv
end
function vim --wraps nvim
    nvim $argv
end

# fzf: Ctrl+R searches history; Ctrl+T selects files; Alt+C selects directories.
if test -r /opt/homebrew/opt/fzf/shell/key-bindings.fish
    source /opt/homebrew/opt/fzf/shell/key-bindings.fish
end

# Activate after PATH setup, which puts ~/.local/bin/mise ahead of ./bin/mise.
# Keep directory/command updates, but do no external work for an empty Enter.
# Activation already applies the initial environment.
mise activate fish | source
functions --erase __mise_env_eval_on_prompt
function _mise_postexec --on-event fish_postexec
    __mise_env_eval
end
