{
  config,
  lib,
  pkgs,
  ...
}:
let
  powerprofilesctl = lib.getExe' config.services.power-profiles-daemon.package "powerprofilesctl";
in
{
  imports = [
    ./doas.nix
    ./boot.nix
    ./hyprland.nix
    ./nix.nix
    ./virtualization.nix
    ./zoom.nix
    ./trippy.nix
    ../orgs
  ];

  programs = {
    nix-ld.enable = true;
    zsh.enable = true;

    bandwhich.enable = true;
    wireshark = {
      enable = true;
      package = pkgs.wireshark-cli;
      dumpcap.enable = true;
    };
  };

  hardware.keyboard.zsa.enable = true;

  time.timeZone = "Europe/Athens";

  i18n.defaultLocale = "en_DK.UTF-8";

  networking.networkmanager = {
    enable = true;
    wifi.powersave = true;
  };

  services = {
    avahi = {
      enable = true;
      nssmdns4 = true;
      settings.publish = {
        disable-publishing = false;
        disable-user-service-publishing = false;
        publish-addresses = true;
        publish-domain = true;
        publish-hinfo = true;
        publish-workstation = true;
      };
    };
    libinput.enable = true;
    upower = {
      enable = true;
      criticalPowerAction = "Hibernate";
      usePercentageForPolicy = true;
      percentageAction = 5;
    };

    # One lid action everywhere; only the office dock holds the lid (office-dock-lid), not any charger.
    logind.settings.Login = {
      HandleLidSwitch = "suspend-then-hibernate";
      HandleLidSwitchDocked = "suspend-then-hibernate";
      HandleLidSwitchExternalPower = "suspend-then-hibernate";
    };

    # power-profiles-daemon keeps one profile until told otherwise; follow the charger.
    udev.extraRules = ''
      SUBSYSTEM=="power_supply", ATTR{type}=="Mains", ATTR{online}=="0", RUN+="${powerprofilesctl} set power-saver"
      SUBSYSTEM=="power_supply", ATTR{type}=="Mains", ATTR{online}=="1", RUN+="${powerprofilesctl} set balanced"
    '';

    pipewire = {
      enable = true;
      alsa.enable = true;
      pulse.enable = true;

      # The M2's Mic1/Mic2 profiles expose one input at a time; Mic3 carries both as FL/FR.
      wireplumber.extraConfig."50-motu-m2"."device.profile.priority.rules" = [
        {
          matches = [ { "device.name" = "alsa_card.usb-MOTU_M2_M2MA0F21X9-00"; } ];
          actions.update-props.priorities = [ "HiFi (Line, Mic3)" ];
        }
      ];

      extraConfig.pipewire."50-motu-m2"."context.modules" =
        let
          input = name: position: priority: {
            name = "libpipewire-module-loopback";
            args = {
              "node.description" = "M2 ${name}";
              "capture.props" = {
                "node.name" = "capture.m2_${lib.toLower name}";
                "audio.position" = [ position ];
                "stream.dont-remix" = true;
                "target.object" = "alsa_input.usb-MOTU_M2_M2MA0F21X9-00.HiFi__Mic3__source";
                "node.passive" = true;
              };
              "playback.props" = {
                "node.name" = "m2_${lib.toLower name}";
                "media.class" = "Audio/Source";
                "audio.position" = [ "MONO" ];
                "priority.session" = priority;
              };
            };
          };
        in
        [
          (input "Mic" "FL" 2100)
          (input "Guitar" "FR" 100)
        ];
    };

    openssh = {
      enable = true;
      ports = [ 22 ];
      settings = {
        PasswordAuthentication = false;
        AllowUsers = [ "nahsi" ];
        UseDns = true;
        X11Forwarding = false;
        PermitRootLogin = "no";
      };
    };

    # wluma talks DDC through this D-Bus service instead of opening /dev/i2c itself.
    dbus.packages = [ pkgs.ddcutil-service ];
  };

  hardware = {
    i2c.enable = true;
    bluetooth = {
      enable = true;
      settings = {
        General = {
          Experimental = true;
        };
      };
    };
  };

  users.users.nahsi = {
    isNormalUser = true;
    createHome = true;
    shell = pkgs.zsh;
    uid = 1000;
    extraGroups = [
      "networkmanager"
      "wheel"
      "dialout"
      "docker"
      "nogroup"
      "plugdev"
      "wireshark"
    ];
    openssh.authorizedKeys.keys = [
      "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQDZ9opAts/fwt8NkGCtyJ4j9Rzw+WZICC1h91OdEpdK6mdyO4dIkb7mbQLRMNFdKoOnX3AervV5nzI0lEbM4aUVMAYya3V4OX7ZJWIPrnFBjsJuzXtk5qyFYa5ShuOqtWlyDMpY9u7hXaDSnxvMw+opP/CXhZOagBcCbr33IaqBmPxwyNz+9iU6ZNcCy/0AhYOMK8lt830Ekjtu0wreii5x7P6KYEAk6SryvUnnp34reGTftTf7XF6HBUGwFP9ggbPOzVfPH6CqbeUSAT6FHGjKRH8Xvn3bA+v0OdcDOOCZhDr0dPOnJlXDM3XltIDqn3H/ZxOoqabM4KIIIAVHOgov"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBoUu5hDFlvZgThaoAuoYvsI5wWETeQfHoR1UX2w0Xdc"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILd/6tTC0ZiExgsuvZnJzF32mjFVJBRwZDcUuKb3d5ia"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIISV8Fd1iZ8a3Lc9Cb3Ule2M47JGbG8xKMJTSq1ae7ae"
    ];
  };

  environment.systemPackages = [ pkgs.git ];

  fonts.fontconfig = {
    enable = true;
  };

  security.rtkit.enable = true;

  systemd.sleep.settings.Sleep.HibernateDelaySec = "30min";
}
