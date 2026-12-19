{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  applyPatches,
  libax25,
  installShellFiles,
  # Pat 1.1.0 pins wl2k-go v1.0.2, which still lacks the AGWPE Port fixes
  # and full-read handling from our fork (ben-kuhn/wl2k-go 2caa00d), and
  # whose AGWPE demux silently drops frames under bursts instead of applying
  # backpressure. Use a patched v1.0.2 tree until upstream merges it.
  wl2k-go-src ? applyPatches {
    name = "wl2k-go-1.0.2-patched";
    src = fetchFromGitHub {
      owner = "la5nta";
      repo = "wl2k-go";
      rev = "v1.0.2";
      hash = "sha256-obiNqQ6ZIxCEe5c9TRc2koAxIwIoO2Uk96cIYMUmwmg=";
    };
    patches = [ ./wl2k-go-agwpe-port.patch ];
  },
}:

buildGoModule rec {
  pname = "pat";
  version = "1.1.0";

  src = fetchFromGitHub {
    owner = "la5nta";
    repo = "pat";
    rev = "v${version}";
    hash = "sha256-ziD+cUZiq5ClkIwVUqgHPm7KxnM13nULTvbReB95Vl0=";
  };

  vendorHash = "sha256-fnY0pdSmQFNRfszK8kHazwAPcUAwFaPAVA8ExiIBas8=";

  proxyVendor = true;

  ldflags = [
    "-s"
    "-w"
  ];

  nativeBuildInputs = [ installShellFiles ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [ libax25 ];

  tags = lib.optionals stdenv.hostPlatform.isLinux [ "libax25" ];

  preBuild = lib.optionalString (wl2k-go-src != null) ''
    # Download all modules first so we can patch wl2k-go before compilation
    go mod download
    # Keep this path in sync with pat's go.mod wl2k-go version.
    wl2k_dir="$(go env GOMODCACHE)/github.com/la5nta/wl2k-go@v1.0.2"
    echo "Replacing $wl2k_dir with local source from ${wl2k-go-src}"
    chmod -R u+w "$wl2k_dir"
    rm -rf "$wl2k_dir"
    cp -r ${wl2k-go-src} "$wl2k_dir"
    chmod -R u+w "$wl2k_dir"
  '';

  postInstall = ''
    installManPage man/pat-configure.1 man/pat.1
  '';

  meta = {
    description = "Cross-platform Winlink client written in Go";
    homepage = "https://getpat.io/";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
    mainProgram = "pat";
  };
}
