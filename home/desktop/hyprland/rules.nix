_: {
  wayland.windowManager.hyprland.settings.window_rule = [
    # Ignore maximize requests from apps
    {
      match.class = ".*";
      suppress_event = "maximize";
    }

    # Fix dragging issues with XWayland
    {
      match = {
        class = "^$";
        title = "^$";
        xwayland = true;
        float = true;
        fullscreen = false;
        pin = false;
      };
      no_focus = true;
    }

    # Ferrosonic scratchpad
    {
      match.class = "^(ferrosonic)$";
      workspace = "special:music silent";
    }

    # Workspaces: Hermes 3, Super Productivity 4, Element 5, Slack 6, Yousician 9.
    {
      match.class = "^hermes$";
      workspace = "3 silent";
    }
    {
      match.class = "^superproductivity$";
      workspace = "4 silent";
    }
    {
      match.class = "^element-desktop$";
      workspace = "5 silent";
    }
    {
      match.class = "^slack$";
      workspace = "6 silent";
    }
    {
      match = {
        class = "^steam_proton$";
        title = "^Yousician$";
      };
      workspace = "9 silent";
    }
  ];
}
