{
  config,
  mkConfigLink,
  pkgs,
  user,
  ...
}:

let
  neotest-remote = pkgs.callPackage ../../pkgs/neotest-remote/package.nix { };

  # lazygit and k9s ignore XDG on macOS.
  appConfigDir =
    if pkgs.stdenv.hostPlatform.isDarwin then "Library/Application Support" else ".config";
in
{
  xdg.configFile = {
    "glamour".source = ../configs/glamour;
    "herdr/config.toml".source = mkConfigLink "herdr/config.toml";
    "nvim".source = config.lib.file.mkOutOfStoreSymlink "${user.home}/Projects/nvim-config";
    "phpactor".source = ../configs/phpactor;
    # Windows Tridactyl cannot load themes through the symlinked directory; paste this command instead.
    "tridactyl/system-theme.md".text = ''
      Paste into the Tridactyl command line:

      ```text
      set customthemes ${
        builtins.toJSON { system = builtins.readFile ../configs/tridactyl/themes/system.css; }
      }
      ```
    '';
    "tridactyl/themes".source = ../configs/tridactyl/themes;
    "tridactyl/tridactylrc".text = builtins.readFile ../configs/tridactyl/tridactylrc;
    "wezterm".source = mkConfigLink "wezterm";
    "yazi/keymap.toml".source = mkConfigLink "yazi/keymap.toml";
  };

  home.file = {
    # The Neovim config calls this fixed path.
    ".local/bin/neotest-remote".source = "${neotest-remote}/bin/neotest-remote";
    ".markdownlint-cli2.yaml".source = ../configs/markdownlint/.markdownlint-cli2.yaml;
    "${appConfigDir}/lazygit/config.yml".source = mkConfigLink "lazygit/config.yml";
    "${appConfigDir}/k9s/config.yaml".source = mkConfigLink "k9s/config.yaml";
    "${appConfigDir}/k9s/skins/gruvbox-material-dark.yaml".source =
      mkConfigLink "k9s/skins/gruvbox-material-dark.yaml";
  };
}
