{ lib, pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./fprintd.nix
    ./nfs.nix
    ./sing-box.nix
    ../../system
  ];

  networking.hostName = "framework";

  networking.firewall.enable = true;
  programs.kdeconnect.openFirewall = true;

  console = {
    font = "${pkgs.terminus_font}/share/consolefonts/ter-132n.psf.gz";
    packages = with pkgs; [ terminus_font ];
    useXkbConfig = true;
    earlySetup = true;
  };

  # Panel Replay freezes the internal panel on its last frame after it is re-enabled
  # (lid opened while docked). nixos-hardware sets this only for the AI 300 models.
  hardware.amdgpu.dcDebugMask.disableReplay = true;

  services = {
    # Tag the serial devices before systemd's 73-seat-late.rules applies seat ACLs.
    udev.packages = [
      (pkgs.writeTextDir "lib/udev/rules.d/70-framework-led-matrix.rules" ''
        SUBSYSTEM=="tty", ATTRS{idVendor}=="32ac", ATTRS{idProduct}=="0020", MODE="0660", TAG+="uaccess"
      '')
      # Office dock NIC as office_dock.device, so services can bind to being at the desk.
      (pkgs.writeTextDir "lib/udev/rules.d/70-office-dock.rules" ''
        SUBSYSTEM=="net", ATTR{address}=="00:e0:4c:f3:b3:f5", TAG+="systemd", ENV{SYSTEMD_ALIAS}+="/office_dock"
      '')
    ];
  };

  # At the office desk the lid stays shut on purpose; unplugging releases this and
  # logind applies the normal lid action to the still-closed lid.
  systemd.services.office-dock-lid = {
    description = "Hold the lid switch while at the office dock";
    wantedBy = [ "office_dock.device" ];
    bindsTo = [ "office_dock.device" ];
    after = [ "office_dock.device" ];
    serviceConfig.ExecStart = "${lib.getExe' pkgs.systemd "systemd-inhibit"} --what=handle-lid-switch --who=office-dock --why=Docked --mode=block ${lib.getExe' pkgs.coreutils "sleep"} infinity";
  };

  system.stateVersion = "26.05";
}
