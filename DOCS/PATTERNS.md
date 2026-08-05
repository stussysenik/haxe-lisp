# Patterns — The 7 Core Design Patterns of Haxe-Lisp

Every feature in Haxe-Lisp conforms to one of these seven canonical patterns. If a proposed feature cannot fit into these patterns, the feature is rejected.

---

## 1. The Fold (`state = fold(ledger)`)
All state in the system is derived from a single pure function over an append-only event ledger:
```clojure
(fold [{:event :create :id 1} {:event :update :id 1 :name "Hero"}])
;; => {:id 1 :name "Hero"}
```
- **Law**: Never mutate state in place. Never read clock/DOM inside `fold`. Same ledger input always yields identical state output.

---

## 2. The Gate (`data -> {:ok true} | {:ok false :errors [...]}`)
All input, AST proposals, and configuration payloads pass through path-qualified validation gates:
```clojure
(gate {:type :node :kind :rect})
;; => {:ok true}
```
- **Law**: Errors must include exact vector paths (`[:node :kind]`).

---

## 3. The Event Table
Commands resolve through a centralized lookup table mapping keyword actions to pure handler functions:
```
input-event → named command → typed op → gate → append → fold
```
- **Law**: No ad-hoc event listeners outside the command table.

---

## 4. The Projection (`doc + state → projection → view-data`)
Views, UI trees, and code emissions are pure projections of state.
```clojure
(project state :html)
```
- **Law**: Projections read state; they never mutate state.

---

## 5. The Registry (`capability = closed-kind-set × registry-entries`)
Extension organs (emit targets, operators, widgets) are declared as rows in closed registries rather than global conditional branches.

---

## 6. The First-Class Refusal (`{:ok false :errors [...]}`)
Refusals are first-class data structures returned by gates. They instruct the caller (human or machine) how to repair the payload without crashing the runtime.

---

## 7. The Parity Gate (`interp == js == cpp`)
Evaluations across Haxe interpreter mode, JavaScript V8 mode, and Native C++ target produce bit-identical data hashes for identical inputs.
