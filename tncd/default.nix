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
  version = "unstable-2026-12-17";

  # tncd main, until the next release: AX.25 v2.2 large frames and windows
  # (PACLEN-aware TX pacing, per-port max_window up to 127 on mod-128, T1
  # floor/ceiling fix, peer XID limits with a negotiation gate).
  src = fetchFromGitHub {
    owner = "ben-kuhn";
    repo = "tncd";
    rev = "09daa91e39709d3b95bf8b8556cad31cef243c92"; # main, until the next release
    hash = "sha256-Oxa/5ji5wUxTPhYdFnRQb6L/SQlO5ftCwjDizfxsMyQ=";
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
