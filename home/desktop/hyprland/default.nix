{ config, ... }:
let
  applications = "${config.home.path}/share/applications";
in
{
  imports = [
    ./services.nix
    ./settings.nix
    ./keybindings.nix
    ./rules.nix
    ./hyprlock.nix
    ./hyprsunset.nix
  ];

  wayland.windowManager.hyprland = {
    enable = true;
    package = null;
    portalPackage = null;
    systemd.enableXdgAutostart = true;
  };

  xdg.autostart = {
    enable = true;
    readOnly = true;
    entries = [
      "${applications}/com.nousresearch.hermes.desktop"
      "${applications}/superproductivity.desktop"
      "${applications}/element-desktop.desktop"
      "${applications}/slack.desktop"
    ];
  };
}
