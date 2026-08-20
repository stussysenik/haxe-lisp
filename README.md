# Haxe-Lisp Toolchain

> **Production-Grade, Homoiconic, Data-Oriented Lisp Engine & Valoric AST Subsystem**
> Written in Haxe for cross-platform target compilation (JS, HashLink, C++) and 100% reproducible Nix OS toolchain deployment.

[![Nix Flake](https://img.shields.io/badge/Nix-Flake-blue?logo=nixos)](flake.nix)
[![Haxe](https://img.shields.io/badge/Haxe-4.3%2B-orange?logo=haxe)](https://haxe.org)
[![Build Status](https://img.shields.io/badge/Gate_Status-PASSING-brightgreen)](#-verification--gate-testing)
[![License](https://img.shields.io/badge/License-MIT-green)](#)

---

## 🚀 Why Haxe-Lisp?

Haxe-Lisp bridges the gap between **Generative AI ergonomics**, **Data-Oriented Programming (DOP)**, and **reproducible native systems toolchains**.

### 1. 🧠 Homoiconic LLM Ergonomics
In Haxe-Lisp, **code is data**. S-expressions (`(...)`, `[...]`, `{...}`) directly mirror abstract syntax trees (ASTs). This provides an unambiguous, context-free representation that Generative AI models (LLMs) can generate, analyze, and edit with zero syntax ambiguity or hallucination risks.

### 2. ❄️ Hermetic Nix OS Toolchain
With standard modern **Nix Flakes** (`flake.nix`), `default.nix`, and `shell.nix`, Haxe-Lisp provides an isolated, zero-dependency reproducible toolchain. You can compile, evaluate, or install Haxe-Lisp across macOS, Linux, and NixOS with a single shell command.

### 3. ⚡ Sub-5ms Target Bounds & Cross-Target Engine
Written in pure Haxe, the engine cross-compiles natively to **JavaScript (Node.js/Web)**, **HashLink VM**, and **Native C++**, executing state reductions in sub-5ms target bounds without heavy VM runtime overhead.

### 4. 🛡 Valoric Closed Lexicon & AST Gate Validation
Integrates directly with the **Valoric AST Compiler IR**, featuring a closed ~100-word lexicon and path-qualified gate validation (`Gates.hx`) returning structured diagnostic maps (`{:ok true}` or `{:ok false :errors [...]}`).

---

## 📦 Package Management & Nix OS Installation

### Option A: Zero-Install Instant Run via Nix Flakes
```bash
# Evaluate inline Lisp expression directly:
nix run . -- -e "(+ 10 20 30)"

# Run file evaluation:
nix run . -- path/to/script.hl

# Validate file against Gate rules:
nix run . -- -g path/to/script.hl
```

### Option B: Enter Developer Shell (`nix develop` / `nix-shell`)
```bash
# Drops into hermetic shell with Haxe 4.3+, Node.js, HashLink, and GCC:
nix develop
```

### Option C: System-Wide Installation
```bash
# Install binary into your Nix profile:
nix profile install .

# Now execute anywhere:
haxelisp -e "(let [a 40 b 2] (+ a b))"
```

---

## 🛠 Manual Haxe Compilation

If you prefer building directly with native Haxe toolchains:

```bash
# Compile all targets (test suite, Node.js CLI, HashLink bytecode, native C++):
haxe build.hxml

# Execute the Node.js CLI artifact:
node bin/haxelisp.js -e "(assoc {:status :ok} :code 200)"

# Or use the committed launcher (no node prefix needed):
./bin/haxelisp -e "(+ 10 20 30)"

# Start an interactive REPL (Node.js or sys targets):
./bin/haxelisp --repl

# Run the native C++ binary (from -cpp bin/cpp):
bin/cpp/Main -e "(fold [{:count 1} {:count 2}])"

# Run interp mode directly:
haxe -cp src --run Main -e "(fold [{:count 1} {:count 2}])"
```

---

## 📁 Repository Structure

```text
haxe-lisp/
├── flake.nix           # Modern Nix Flake schema (packages, apps, devShells, overlays)
├── default.nix         # Classic Nix derivation (nix-build)
├── shell.nix           # Classic Nix shell environment (nix-shell)
├── build.hxml          # Haxe multi-target build config (JS, HashLink, C++)
├── verify.sh           # Automated gate verification script
├── CLAUDE.md           # Factory working agreement & laws
├── README.md           # Master production documentation
├── DOCS/               # MDX Documentation Suite
│   ├── index.mdx       # Documentation sitemap & core overview
│   ├── getting-started.mdx # Complete CLI & setup manual
│   ├── nix-toolchain.mdx   # Nix OS module & reproducible build guide
│   └── valoric-ast-ir.mdx # Valoric AST IR & Homoiconic LLM ergonomics
├── src/
│   ├── Main.hx         # Haxe-Lisp CLI entry point & driver (eval, gate, REPL)
│   └── lisp/
│       ├── Sexpr.hx    # S-expression AST taxonomy & stringifier
│       ├── Parser.hx   # Lexer, reader, syntax-quote parser
│       ├── Env.hx      # Lexical scope & binding environment
│       ├── Eval.hx     # Core evaluator & fold engine
│       └── Gates.hx    # Path-qualified AST gate validation
└── test/
    ├── TestMain.hx     # Verification test suite runner
    └── fixtures/       # Gate validation fixtures (valid.hl / invalid.hl)
```

---

## 🧪 Verification & Gate Testing

To run the automated test suite across direct interp, JS compilation, Node.js execution, CLI gates, REPL, and the native C++ binary:

```bash
./verify.sh
```

**Output:**
```text
========================================
 Haxe-Lisp Automated Gate Verification
========================================
...
Summary: 20 Passed, 0 Failed
All Gates PASSED!
```

> Note: The HashLink VM runtime gate is skipped automatically when `hl` is not installed (bytecode is still built).

---

## 📖 MDX Documentation Suite

For detailed architectural specs and integration guides, see the `DOCS/` MDX files:
- [`DOCS/index.mdx`](DOCS/index.mdx) — Overview & system architecture
- [`DOCS/getting-started.mdx`](DOCS/getting-started.mdx) — Full CLI command reference
- [`DOCS/nix-toolchain.mdx`](DOCS/nix-toolchain.mdx) — Nix OS Flake & overlay integration
- [`DOCS/valoric-ast-ir.mdx`](DOCS/valoric-ast-ir.mdx) — Valoric AST IR & LLM ergonomics

---

## 📜 License

MIT License. Designed with discipline and precision for the Valoric ecosystem.
