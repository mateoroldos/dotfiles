# Dotfiles

Personal dotfiles for an Arch desktop and a Debian 13 devbox. `mise bootstrap` installs system packages, links configs into `~/.config`, and installs dev tools.

Configured tools include Fish, Neovim/LazyVim, mise, tuicr, herdr-app, yazi, and Jujutsu.

## Layout

```text
mise.toml          every machine: pacman/apt packages, login shell, docker, portless, config/ → ~/.config
mise.desktop.toml  desktop apps, fonts, keyd, desktop/config/ → ~/.config
config/            linked into ~/.config on every machine
desktop/           desktop-only configs and keyd/default.conf
```

Configs are linked one file at a time. After adding or deleting a file under `config/`, run `mise dotfiles apply`. On the desktop, run `mise -E desktop dotfiles apply`: `desktop/config/` is declared in `mise.desktop.toml`, which loads only with `-E desktop`.

herdr-app reloads a file only when its link in `~/.config/herdr-app` changes. After editing one here, run `touch -h ~/.config/herdr-app/<file>`. Its theme comes from `settings.json`; picking another theme in the app overrides it for that layout. After changing `font`, restart it: a font switched while it runs draws too heavy. The `personal` layout adds ctrl+hjkl pane moves (the `vim-nav` mod); pick it once per machine: `herdr-app do layout.switch --name personal`.

Dev tools live in `config/mise/config.toml`, mise's global config. Add one with `mise use -g <tool>`.

A tool for one machine only goes in `~/.config/mise/conf.d/local.toml`, which mise loads and dotfiles doesn't track: `mise use --path ~/.config/mise/conf.d/local.toml <tool>`.

## Usage

The repo must live at `~/dotfiles`; `mise.toml` sets it as `dotfiles.root`.

Install mise first with `curl https://mise.run | sh`; this needs `sudo` and `curl`. Distro packages lag the `dotfile_groups` support `mise.toml` needs. On Arch, also install `yay` for AUR packages.

```sh
git clone <repo-url> ~/dotfiles
cd ~/dotfiles
mise trust

mise bootstrap              # devbox
mise -E desktop bootstrap   # desktop
```

Add `--dry-run` to preview.

Log in again afterwards so fish becomes the login shell.

## Portless

`portless` is installed globally by mise (`npm:portless` in `config/mise/config.toml`), not
from the AUR - the AUR package lags npm by several minor versions, and the proxy and the
`portless` a repo runs must speak the same route-file format.

The `bootstrap` task in `mise.toml` registers the proxy as a systemd service, so one process owns port 443 for
`*.localhost` from boot. Without it, the proxy is started ad-hoc by whichever repo runs
`portless` first; when that repo's version differs, every other app 404s with
"No app registered".

After `mise upgrade`, restart the service so it picks up the new binary:

```sh
sudo systemctl restart portless
```

## Open a T3 checkout in Neovim

On the laptop, run `mise -E desktop dotfiles apply` and sign back into Niri.
For remote checkouts, connect Herdr to the machine named `devbox`.

In T3, add a project action under Settings → Projects → Actions:

```fish
herdr-core run --bg --rm --label t3vim=open true
```

Bind the action to Ctrl+Alt+V under Settings → Keybindings.
The command starts a short-lived terminal so Herdr reports the checkout and machine to the laptop.
The listener focuses the matching Neovim space or opens one. Close the space when finished.
