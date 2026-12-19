{ inputs, user, ... }:

{
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "pre-nix-bak";
    extraSpecialArgs = { inherit inputs user; };
  };
}
