# Every fish reads this, scripts included, so keep the part above the
# interactive check small.
set -gx EDITOR nvim
set -gx VISUAL nvim
set -gx SSH_SK_PROVIDER /usr/lib/ssh-keychain.dylib
# Resolve this file's symlink to find bin in the checkout.
set -l dotfiles (path resolve (status filename) | path dirname | path dirname | path dirname | path dirname)
fish_add_path --global --move --path ~/.local/bin $dotfiles/bin /opt/homebrew/bin /opt/homebrew/sbin

status is-interactive; or return

set -g fish_greeting
set -g CDPATH . ~/Developer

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

# Activate after PATH setup, which puts ~/.local/bin/mise ahead of ./bin/mise.
mise activate fish | source
