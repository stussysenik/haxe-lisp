# OpenSpec 03: Evaluator & Special Forms

> **Module**: `src/lisp/Eval.hx`, `src/lisp/Env.hx`  
> **Status**: Approved for Implementation  

---

## 1. Goal
Build the environment lexical scoping system and special form evaluation engine.

---

## 2. Special Forms Specification

1. **`def`**:
   - `(def name expr)`
   - Evaluates `expr` and binds result to `name` in top-level `Env`. Returns the evaluated value.

2. **`let`**:
   - `(let [var1 val1 var2 val2 ...] body1 body2 ...)`
   - Creates a new child `Env`. Sequentially evaluates bindings, making `var1` available to subsequent bindings. Evaluates body forms and returns the last result.

3. **`if`**:
   - `(if test then-branch else-branch)`
   - Evaluates `test`. If true (neither `false` nor `nil`), evaluates `then-branch`. Otherwise evaluates `else-branch`.

4. **Arithmetic Operators**:
   - `(+)`, `(-)`, `(*)`, `(/)`, `(=)`
   - Performs binary/variadic numeric and equality operations.

---

## 3. Verification Test Contract

```haxe
(def x 10)
(let [a 5 b (+ x a)] (* a b)) ;; => 75
(if (= 1 1) :yes :no) ;; => :yes
```
