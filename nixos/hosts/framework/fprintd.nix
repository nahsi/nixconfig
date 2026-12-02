{ pkgs, ... }:
{
  services.fprintd.enable = true;

  # The sensor is under the lid. fprintd is D-Bus activated and exits when idle, so this
  # check runs on every authentication; with the lid closed PAM falls through to the password.
  systemd.services.fprintd.serviceConfig.ExecCondition =
    "${pkgs.gnugrep}/bin/grep -q open /proc/acpi/button/lid/LID0/state";
}
