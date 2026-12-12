# nixconf

My macOS (Apple Silicon) system configuration, managed with
[nix-darwin](https://github.com/nix-darwin/nix-darwin) and
[home-manager](https://github.com/nix-community/home-manager) as a nix-darwin
module.

- `flake.nix`: flake inputs and one `darwinConfigurations` entry per machine
  hostname.
- `configuration.nix`: system settings and packages.
- `programs/`: home-manager configuration (git, tmux, zsh).

# First setup

Install Nix, then enable flakes:

```sh
mkdir -p ~/.config/nix/
echo "experimental-features = nix-command flakes" >> ~/.config/nix/nix.conf
```

The machine hostname (`hostname -s`) must match one of the
`darwinConfigurations` in `flake.nix`. Then bootstrap nix-darwin from this
directory:

```sh
sudo nix run nix-darwin/master#darwin-rebuild -- switch --flake .
```

After that, `darwin-rebuild` is available on the `PATH`.

# Apply changes

```sh
./update.sh
```

This runs `sudo darwin-rebuild switch --flake .` with the pinned inputs from
`flake.lock`.

# Upgrade dependencies

```sh
./upgrade.sh
```

This runs `nix flake update` to bump all flake inputs, then switches to the new
configuration.

A GitHub Actions workflow also opens a `chore(deps): upgrade dependencies` pull
request every Monday, with CI checking that both configurations still evaluate.
After merging it, run `git pull` and `./update.sh`.

# Garbage collect

```sh
nix-collect-garbage # delete unreachable derivations
nix-collect-garbage -d # delete also all old generations
```

# Troubleshooting

## The program 'nix' is currently not installed

This error can occur after upgrading the system.

Make sure the following lines are in the `/etc/zshrc` file:

```sh
# Nix
if [ -e '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh' ]; then
  . '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh'
fi
# End Nix
```

# License

[MIT](LICENSE)
