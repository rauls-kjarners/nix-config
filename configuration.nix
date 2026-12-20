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
  ];

  nixpkgs = {
    hostPlatform = "x86_64-linux";
    config.allowUnfree = true;
    overlays = [ (import ./overlays/mise.nix) ];
  };
  networking.hostName = "nixos-wsl";

  wsl = {
    enable = true;
    defaultUser = user.name;
    interop.register = true;
  };

  # Flakes only; nixpkgs on NIX_PATH and in the registry comes from the flake input.
  nix.channel.enable = false;
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    auto-optimise-store = true;
    substituters = [
      "https://nix-community.cachix.org"
      "https://rauls-kjarners.cachix.org"
    ];
    trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "rauls-kjarners.cachix.org-1:RSdkuWzf4oGawS9XlJzcsKrlboViERYY5qC6S8SYLqw="
    ];
  };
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
    shell = pkgs.fish;
    autoSubUidGidRange = true;
  };

  programs.fish.enable = true;
  programs.nix-ld.enable = true;

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs user; };
    users.${user.name} = ./home;
  };

  system.stateVersion = "27.05";
}
