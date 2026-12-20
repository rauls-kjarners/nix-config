# Temporary: nixpkgs mise predates lockfile v5 (needs >= 2026.12.6).
# Falls back to nixpkgs once it catches up; delete this file then.
_final: prev:
let
  version = "2026.12.6";
in
{
  mise =
    if prev.lib.versionOlder prev.mise.version version then
      prev.stdenvNoCC.mkDerivation {
        pname = "mise";
        inherit version;

        src = prev.fetchurl {
          url = "https://github.com/jdx/mise/releases/download/v${version}/mise-v${version}-linux-x64-musl.tar.gz";
          hash = "sha256-Y/EbOXNBFh2jV4kN90Rgbq5HNPit+pJT/+/GwQZZBCQ=";
        };

        dontConfigure = true;
        dontBuild = true;

        installPhase = ''
          runHook preInstall
          mkdir -p $out/bin $out/share/man/man1 $out/lib/mise
          install -m755 bin/mise $out/bin/mise
          install -m644 man/man1/mise.1 $out/share/man/man1/mise.1
          touch $out/lib/mise/.disable-self-update
          runHook postInstall
        '';

        meta = {
          inherit (prev.mise.meta)
            description
            homepage
            license
            mainProgram
            ;
          changelog = "https://github.com/jdx/mise/releases/tag/v${version}";
          platforms = [ "x86_64-linux" ];
          sourceProvenance = [ prev.lib.sourceTypes.binaryNativeCode ];
        };
      }
    else
      prev.mise;
}
