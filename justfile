set shell := ["bash", "-euo", "pipefail", "-c"]

flake := justfile_directory()
projects := parent_directory(flake)

# List recipes
default:
    @just --list

# Build and activate the configuration
switch:
    nh os switch {{ flake }} -H nixos-wsl

# Build without activating and show the package diff
build:
    nh os build {{ flake }} -H nixos-wsl

# Update flake inputs, then switch
update:
    nix flake update --flake {{ flake }}
    just --justfile {{ justfile() }} switch

# Format every file
fmt:
    nix fmt {{ flake }}

# Run all flake checks (formatting, linters)
check:
    nix flake check --no-update-lock-file {{ flake }}

# Fail if a Home Manager link points at a missing file in dotfiles or nvim-config
check-links:
    #!/usr/bin/env bash
    set -euo pipefail
    files=$(nix build --no-link --print-out-paths "{{ flake }}#nixosConfigurations.nixos-wsl.config.home-manager.users.nixos.home-files")
    missing=0
    while IFS= read -r link; do
        target=$(readlink -m "$link")
        case "$target" in
            /nix/store/* | /mnt/*) continue ;; # store copies; Windows host paths
        esac
        if [ ! -e "$target" ]; then
            echo "missing: ~/${link#"$files"/} -> $target"
            missing=1
        fi
    done < <(find "$files" -type l)
    exit "$missing"

# Enter the dev shell; installs the pre-commit hook
dev:
    nix develop {{ flake }}

# Delete generations older than 14 days and collect garbage
gc:
    nh clean all --keep-since 14d

# Clone dotfiles and nvim-config next to this repository; Home Manager links into both
setup:
    #!/usr/bin/env bash
    set -euo pipefail
    for repo in dotfiles nvim-config; do
        target="{{ projects }}/$repo"
        [ -d "$target" ] || git clone "https://github.com/rauls-kjarners/$repo.git" "$target"
    done

# Wipe Neovim data, state and cache directories
clean-nvim:
    rm -rf ~/.local/share/nvim ~/.local/state/nvim ~/.cache/nvim

# Link WezTerm and Tridactyl configs on the Windows host (UAC prompt), then write tridactylrc and the Windows Terminal fragment there
symlink-windows:
    #!/usr/bin/env bash
    set -euo pipefail
    dotfiles=$(wslpath -w "{{ projects }}/dotfiles")
    windows=$(wslpath -w "{{ flake }}/windows")
    script="& { $(cat "{{ flake }}/windows/link-configs.ps1") } -Dotfiles '$dotfiles' -Windows '$windows'"
    encoded=$(printf '%s' "$script" | iconv -f UTF-8 -t UTF-16LE | base64 -w0)
    powershell.exe -NoProfile -Command "Start-Process powershell -Verb RunAs -ArgumentList '-NoProfile','-EncodedCommand','$encoded'"
    win_home=$(wslpath "$(powershell.exe -NoProfile -Command 'Write-Host -NoNewline $env:USERPROFILE')")
    editor=$(wslpath -w "{{ flake }}/windows/wsl-nvim.bat")
    # tridactylrc needs every backslash doubled. This editorcmd overrides the one in the shared rc.
    {
        cat "{{ projects }}/dotfiles/home/private_dot_config/tridactyl/tridactylrc"
        printf '%s\n' "set editorcmd powershell.exe -NoProfile -WindowStyle Hidden -Command \"& '${editor//\\/\\\\}' '%f'\""
    } >"$win_home/_tridactylrc"
    local_app_data=$(wslpath "$(powershell.exe -NoProfile -Command 'Write-Host -NoNewline $env:LOCALAPPDATA')")
    fragments="$local_app_data/Microsoft/Windows Terminal/Fragments"
    # WSL derives the profile GUID from the distribution ID, which changes when the distro is reinstalled.
    profile_guid=$(jq -r --arg distro "$WSL_DISTRO_NAME" '.profiles[] | select(.name == $distro) | .guid' "$fragments"/Microsoft.WSL/*.json)
    [ -n "$profile_guid" ] || { echo "No Windows Terminal profile for $WSL_DISTRO_NAME" >&2; exit 1; }
    mkdir -p "$fragments/nix-config"
    jq --arg guid "$profile_guid" '.profiles[0].updates = $guid' "{{ flake }}/windows/windows-terminal-gruvbox.json" >"$fragments/nix-config/gruvbox.json"

# Install the latest JetBrains Mono Nerd Font on the Windows host
install-fonts-windows:
    #!/usr/bin/env bash
    powershell.exe -NoProfile -Command '
        $ErrorActionPreference = "Stop";
        $tag = (Invoke-RestMethod https://api.github.com/repos/ryanoasis/nerd-fonts/releases/latest).tag_name;
        $url = "https://github.com/ryanoasis/nerd-fonts/releases/download/$tag/JetBrainsMono.zip";
        Write-Host "Downloading $url...";
        $TempDir = Join-Path $env:TEMP "JetBrainsMonoTemp";
        New-Item -ItemType Directory -Path $TempDir -Force | Out-Null;
        Invoke-WebRequest -Uri $url -OutFile "$TempDir\JetBrainsMono.zip";
        Write-Host "Extracting fonts...";
        Expand-Archive -Path "$TempDir\JetBrainsMono.zip" -DestinationPath "$TempDir\Fonts" -Force;
        Write-Host "Installing to Windows Registry (may require a moment)...";
        $shell = New-Object -ComObject Shell.Application;
        $fontFolder = $shell.Namespace(0x14);
        foreach ($font in Get-ChildItem -Path "$TempDir\Fonts" -Filter "*.ttf") {
            $fontFolder.CopyHere($font.FullName, 16)
        };
        Remove-Item -Recurse -Force $TempDir;
        Write-Host "Fonts installed successfully!"
    '
