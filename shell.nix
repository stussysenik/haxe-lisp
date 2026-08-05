{ pkgs ? import <nixpkgs> {} }:

pkgs.mkShell {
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
    echo " 🚀 Welcome to Haxe-Lisp Dev Shell (Classic Nix)"
    echo " Run './verify.sh' to execute full verification suite."
    echo "=========================================================="
  '';
}
