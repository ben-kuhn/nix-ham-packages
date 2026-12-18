{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  qt5,
  copyDesktopItems,
  makeDesktopItem,
}:

# G8BPQ publishes newer QtTermTCP beta binaries on cantab.net than the
# source pushed to GitHub (the Dec 4 2026 beta binary is 0.0.0.83; GitHub
# master is still 0.0.0.81 from Feb 2026).  Use the upstream Linux binary
# where one is published; other architectures fall back to the source build.
let
  version = "0.0.0.83";
  sources = {
    x86_64-linux = {
      url = "https://www.cantab.net/users/john.wiseman/Downloads/Beta/QtTermTCP64";
      hash = "sha256-QFxWq/s8f24oBIYDEo6deUwrcSaLgaN9ziCna045Oqg=";
    };
    aarch64-linux = {
      url = "https://www.cantab.net/users/john.wiseman/Downloads/Beta/piQtTermTCP64";
      hash = "sha256-gh8Q8FHFNNUU9XFhkTxauZTdGgCXyuLEKDHJigqAFq8=";
    };
  };
  src = fetchurl (
    sources.${stdenv.hostPlatform.system}
      or (throw "qttermtcp: no upstream beta binary for ${stdenv.hostPlatform.system}")
  );
in
stdenv.mkDerivation rec {
  pname = "qttermtcp";
  inherit version src;

  nativeBuildInputs = [
    autoPatchelfHook
    qt5.wrapQtAppsHook
    copyDesktopItems
  ];

  buildInputs = [
    qt5.qtbase
    qt5.qtmultimedia
    qt5.qtserialport
  ];

  dontUnpack = true;

  desktopItems = [
    (makeDesktopItem {
      name = "qttermtcp";
      desktopName = "QtTermTCP";
      exec = "QtTermTCP";
      icon = "net.g8bpq.qttermtcp";
      categories = [ "Network" "HamRadio" ];
      comment = meta.description;
    })
  ];

  installPhase = ''
    runHook preInstall

    install -Dm755 $src $out/bin/QtTermTCP

    mkdir -p $out/share/icons/hicolor/256x256/apps
    install -Dm644 ${./net.g8bpq.qttermtcp.png} $out/share/icons/hicolor/256x256/apps/net.g8bpq.qttermtcp.png

    runHook postInstall
  '';

  meta = {
    description = "GUI terminal for BPQ (FBB mode) as well as AGWPE, KISS, and VARA modems";
    homepage = "https://www.cantab.net/users/john.wiseman/Documents/QtTermTCP.html";
    license = lib.licenses.gpl3Plus;
    maintainers = [ ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    mainProgram = "QtTermTCP";
  };
}
