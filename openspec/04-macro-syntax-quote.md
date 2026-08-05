# OpenSpec 04: Macro Expansion & Syntax-Quote Engine

> **Module**: `src/lisp/Eval.hx`  
> **Status**: Approved for Implementation  

---

## 1. Goal
Provide code-as-data metaprogramming and macro template expansion using `syntax-quote` (`` ` ``) and `unquote` (`~`).

---

## 2. Specification

1. **`quote` (`'expr`)**:
   - Suppresses evaluation, returning literal S-expression syntax tree.

2. **`syntax-quote` (`` `expr ``)**:
   - Recursively quotes forms, but evaluates any nested `(unquote x)` or `~x` forms in the current environment scope before assembling the final tree.

---

## 3. Verification Test Contract

```haxe
(let [name "Valoric"] `{:app ~name :version 1})
;; => {:app "Valoric" :version 1}
```
