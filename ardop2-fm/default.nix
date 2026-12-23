{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  alsa-lib,
  libpulseaudio,
  ardop2,
}:

# ARDOP2 FM — ARDOP_Win FM mode-compatible headless TNC for VHF/UHF.
# ARSFI publishes prebuilt Linux bundles and has not published the ARDOP2
# application source yet.  The FM and HF bundles ship byte-identical
# libardop2_ldpc_tables and udev rules; reuse the HF package's copies so the
# two packages can be installed side by side.
let
  version = "2.0.0-field-test.615";

  sources = {
    x86_64-linux = {
      url = "https://downloads.winlink.org/User%20Programs/ARDOP/ardop2-fm-${version}-Linux-x86_64.tar.gz";
      hash = "sha256-+vk/S9HR2q/h2p8g91Pu/yhdUqSgA56NMJUJp3hmmgA=";
    };
    aarch64-linux = {
      url = "https://downloads.winlink.org/User%20Programs/ARDOP/ardop2-fm-${version}-Linux-aarch64.tar.gz";
      hash = "sha256-mDlv7xx1U9uPm25+64oKIIzjmKChVyNaR0WaDlfb8/4=";
    };
  };

  # downloads.winlink.org is behind Cloudflare, which rejects curl's default
  # user agent with 403.
  src = fetchurl (
    (
      sources.${stdenv.hostPlatform.system}
        or (throw "ardop2-fm: no upstream Linux bundle for ${stdenv.hostPlatform.system}")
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
  pname = "ardop2-fm";
  inherit version src;

  nativeBuildInputs = [ autoPatchelfHook ];

  buildInputs = [
    ardop2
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

    mkdir -p $out/bin $out/share/doc
    install -Dm755 bin/ardop2fm-tnc $out/bin/ardop2fm-tnc

    cp -r share/doc/ardop2 $out/share/doc/ardop2-fm

    # Upstream's systemd user unit (ardop2fm-tnc.service); the shared
    # ardop2-tnc.service comes from ardop2 and doesn't collide.
    install -Dm644 share/ardop2/systemd/ardop2fm-tnc.service \
      $out/share/ardop2/systemd/ardop2fm-tnc.service

    # udev rule is identical to HF's; keep a copy at a non-colliding path.
    install -Dm644 share/ardop2/udev/99-ardop2-cm108.rules \
      $out/share/ardop2-fm/udev/99-ardop2-cm108.rules

    runHook postInstall
  '';

  meta = with lib; {
    description = "ARDOP2 FM headless TNC (ARDOP Burst field-test release)";
    longDescription = ''
      ARDOP2 FM is the FM-mode companion to ARDOP2 HF, presenting the
      ARDOP_Win FM host interface on 127.0.0.1:8517/8518 for Pat and other
      Winlink clients.  It supports FM Narrow and FM Wide sessions and keys
      radios via serial RTS/DTR, C-Media USB interfaces, or VOX.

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
    mainProgram = "ardop2fm-tnc";
  };
}
