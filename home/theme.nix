_: {
  catppuccin = {
    enable = true;
    autoEnable = true;
    qutebrowser.plainLook = true;
    flavor = "mocha";
    accent = "lavender";
    cursors.enable = true;
  };

  home.pointerCursor = {
    enable = true;
    size = 32;
  };

  gtk = {
    enable = true;
    gtk3.extraConfig = {
      gtk-application-prefer-dark-theme = true;
    };
  };

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
    };
  };
}
