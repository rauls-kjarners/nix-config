{ mkConfigLink, pkgs, ... }:

let
  # lazygit and k9s ignore XDG on macOS.
  appConfigDir =
    if pkgs.stdenv.hostPlatform.isDarwin then "Library/Application Support" else ".config";
in
{
  xdg.configFile = {
    "glamour".source = ../configs/glamour;
    "herdr/config.toml".source = mkConfigLink "herdr/config.toml";
    "phpactor".source = ../configs/phpactor;
    "tridactyl/themes".source = ../configs/tridactyl/themes;
    "tridactyl/tridactylrc".text = builtins.readFile ../configs/tridactyl/tridactylrc;
    "wezterm".source = mkConfigLink "wezterm";
  };

  home.file = {
    ".local/bin/neotest-remote".source = ../configs/bin/neotest-remote;
    ".markdownlint-cli2.yaml".source = ../configs/markdownlint/.markdownlint-cli2.yaml;
    "${appConfigDir}/lazygit/config.yml".source = mkConfigLink "lazygit/config.yml";
    "${appConfigDir}/k9s/config.yaml".source = mkConfigLink "k9s/config.yaml";
    "${appConfigDir}/k9s/skins/gruvbox-material-dark.yaml".source =
      mkConfigLink "k9s/skins/gruvbox-material-dark.yaml";
  };
}
