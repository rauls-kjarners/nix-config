# nix-config

![CI](https://github.com/rauls-kjarners/nix-config/actions/workflows/ci.yml/badge.svg)

Nix flake for two machines: NixOS-WSL (`nixos-wsl`) and macOS (`macbook`, nix-darwin). Home Manager runs as a system module on both.

## Deploy

Clone this repository to `~/Projects/nix-config`. The out-of-store links point to that path.

The first deploy enables flakes for one command and uses the `path:` flake type, because `git` and `nh` are not installed yet.

```sh
# NixOS-WSL (default user nixos)
sudo env NIX_CONFIG="experimental-features = nix-command flakes" \
  nixos-rebuild switch --flake path:.#nixos-wsl

# macOS: install Nix with the upstream installer first; nix-darwin manages it from then on.
# nix-homebrew installs Homebrew.
sudo env NIX_CONFIG="experimental-features = nix-command flakes" \
  nix run github:nix-darwin/nix-darwin#darwin-rebuild -- switch --flake path:.#macbook
```

Then run `just setup-nvim`. After that, use `just switch`, or `just update` to also update the flake inputs.

## Layout

| Path                  | Contents                                                                            |
| --------------------- | ----------------------------------------------------------------------------------- |
| `flake.nix`           | Inputs, the two systems, the user identity (`mkUser`), formatter, checks, dev shell |
| `hosts/<host>/`       | System configuration of one machine                                                 |
| `modules/`            | System modules shared by both hosts: nix settings, Home Manager wiring              |
| `home/<host>.nix`     | Home Manager entry point of one machine                                             |
| `home/common.nix`     | Shared Home Manager entry point; imports `home/modules/`                            |
| `home/modules/`       | Home Manager modules by concern: `ai`, `dotfiles`, `git`, `packages`, `shell`       |
| `home/configs/<app>/` | Raw config files                                                                    |
| `pkgs/`               | Local packages                                                                      |
| `overlays/`           | nixpkgs overlays                                                                    |
| `scripts/`            | Scripts that run outside Nix (Windows host)                                         |
| `treefmt.nix`         | Formatters and linters for every file type                                          |

### Config files

Home Manager links each file in one of two ways:

- **Out-of-store link** (`mkConfigLink`) for configs that apps edit, or that you edit often. The link points into this repository, so changes apply at once and show in `git status`.
- **Store copy** for configs that only change through this repository.

Theme-dependent configs are not linked. `switch_theme` writes them from `<app>/{dark,light}.<ext>`, joined to `<app>/base.<ext>` where the app has one.

## Commands

| Command                      | Action                                                                    |
| ---------------------------- | ------------------------------------------------------------------------- |
| `just switch`                | Build and activate this machine's configuration (`nh`, shows a diff)      |
| `just build`                 | Build only and show the package diff                                      |
| `just update`                | Update flake inputs, then switch; on macOS also upgrade Homebrew packages |
| `just fmt`                   | Format every file (`nix fmt`, treefmt)                                    |
| `just check`                 | Run `nix flake check`: treefmt in check mode and statix                   |
| `just dev`                   | Enter the dev shell; installs the pre-commit hook                         |
| `just gc`                    | Delete generations older than 14 days                                     |
| `just setup-nvim`            | Clone `nvim-config` next to this repository; Home Manager links it        |
| `just clean-nvim`            | Delete Neovim data, state and cache                                       |
| `just symlink-windows`       | WSL: link WezTerm and Tridactyl configs on Windows (UAC prompt)           |
| `just install-fonts-windows` | WSL: install JetBrains Mono Nerd Font on Windows                          |

## Language runtimes

Nix provides the global default runtimes (`home/modules/packages.nix`). Neovim's Mason installs language servers and linters into `~/.local/share/nvim/mason/bin`, which comes before the Nix profiles on PATH. Projects pin their own versions with mise (`mise.toml`), which takes precedence inside the project.

## Theme switching

- WezTerm follows the OS appearance itself.
- `switch_theme dark|light` (fish) sets the theme for fish, fzf, bat, delta, glamour, btop, lazydocker, yazi, pgcli, tealdeer and zellij. Running zellij sessions switch live. New shells skip the rewrite when the theme is unchanged; `--force` rewrites anyway after you edit the theme sources, and the `dark` and `light` aliases pass it.
- Each new shell calls `switch_theme` with the OS appearance. On macOS, a `dark-notify` launchd agent also calls it on every appearance change. On WSL, use the `dark` and `light` aliases.

## Windows host (WSL)

Windows apps cannot read `~/.config` inside WSL. `just symlink-windows` creates Windows symlinks to this repository for WezTerm and the Tridactyl native messenger manifest and themes. It also copies the generated `tridactylrc` to `%USERPROFILE%\_tridactylrc`.

Tridactyl:

1. Run `:installnative` in Firefox, then run the downloaded script on Windows:

   ```powershell
   powershell -ExecutionPolicy Bypass -File "$env:TEMP\tridactyl_installnative.ps1" -Tag 1.24.6
   ```

2. Run `just symlink-windows`.
3. Tridactyl on Windows cannot load themes through the symlink. Paste the command from `~/.config/tridactyl/system-theme.md`, which Nix generates from `system.css`.

On macOS, run `:installnative` and the `curl` command it prints; Tridactyl reads `~/.config/tridactyl/tridactylrc` directly.

## Containers (WSL)

Rootless podman serves a Docker-compatible socket at `$XDG_RUNTIME_DIR/podman/podman.sock`. `DOCKER_HOST` points there, so `docker`, `docker-compose` and `lazydocker` work without a Docker daemon.

## Browser extensions

Import `home/configs/vimium-c/options.json` from the Vimium C options page. Nix does not manage it.
