{
  projectRootFile = "flake.nix";

  programs = {
    actionlint.enable = true;
    deadnix.enable = true;
    fish_indent.enable = true;
    just.enable = true;
    nixfmt.enable = true;
    prettier.enable = true;
    shellcheck.enable = true;
    shfmt.enable = true;
    stylua.enable = true;
    taplo.enable = true;
  };

  settings.global.excludes = [
    "LICENSE"
    "flake.lock"
    "*.bat"
    "*.kdl"
  ];
}
