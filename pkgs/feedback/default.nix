{
  lib,
  appimageTools,
  fetchurl,
}:

let
  pname = "feedback";
  version = "0.4.20";

  # Upstream got-feedback repos are gone; this fork builds on their last code (July 2026).
  src = fetchurl {
    url = "https://github.com/mattromano/feedBack-desktop/releases/download/v${version}/feedback-0.3.0-x86_64.AppImage";
    hash = "sha256-ujAWBhWhhkzoSTzn6hbNEmhOQdOyu9XdYrFXkOx7bIc=";
  };

  contents = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;

  # JUCE audio engine and VST host dlopen these; PipeWire's libjack exposes the session graph.
  extraPkgs =
    pkgs: with pkgs; [
      alsa-lib
      pipewire.jack
      curl
      libxcursor
      libxinerama
      libxi
      libxscrnsaver
      libxtst
    ];

  extraInstallCommands = ''
    install -Dm444 ${contents}/feedback.desktop $out/share/applications/feedback.desktop
    substituteInPlace $out/share/applications/feedback.desktop \
      --replace-fail 'Exec=AppRun' 'Exec=feedback'
    install -Dm444 ${contents}/usr/share/icons/hicolor/512x512/apps/feedback.png \
      $out/share/icons/hicolor/512x512/apps/feedback.png
  '';

  meta = {
    description = "Open-source rhythm game and practice tool that listens to a real instrument";
    homepage = "https://got-feedback.org";
    license = lib.licenses.agpl3Only;
    mainProgram = "feedback";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
