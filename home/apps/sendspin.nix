{
  services.sendspin = {
    enable = true;
    bindToDevice = "office_dock.device";
    extraArgs = [
      "--name"
      "Framework"
      "--audio-device"
      "pipewire"
      "--hardware-volume"
      "false"
      "--url"
      "wss://ha.nahsi.dev/sendspin"
    ];
  };
}
