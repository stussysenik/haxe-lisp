{ pkgs ? import <nixpkgs> {} }:

pkgs.stdenv.mkDerivation {
  pname = "haxe-lisp";
  version = "0.1.0-alpha";

  src = ./.;

  nativeBuildInputs = [ pkgs.haxe pkgs.makeWrapper ];
  buildInputs = [ pkgs.nodejs ];

  buildPhase = ''
    export HOME=$TMPDIR
    haxe build.hxml
  '';

  installPhase = ''
    mkdir -p $out/bin $out/share/haxe-lisp
    cp -r bin src test README.md CLAUDE.md $out/share/haxe-lisp/

    makeWrapper ${pkgs.nodejs}/bin/node $out/bin/haxelisp \
      --add-flags "$out/share/haxe-lisp/bin/haxelisp.js"

    ln -s $out/bin/haxelisp $out/bin/haxe-lisp
  '';

  meta = with pkgs.lib; {
    description = "Homoiconic Clojure-style data-oriented Lisp engine built in Haxe for cross-platform compilation & Valoric AST IR";
    license = licenses.mit;
    mainProgram = "haxelisp";
  };
}
