{
  coreutils,
  gnused,
  writeShellApplication,
}:

writeShellApplication {
  name = "neotest-remote";
  # docker-compose comes from the host profile: Nix on WSL, OrbStack on macOS.
  runtimeInputs = [
    coreutils
    gnused
  ];
  text = builtins.readFile ./neotest-remote.sh;
}
