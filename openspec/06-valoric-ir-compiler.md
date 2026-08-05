# OpenSpec 06: Valoric Closed Lexicon AST Compiler Target

> **Module**: `src/lisp/Sexpr.hx`, `src/lisp/Eval.hx`  
> **Status**: Approved for Implementation  

---

## 1. Goal
Map S-expression layout definitions directly into Valoric AST `NodeKind` trees using Valoric's closed ~100-word lexicon.

---

## 2. Specification

S-Expressions map directly into Valoric component trees:

```clojure
(def hero-section
  {:kind :node
   :type :frame
   :style {:width :fill :height 400 :padding 24}
   :children [
     {:kind :node :type :text :value "Welcome to Valoric"}
     {:kind :node :type :rect :style {:bg "#000000" :radius 8}}
   ]})
```

---

## 3. Verification Test Contract

```haxe
(gate hero-section) ;; => {:ok true}
```
