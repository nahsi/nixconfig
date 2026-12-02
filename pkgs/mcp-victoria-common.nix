{ buildGo127Module, buildNpmPackage }:
{
  pname,
  version,
  src,
  npmDepsHash,
  meta,
}:

let
  web = buildNpmPackage {
    pname = "${pname}-web";
    inherit version src npmDepsHash;
    sourceRoot = "${src.name}/web";
    installPhase = ''
      runHook preInstall
      mkdir -p $out
      cp -r dist/* $out/
      runHook postInstall
    '';
  };
in
buildGo127Module {
  inherit
    pname
    version
    src
    meta
    ;

  vendorHash = null;

  preBuild = ''
    cp -r ${web} web/dist/
    make docs-index
  '';

  ldflags = [
    "-X main.version=v${version}"
    "-X main.date=1970-01-01T00:00:00Z"
  ];

  subPackages = [ "cmd/${pname}" ];
}
