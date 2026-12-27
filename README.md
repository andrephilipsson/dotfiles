# Dotfiles

My personal dotfiles. It's mostly here so I can get a new machine running
quickly, but feel free to poke around and borrow whatever you like.

As I do almost all of my development in
[Orbs](https://ampcode.com/what-are-orbs), this is intentionally very minimal.

## New Mac

Run this in Terminal:

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/andrephilipsson/dotfiles/main/bin/setup)"
```

The setup script uses the repo's pinned mise to install the Xcode Command Line
Tools, clone the repo into `~/Developer/dotfiles`, and run bootstrap. It asks
for a computer name and hostname, then installs everything except the App
Store apps.

Once it's done, open a new terminal and create a non-exportable Secure Enclave
key for this Mac. Approve with Touch ID.

```sh
mkdir -p ~/.ssh &&
cd ~/.ssh &&
/usr/sbin/sc_auth create-ctk-identity -l ssh -k p-256-ne -t bio &&
/usr/bin/ssh-keygen -w /usr/lib/ssh-keychain.dylib -K -N "" &&
mv -i id_ecdsa_sk_rk_ssh id_secure_enclave &&
mv -i id_ecdsa_sk_rk_ssh.pub id_secure_enclave.pub
```

Leave the authenticator PIN blank and press Enter. The file without `.pub` is
a key reference, the private key stays in the Secure Enclave.

Add `~/.ssh/id_secure_enclave.pub` to GitHub as both an authentication key and
a signing key.

Sign in to the App Store, then open a new terminal and run bootstrap again. This time it picks up the App
Store apps and switches the repo over to SSH:

```sh
cd ~/Developer/dotfiles
./bin/mise bootstrap
```

Last thing: install
[Berkeley Mono](https://usgraphics.com/products/berkeley-mono) by hand. It's
licensed, so it's not in here.

## Commands

```sh
./bin/mise bootstrap                  # apply changes
./bin/mise bootstrap --upgrade        # apply and upgrade packages
./bin/mise bootstrap --only dotfiles  # just relink dotfiles
./bin/mise bootstrap --prompt-vars    # ask for missing names and apply changes
```

Mise remembers both names on this Mac. To rename it without running the rest
of bootstrap:

```sh
./bin/mise vars unset computer_name hostname
./bin/mise vars prompt
./bin/mise run configure-hostname
```

If `mise.local.toml` already sets `vars.computer_name` or `vars.hostname`,
edit those values instead. They override saved answers.

Removing a package from `mise.toml` doesn't uninstall it. Use
`./bin/mise bootstrap packages prune --dry-run` to see what would go.
