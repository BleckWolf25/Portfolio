# @file flake.nix
#
# @version 1.0.0
# @author BleckWolf25
# @license MIT
#
# @summary Reproducible Nix development environment for the Portfolio project.
#
# @description
# Provides a devShell pinned to the Node.js version the project is developed
# and tested against, and activates pnpm through corepack using the exact
# version pinned in package.json's packageManager field. Enter with
# `nix develop`, or automatically via direnv through the committed .envrc.
#
# @since 15/12/2026

# ---------- ARGUMENTS
{
  description = "Personal Portfolio of João Costa";

  # ---------- INPUTS
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  # ---------- OUTPUTS
  outputs = { self, nixpkgs }:
    # ---------- LET BINDINGS
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      # ---------- DEV SHELLS
      devShells = forAllSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          # Node.js 24 matches the >=22 engines range and the runtime the
          # project is tested with. corepack reads the packageManager pin
          # from package.json, so pnpm stays at the exact pinned version
          # with its integrity hash — the toolchain is pinned in one place.
          default = pkgs.mkShell {
            packages = with pkgs; [
              git
              nodejs_24
            ];

            shellHook = ''
              export COREPACK_ENABLE_DOWNLOAD_PROMPT=0
              mkdir -p .corepack/bin
              corepack enable --install-directory "$PWD/.corepack/bin"
              export PATH="$PWD/.corepack/bin:$PATH"
            '';
          };
        });

      # ---------- FORMATTER
      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);
    };
}
