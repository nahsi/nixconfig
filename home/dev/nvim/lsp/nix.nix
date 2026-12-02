{ config, ... }:
let
  flake = ''(builtins.getFlake "${config.programs.nh.flake}")'';
in
{
  programs.nvf.settings.vim = {
    languages.nix = {
      enable = true;
      lsp.servers = [ "nixd" ];
    };

    # Schemas nixd evaluates for module-option completion.
    # `home-manager` points at the standalone homeConfigurations output
    # in flake.nix because HM-as-NixOS-module's getSubOptions doesn't expose
    # user-imported modules (nvf, catppuccin, ...).
    lsp.servers.nixd.settings.nixd = {
      nixpkgs.expr = "import ${flake}.inputs.nixpkgs.outPath { }";
      options = {
        nixos.expr = "${flake}.nixosConfigurations.framework.options";
        home-manager.expr = "${flake}.homeConfigurations.nahsi.options";
      };
    };
  };
}
