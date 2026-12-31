{ lib
, fetchurl
, stdenvNoCC
}:

let
  inherit (stdenvNoCC) hostPlatform;
  version = "2.0.25";
  sources = {
    # Linux builds are static-pie, so no patchelf is needed.
    x86_64-linux = fetchurl {
      url = "https://x.ai/cli/unified/agent-host-${version}-linux-x86_64";
      hash = "sha256-vqtVh02ADQwSlG80nyUI6Dxkz0dzwD83dhHa/PMOb28=";
    };
    aarch64-linux = fetchurl {
      url = "https://x.ai/cli/unified/agent-host-${version}-linux-aarch64";
      hash = "sha256-xECD5TAruerparbSqLZQnSbocd7DVoMt0+YMTL9/Tw4=";
    };
    aarch64-darwin = fetchurl {
      url = "https://x.ai/cli/unified/agent-host-${version}-macos-aarch64";
      hash = "sha256-VqYdHSoGNu9YH6GH+eHq8T1wdXYDXIv7BkU8ZzdCitY=";
    };
  };
in
stdenvNoCC.mkDerivation {
  pname = "grok-build";
  inherit version;

  src = sources.${hostPlatform.system} or (throw "Unsupported platform: ${hostPlatform.system}");

  dontUnpack = true;
  dontPatchELF = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 $src $out/bin/agent-host
    ln -s agent-host $out/bin/grok
    ln -s agent-host $out/bin/agent
    ln -s agent-host $out/bin/cursor-agent

    runHook postInstall
  '';

  meta = {
    description = "Grok Build CLI (unified grok / cursor-agent)";
    homepage = "https://docs.grok.com/build/whats-new";
    license = lib.licenses.unfree;
    platforms = builtins.attrNames sources;
    mainProgram = "grok";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
}
