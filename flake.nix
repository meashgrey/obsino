{
  description = "🔮 Obsino — inquiry-based Typst knowledge tree";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      allSystems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAllSystems = f: nixpkgs.lib.genAttrs allSystems (system: f {
        pkgs = import nixpkgs { inherit system; };
      });
    in
    {
      formatter = forAllSystems ({ pkgs }: pkgs.typstyle);

      devShells = forAllSystems ({ pkgs }: {
        default = pkgs.mkShell {
          packages = with pkgs; [
            typst
            typstyle
            python3
            git
          ];

          shellHook = ''
            echo "→ Obsino environment ready"
            typst --version
            typstyle --version
          '';
        };
      });
    };
}
