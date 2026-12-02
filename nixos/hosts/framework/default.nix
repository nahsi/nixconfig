{ pkgs, ... }:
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

  environment.systemPackages = [
    (pkgs.writeShellApplication {
      name = "undock-suspend";
      text = ''
        grep -q closed /proc/acpi/button/lid/LID0/state || exit 0
        [[ "$(cat /sys/class/power_supply/ACAD/online)" == 1 ]] && exit 0
        systemctl suspend-then-hibernate
      '';
    })
  ];

  services = {
    # Tag the serial devices before systemd's 73-seat-late.rules applies seat ACLs.
    udev.packages = [
      (pkgs.writeTextDir "lib/udev/rules.d/70-framework-led-matrix.rules" ''
        SUBSYSTEM=="tty", ATTRS{idVendor}=="32ac", ATTRS{idProduct}=="0020", MODE="0660", TAG+="uaccess"
      '')
      # Office dock NIC as office_dock.device; Sendspin runs only while docked.
      (pkgs.writeTextDir "lib/udev/rules.d/70-office-dock.rules" ''
        SUBSYSTEM=="net", ATTR{address}=="00:e0:4c:f3:b3:f5", TAG+="systemd", ENV{SYSTEMD_ALIAS}+="/office_dock"
      '')
    ];
  };

  system.stateVersion = "26.05";
}
