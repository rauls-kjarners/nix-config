# Temporary: nixpkgs mise predates lockfile v5 (needs >= 2026.12.6).
# Falls back to nixpkgs once it catches up; delete this file then.
_final: prev:
let
  version = "2026.12.6";
  sources = {
    x86_64-linux = {
      artifact = "linux-x64-musl";
      hash = "sha256-Y/EbOXNBFh2jV4kN90Rgbq5HNPit+pJT/+/GwQZZBCQ=";
    };
    aarch64-darwin = {
      artifact = "macos-arm64";
      hash = "sha256-bSJ7sQWhawHUpgs8kcKp5leHZX2++zDFVptmVI0GTlE=";
    };
  };
  platform = sources.${prev.stdenv.hostPlatform.system} or null;
in
{
  mise =
    if platform != null && prev.lib.versionOlder prev.mise.version version then
      prev.stdenvNoCC.mkDerivation {
        pname = "mise";
        inherit version;

        src = prev.fetchurl {
          url = "https://github.com/jdx/mise/releases/download/v${version}/mise-v${version}-${platform.artifact}.tar.gz";
          inherit (platform) hash;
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
          platforms = builtins.attrNames sources;
          sourceProvenance = [ prev.lib.sourceTypes.binaryNativeCode ];
        };
      }
    else
      prev.mise;
}
