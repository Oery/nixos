# Ladybird alpha, repackaged from the official Ubuntu 24.04 .deb.
# The deb bundles Qt, ICU and a trimmed FFmpeg under /opt/ladybird with
# $ORIGIN rpaths, so only system libraries need patching in.
# Releases: https://download.ladybird.org/releases.json
# Packages: https://apt.ladybird.org/dists/noble/main/binary-<arch>/Packages
{
  lib,
  stdenv,
  fetchurl,
  ffmpeg,
  dpkg,
  autoPatchelfHook,
  makeWrapper,
  glib,
  libGL,
  libdrm,
  libpulseaudio,
  libx11,
  libxkbcommon,
  libxcb,
  libxcb-cursor,
  libxcb-image,
  libxcb-keysyms,
  libxcb-render-util,
  libxcb-util,
  libxcb-wm,
  vulkan-loader,
  wayland,
}:
let
  version = "2026.47.7";
  sources = {
    aarch64-linux = {
      arch = "arm64";
      hash = "sha256-dVCjoT9qVFWgBCIBdCPzqMbplf1oQ4BruEH8XFvUlJw=";
    };
    x86_64-linux = {
      arch = "amd64";
      hash = "sha256-Z+M/CiNLZyc0uJZep91cY8jwthYxO5HUNSLFOtaGsdQ=";
    };
  };
  source =
    sources.${stdenv.hostPlatform.system}
      or (throw "ladybird: unsupported system ${stdenv.hostPlatform.system}");

  # Loaded with dlopen (GL/EGL/Vulkan by Qt and the compositor, system
  # FFmpeg for patent-encumbered codecs like H.264 by MediaServer), so
  # autoPatchelf can't see them through DT_NEEDED.
  runtimeLibs = [
    libGL
    vulkan-loader
    wayland
    libxkbcommon
    libpulseaudio
    ffmpeg.lib
  ];
in
stdenv.mkDerivation {
  pname = "ladybird";
  inherit version;

  src = fetchurl {
    url = "https://apt.ladybird.org/pool/main/l/ladybird/ladybird_${version}-1~ubuntu24.04_${source.arch}.deb";
    inherit (source) hash;
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = runtimeLibs ++ [
    (lib.getLib stdenv.cc.cc) # libstdc++, libgcc_s, libatomic
    glib
    libdrm
    libx11
    libxcb
    libxcb-cursor
    libxcb-image
    libxcb-keysyms
    libxcb-render-util
    libxcb-util
    libxcb-wm
  ];

  runtimeDependencies = runtimeLibs;

  # Optional dlopen() hints embedded by the bundled SDL; never needed here.
  autoPatchelfIgnoreMissingDeps = [
    "libGLES_CM.so.1"
    "libsteam_api.so"
  ];

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/opt $out/bin
    # Keep the /opt/ladybird tree intact: Ladybird finds libexec/, lib/ and
    # share/Lagom relative to its own executable.
    cp -a opt/ladybird $out/opt/
    cp -a usr/share $out/share

    # The bundled Qt must not pick up the system's Qt plugins.
    makeWrapper $out/opt/ladybird/bin/Ladybird $out/bin/ladybird \
      --unset QT_PLUGIN_PATH \
      --unset QML2_IMPORT_PATH

    substituteInPlace \
      $out/share/applications/org.ladybird.Ladybird.desktop \
      $out/share/dbus-1/services/org.ladybird.Ladybird.service \
      --replace-fail /opt/ladybird/bin/Ladybird $out/bin/ladybird

    runHook postInstall
  '';

  meta = {
    description = "Truly independent web browser (official alpha build)";
    homepage = "https://ladybird.org";
    license = lib.licenses.bsd2;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames sources;
    mainProgram = "ladybird";
  };
}
