{
  # Keep catppuccin's palette ($base, $accent, ...) but not its whole layout on top of ours.
  catppuccin.hyprlock.useDefaultConfig = false;

  programs.hyprlock = {
    enable = true;
    settings = {
      general = {
        hide_cursor = true;
        # Draw the input field at once instead of after the screenshot, so the first
        # keys typed are not lost, and don't count a wake-up Enter as a failed attempt.
        immediate_render = true;
        ignore_empty_input = true;
      };

      # Runs in parallel with the password; see the hyprlock PAM service in nixos/system/hyprland.nix.
      auth."fingerprint:enabled" = true;

      background = {
        path = "screenshot";
        color = "$base";
        blur_passes = 3;
        blur_size = 8;
        brightness = 0.6;
      };

      label = [
        {
          text = "$TIME";
          color = "$text";
          font_size = 96;
          font_family = "Fira Code";
          position = "0, 160";
          halign = "center";
          valign = "center";
        }
        {
          text = ''cmd[update:60000] date +"%A, %d %B"'';
          color = "$subtext0";
          font_size = 22;
          font_family = "Fira Code";
          position = "0, 70";
          halign = "center";
          valign = "center";
        }
        {
          text = "$FPRINTPROMPT";
          color = "$subtext0";
          font_size = 14;
          font_family = "Fira Code";
          position = "0, -60";
          halign = "center";
          valign = "center";
        }
        # The password is typed in whichever layout is active (us/ru).
        {
          text = "$LAYOUT";
          color = "$overlay1";
          font_size = 14;
          font_family = "Fira Code";
          position = "0, 40";
          halign = "center";
          valign = "bottom";
        }
      ];

      input-field = {
        size = "320, 56";
        outline_thickness = 3;
        dots_size = 0.25;
        dots_spacing = 0.3;
        dots_center = true;
        outer_color = "$accent";
        inner_color = "$surface0";
        font_color = "$text";
        check_color = "$accent";
        fail_color = "$red";
        capslock_color = "$yellow";
        fade_on_empty = false;
        placeholder_text = ''<span foreground="##$overlay1Alpha"><i>Password</i></span>'';
        fail_text = "<i>$FAIL ($ATTEMPTS)</i>";
        rounding = -1;
        position = "0, 0";
        halign = "center";
        valign = "center";
      };
    };
  };
}
