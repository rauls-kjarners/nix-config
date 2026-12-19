{ user, ... }:

{
  # Flakes only; nixpkgs on NIX_PATH and in the registry comes from the flake input.
  nix.channel.enable = false;

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    trusted-users = [
      "root"
      user.name
    ];
    substituters = [
      "https://cache.nixos.org"
      "https://nix-community.cachix.org"
      "https://rauls-kjarners.cachix.org"
    ];
    trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "rauls-kjarners.cachix.org-1:RSdkuWzf4oGawS9XlJzcsKrlboViERYY5qC6S8SYLqw="
    ];
  };

  nixpkgs = {
    config.allowUnfree = true;
    overlays = [ (import ../overlays/mise.nix) ];
  };
}
