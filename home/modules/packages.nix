{ pkgs, user, ... }:

{
  home.packages = [
    # Editors and multiplexers
    pkgs.neovim
    pkgs.zellij
    pkgs.herdr

    # CLI utilities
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
    pkgs.shellcheck
    pkgs.tealdeer

    # Data processors
    pkgs.htmlq
    pkgs.jq
    pkgs.yq-go

    # Neovim and LSP dependencies
    pkgs.curl
    pkgs.gzip
    pkgs.luarocks
    pkgs.markdownlint-cli2
    pkgs.nixfmt
    pkgs.python3
    pkgs.statix
    pkgs.stylua
    pkgs.unzip
    pkgs.wget

    # Containers, Kubernetes, databases and cloud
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

    # Global toolchains and language servers
    pkgs.bun
    pkgs.cargo
    pkgs.go
    pkgs.gopls
    pkgs.nil
    pkgs.nodejs
    pkgs.phpactor
    pkgs.typescript-language-server
    pkgs.uv
  ];

  programs.nh = {
    enable = true;
    flake = user.flakePath;
  };

  programs.man.generateCaches = false;
  fonts.fontconfig.enable = true;
}
