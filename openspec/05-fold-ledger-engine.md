# OpenSpec 05: Pure Ledger Fold Engine

> **Module**: `src/lisp/Eval.hx`  
> **Status**: Approved for Implementation  

---

## 1. Goal
Implement the core pure state fold law:

$$\text{state} = \text{fold}(\text{ledger})$$

---

## 2. Specification

- **Signature**: `(fold ledger-vector)`
- **Behavior**: Iterates over a sequence of event maps in `ledger-vector`. Each event map's key-value pairs are merged sequentially into an immutable state map result.
- **Invariants**:
  - Pure computation: zero side effects, no IO, no DOM reads.
  - Deterministic replay: same vector of event maps yields identical state map hash.

---

## 3. Verification Test Contract

```haxe
(fold [{:user "alice" :role :admin} {:role :editor}])
;; => {:user "alice" :role :editor}
```
