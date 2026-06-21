{
  description = "Nix plugin that brings you the standard regular expression";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/26.05";
    utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, utils }:
    utils.lib.eachSystem [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ] (system:
      let
        pkgs = import nixpkgs { inherit system; };

        mkClangShell = pkgs.mkShell.override { 
          stdenv = pkgs.clangStdenv; 
        };
      in
      {
        packages.default = pkgs.clangStdenv.mkDerivation {
          pname = "libnixregex";
          version = "1.0";

          src = ./.;

          nativeBuildInputs = with pkgs; [ gnumake ];

          buildInputs = [ pkgs.nix ];

          makeFlags = [ "PREFIX=$(out)" ];
        };

        devShells.default = mkClangShell {
          inputsFrom = [ self.packages.${system}.default ];

          packages = with pkgs; [ 
            bear lldb clang-tools
          ];
        };
      });
}

