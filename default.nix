# NixOS Overlay for Amateur Radio Packages
#
# This overlay provides several amateur radio related packages:
# - aether-hf: Aether HF open-source HF modem (desktop shell + aetherd)
# - aetherd: headless Aether HF modem daemon
# - ardop2: ARDOP2 HF headless TNC (ARDOP Burst field-test release)
# - ardop2-fm: ARDOP2 FM headless TNC (ARDOP Burst field-test release)
# - bpq-monitor: Web UI for BPQ node modem traffic and status
# - cwdaemon: Morse code (CW) keying daemon (used by not1mm)
# - data2g: Open-source HF data modem with a VARA-compatible TNC
# - data2g-next: Data2G 1.0 beta (separate, not on-air compatible with 0.6)
# - deviation-station: GNU Radio FM deviation instrument
# - hams-local-relay: Hams.com Local Hardware Relay (proprietary, binary)
# - htcommander: Bluetooth radio control/programming GUI
# - ionhf: Ion HF adaptive HF data modem
# - linbpq: BPQ Packet Radio Node software
# - mercury-modem: Mercury Modem
# - mercury-ui: Mercury Fyne GUI (embedded modem engine)
# - mercury-qt: Mercury PySide6 GUI
# - modem73: High-speed software modem (KISS TNC) for 2400 Hz radios
# - not1mm: Amateur radio contest logger (PyQt6)
# - rms-radar: Winlink RMS gateway map (Go, includes a NixOS module)
# - rms-radar-desktop: native WebKitGTK desktop window for RMS Radar
# - packet-browser-client: AX.25/VARA client with a web proxy interface
# - packet-browser-server: Web page fetcher for AX.25 packet radio
# - paracon: Paracon terminal (depends on pyham-ax25 and pyham-pe)
# - pat: Cross-platform Winlink client (updated to v1.0.1)
# - pyham-ax25: AX.25 protocol library for Python
# - pyham-pe: AGWPE protocol client library for Python
# - qtsoundmodem: Qt Sound Modem
# - qttermtcp: Qt Terminal TCP client
# - tncd: AGWPE-to-KISS Translation Bridge (Go)
# - tuxlink: Native Linux Winlink client (Rust + Tauri, alpha)
# - vardefm: VARA FM-compatible FM data modem
# - voacapl: VOACAP HF propagation prediction engine
# - wavelog: Web-based amateur radio logging software
# - xara: VARA-compatible HF/FM software modem
#
# NixOS modules live next to their packages:
# hams-local-relay, linbpq, rms-radar, packet-browser-client,
# packet-browser-server, tncd and xara each have a module.nix.
#
# Usage: Import this file as an overlay in your NixOS configuration

