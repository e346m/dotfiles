{ lib
, fetchurl
, stdenvNoCC
}:

let
  inherit (stdenvNoCC) hostPlatform;
  version = "0.9.5";
  sources = {
    # Linux builds are static-pie, so no patchelf is needed.
    x86_64-linux = fetchurl {
      url = "https://github.com/herdrdev/herdr/releases/download/v${version}/herdr-linux-x86_64";
      hash = "sha256-FNnovItKngEY13wyJm921GHwm0A0LrI3UpYL2J9Zkp0=";
    };
    aarch64-linux = fetchurl {
      url = "https://github.com/herdrdev/herdr/releases/download/v${version}/herdr-linux-aarch64";
      hash = "sha256-F9dTby2lCFlSNoDvJ53/ysjkojX05G/o2mwuxEFBiXw=";
    };
    aarch64-darwin = fetchurl {
      url = "https://github.com/herdrdev/herdr/releases/download/v${version}/herdr-macos-aarch64";
      hash = "sha256-+3fCIyoFqANUITgsiUOS9BdOTjihjkivPdApAVfDp+I=";
    };
  };
in
stdenvNoCC.mkDerivation {
  pname = "herdr";
  inherit version;

  src = sources.${hostPlatform.system} or (throw "Unsupported platform: ${hostPlatform.system}");

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 $src $out/bin/herdr

    runHook postInstall
  '';

  meta = {
    description = "Terminal workspace manager for AI coding agents";
    homepage = "https://github.com/herdrdev/herdr";
    license = lib.licenses.asl20;
    platforms = builtins.attrNames sources;
    mainProgram = "herdr";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
}
