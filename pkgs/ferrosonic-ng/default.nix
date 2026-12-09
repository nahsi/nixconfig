{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  openssl,
  makeWrapper,
  mpv,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "ferrosonic";
  version = "0.8.3";

  src = fetchFromGitHub {
    owner = "Jamie098";
    repo = "ferrosonic-ng";
    rev = "v${finalAttrs.version}";
    hash = "sha256-7BXegC4nUVNM44t7Rzkuh5Efh1u2eznwjv9FqAi6nzE=";
  };

  patches = [
    # Upstream signs every cover URL with a fresh random salt, so artUrl changes on
    # each metadata emit and ashell refetches the cover (flicker).
    ./stable-cover-art-url.patch
    # Upstream applies volume changes but always reports 1.0.
    ./mpris-report-volume.patch
  ];

  cargoHash = "sha256-znpZy9i5gNYMom2jnbDr7J7slkBITTIt8rpzVMxdluM=";

  nativeBuildInputs = [
    pkg-config
    makeWrapper
  ];

  buildInputs = [ openssl ];

  postInstall = ''
    wrapProgram $out/bin/ferrosonic \
      --prefix PATH : ${lib.makeBinPath [ mpv ]}
  '';

  meta = {
    description = "Terminal-based Subsonic music client with bit-perfect audio playback";
    homepage = "https://github.com/Jamie098/ferrosonic-ng";
    license = lib.licenses.mit;
    mainProgram = "ferrosonic";
  };
})
