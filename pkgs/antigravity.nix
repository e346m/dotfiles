{ lib
, stdenv
, fetchurl
, glibc
, patchelf
}:

let
  version = "1.6.1";
  # The storage path embeds an opaque build/execution id alongside the version.
  # The update script keeps both in sync from the CLI auto-updater manifest.
  build = "5833254750781440";
  baseUrl = "https://storage.googleapis.com/antigravity-public/antigravity-cli/${version}-${build}";

  # Linux only: Antigravity CLI (`agy`) is a cgo Go binary that just needs the
  # glibc interpreter patched for NixOS. macOS is intentionally not packaged.
  platforms = {
    x86_64-linux = {
      sub = "linux-x64";
      file = "cli_linux_x64.tar.gz";
      hash = "sha512-MLn0a401dPayZOpFmdmO8CbjK0bgvLFgUiHY4nlpaK33q15fr+/ec3Gbyl/DzEgf3CcWBh0EY8dpYVM+PrzywA==";
    };
    aarch64-linux = {
      sub = "linux-arm";
      file = "cli_linux_arm64.tar.gz";
      hash = "sha512-KFthBRrNHW/0XK+Dfn7IyWf9Geuq4/n0l/HhUY2Qx+7Qz/WaXSENWfUkiGVYaOQF9P70zT2cmQjNcojt91zUdA==";
    };
  };

  platformInfo = platforms.${stdenv.hostPlatform.system} or (throw "Unsupported platform: ${stdenv.hostPlatform.system}");

  interpreter = if stdenv.hostPlatform.isAarch64
    then "${glibc}/lib/ld-linux-aarch64.so.1"
    else "${glibc}/lib/ld-linux-x86-64.so.2";
in
stdenv.mkDerivation {
  pname = "antigravity";
  inherit version;

  src = fetchurl {
    url = "${baseUrl}/${platformInfo.sub}/${platformInfo.file}";
    hash = platformInfo.hash;
    name = "antigravity-cli-${version}-${platformInfo.sub}.tar.gz";
  };

  # Tarball contains a single `antigravity` binary.
  sourceRoot = ".";
  dontStrip = true;  # Go binary with embedded data; stripping risks breakage.

  nativeBuildInputs = [ patchelf ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin
    # Upstream installs it as `agy`; keep that as the primary command.
    install -m755 antigravity $out/bin/agy

    # Patch the interpreter for NixOS.
    patchelf --set-interpreter "${interpreter}" $out/bin/agy

    runHook postInstall
  '';

  meta = with lib; {
    description = "Antigravity CLI (agy) - Google Antigravity agentic CLI (native build)";
    homepage = "https://antigravity.google";
    license = licenses.unfree;
    maintainers = with maintainers; [ ];
    platforms = [ "x86_64-linux" "aarch64-linux" ];
    mainProgram = "agy";
  };
}
