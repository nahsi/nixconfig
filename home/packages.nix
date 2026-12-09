{
  inputs,
  pkgs,
  system,
  ...
}:
let
  localPkgs = inputs.self.packages."${system}";
in
{
  programs.devenv.enable = true;
  home.sessionVariables.KROKI_ENDPOINT = "https://kroki.nahsi.dev";

  home.packages = [
    localPkgs.feedback
    localPkgs.kroki-cli
    localPkgs.negpy
  ]
  ++ (with pkgs; [
    # network
    wireguard-tools
    iperf
    tcpdump
    termshark
    xh
    doggo
    gping

    # hardware
    dmidecode
    powertop

    # nix
    nix-melt
    statix
    deadnix
    nix-output-monitor
    nix-update
    nixos-generators

    # devops
    awscli2
    talosctl
    kustomize
    kubernetes-helm
    kubectl
    vault
    terraform
    kubevirt
    hclfmt
    lazygit
    dive

    # media
    yt-dlp
    mkvtoolnix
    mediainfo
    ffmpeg
    exiftool

    # desktop
    wl-clipboard
    brightnessctl
    playerctl
    pavucontrol
    ddcutil
    # Capturing the camera directly resets its controls to defaults, so go through PipeWire.
    (slack.overrideAttrs {
      postInstall = ''
        substituteInPlace $out/bin/slack \
          --replace-fail WebRTCPipeWireCapturer WebRTCPipeWireCapturer,WebRtcPipeWireCamera
      '';
    })
    keymapp
    super-productivity
  ]);
}