final: prev: {
  # Aether HF - open-source HF data modem (desktop shell and daemon)
  aether-hf = prev.callPackage ./aether-hf { };
  aetherd = final.aether-hf.passthru.aetherd;

  # ARDOP2 HF - headless ARDOP Burst / ARDOP_Win 1.9-compatible TNC
  ardop2 = prev.callPackage ./ardop2 { };

  # ARDOP2 FM - headless FM-mode ARDOP Burst TNC
  ardop2-fm = prev.callPackage ./ardop2-fm { inherit (final) ardop2; };

  # BPQ Monitor - web UI for BPQ node modem traffic and status
  bpq-monitor = prev.callPackage ./bpq-monitor { };

  # LinBPQ - Linux BPQ Packet Radio Node
  linbpq = prev.callPackage ./linbpq { };

  # Mercury Modem
  mercury-modem = prev.callPackage ./mercury { };

  # Mercury Fyne GUI (embeds the modem engine)
  mercury-ui = prev.callPackage ./mercury-ui { };

  # Mercury Qt GUI (talks to the modem over its WebSocket UI channel)
  mercury-qt = prev.callPackage ./mercury-qt { };

  # MODEM73 - software modem (KISS TNC) for HF/VHF/UHF at 2400 Hz
  modem73 = prev.callPackage ./modem73 { };

  # PyHam AX.25 - AX.25 protocol library for Python
  pyham-ax25 = prev.callPackage ./pyham-ax25 { };

  # PyHam PE - AGWPE protocol client library for Python
  pyham-pe = prev.callPackage ./pyham-pe {
    inherit (final) pyham-ax25;
  };

  # Not1MM dependency: CTY file parser
  notctyparser = prev.callPackage ./not1mm/notctyparser.nix { };

  # Not1MM dependency: ADIF format reader/writer
  adif-io = prev.callPackage ./not1mm/adif-io.nix { };

  # Not1MM dependency: XDG app-data helpers
  appdata = prev.callPackage ./not1mm/appdata.nix { };

  # Not1MM - amateur radio contest logger
  not1mm = prev.callPackage ./not1mm {
    inherit (final) notctyparser adif-io appdata;
  };

  # cwdaemon - Morse keying daemon (used by not1mm)
  cwdaemon = prev.callPackage ./cwdaemon { };

  # Data2G - open-source HF data modem with a VARA-compatible TNC
  data2g = prev.callPackage ./data2g { };

  # Data2G 1.0 beta - separate, not on-air compatible with the 0.6 line
  data2g-next = prev.callPackage ./data2g-next { };

  # DeviationStation - GNU Radio FM deviation instrument
  deviation-station = prev.callPackage ./deviation-station { };

  # Hams.com Local Hardware Relay - per-user radio/audio bridge daemon
  # (proprietary, pre-built binary; requires allowUnfree)
  hams-local-relay = prev.callPackage ./hams-local-relay { };

  # HTCommander - build from source when the available Flutter is new enough
  # (nixpkgs-unstable); otherwise use the official Linux release bundle.
  htcommander =
    if prev ? flutter347 then
      prev.callPackage ./htcommander/source.nix { }
    else
      prev.callPackage ./htcommander/binary.nix { };

  # Ion HF - adaptive HF data modem
  ionhf = prev.callPackage ./ionhf { };

  # Paracon - Packet radio terminal application
  paracon = prev.callPackage ./paracon {
    inherit (final) pyham-ax25 pyham-pe;
  };

  # QtSoundModem - Qt-based sound modem
  qtsoundmodem = prev.callPackage ./qtsoundmodem { };

  # QtTermTCP - Qt Terminal TCP client for BPQ.  Upstream's newest beta
  # binaries (0.0.0.83) are ahead of the GitHub source (0.0.0.81), so use the
  # published Linux binary on architectures that have one and build from
  # source elsewhere.
  qttermtcp =
    if prev.stdenv.hostPlatform.isx86_64 || prev.stdenv.hostPlatform.isAarch64 then
      prev.callPackage ./qttermtcp/binary.nix { }
    else
      prev.callPackage ./qttermtcp { };

  # tncd - AGWPE-to-KISS Translation Bridge (Go)
  tncd = prev.callPackage ./tncd { };

  # rms-radar - Winlink RMS gateway map (Go)
  rms-radar = prev.callPackage ./rms-radar { };
  rms-radar-desktop = prev.callPackage ./rms-radar/desktop.nix { src = null; };

  # PAT - Cross-platform Winlink client (v1.0.0, upstream nixpkgs has 0.19.1)
  pat = prev.callPackage ./pat { };

  # Tuxlink - Linux-native Winlink client (Tauri 2.x, Rust + React)
  tuxlink = prev.callPackage ./tuxlink { };

  # VardeFM - VARA FM-compatible FM data modem
  vardefm = prev.callPackage ./vardefm { };

  # voacapl - VOACAP HF propagation engine for Pat
  voacapl = prev.callPackage ./voacapl { };

  # Wavelog - web-based amateur radio logging software
  wavelog = prev.callPackage ./wavelog { };

  # xara - VARA-compatible HF/FM software modem
  xara = prev.callPackage ./xara { };

  # Packet Browser Server - Web page fetcher for AX.25 packet radio
  packet-browser-server = prev.callPackage ./packet-browser-server { };

  # Packet Browser Client - AGWPE client with web proxy interface
  packet-browser-client = prev.callPackage ./packet-browser-client { };
}
