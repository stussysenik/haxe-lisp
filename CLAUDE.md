# Haxe-Lisp — Working Agreement & Factory Specification

## 1. Core Mandate
Haxe-Lisp is a production-grade, homoiconic, Clojure-style data-oriented Lisp engine built in Haxe for high-performance cross-platform compilation (JS, HashLink, C++) and direct compilation to Valoric AST IR.

## 2. Universal Paradigms
- **Homoiconicity & LLM Ergonomics**: Code is data. S-expressions (`(...)`, `[...]`, `{...}`) represent code trees directly, providing unambiguous structural representation for Generative AI and macro expansion.
- **Data-Oriented Programming (DOP)**: Pure immutable data structures (`LList`, `LVector`, `LMap`, `LKeyword`, `LSymbol`).
- **Fold State Engine**: `state = fold(ledger)`. All side-effects and state transitions are pure reductions over append-only ledgers.
- **Gate Enforcement**: Every proposal passes strict, path-qualified validation gates (`{:ok true}` or `{:ok false, :errors [...]}`). No unverified mutations.

## 3. Architecture & File Layout
- `src/lisp/Sexpr.hx` — S-Expression data taxonomy (Atoms, Symbols, Keywords, Lists, Vectors, Maps).
- `src/lisp/Parser.hx` — Lexer & Reader for Lisp syntax (handles quote, syntax-quote, vectors, maps, keywords).
- `src/lisp/Env.hx` — Lexical scope and binding environment.
- `src/lisp/Eval.hx` — Evaluator engine (special forms: `def`, `let`, `if`, `fn`, `quote`, `fold`, `propose`, `gate`).
- `src/lisp/Gates.hx` — Structural validation gate.
- `test/TestMain.hx` — Test suite runner.
- `build.hxml` — Haxe compiler configuration.
- `verify.sh` — Automated gate verification suite.

## 4. Factory Verification Law
No feature is considered complete until `bash verify.sh` passes 100% cleanly.
