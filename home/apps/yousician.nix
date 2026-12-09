{ pkgs, ... }:
let
  # Only combination known to run Yousician with working audio: https://gist.github.com/SFaguiar/4628ce08cc891399e8f99fd471cf18bb
  runner = pkgs.fetchzip {
    url = "https://github.com/Kron4ek/Wine-Builds/releases/download/proton-11.0-1/wine-proton-11.0-1-amd64.tar.xz";
    hash = "sha256-6BDPhh+5JqhSse4V7xcnWYmogOyzU/uq2uULw8YLfl8=";
  };
  dxvk = pkgs.fetchzip {
    url = "https://github.com/doitsujin/dxvk/releases/download/v3.0.1/dxvk-3.0.1.tar.gz";
    hash = "sha256-QbONVwrzjj1pW3KEKdJ8BiP5Cs9aQ/UIC0TaEhcioSs=";
  };
  # GStreamer's HTTPS source needs a GIO TLS backend to stream lesson videos.
  bottles = pkgs.bottles.override { extraLibraries = p: [ p.glib-networking ]; };
in
{
  home.packages = [ bottles ];

  xdg.desktopEntries.yousician = {
    name = "Yousician";
    exec = "${bottles}/bin/bottles-cli run -b Yousician -p YousicianApp";
    icon = "com.usebottles.bottles";
    categories = [
      "Education"
      "Music"
    ];
  };

  xdg.dataFile = {
    "bottles/runners/wine-proton-11.0-1-amd64".source = runner;
    "bottles/dxvk/dxvk-3.0.1".source = dxvk;
  };
}
