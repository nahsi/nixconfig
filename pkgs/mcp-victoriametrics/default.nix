{
  lib,
  buildGo127Module,
  buildNpmPackage,
  fetchFromGitHub,
}:

let
  version = "1.22.0";

  src = fetchFromGitHub {
    owner = "VictoriaMetrics";
    repo = "mcp-victoriametrics";
    tag = "v${version}";
    hash = "sha256-WgeyoM9ZSgEiU+78ObCFEzDyg2jVnbqqa4SuaICK2Iw=";
  };

  web = buildNpmPackage {
    pname = "mcp-victoriametrics-web";
    inherit version src;
    sourceRoot = "${src.name}/web";
    npmDepsHash = "sha256-DToHwJw3sLgnPOcQM/nQAkz65/X6FWRRdS+hEYuTpic=";
    installPhase = ''
      runHook preInstall
      mkdir -p $out
      cp -r dist/* $out/
      runHook postInstall
    '';
  };
in
buildGo127Module {
  pname = "mcp-victoriametrics";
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

  subPackages = [ "cmd/mcp-victoriametrics" ];

  meta = {
    description = "Model Context Protocol (MCP) server for VictoriaMetrics";
    homepage = "https://github.com/VictoriaMetrics/mcp-victoriametrics";
    license = lib.licenses.asl20;
    mainProgram = "mcp-victoriametrics";
  };
}
