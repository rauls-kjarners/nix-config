{ config, user, ... }:

{
  imports = [
    ./modules/ai.nix
    ./modules/dotfiles.nix
    ./modules/git.nix
    ./modules/packages.nix
    ./modules/shell.nix
  ];

  # Paths are chezmoi source names in the dotfiles repo, e.g. private_dot_config/lazygit/config.yml.
  _module.args.mkConfigLink =
    path: config.lib.file.mkOutOfStoreSymlink "${user.projects}/dotfiles/home/${path}";

  home.file."OneDrive/vaults".source =
    config.lib.file.mkOutOfStoreSymlink "/mnt/c/Users/rauls/OneDrive/vaults";

  programs.home-manager.enable = true;

  home.stateVersion = "27.05";
}
