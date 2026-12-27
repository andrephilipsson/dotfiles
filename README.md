# Dotfiles

I do most of my development in [Orbs](https://ampcode.com/what-are-orbs),
so I keep my Mac pretty bare.

## New Mac

Sign in to the App Store before running setup.

Create a Secure Enclave SSH key if this Mac doesn't have one yet.
Use Touch ID and press Enter at the PIN prompt.

```sh
mkdir -p ~/.ssh &&
cd ~/.ssh &&
test ! -e id_secure_enclave && test ! -e id_secure_enclave.pub &&
/usr/sbin/sc_auth create-ctk-identity -l ssh -k p-256-ne -t bio &&
/usr/bin/ssh-keygen -w /usr/lib/ssh-keychain.dylib -K -N "" &&
mv -i id_ecdsa_sk_rk_ssh id_secure_enclave &&
mv -i id_ecdsa_sk_rk_ssh.pub id_secure_enclave.pub
```

Copy the public key and add it to [GitHub](https://github.com/settings/keys)
twice, once for authentication and once for signing.

```sh
pbcopy < ~/.ssh/id_secure_enclave.pub
```

Run setup. Check [GitHub's SSH fingerprint](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/githubs-ssh-key-fingerprints)
before accepting the connection.

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/andrephilipsson/dotfiles/main/bin/setup)"
```

Install [Berkeley Mono](https://usgraphics.com/products/berkeley-mono) by hand,
then open a new terminal and check the setup:

```sh
cd ~/Developer/dotfiles
./bin/mise doctor project
```

## Work Mac

To install work apps, run this from the repo root:

```sh
grep -Fxq 'env = ["work"]' .miserc.local.toml 2>/dev/null ||
  echo 'env = ["work"]' >> .miserc.local.toml &&
  ./bin/mise bootstrap
```

## Commands

```sh
./bin/mise bootstrap                           # apply changes
./bin/mise bootstrap --upgrade                 # upgrade packages too
./bin/mise bootstrap --only dotfiles           # relink dotfiles
./bin/mise bootstrap packages prune --dry-run  # preview removals
mise self-update                               # update the shell copy, not the repo pin
```

To rename this Mac:

```sh
./bin/mise vars unset computer_name hostname
./bin/mise vars prompt
./bin/mise run configure-hostname
```
