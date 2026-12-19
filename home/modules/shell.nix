{
  mkConfigLink,
  pkgs,
  user,
  ...
}:

{
  home.packages = [
    pkgs.atuin
    pkgs.direnv
    pkgs.mise
    pkgs.yazi
    pkgs.zoxide
  ];

  programs.fish = {
    enable = true;
    shellAliases = {
      update = "just -f ${user.flakePath}/justfile update";

      cat = "bat";
      ls = "eza --color=always --icons=always";
      ll = "eza --color=always --long --git --icons=always";
      la = "eza --color=always --long --git --icons=always --all";

      lzg = "lazygit";
      lzd = "lazydocker";
      lzs = "lazysql";
      zj = "zellij attach -c main";
      agya = "agy --dangerously-skip-permissions";
      dark = "switch_theme dark";
      light = "switch_theme light";
    };
    plugins = [
      {
        name = "plugin-git";
        inherit (pkgs.fishPlugins.plugin-git) src;
      }
      {
        name = "fzf.fish";
        inherit (pkgs.fishPlugins.fzf-fish) src;
      }
      {
        name = "hydro";
        inherit (pkgs.fishPlugins.hydro) src;
      }
    ];
    interactiveShellInit = ''
      source ${../configs/fish/config.fish}
    '';
  };

  xdg.configFile."fish/functions".source = mkConfigLink "fish/functions";

  home.sessionVariables.FLAKE_PATH = user.flakePath;
}
