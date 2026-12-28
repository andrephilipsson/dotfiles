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

Install [Berkeley Mono](https://usgraphics.com/products/berkeley-mono) by hand
and connect Tailscale. In a new terminal, rerun bootstrap to apply the saved
hostname to Tailscale, then check the setup:

```sh
cd ~/Developer/dotfiles
./bin/mise bootstrap
./bin/mise doctor project
```

## Profiles

| Profile | Setup | Dotfiles |
| --- | --- | --- |
| Shared (every Mac) | [mise.toml](mise.toml) | [files/](files/) |
| Work (adds to shared) | [mise.work.toml](mise.work.toml) | [files.work/](files.work/) |

On a work Mac, add `env = ["work"]` to `.miserc.local.toml` and run
`./bin/mise bootstrap`. Approve Traffic Control as the default browser.
[Routing rules](files.work/.config/traffic-control/config.json) reload on save.

## Commands

```sh
./bin/mise bootstrap                           # apply changes
./bin/mise bootstrap --upgrade                 # upgrade packages too
./bin/mise bootstrap --only dotfiles           # relink dotfiles
./bin/mise bootstrap packages prune --dry-run  # preview removals
mise self-update                               # update the shell copy, not the repo pin
```

To rename this Mac, replace both names below:

```sh
./bin/mise vars prompt computer_name="André's MacBook Pro" hostname=mbp
./bin/mise run configure-hostname
```
