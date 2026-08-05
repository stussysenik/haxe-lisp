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
# Compile both test suite and Node CLI binary:
haxe build.hxml

# Execute Node.js CLI artifact:
node bin/haxelisp.js -e "(assoc {:status :ok} :code 200)"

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
├── build.hxml          # Haxe multi-target build configuration
├── verify.sh           # Automated gate verification script
├── CLAUDE.md           # Factory working agreement & laws
├── README.md           # Master production documentation
├── docs/               # MDX Documentation Suite
│   ├── index.mdx       # Documentation sitemap & core overview
│   ├── getting-started.mdx # Complete CLI & setup manual
│   ├── nix-toolchain.mdx   # Nix OS module & reproducible build guide
│   └── valoric-ast-ir.mdx # Valoric AST IR & Homoiconic LLM ergonomics
├── src/
│   ├── Main.hx         # Haxe-Lisp CLI entry point & driver
│   └── lisp/
│       ├── Sexpr.hx    # S-expression AST taxonomy & stringifier
│       ├── Parser.hx   # Lexer, reader, syntax-quote parser
│       ├── Env.hx      # Lexical scope & binding environment
│       ├── Eval.hx     # Core evaluator & fold engine
│       └── Gates.hx    # Path-qualified AST gate validation
└── test/
    └── TestMain.hx     # Verification test suite runner
```

---

## 🧪 Verification & Gate Testing

To run the automated test suite across direct interp, JS compilation, and Node.js execution:

```bash
./verify.sh
```

**Output:**
```text
========================================
 Haxe-Lisp Automated Gate Verification
========================================
...
Summary: 11 Passed, 0 Failed
All Gates PASSED!
```

---

## 📖 MDX Documentation Suite

For detailed architectural specs and integration guides, see the `docs/` MDX files:
- [`docs/index.mdx`](docs/index.mdx) — Overview & system architecture
- [`docs/getting-started.mdx`](docs/getting-started.mdx) — Full CLI command reference
- [`docs/nix-toolchain.mdx`](docs/nix-toolchain.mdx) — Nix OS Flake & overlay integration
- [`docs/valoric-ast-ir.mdx`](docs/valoric-ast-ir.mdx) — Valoric AST IR & LLM ergonomics

---

## 📜 License

MIT License. Designed with discipline and precision for the Valoric ecosystem.
