{
  description = "unpoller: collect UniFi controller metrics and events";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      systems = [
        "aarch64-darwin"
        "x86_64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      devShells = forAllSystems (
        pkgs:
        let
          # go.mod requires 1.27.5, newer than nixpkgs' Go; drop this once nixpkgs catches up.
          go = pkgs.go_1_27.overrideAttrs (old: rec {
            version = "1.27.5";
            src = pkgs.fetchurl {
              url = "https://go.dev/dl/go${version}.src.tar.gz";
              hash = "sha256-cri6xmlmaxpycG8HA7q/iTbzFhg6/UzcR5rbKlmzR3k=";
            };
          });
        in
        {
          default = pkgs.mkShell {
            packages = [
              go
              pkgs.golangci-lint
              pkgs.gnumake
            ];
          };
        }
      );

      formatter = forAllSystems (pkgs: pkgs.nixfmt);
    };
}
