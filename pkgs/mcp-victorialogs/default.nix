{
  lib,
  buildGo127Module,
  buildNpmPackage,
  fetchFromGitHub,
}:

let
  version = "1.11.0";

  src = fetchFromGitHub {
    owner = "VictoriaMetrics";
    repo = "mcp-victorialogs";
    tag = "v${version}";
    hash = "sha256-F61g7Br7sR8b9Bbi/ZBbBE3ZfeogXyY5lxpa/0ayHFI=";
  };

  web = buildNpmPackage {
    pname = "mcp-victorialogs-web";
    inherit version src;
    sourceRoot = "${src.name}/web";
    npmDepsHash = "sha256-I5SdSq6O0DYuLHoREeSoA5q4GYh4iwOY9XvhQPfEDRU=";
    installPhase = ''
      runHook preInstall
      mkdir -p $out
      cp -r dist/* $out/
      runHook postInstall
    '';
  };
in
buildGo127Module {
  pname = "mcp-victorialogs";
  inherit version src;

  vendorHash = null;

  preBuild = ''
    cp -r ${web} web/dist/
    make docs-index
  '';

  ldflags = [
    "-X main.version=v${version}"
    "-X main.date=1970-01-01T00:00:00Z"
  ];

  subPackages = [ "cmd/mcp-victorialogs" ];

  meta = {
    description = "Model Context Protocol (MCP) server for VictoriaLogs";
    homepage = "https://github.com/VictoriaMetrics/mcp-victorialogs";
    license = lib.licenses.asl20;
    mainProgram = "mcp-victorialogs";
  };
}
