# Architectural Decisions Log (DECISIONS.md)

This log records every foundational architectural decision for Haxe-Lisp, its rationale, and its trade-offs.

---

### D001: S-Expressions as LLM Code Interlingua
- **Status**: Accepted
- **Context**: Code generation via Large Language Models often suffers from syntax errors (missing closing braces, misplaced semicolons, unescaped string literals).
- **Decision**: Use Lisp S-expressions (`(...)`, `[...]`, `{...}`) as the interlingua for program generation and transformation.
- **Consequence**: Generative models produce ASTs with zero syntax errors. Code is data (homoiconicity).

---

### D002: Clojure-Style Data Semantics over Common Lisp CLOS
- **Status**: Accepted
- **Context**: Common Lisp relies on mutable state, OOP (CLOS), and dynamic variables, which complicate state tracking and deterministic replay.
- **Decision**: Adopt Clojure's data-oriented paradigm: immutable vectors, maps, keywords, pure functions, and ledger reduction.
- **Consequence**: State transitions are pure, replayable, and lock-free.

---

### D003: Haxe as Host Language and Compiler Target
- **Status**: Accepted
- **Context**: Clojure requires the JVM (heavy startup) or JS (ClojureScript bundle weight). Common Lisp (SBCL) is hard to embed in web/mobile runtimes.
- **Decision**: Build the engine in Haxe, compiling to JS, HashLink, and C++ (`hxcpp`).
- **Consequence**: Sub-5ms pulse bounds, fast cold starts, zero heavy external runtime dependencies, cross-platform web and native binaries.

---

### D004: `state = fold(ledger)` Single State Channel
- **Status**: Accepted
- **Context**: Managing parallel state channels creates sync bugs and non-deterministic UI states.
- **Decision**: Enforce a single state channel: `state = fold(ledger)`.
- **Consequence**: Undo/redo, state persistence, time-travel debugging, and multi-user sync are completely free.

---

### D005: Path-Qualified Gate Refusals
- **Status**: Accepted
- **Context**: Generic error messages (e.g. `TypeError: Cannot read property of undefined`) waste developer time and prevent automatic LLM self-repair.
- **Decision**: Gates return path-qualified error objects: `{:ok false :errors [{:path "pairs[0].key" :msg "Reason"}]}`.
- **Consequence**: Refusals pinpoint the exact illegal node in the tree, allowing human developers and automated loops to fix defects instantly.

---

### D006: Closed Lexicon Alignment with Valoric AST
- **Status**: Accepted
- **Context**: Infinite macro/keyword proliferation causes domain drift and unmaintainable API surfaces.
- **Decision**: Align S-expression keywords with Valoric's closed ~100-word lexicon (`:node`, `:rect`, `:text`, `:gap`, `:flex`).
- **Consequence**: S-expressions compile directly to low-level Valoric layout and render trees without translation layers.

---

### D007: Mandatory Verification Gates (`verify.sh`)
- **Status**: Accepted
- **Context**: Code edits can break cross-target compilation or introduce silent runtime regressions.
- **Decision**: Every change must pass `bash verify.sh`, which compiles and runs unit tests across Haxe eval, JS/Node, and native targets.
- **Consequence**: No untested or unverified code enters the codebase.
