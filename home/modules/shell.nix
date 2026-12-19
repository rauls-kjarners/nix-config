{
  mkConfigLink,
  pkgs,
  user,
  ...
}:

{
  home.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
    COLORTERM = "truecolor";
    FLAKE_PATH = user.flakePath;
  };

  home.sessionPath = [
    "$HOME/.local/bin"
    # Claude Code LSP plugins find Mason-installed servers here.
    "$HOME/.local/share/nvim/mason/bin"
  ];

  # Loads the session variables into bash too (scripts, agent tool shells).
  programs.bash.enable = true;

  programs.atuin.enable = true;
  programs.direnv.enable = true;
  programs.mise.enable = true;
  programs.yazi = {
    enable = true;
    shellWrapperName = "y";
  };
  programs.zoxide = {
    enable = true;
    options = [
      "--cmd"
      "cd"
    ];
  };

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
      dark = "switch_theme --force dark";
      light = "switch_theme --force light";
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

  xdg.configFile."fish/functions/switch_theme.fish".source =
    mkConfigLink "fish/functions/switch_theme.fish";
}
