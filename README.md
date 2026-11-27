# Haxe-Lisp Toolchain

Haxe Lisp engine compiling to JS, HashLink, and native C++ inside a Nix flake.

**Reviewed 2026-11-27** · 2026-08-05 → 2026-08-20 · 2 commits

- **What it is** — S-expression engine with a REPL, lexical env, path-qualified AST gates, and a hermetic Nix toolchain
- **Focus** — Give generated code a syntax an LLM can emit without ambiguity and a gate can verify
- **Learning outcome** — Run one Lisp program through interpreter, Node, HashLink bytecode, and a native binary
- **Innovation** — A closed ~100-word lexicon and gate checks return structured `{:ok true}` or `{:ok false :errors [...]}` maps
- **Build** — 15 days, 2 commits

## Screenshots / evidence

Real output from the committed launcher:

```
$ ./bin/haxelisp -e "(+ 10 20 30)"
60
```

## Run

```bash
nix run . -- -e "(+ 10 20 30)"
nix develop
haxe build.hxml
node bin/haxelisp.js -e "(assoc {:status :ok} :code 200)"
./bin/haxelisp --repl
bin/cpp/Main -e "(fold [{:count 1} {:count 2}])"
./verify.sh
```

## Details

S-expressions span `(...)`, `[...]`, and `{...}`; `verify.sh` checks interp, JS, Node CLI, gates, REPL, and C++, skipping only the HashLink runtime when `hl` is absent
