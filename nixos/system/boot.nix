{ pkgs, lib, ... }:
{
  catppuccin.plymouth.enable = false;

  boot = {
    plymouth = {
      enable = true;
      theme = "nixos-bgrt";
      themePackages = [ pkgs.nixos-bgrt-plymouth ];
    };
    supportedFilesystems = [ "ntfs" ];
    tmp.cleanOnBoot = true;
    binfmt.emulatedSystems = [ "aarch64-linux" ];
    loader = {
      # Lanzaboote installs the signed entries; it still reads consoleMode and configurationLimit.
      systemd-boot = {
        enable = lib.mkForce false;
        consoleMode = "auto";
        configurationLimit = 10;
      };
      efi = {
        canTouchEfiVariables = true;
        efiSysMountPoint = "/boot";
      };
      timeout = 3;
    };
    lanzaboote = {
      enable = true;
      pkiBundle = "/etc/secureboot";
    };
    kernelParams = [ "console=tty1" ];
    consoleLogLevel = 0;
  };
  environment.systemPackages = [ pkgs.sbctl ];
}
