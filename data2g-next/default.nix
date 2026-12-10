{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  ninja,
  pkg-config,
  qt6,
  hamlib_4,
  zlib,
  alsa-lib,
}:

stdenv.mkDerivation rec {
  pname = "data2g-next";
  version = "1.0.0-beta2";

  src = fetchFromGitHub {
    owner = "arodland";
    repo = "Data2G";
    rev = "v${version}";
    hash = "sha256-NaQ/hs8/c1Oqf35EmQOhF0M1pJtxbMBunXMfNuQAkcs=";
  };

  # The project root has the Python reference; the native C++/Qt build with
  # the CMakeLists lives in native/.
  cmakeDir = "../native";

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtwebsockets
    qt6.qtwayland
    hamlib_4
    zlib
    alsa-lib
  ];

  cmakeFlags = [
    "-DCMAKE_BUILD_TYPE=RelWithDebInfo"
    "-DDATA2G_BUILD_HOST=ON"
    "-DDATA2G_BUILD_GUI=ON"
    "-DDATA2G_BUILD_QTAUDIO=ON"
    "-DDATA2G_AUDIO_BACKEND=miniaudio"
    "-DDATA2G_BUILD_RIG=ON"
    "-DDATA2G_HAMLIB_SYSTEM=ON"
    "-DDATA2G_BUILD_TESTS=OFF"
    "-DDATA2G_BUILD_PYMODULE=OFF"
  ];

  installPhase = ''
    runHook preInstall

    # Native/ has no install() rules; stage only the application binaries.
    for b in data2g-host data2g-gui data2g-web data2g-monitor \
             data2g-replay data2g-bench-rx data2g-bench-tx data2g-bench-turn \
             data2g-audio-check; do
      if [ -x "./$b" ]; then
        install -Dm755 "./$b" "$out/bin/data2g-next-''${b#data2g-}"
      fi
    done

    install -Dm644 ../native/packaging/org.cleverdomain.data2g.desktop \
      "$out/share/applications/org.cleverdomain.data2g-next.desktop"
    substituteInPlace "$out/share/applications/org.cleverdomain.data2g-next.desktop" \
      --replace-fail 'Name=Data2G' 'Name=Data2G Next' \
      --replace-fail 'Exec=data2g' 'Exec=data2g-next-gui' \
      --replace-fail 'Icon=org.cleverdomain.data2g' 'Icon=org.cleverdomain.data2g-next' \
      --replace-fail 'StartupWMClass=data2g-gui' 'StartupWMClass=data2g-next-gui'

    install -Dm644 ../native/packaging/org.cleverdomain.data2g.metainfo.xml \
      "$out/share/metainfo/org.cleverdomain.data2g-next.metainfo.xml"
    substituteInPlace "$out/share/metainfo/org.cleverdomain.data2g-next.metainfo.xml" \
      --replace-fail '<id>org.cleverdomain.data2g</id>' '<id>org.cleverdomain.data2g-next</id>' \
      --replace-fail '<name>Data2G</name>' '<name>Data2G Next</name>'

    install -Dm644 ../native/packaging/data2g.svg \
      "$out/share/icons/hicolor/scalable/apps/org.cleverdomain.data2g-next.svg"

    for png in ../native/packaging/icons/data2g-*.png; do
      size="''${png##*-}"
      size="''${size%.png}"
      install -Dm644 "$png" \
        "$out/share/icons/hicolor/''${size}x''${size}/apps/org.cleverdomain.data2g-next.png"
    done

    runHook postInstall
  '';

  meta = with lib; {
    description = "Open-source HF data modem (1.0 beta, separate on-air protocol)";
    longDescription = ''
      Data2G 1.0 beta is the next-generation branch of the Data2G HF modem.
      It is not on-air compatible with the 0.6 stable line, so this package
      is installed separately from `data2g` and can be used alongside it.
      It provides the Qt GUI, headless host, web UI, monitor and benchmark
      tools.
    '';
    homepage = "https://github.com/arodland/Data2G";
    changelog = "https://github.com/arodland/Data2G/releases/tag/v${version}";
    license = licenses.artistic2;
    maintainers = [ ];
    platforms = platforms.linux;
    mainProgram = "data2g-next-gui";
  };
}
