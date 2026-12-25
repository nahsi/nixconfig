{
  config,
  lib,
  pkgs,
  ...
}:
let
  tomat-task = pkgs.writers.writePython3Bin "tomat-task" {
    flakeIgnore = [ "E501" ];
  } ./superproductivity.py;

  hook = action: {
    cmd = lib.getExe tomat-task;
    args = [ action ];
  };
in
{
  services.tomat = {
    enable = true;

    settings = {
      timer = {
        work = 50;
        break = 10;
        long_break = 20;
        sessions = 4;
        auto_advance = "none";
      };

      notification.enabled = true;

      sound = {
        mode = "embedded";
        volume = 0.1;
      };

      display.text_format = "{time}";

      hooks = {
        on_work_start = hook "resume";
        on_resume = hook "resume";
        on_pause = hook "pause";
        on_work_end = hook "pause";
        on_stop = hook "stop";
      };
    };
  };

  # The daemon reads hooks only at startup.
  systemd.user.services.tomat.Unit.X-Restart-Triggers = [
    "${config.home.file."${config.xdg.configHome}/tomat/config.toml".source}"
  ];

  home.packages = [ tomat-task ];

  programs.zsh.zsh-abbr.abbreviations = {
    pd = "tomat start -w 90 -b 20 -l 30 -s 2";
    pf = "tomat start";
    pq = "tomat start -w 25 -b 5";
    ps = "tomat stop";
    pk = "tomat skip";
  };
}
