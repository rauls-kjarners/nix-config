{
  inputs,
  pkgs,
  user,
  ...
}:

{
  imports = [
    inputs.nixos-wsl.nixosModules.default
    inputs.home-manager.nixosModules.home-manager
    ../../modules/nix.nix
    ../../modules/home-manager.nix
  ];

  nixpkgs.hostPlatform = "x86_64-linux";
  networking.hostName = "nixos-wsl";

  wsl = {
    enable = true;
    defaultUser = user.name;
    interop.register = true;
    wslConf.network.hostname = "nixos-wsl";
  };

  nix.settings.auto-optimise-store = true;
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  # Also enables the per-user podman.socket that DOCKER_HOST targets.
  virtualisation.podman = {
    enable = true;
    dockerCompat = true;
  };

  users.users.${user.name} = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    shell = pkgs.fish;
    autoSubUidGidRange = true;
  };

  programs.fish.enable = true;
  programs.nix-ld.enable = true;

  home-manager.users.${user.name} = ../../home/nixos-wsl.nix;

  system.stateVersion = "27.05";
}
