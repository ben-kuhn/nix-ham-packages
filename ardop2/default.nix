{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  alsa-lib,
  libpulseaudio,
}:

# ARDOP2 HF — ARDOP Burst / ARDOP_Win 1.9-compatible headless TNC.
# ARSFI publishes prebuilt Linux bundles and has not published the ARDOP2
# application source yet, so this packages the official headless tarball.
let
  version = "2.0.0-field-test.615";

  sources = {
    x86_64-linux = {
      url = "https://downloads.winlink.org/User%20Programs/ARDOP/ardop2-hf-${version}-Linux-x86_64.tar.gz";
      hash = "sha256-zKtLhvDeyBKZa8h7AR8iuf0a8vmH5QzJTD1A/YfBbLw=";
    };
    aarch64-linux = {
      url = "https://downloads.winlink.org/User%20Programs/ARDOP/ardop2-hf-${version}-Linux-aarch64.tar.gz";
      hash = "sha256-XYh9R+OOVqKGS1+QiQXhjjLm+fh4hsHn/PmLVAOlH40=";
    };
  };

  # downloads.winlink.org is behind Cloudflare, which rejects curl's default
  # user agent with 403.
  src = fetchurl (
    (
      sources.${stdenv.hostPlatform.system}
        or (throw "ardop2: no upstream Linux bundle for ${stdenv.hostPlatform.system}")
    )
    // {
      curlOptsList = [
        "-A"
        "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0 Safari/537.36"
      ];
    }
  );
in
stdenv.mkDerivation {
  pname = "ardop2";
  inherit version src;

  nativeBuildInputs = [ autoPatchelfHook ];

  buildInputs = [
    alsa-lib
    libpulseaudio
    stdenv.cc.cc.lib
  ];

  # The binary dlopens the ALSA and PulseAudio backends rather than linking
  # them, so autoPatchelf can't discover them from DT_NEEDED alone.
  runtimeDependencies = [
    alsa-lib
    libpulseaudio
  ];

  dontBuild = true;
  dontConfigure = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin $out/lib $out/share
    install -Dm755 bin/ardop2-tnc $out/bin/ardop2-tnc

    install -Dm755 lib/libardop2_ldpc_tables.so.1.0.0 \
      $out/lib/libardop2_ldpc_tables.so.1.0.0
    ln -s libardop2_ldpc_tables.so.1.0.0 \
      $out/lib/libardop2_ldpc_tables.so.1

    cp -r share/doc $out/share/
    cp -r share/ardop2 $out/share/

    runHook postInstall
  '';

  meta = with lib; {
    description = "ARDOP2 HF headless TNC (ARDOP Burst field-test release)";
    longDescription = ''
      ARDOP2 HF is the cross-platform version of ARDOP Burst, a C++ port
      of ARDOP_Win 1.9 with Burst Mode included.  It presents the same
      host interface as ARDOP_Win on 127.0.0.1:8515/8516 and works with
      Pat and other Winlink clients.

      This is a field-test release.  ARDOP2 is licensed under the PolyForm
      Noncommercial License 1.0.0; ARSFI publishes Linux binaries but not
      the application source yet.
    '';
    homepage = "https://downloads.winlink.org/User%20Programs/ARDOP/";
    license = licenses.unfreeRedistributable;
    sourceProvenance = [ sourceTypes.binaryNativeCode ];
    maintainers = [ ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    mainProgram = "ardop2-tnc";
  };
}
