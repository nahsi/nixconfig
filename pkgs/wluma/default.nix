{
  lib,
  rustPlatform,
  fetchFromGitHub,
  makeWrapper,
  pkg-config,
  udev,
  libv4l,
  vulkan-loader,
  dbus,
  pipewire,
  wayland,
}:

# nixpkgs ships 4.11.1; 5.x adds the external ALS socket, ddcutil-service and the control CLI.
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "wluma";
  version = "5.0.4";

  src = fetchFromGitHub {
    owner = "max-baz";
    repo = "wluma";
    tag = finalAttrs.version;
    hash = "sha256-74DUlFkLK4RncESgKTmUfLH6aZPnDPzrISpJ8OKc0sg=";
  };

  cargoHash = "sha256-SQwtziGI8/RLynrj6dqTsqqmBlYFU/wfnBfrkyiYK0k=";

  env.WLUMA_VERSION = finalAttrs.version;

  nativeBuildInputs = [
    makeWrapper
    pkg-config
    rustPlatform.bindgenHook
  ];

  buildInputs = [
    udev
    libv4l
    vulkan-loader
    dbus
    pipewire
  ];

  postInstall = ''
    wrapProgram $out/bin/wluma \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath [ wayland ]}"
  '';

  meta = {
    description = "Automatic brightness adjustment based on screen contents and ALS";
    homepage = "https://github.com/max-baz/wluma";
    license = lib.licenses.isc;
    platforms = lib.platforms.linux;
    mainProgram = "wluma";
  };
})
