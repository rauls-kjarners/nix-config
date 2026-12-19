{ lib, pkgs, ... }:

{
  imports = [ ./common.nix ];

  xdg.configFile."tridactyl/tridactylrc".text = lib.mkAfter ''
    set editorcmd /opt/homebrew/bin/wezterm start --always-new-process -- ${pkgs.fish}/bin/fish -lc 'nvim "%f"; open -a Firefox'
  '';

  home.stateVersion = "27.05";
}
