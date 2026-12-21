{
  config,
  mkConfigLink,
  user,
  ...
}:

{
  # File links, not directory links, where the app writes state next to its config.
  xdg.configFile = {
    "fish/functions/switch_theme.fish".source =
      mkConfigLink "private_dot_config/private_fish/functions/switch_theme.fish";
    "glamour".source = mkConfigLink "private_dot_config/glamour";
    "herdr/config.toml".source = mkConfigLink "private_dot_config/herdr/config.toml";
    "k9s/config.yaml".source = mkConfigLink "private_dot_config/k9s/config.yaml";
    "k9s/skins/gruvbox-material-dark.yaml".source =
      mkConfigLink "private_dot_config/k9s/skins/gruvbox-material-dark.yaml";
    "lazygit/config.yml".source = mkConfigLink "private_dot_config/lazygit/config.yml";
    "nvim".source = config.lib.file.mkOutOfStoreSymlink "${user.projects}/nvim-config";
    "phpactor".source = mkConfigLink "private_dot_config/phpactor";
    "uv/uv.toml".source = mkConfigLink "private_dot_config/uv/uv.toml";
    "yazi/keymap.toml".source = mkConfigLink "private_dot_config/yazi/keymap.toml";
  };

  # switch_theme builds the theme-dependent configs from these sources.
  xdg.dataFile."switch_theme".source = mkConfigLink "private_dot_local/private_share/switch_theme";

  home.file = {
    # The Neovim config calls this fixed path.
    ".local/bin/neotest-remote".source = mkConfigLink "private_dot_local/bin/neotest-remote";
    ".bunfig.toml".source = mkConfigLink "dot_bunfig.toml";
    ".cargo/config.toml".source = mkConfigLink "dot_cargo/config.toml";
    ".markdownlint-cli2.yaml".source = mkConfigLink "dot_markdownlint-cli2.yaml";
  };
}
