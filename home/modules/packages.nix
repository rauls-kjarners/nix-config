{ pkgs, user, ... }:

let
  editors = [
    pkgs.neovim
    pkgs.zellij
    pkgs.herdr
  ];
  cliTools = [
    pkgs._7zz
    pkgs.bat
    pkgs.btop
    pkgs.coreutils
    pkgs.eza
    pkgs.fastfetch
    pkgs.fd
    pkgs.fzf
    pkgs.ghostscript
    pkgs.glow
    pkgs.gnumake
    pkgs.gnused
    pkgs.gum
    pkgs.imagemagick
    pkgs.jira-cli-go
    pkgs.just
    pkgs.lazygit
    pkgs.mermaid-cli
    pkgs.pre-commit
    pkgs.ripgrep
    pkgs.tealdeer
  ];
  dataTools = [
    pkgs.htmlq
    pkgs.jq
    pkgs.yq-go
  ];
  neovimDeps = [
    pkgs.curl
    pkgs.gzip
    pkgs.luarocks
    pkgs.nixfmt
    pkgs.python3
    pkgs.statix
    pkgs.unzip
    pkgs.wget
  ];
  infraTools = [
    pkgs.ansible
    pkgs.ansible-lint
    pkgs.awscli2
    pkgs.k9s
    pkgs.kubectx
    pkgs.kubernetes-helm
    pkgs.lazydocker
    pkgs.lazysql
    pkgs.pgcli
    pkgs.postgresql_18
    pkgs.redis
    pkgs.sops
    pkgs.sqlite
  ];
  toolchains = [
    pkgs.bun
    pkgs.cargo
    pkgs.go
    pkgs.nodejs
    pkgs.phpactor
    pkgs.uv
  ];
in
{
  home.packages = editors ++ cliTools ++ dataTools ++ neovimDeps ++ infraTools ++ toolchains;

  programs.nh = {
    enable = true;
    flake = user.flakePath;
  };

  programs.man.generateCaches = false;
  fonts.fontconfig.enable = true;
}
