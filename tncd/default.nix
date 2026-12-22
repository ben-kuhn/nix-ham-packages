{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

# tncd 2.0 — pure-Go rewrite of the AGWPE-to-KISS AX.25 bridge.
# (The 1.x Python line is maintenance-only on the `v1` git branch; the public
#  APT/RPM repos serve the Go line since v2.0.0.)
buildGoModule rec {
  pname = "tncd";
  version = "unstable-2026-12-18";

  # tncd main, until the next release: AX.25 v2.2 large frames and windows
  # (PACLEN-aware TX pacing, per-port max_window up to 127 on mod-128, T1
  # floor/ceiling fix, peer XID limits with a negotiation gate), plus the
  # incoming-connect robustness fixes from PR #4 and the modulo-fold follow-up:
  # dedup SABM(E) retransmits (no double session, no deaf-peer session storm),
  # reap setup-phase peers past N2, signal 'd' before 'C' on a DISC-less
  # reconnect, and fold the send window when a fallback flips the modulo.
  src = fetchFromGitHub {
    owner = "ben-kuhn";
    repo = "tncd";
    rev = "56d308b2678c174eb26e26280f848a7f92767987"; # main, until the next release
    hash = "sha256-kSDnGRO1IcCNYmLI9Wmlm6WoFWNQQbmrqVBD2PiuoJw=";
  };

  # go.mod is unchanged since the tncd-go dev package; same vendorHash.
  vendorHash = "sha256-iRvDXz9Dn7Pi6m2rA+nwgDYCgqd3KWJATBMSKvxwRZ8=";

  env.CGO_ENABLED = 0;

  subPackages = [ "cmd/tncd" ];

  ldflags = [
    "-s"
    "-w"
    "-X github.com/ben-kuhn/tncd/v2/internal/version.Version=${version}"
  ];

  postInstall = ''
    install -Dm644 tncd.ini $out/share/tncd/tncd.ini.example
  '';

  meta = with lib; {
    description = "AGWPE-to-KISS Translation Bridge (Go)";
    longDescription = ''
      A bridge that allows AGWPE-client applications (PAT/Winlink, Paracon,
      Xastir) to communicate with KISS TNCs over serial, TCP, or Bluetooth SPP.
      Implements AX.25 layer-2 connected mode. Pure-Go 2.0 rewrite.
    '';
    homepage = "https://tncd.dev";
    license = licenses.gpl3Plus;
    maintainers = [ ];
    platforms = platforms.linux;
    mainProgram = "tncd";
  };
}
