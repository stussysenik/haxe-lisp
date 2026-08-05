# OpenSpec 01: S-Expression Parser & Reader Grammar

> **Module**: `src/lisp/Parser.hx`  
> **Status**: Approved for Implementation  

---

## 1. Goal
Implement a robust, zero-dependency S-expression lexer and reader in Haxe that converts Lisp source strings into structured `Sexpr` enum trees.

---

## 2. Requirements

1. **Atoms**:
   - `nil` → `LNil`
   - `true` / `false` → `LBool(b)`
   - Integers (e.g. `42`, `-10`) → `LInt(i)`
   - Floats (e.g. `3.14`, `-0.5`) → `LFloat(f)`
   - Strings with escape sequences `\n`, `\t`, `\"` → `LString(s)`
   - Keywords starting with `:` (e.g. `:name`, `:kind`) → `LKeyword(s)`
   - Symbols (e.g. `def`, `+`, `my-var`) → `LSymbol(s)`

2. **Collections**:
   - Parenthesized lists `(a b c)` → `LList([a, b, c])`
   - Bracketed vectors `[a b c]` → `LVector([a, b, c])`
   - Curly-brace maps `{:a 1 :b 2}` → `LMap([{key: :a, val: 1}, {key: :b, val: 2}])`

3. **Reader Macros**:
   - `'form` → `(quote form)`
   - `` `form `` → `(syntax-quote form)`
   - `~form` → `(unquote form)`

4. **Comments & Whitespace**:
   - Ignore spaces, tabs, newlines, commas `,`.
   - Skip single-line comments starting with `;` until `\n`.

---

## 3. Verification Test Contract

```haxe
assert(SexprUtils.toString(Parser.parseOne("(+ 1 2)")) == "(+ 1 2)");
assert(SexprUtils.toString(Parser.parseOne("[:a :b]")) == "[:a :b]");
assert(SexprUtils.toString(Parser.parseOne("{:k 1}")) == "{:k 1}");
assert(SexprUtils.toString(Parser.parseOne("'(1 2)")) == "(quote (1 2))");
```
