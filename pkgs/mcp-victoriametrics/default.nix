{
  lib,
  buildGo127Module,
  buildNpmPackage,
  fetchFromGitHub,
}:

let
  buildVictoriaMcp = import ../mcp-victoria-common.nix { inherit buildGo127Module buildNpmPackage; };
  version = "1.22.0";

  src = fetchFromGitHub {
    owner = "VictoriaMetrics";
    repo = "mcp-victoriametrics";
    tag = "v${version}";
    hash = "sha256-WgeyoM9ZSgEiU+78ObCFEzDyg2jVnbqqa4SuaICK2Iw=";
  };
in
buildVictoriaMcp {
  pname = "mcp-victoriametrics";
  inherit version src;

  npmDepsHash = "sha256-DToHwJw3sLgnPOcQM/nQAkz65/X6FWRRdS+hEYuTpic=";

  meta = {
    description = "Model Context Protocol (MCP) server for VictoriaMetrics";
    homepage = "https://github.com/VictoriaMetrics/mcp-victoriametrics";
    license = lib.licenses.asl20;
    mainProgram = "mcp-victoriametrics";
  };
}
