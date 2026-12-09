{
  osConfig,
  lib,
  pkgs,
  inputs,
  system,
  ...
}:
let
  dock = "office_dock.device";
  dbus2mqtt = inputs.self.packages.${system}.dbus2mqtt;

  # Office music and laptop state reach Home Assistant only while docked at the office desk.
  bridge = description: config: {
    Unit = {
      Description = description;
      After = [ dock ];
      BindsTo = [ dock ];
    };
    Install.WantedBy = [ dock ];
    Service = {
      ExecStart = pkgs.writeShellScript "dbus2mqtt" ''
        MQTT__PASSWORD=$(< ${osConfig.age.secrets.mqtt-framework.path}) \
          exec ${lib.getExe dbus2mqtt} --config ${config}
      '';
      Environment = [
        "MQTT__HOST=mqtt.nahsi.dev"
        "MQTT__PORT=8883"
        "MQTT__TLS=true"
        "MQTT__USERNAME=framework"
      ];
      Restart = "on-failure";
      RestartSec = 10;
    };
  };
in
{
  systemd.user.services = {
    dbus2mqtt-mpris = bridge "Office music player for Home Assistant" ./mpris.yaml;
    dbus2mqtt-logind = bridge "Laptop sleep blockers for Home Assistant" ./logind.yaml;
  };
}
