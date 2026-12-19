{
  config,
  lib,
  pkgs,
  user,
  ...
}:

let
  # tridactylrc needs the backslashes doubled.
  tridactylUncPath =
    path: "\\\\\\\\wsl.localhost\\\\NixOS" + lib.replaceStrings [ "/" ] [ "\\\\" ] path;
in
{
  imports = [ ./common.nix ];

  # On macOS the Xcode command line tools provide the compiler and OrbStack provides compose.
  home.packages = [
    pkgs.docker-compose
    pkgs.gcc
  ];

  home.sessionVariables.DOCKER_HOST = "unix://$XDG_RUNTIME_DIR/podman/podman.sock";

  home.file."OneDrive/vaults".source =
    config.lib.file.mkOutOfStoreSymlink "/mnt/c/Users/rauls/OneDrive/vaults";

  xdg.configFile."tridactyl/tridactylrc".text = lib.mkAfter ''
    set editorcmd powershell.exe -NoProfile -WindowStyle Hidden -Command "& '${tridactylUncPath "${user.flakePath}/home/configs/tridactyl/wsl-nvim.bat"}' '%f'"
  '';

  home.stateVersion = "27.05";
}
