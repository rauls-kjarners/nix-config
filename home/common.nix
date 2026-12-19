{ config, user, ... }:

{
  imports = [
    ./modules/ai.nix
    ./modules/dotfiles.nix
    ./modules/git.nix
    ./modules/packages.nix
    ./modules/shell.nix
  ];

  _module.args.mkConfigLink =
    path: config.lib.file.mkOutOfStoreSymlink "${user.flakePath}/home/configs/${path}";

  programs.home-manager.enable = true;
}
