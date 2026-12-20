{ mkConfigLink, pkgs, ... }:

{
  home.packages = [
    pkgs.delta
    pkgs.git
    pkgs.git-lfs
  ];

  xdg.configFile = {
    "git/config".source = mkConfigLink "private_dot_config/git/config";
    # dotfiles renders git/ignore from this template; it holds the plain shared list.
    "git/ignore".source = mkConfigLink ".chezmoitemplates/git-ignore";
  };

  programs.gh = {
    enable = true;
    # The linked git config already sets gh as the GitHub credential helper.
    gitCredentialHelper.enable = false;
    extensions = [ pkgs.gh-dash ];
  };
}
