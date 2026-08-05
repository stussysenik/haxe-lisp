# Haxe-Lisp Roadmap, Estimates & Verification Falsifiers (ROADMAP.md)

This document specifies the exact session roadmap, line-of-code (LOC) debt budget, milestone build targets, and mechanical falsifiers for proving correctness.

---

## 1. Lines of Code (LOC) Budget & Module Breakdown

> **Law**: Code is a sacred liability. Keep atomic batch edits under 100 LOC.

| Module | Purpose | Target LOC Budget | Current LOC | Status |
| :--- | :--- | :--- | :--- | :--- |
| `src/lisp/Sexpr.hx` | AST taxonomy, stringification, equality | ~70 LOC | 46 LOC | ✅ Complete |
| `src/lisp/Parser.hx` | Lexer, reader, quotes (`'`, `` ` ``, `~`) | ~160 LOC | 170 LOC | ✅ Complete |
| `src/lisp/Env.hx` | Lexical scope bindings & lookup | ~40 LOC | 31 LOC | ✅ Complete |
| `src/lisp/Eval.hx` | Special forms, primitives, `fold` | ~220 LOC | 215 LOC | ✅ Complete |
| `src/lisp/Gates.hx` | Path-qualified AST validation gate | ~50 LOC | 46 LOC | ✅ Complete |
| `src/lisp/Macro.hx` | Macro expansion & AOT Haxe AST transpiler | ~120 LOC | 0 LOC | ⏳ Session 3 |
| `src/lisp/ValoricBridge.hx` | Valoric IR & closed lexicon emission | ~150 LOC | 0 LOC | ⏳ Session 4 |
| `test/TestMain.hx` | Cross-platform test suite | ~180 LOC | 116 LOC | ✅ Phase 1 Pass |
| **Total Project** | **Complete Engine & Multi-Target Bridge** | **~990 LOC** | **624 LOC** | **Phase 1 Verified** |

---

## 2. Session Sequence (The 6-Session Plan)

- **Session 1: Core Engine & Verification Infrastructure (DONE)**
  - Parser, Evaluator, Scope, Fold Engine, Gate Validator, `verify.sh`, full OpenSpecs.
- **Session 2: Extended Clojure Data Primitives**
  - `assoc-in`, `update-in`, `select-keys`, `zipmap`, `map`, `filter`, `reduce`.
- **Session 3: Lisp Macro Engine (`defmacro` & Quasiquote Expansion)**
  - Implement dynamic and compile-time macro expansion algorithm.
- **Session 4: Valoric AST Compiler Bridge**
  - Translate S-expressions to 7 Valoric `NodeKind` constructors and parametric properties.
- **Session 5: Haxe AOT Macro Transpiler**
  - Compile Lisp S-expressions directly to typed Haxe code (`haxe.macro.Expr`) for zero runtime cost.
- **Session 6: Parity Gate Verification & Generative UI Steel Thread**
  - Full end-to-end demo layout compiler tested across C++, HashLink, and JS.

---

## 3. How We Know We've Built The Right Thing (The 5 Truth Falsifiers)

1. **The Parity Gate (`interp == js == cpp`)**:
   Evaluating an S-expression on Haxe Interpreter, JS V8, or C++ binary must produce bit-identical data hashes.
2. **The $\le 5\text{ms}$ Pulse Bound**:
   A 1,000-node transformation must evaluate in under 5ms on all target platforms.
3. **The Refusal Path Guarantee**:
   Passing invalid ASTs into `(gate ast)` must return path-qualified diagnostics (`{:ok false :errors [{:path ... :msg ...}]}`) without throwing uncaught runtime exceptions.
4. **The Deterministic Fold Law**:
   Replaying a 10,000-event ledger sequence must yield bit-identical state map results.
5. **The Closed Lexicon Law**:
   Layout macros emit terms strictly belonging to Valoric's closed ~100-word lexicon (`D53`).
