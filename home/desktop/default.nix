{ ... }:
{
  imports = [
    ./hyprland
    ./ghostty
    ./ashell
    ./led-matrix
    ./wluma
  ];

  programs.fuzzel.enable = true;
}
