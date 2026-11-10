# Login shells run this after macOS's /etc/zprofile and path_helper.
export EDITOR=vim
export VISUAL=vim
export SSH_SK_PROVIDER=/usr/lib/ssh-keychain.dylib
typeset -U PATH path
path=(
  "$HOME/.local/bin"
  # Resolve this file's symlink to find bin in the checkout.
  "${${(%):-%x}:A:h:h:h:h}/bin"
  /opt/homebrew/bin
  /opt/homebrew/sbin
  $path
)
