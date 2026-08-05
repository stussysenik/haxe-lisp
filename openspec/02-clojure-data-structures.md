# OpenSpec 02: Clojure Data Structure Semantics

> **Module**: `src/lisp/Sexpr.hx`, `src/lisp/Eval.hx`  
> **Status**: Approved for Implementation  

---

## 1. Goal
Provide persistent, immutable collection manipulation functions in Haxe-Lisp matching Clojure's core collection API.

---

## 2. Functions & API

### 2.1 `(first coll)`
Returns the first element of a List or Vector. Returns `nil` if empty or non-sequence.

### 2.2 `(rest coll)`
Returns a new List or Vector containing all elements except the first.

### 2.3 `(conj coll item)`
Appends `item` to a Vector or prepends `item` to a List. Always returns a new collection without modifying the input collection.

### 2.4 `(get map key)`
Looks up `key` in `LMap`. Returns value if found, or `nil` if missing.

### 2.5 `(assoc map key val)`
Returns a new `LMap` with `key` set to `val`. Replaces key if already present.

### 2.6 `(count coll)`
Returns the integer count of items in a collection.

---

## 3. Verification Test Contract

```haxe
(first [10 20 30]) ;; => 10
(rest (quote (10 20 30))) ;; => (20 30)
(conj [1 2] 3) ;; => [1 2 3]
(assoc {:x 1} :y 2) ;; => {:x 1 :y 2}
```
