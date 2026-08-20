{
  description = "Haxe-Lisp — Production-grade Homoiconic Clojure-style Lisp Toolchain & Valoric AST Compiler Engine";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; };

        haxeLispPackage = pkgs.stdenv.mkDerivation {
          pname = "haxe-lisp";
          version = "0.2.0";

          src = ./.;

          nativeBuildInputs = [ pkgs.haxe pkgs.makeWrapper ];
          buildInputs = [ pkgs.nodejs ];

          buildPhase = ''
            export HOME=$TMPDIR
            haxe -cp src -main Main -js bin/haxelisp.js
            haxe -cp src -cp test -main test.TestMain -js bin/test.js
          '';

          installPhase = ''
            mkdir -p $out/bin $out/share/haxe-lisp/bin
            cp bin/haxelisp.js bin/haxelisp bin/test.js $out/share/haxe-lisp/bin/

            # Create node-backed executable wrapper
            makeWrapper ${pkgs.nodejs}/bin/node $out/bin/haxelisp \
              --add-flags "$out/share/haxe-lisp/bin/haxelisp.js"

            # Create alias haxe-lisp
            ln -s $out/bin/haxelisp $out/bin/haxe-lisp
          '';

          meta = with pkgs.lib; {
            description = "Homoiconic Clojure-style data-oriented Lisp engine built in Haxe for cross-platform compilation & Valoric AST IR";
            homepage = "https://github.com/valoric/haxe-lisp";
            license = licenses.mit;
            maintainers = [ ];
            mainProgram = "haxelisp";
          };
        };
      in
      {
        packages = {
          default = haxeLispPackage;
          haxe-lisp = haxeLispPackage;
        };

        apps = {
          default = flake-utils.lib.mkApp {
            drv = haxeLispPackage;
            name = "haxelisp";
          };
          haxe-lisp = flake-utils.lib.mkApp {
            drv = haxeLispPackage;
            name = "haxe-lisp";
          };
        };

        devShells.default = pkgs.mkShell {
          name = "haxe-lisp-dev-shell";

          buildInputs = with pkgs; [
            haxe
            nodejs
            hashlink
            gcc
            git
          ];

          shellHook = ''
            echo "=========================================================="
            echo " 🚀 Welcome to Haxe-Lisp Nix Toolchain Development Shell"
            echo " Haxe Version: $(haxe --version 2>/dev/null || echo 'N/A')"
            echo " Node Version: $(node --version 2>/dev/null || echo 'N/A')"
            echo " Run './verify.sh' to execute the full gate verification."
            echo "=========================================================="
          '';
        };
      }
    );
}
