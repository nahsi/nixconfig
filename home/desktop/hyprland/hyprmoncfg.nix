{
  config,
  lib,
  pkgs,
  ...
}:
let
  generated = "${config.xdg.configHome}/hypr/hyprmoncfg-monitors.lua";
in
{
  # Profiles are app state in ~/.config/hyprmoncfg/profiles (edit with `hyprmoncfg`),
  # matched by monitor serial, not connector name.
  home.packages = [ pkgs.hyprmoncfg ];

  # Loaded last so the applied profile overrides the baseline monitor rules.
  wayland.windowManager.hyprland.extraConfig = ''
    do local path = "${generated}"; local file = io.open(path, "r"); if file then file:close(); dofile(path) end end
  '';

  systemd.user.services.hyprmoncfgd = {
    Unit = {
      Description = "Hyprland monitor profile daemon";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      # Laptop panel at 60 Hz on battery (~0.5-1.5 W idle), full refresh on AC.
      ExecStart = "${lib.getExe' pkgs.hyprmoncfg "hyprmoncfgd"} --power-aware-refresh";
      Restart = "on-failure";
      RestartSec = 2;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
