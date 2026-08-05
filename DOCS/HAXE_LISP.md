# Haxe-Lisp — Master Specification & Technical Architecture

> **Version**: 1.0.0  
> **Status**: Approved & Canonical  
> **Author**: Valoric Core Engineering  

---

## 1. Thesis & Architectural Purpose

Haxe-Lisp is a production-grade, homoiconic, data-oriented Lisp engine implemented in Haxe. It solves three critical problems for high-performance generative applications and the Valoric compiler stack:

1. **Homoiconic LLM Ergonomics**: Traditional programming languages require complex AST parsers and are prone to syntax hallucinations by LLMs (missing braces, semi-colons, unclosed tags). S-expressions (`(...)`, `[...]`, `{...}`) are pure structural trees. Code is data. An LLM can generate, query, and transform Lisp ASTs with 100% structural fidelity.
2. **Sub-5ms Target Bounds**: By compiling Haxe-Lisp directly to native targets (C++ via `hxcpp`, HashLink bytecode via `hl`, and JS via V8/JavaScript engines), we bypass heavy VM startup delays (JVM/Clojure) and runtime JS bundle bloat (ClojureScript).
3. **Valoric AST Compiler Integration**: Haxe-Lisp's data primitives map 1:1 into Valoric's closed ~100-word lexicon and `NodeKind` compiler trees, serving as the meta-programming and macro transformation engine for generative layout and UI synthesis.

---

## 2. Lexical Grammar & S-Expression Specification

### 2.1 EBNF Grammar

```ebnf
Program       ::= Form*
Form          ::= WhiteSpace* ( Atom | List | Vector | Map | Quote | SyntaxQuote | Unquote ) WhiteSpace*

List          ::= "(" Form* ")"
Vector        ::= "[" Form* "]"
Map           ::= "{" ( Form Form )* "}"

Quote         ::= "'" Form
SyntaxQuote   ::= "`" Form
Unquote       ::= "~" Form

Atom          ::= Nil | Bool | Int | Float | String | Keyword | Symbol
Nil           ::= "nil"
Bool          ::= "true" | "false"
Int           ::= [ "+" | "-" ] Digit+
Float         ::= [ "+" | "-" ] Digit+ "." Digit+
String        ::= '"' ( EscapedChar | [^"\\] )* '"'
Keyword       ::= ":" SymbolName
Symbol        ::= SymbolName

SymbolName    ::= [a-zA-Z0-9_+\-*\/<>=!?$%&^~.]+
WhiteSpace    ::= [ \t\r\n,] | Comment
Comment       ::= ";" [^\n]* "\n"
```

### 2.2 Sexpr Data Structure (`src/lisp/Sexpr.hx`)

```haxe
package lisp;

enum Sexpr {
	LNil;
	LBool(v:Bool);
	LInt(v:Int);
	LFloat(v:Float);
	LString(v:String);
	LSymbol(name:String);
	LKeyword(name:String);
	LList(items:Array<Sexpr>);
	LVector(items:Array<Sexpr>);
	LMap(pairs:Array<{key:Sexpr, val:Sexpr}>);
}
```

---

## 3. Clojure Data-Oriented Semantics

Haxe-Lisp adopts Clojure's data-first semantics rather than Common Lisp's object/CLOS model.

### 3.1 Data Structures & Laws
- **Immutable Vectors (`LVector`)**: Indexable, sequential, growable via `(conj vec item)`.
- **Immutable Maps (`LMap`)**: Key-value lookup via `(get map key)`, immutable updating via `(assoc map key val)` and `(dissoc map key)`.
- **Keywords (`LKeyword`)**: Self-evaluating identifier types used as map keys and command tags (`:node`, `:rect`, `:gap`).

---

## 4. Evaluator & Special Forms

The Evaluator (`src/lisp/Eval.hx`) executes expressions against a lexical `Env`:

| Form | Syntax | Behavior |
| :--- | :--- | :--- |
| `def` | `(def name val)` | Binds `name` to evaluated `val` in root environment. |
| `let` | `(let [k1 v1 k2 v2] body...)` | Evaluates body in a child scope with local bindings. |
| `if` | `(if cond then else)` | Branching evaluation. Truthy unless `false` or `nil`. |
| `quote` | `'expr` or `(quote expr)` | Returns `expr` uncompiled and unevaluated. |
| `syntax-quote` | `` `expr `` | Quoted template with variable unquoting `~x`. |
| `fold` | `(fold ledger)` | Executes deterministic reduction `state = fold(ledger)`. |
| `gate` | `(gate ast)` | Validates AST against path-qualified gate laws. |

---

## 5. The Fold Engine (`state = fold(ledger)`)

The primary state channel in Haxe-Lisp is the **Fold Engine**. 

$$\text{State} = \text{fold}(\text{Ledger})$$

All state transformations occur by appending immutable event maps to a ledger sequence. `(fold ledger)` iterates through events, accumulating key-value pairs into a clean state map. This guarantees:
1. **Deterministic Replayability**: Any state can be reconstructed anywhere by replaying its ledger.
2. **Zero In-Place Mutation**: State is a pure projection of events.

---

## 6. Path-Qualified Gate Validation (`src/lisp/Gates.hx`)

Every proposed AST or data payload must pass a gate before acceptance:

```clojure
;; Success Gate Result
{:ok true}

;; Refusal Gate Result
{:ok false
 :errors [{:path "pairs[0].key"
           :msg "Map keys must be keywords or strings"}]}
```

No invalid or unverified AST can mutate the system state.

---

## 7. Multi-Target Compilation Strategy

Haxe-Lisp relies on Haxe's cross-compiler to target three primary production environments:

1. **JS Target (`-js bin/test.js`)**: For Web browsers, Node.js, and V8 runtime engines.
2. **Native HashLink (`-hl bin/main.hl`)**: High-performance bytecode VM for fast local dev iterations.
3. **Native C++ (`-cpp bin/cpp`)**: Zero-overhead compiled native binary for sub-5ms embedded execution.
