{
  inputs,
  pkgs,
  user,
  ...
}:

{
  imports = [
    inputs.nix-homebrew.darwinModules.nix-homebrew
    inputs.home-manager.darwinModules.home-manager
    ../../modules/nix.nix
    ../../modules/home-manager.nix
  ];

  nixpkgs.hostPlatform = "aarch64-darwin";

  nix.enable = true;
  # Not auto-optimise-store: it corrupts the store on macOS (NixOS/nix#7273).
  nix.optimise.automatic = true;
  nix.gc = {
    automatic = true;
    interval = {
      Weekday = 0;
      Hour = 3;
      Minute = 0;
    };
    options = "--delete-older-than 14d";
  };

  programs.zsh.enable = true;
  programs.fish.enable = true;
  # nix-darwin, unlike NixOS, does not register the shell in /etc/shells.
  environment.shells = [ pkgs.fish ];

  # nix-darwin sets the login shell only for users it knows; 501 is the first macOS account.
  users.knownUsers = [ user.name ];
  users.users.${user.name} = {
    inherit (user) name home;
    uid = 501;
    shell = pkgs.fish;
  };

  system.primaryUser = user.name;
  system.stateVersion = 7;

  system.defaults.NSGlobalDomain = {
    # Match the Windows maximums: 33 ms repeat, 250 ms delay.
    KeyRepeat = 2;
    InitialKeyRepeat = 15;
  };

  fonts.packages = [ pkgs.nerd-fonts.jetbrains-mono ];

  nix-homebrew = {
    enable = true;
    user = user.name;
    mutableTaps = true;
  };

  homebrew = {
    enable = true;
    onActivation = {
      cleanup = "zap";
      autoUpdate = false;
      upgrade = false;
    };
    taps = [
      "buo/cask-upgrade"
      {
        name = "cormacrelf/tap";
        trusted = true;
      }
    ];
    brews = [
      "dark-notify"
      "docker-credential-helper"
      "docker-credential-helper-ecr"
      "mas"
      "pngpaste"
    ];
    casks = [
      "appcleaner"
      "betterdisplay"
      "copilot-cli"
      "cyberduck"
      "ghostty"
      "github"
      "google-chrome"
      "homerow"
      "ngrok"
      "obsidian"
      "orbstack"
      "raycast"
      "session-manager-plugin"
      "suspicious-package"
      "visual-studio-code"
      "wezterm@nightly"
    ];
    masApps = {
      "Dimify" = 6758863439;
      "Keynote" = 409183694;
      "Numbers" = 409203825;
      "Pages" = 409201541;
      "The Unarchiver" = 425424353;
    };
  };

  # dark-notify runs the command with the new mode at startup and on every appearance change.
  launchd.user.agents.dark-notify.serviceConfig = {
    Label = "com.user.dark-notify";
    KeepAlive = true;
    RunAtLoad = true;
    StandardErrorPath = "/tmp/dark-notify-stderr.log";
    StandardOutPath = "/tmp/dark-notify-stdout.log";
    ProgramArguments = [
      "/opt/homebrew/bin/dark-notify"
      "-c"
      "${pkgs.writeShellScript "theme-notify" ''
        exec /run/current-system/sw/bin/fish -l -c "switch_theme $1"
      ''}"
    ];
  };

  home-manager.users.${user.name} = ../../home/macbook.nix;
}
