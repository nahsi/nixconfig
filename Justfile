default:
  @just --list

build:
  nh os build

check:
  #!/usr/bin/env bash
  set -euo pipefail
  nix flake check |& nom

fmt:
  nix fmt

boot:
  nh os boot

switch:
  nh os switch

debug:
  nh os switch --show-trace --verbose

up:
  nix flake update

# Update specific input
# usage: just upp home-manager
upp i:
  nix flake update {{i}}

# Add a signed-in download of Tern to the store, keep it as a GC root, and print its hash for pkgs/tern
# usage: just tern ~/Downloads/Tern-<version>-linux-x86_64.tar.gz
tern file:
  nix-store --realise "$(nix-store --add-fixed sha256 '{{file}}')" --add-root .gcroots/tern-source --indirect
  nix hash file --type sha256 --sri '{{file}}'

mcp:
  nix build .#mcp-config -o .mcp.json

history:
  nix profile history --profile /nix/var/nix/profiles/system

repl:
  nix repl -f flake:nixpkgs

clean:
  # remove all generations older than 7 days
  doas nix profile wipe-history --profile /nix/var/nix/profiles/system  --older-than 7d

gc:
  # collect unreachable store paths; generations are pruned by `clean`
  doas nix-collect-garbage
