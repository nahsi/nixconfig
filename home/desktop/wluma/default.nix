{
  config,
  osConfig,
  pkgs,
  inputs,
  system,
  ...
}:
let
  target = config.services.wluma.systemd.target;
  dock = "office_dock.device";

  # Percent cut from the level set with the brightness keys, by room lux.
  roomLight = {
    capturer = "none";
    predictor.manual.points = [
      {
        als = 0;
        luma = 0;
        reduction = 90;
      }
      {
        als = 5;
        luma = 0;
        reduction = 85;
      }
      {
        als = 50;
        luma = 0;
        reduction = 70;
      }
      {
        als = 300;
        luma = 0;
        reduction = 40;
      }
      {
        als = 2500;
        luma = 0;
        reduction = 0;
      }
      # Keeps sunlight readings from interpolating back toward the dim end.
      {
        als = 100000;
        luma = 0;
        reduction = 0;
      }
    ];
  };

  als-mqtt = pkgs.writers.writePython3Bin "wluma-als-mqtt" {
    libraries = [ pkgs.python3Packages.aiomqtt ];
  } ./als-mqtt.py;
in
{
  services.wluma = {
    enable = true;
    package = inputs.self.packages.${system}.wluma;
    # Idle dim one minute before hypridle locks (hyprland/services.nix).
    settings.idle.timeout = 540;
    # Gamma off: wluma sets brightness only, no colour temperature or software dimming.
    # Manual predictor: the adaptive one compromised between old points and pulled
    # brightness away from what was just set.
    settings.output = {
      backlight = [
        (
          roomLight
          // {
            name = "eDP-1";
            gamma = false;
          }
        )
      ];
      ddcutil = [
        (
          roomLight
          // {
            name = "DP-3";
            gamma = false;
          }
        )
      ];
    };
  };

  # wluma runs DDC calls and the external light sensor read on one executor thread by
  # default; a slow DDC call then times out the sensor and wluma briefly falls back.
  systemd.user.services.wluma.Service.Environment = "SMOL_THREADS=2";

  # The office sensor only describes the office desk, so the bridge lives with the dock;
  # elsewhere wluma falls back to the laptop's own sensor.
  systemd.user.services.wluma-als-mqtt = {
    Unit = {
      Description = "Office light sensor for wluma";
      After = [
        target
        dock
      ];
      PartOf = [ target ];
      BindsTo = [ dock ];
    };
    Install.WantedBy = [
      target
      dock
    ];
    Service = {
      ExecStart = builtins.concatStringsSep " " [
        "${als-mqtt}/bin/wluma-als-mqtt"
        "--host mqtt.nahsi.dev"
        "--username framework"
        "--password-file ${osConfig.age.secrets.mqtt-framework.path}"
        "--topic zigbee2mqtt/office_presence_sensor"
      ];
      Environment = "PYTHONUNBUFFERED=1";
      Restart = "on-failure";
      RestartSec = 10;
    };
  };
}
