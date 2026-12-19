set shell := ["bash", "-euo", "pipefail", "-c"]

flake := justfile_directory()

# List recipes
default:
    @just --list

# Build and activate this machine's configuration
[linux]
switch:
    nh os switch {{ flake }} -H nixos-wsl

# Build and activate this machine's configuration
[macos]
switch:
    nh darwin switch {{ flake }} -H macbook

# Build without activating and show the package diff
[linux]
build:
    nh os build {{ flake }} -H nixos-wsl

# Build without activating and show the package diff
[macos]
build:
    nh darwin build {{ flake }} -H macbook

# Update flake inputs, then switch
[linux]
update:
    nix flake update --flake {{ flake }}
    just --justfile {{ justfile() }} switch

# Update flake inputs, switch, then upgrade Homebrew packages
[macos]
update:
    nix flake update --flake {{ flake }}
    just --justfile {{ justfile() }} switch
    brew update && brew upgrade && brew cleanup

# Format every file
fmt:
    nix fmt {{ flake }}

# Run all flake checks (formatting, linters)
check:
    nix flake check {{ flake }}

# Enter the dev shell; installs the pre-commit hook
dev:
    nix develop {{ flake }}

# Delete generations older than 14 days and collect garbage
gc:
    nh clean all --keep-since 14d

# Clone the Neovim configuration that Home Manager links to ~/.config/nvim
setup-nvim:
    #!/usr/bin/env bash
    set -euo pipefail
    target="{{ flake }}/../nvim-config"
    [ -d "$target" ] || git clone https://github.com/rauls-kjarners/nvim-config.git "$target"

# Wipe Neovim data, state and cache directories
clean-nvim:
    rm -rf ~/.local/share/nvim ~/.local/state/nvim ~/.cache/nvim

# Link WezTerm and Tridactyl configs on the Windows host; opens a UAC prompt
[linux]
symlink-windows:
    #!/usr/bin/env bash
    set -euo pipefail
    configs=$(wslpath -w "{{ flake }}/home/configs")
    script="& { $(cat "{{ flake }}/scripts/link-windows-configs.ps1") } -Configs '$configs'"
    encoded=$(printf '%s' "$script" | iconv -f UTF-8 -t UTF-16LE | base64 -w0)
    powershell.exe -NoProfile -Command "Start-Process powershell -Verb RunAs -ArgumentList '-NoProfile','-EncodedCommand','$encoded'"
    win_home=$(wslpath "$(powershell.exe -NoProfile -Command 'Write-Host -NoNewline $env:USERPROFILE')")
    install -m644 ~/.config/tridactyl/tridactylrc "$win_home/_tridactylrc"

# Install the latest JetBrains Mono Nerd Font on the Windows host
[linux]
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
