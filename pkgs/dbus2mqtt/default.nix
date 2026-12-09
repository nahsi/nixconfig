{
  lib,
  python3Packages,
  fetchFromGitHub,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "dbus2mqtt";
  version = "0.9.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "jwnmulder";
    repo = "dbus2mqtt";
    tag = "v${finalAttrs.version}";
    hash = "sha256-kbS+om7ssHgIniG1XwT2Viw7khjLUYYI4Wdh6pYkt4Q=";
  };

  # Upstream connects in plain text only; the broker is reachable from the LAN over TLS only.
  patches = [ ./mqtt-tls.patch ];

  env.SETUPTOOLS_SCM_PRETEND_VERSION = finalAttrs.version;

  build-system = with python3Packages; [
    hatchling
    hatch-vcs
  ];

  # Upstream pins exact versions; nixpkgs carries neighbouring releases.
  pythonRelaxDeps = true;

  dependencies =
    with python3Packages;
    [
      apscheduler
      colorlog
      dbus-fast
      docstring-parser
      janus
      jinja2
      jinja2-ansible-filters
      jsonargparse
      paho-mqtt
      python-dotenv
      pyyaml
      ruamel-yaml
      tzlocal
    ]
    ++ jsonargparse.optional-dependencies.signatures;

  pythonImportsCheck = [ "dbus2mqtt" ];

  meta = {
    description = "General purpose D-Bus to MQTT bridge";
    homepage = "https://github.com/jwnmulder/dbus2mqtt";
    license = lib.licenses.mit;
    mainProgram = "dbus2mqtt";
  };
})
