# nix-config

![CI](https://github.com/rauls-kjarners/nix-config/actions/workflows/ci.yml/badge.svg)

Nix flake for NixOS-WSL (`nixos-wsl`). Home Manager runs as a NixOS module.

App configs live in [dotfiles](https://github.com/rauls-kjarners/dotfiles), which also sets up the work Mac with chezmoi. This repository owns the system, the packages and the Windows host; Home Manager links the app configs from a dotfiles clone.

## Deploy

Clone this repository to `~/Projects/nix-config`.

The first deploy enables flakes for one command and uses the `path:` flake type, because `git` and `nh` are not installed yet.

```sh
sudo env NIX_CONFIG="experimental-features = nix-command flakes" \
  nixos-rebuild switch --flake path:.#nixos-wsl
```

Then run `just setup` to clone `dotfiles` and `nvim-config` next to this repository. The config links stay broken until both exist. After that, use `just switch`, or `just update` to also update the flake inputs.

## Layout

| Path                | Contents                                                                      |
| ------------------- | ----------------------------------------------------------------------------- |
| `flake.nix`         | Inputs, the system, the user (`user`), formatter, checks, dev shell           |
| `configuration.nix` | NixOS configuration: WSL, nix settings, podman, Home Manager wiring           |
| `home/default.nix`  | Home Manager entry point; defines `mkConfigLink`                              |
| `home/modules/`     | Home Manager modules by concern: `ai`, `dotfiles`, `git`, `packages`, `shell` |
| `overlays/`         | nixpkgs overlays                                                              |
| `windows/`          | Files for the Windows host: link script, Tridactyl manifest and editor script |
| `treefmt.nix`       | Formatters and linters for every file type                                    |

### Config files

`mkConfigLink "<path>"` links a file or directory from `~/Projects/dotfiles/home/<path>`, by its chezmoi source name (`private_dot_config/…`). The links are out-of-store, so edits apply at once and show in the dotfiles `git status`. Renaming a linked file in dotfiles breaks its link here; `just check-links` reports it, and CI runs it on pushes to `main`, on pull requests and weekly, against dotfiles `main`.

Theme-dependent configs are not linked. `switch_theme` writes them from the dark and light fragments in `~/.local/share/switch_theme`, which links to dotfiles.

## Commands

| Command                      | Action                                                                                                            |
| ---------------------------- | ----------------------------------------------------------------------------------------------------------------- |
| `just switch`                | Build and activate the configuration (`nh`, shows a diff)                                                         |
| `just build`                 | Build only and show the package diff                                                                              |
| `just update`                | Update flake inputs, then switch                                                                                  |
| `just fmt`                   | Format every file (`nix fmt`, treefmt)                                                                            |
| `just check-links`           | Fail if a link points at a missing file in `dotfiles` or `nvim-config`                                            |
| `just check`                 | Run `nix flake check`: treefmt in check mode and statix                                                           |
| `just dev`                   | Enter the dev shell; installs the pre-commit hook                                                                 |
| `just gc`                    | Delete generations older than 14 days                                                                             |
| `just setup`                 | Clone `dotfiles` and `nvim-config` next to this repository                                                        |
| `just clean-nvim`            | Delete Neovim data, state and cache                                                                               |
| `just symlink-windows`       | Link WezTerm and Tridactyl configs on Windows (UAC prompt), write `tridactylrc` and the Windows Terminal fragment |
| `just install-fonts-windows` | Install JetBrains Mono Nerd Font on Windows                                                                       |

## Language runtimes

Nix provides the global default runtimes (`home/modules/packages.nix`). Neovim's Mason installs language servers and linters into `~/.local/share/nvim/mason/bin`, which comes before the Nix profiles on PATH. Projects pin their own versions with mise (`mise.toml`), which takes precedence inside the project.

## Theme switching

- WezTerm follows the Windows appearance itself.
- The NixOS profile in Windows Terminal switches between Gruvbox Dark Hard and Gruvbox Light Hard with the Windows appearance.
- `switch_theme dark|light` (fish) sets the theme for fish, fzf, bat, delta, glamour, btop, lazydocker, yazi, pgcli, tealdeer and zellij. Running zellij sessions switch live. New shells skip the rewrite when the theme is unchanged; `--force` rewrites anyway after you edit the theme sources, and the `dark` and `light` aliases pass it.
- Each new shell calls `switch_theme` with the Windows appearance. Already open shells switch with the `dark` and `light` aliases.

## Windows host

Windows apps cannot read `~/.config` inside WSL. `just symlink-windows` creates Windows symlinks for WezTerm (to dotfiles) and the Tridactyl native messenger manifest (to `windows/`). It also writes two files:

- `%USERPROFILE%\_tridactylrc`: the shared dotfiles rc plus an `editorcmd` that opens Neovim in WSL through `windows/wsl-nvim.bat`.
- `%LOCALAPPDATA%\Microsoft\Windows Terminal\Fragments\nix-config\gruvbox.json`: `windows/windows-terminal-gruvbox.json` with the NixOS profile GUID from WSL's own fragment. The GUID changes when the distro is reinstalled; run `just symlink-windows` again after a reinstall or after editing the schemes.

Tridactyl:

1. Run `:installnative` in Firefox, then run the PowerShell command it prints on Windows.
2. Run `just symlink-windows`. Run it again after the shared `tridactylrc` changes, because Windows gets a copy.

## Containers

Rootless podman serves a Docker-compatible socket at `$XDG_RUNTIME_DIR/podman/podman.sock`. `DOCKER_HOST` points there, so `docker`, `docker-compose` and `lazydocker` work without a Docker daemon.

## Browser extensions

Import `vimium/vimium_c-options.json` from the dotfiles repository on the Vimium C options page. Nothing manages it automatically.
