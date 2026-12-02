{
  lib,
  buildGo127Module,
  buildNpmPackage,
  fetchFromGitHub,
}:

let
  buildVictoriaMcp = import ../mcp-victoria-common.nix { inherit buildGo127Module buildNpmPackage; };
  version = "1.11.0";

  src = fetchFromGitHub {
    owner = "VictoriaMetrics";
    repo = "mcp-victorialogs";
    tag = "v${version}";
    hash = "sha256-F61g7Br7sR8b9Bbi/ZBbBE3ZfeogXyY5lxpa/0ayHFI=";
  };
in
buildVictoriaMcp {
  pname = "mcp-victorialogs";
  inherit version src;

  npmDepsHash = "sha256-I5SdSq6O0DYuLHoREeSoA5q4GYh4iwOY9XvhQPfEDRU=";

  meta = {
    description = "Model Context Protocol (MCP) server for VictoriaLogs";
    homepage = "https://github.com/VictoriaMetrics/mcp-victorialogs";
    license = lib.licenses.asl20;
    mainProgram = "mcp-victorialogs";
  };
}
