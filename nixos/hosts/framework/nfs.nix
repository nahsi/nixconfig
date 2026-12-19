{ config, lib, ... }:
let
  home = config.users.users.nahsi.home;
  mounts = {
    "media/video" = "media/video";
    "media/audiobooks" = "media/audiobooks";
    "media/library" = "media/library";
    "media/podcasts" = "media/podcasts";
    "media/music" = "media/music";
    "film" = "media/film";
    "downloads" = "downloads";
    "games/PS2" = "games/PS2";
    "scans" = "data/scans";
  };
in
{
  fileSystems = lib.mapAttrs' (
    local: remote:
    lib.nameValuePair "${home}/nfs/${local}" {
      device = "nfs.lan:/mnt/storage/${remote}";
      fsType = "nfs4";
      options = [
        "rw"
        "async"
        "noatime"
        "_netdev"
        "nofail"
        "soft"
        "timeo=30"
        "retrans=3"
        "x-systemd.automount"
        "x-systemd.idle-timeout=600"
        "x-systemd.mount-timeout=10s"
      ];
    }
  ) mounts;
}
