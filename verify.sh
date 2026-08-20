#!/bin/bash
set -e

echo "========================================"
echo " Haxe-Lisp Automated Gate Verification"
echo "========================================"
echo

mkdir -p bin

echo "=== 1. Haxe Direct Compile & Test Gate (interp) ==="
haxe -cp src -cp test --main test.TestMain --interp

echo
echo "=== 2. Haxe Multi-Target Build (JS, HashLink, C++) ==="
haxe build.hxml
echo "[PASS] bin/test.js, bin/haxelisp.js, bin/haxelisp.hl, bin/cpp/Main built"

echo
echo "=== 3. Node.js Test Gate ==="
node bin/test.js

echo
echo "=== 4. CLI Eval Gate (Node.js) ==="
EVAL_OUT=$(node bin/haxelisp.js -e "(+ 10 20 30)")
if [ "$EVAL_OUT" = "60" ]; then
    echo "[PASS] CLI eval (+ 10 20 30) => 60"
else
    echo "[FAIL] CLI eval returned: $EVAL_OUT"
    exit 1
fi

echo
echo "=== 5. CLI Gate Validation (valid fixture) ==="
GATE_OK=$(node bin/haxelisp.js -g test/fixtures/valid.hl)
if [ "$GATE_OK" = "{:ok true}" ]; then
    echo "[PASS] valid.hl => {:ok true}"
else
    echo "[FAIL] valid.hl gate returned: $GATE_OK"
    exit 1
fi

echo
echo "=== 6. CLI Gate Validation (invalid fixture) ==="
GATE_BAD=$(node bin/haxelisp.js -g test/fixtures/invalid.hl)
case "$GATE_BAD" in
    *":ok false"*"Unknown Valoric NodeKind type"*) echo "[PASS] invalid.hl rejected with path error" ;;
    *) echo "[FAIL] invalid.hl gate returned: $GATE_BAD"; exit 1 ;;
esac

echo
echo "=== 7. CLI Error Handling (unbound symbol) ==="
UNBOUND=$(node bin/haxelisp.js -e "undefined_sym" 2>&1 || true)
case "$UNBOUND" in
    *"Unbound symbol"*) echo "[PASS] unbound symbol reported as error" ;;
    *) echo "[FAIL] unbound symbol returned: $UNBOUND"; exit 1 ;;
esac

echo
echo "=== 8. CLI REPL Gate (Node.js, piped stdin) ==="
REPL_OUT=$(printf '(def x 21)\n(* x 2)\n(exit)\n' | node bin/haxelisp.js --repl)
case "$REPL_OUT" in
    *"42"*) echo "[PASS] REPL evaluated (* x 2) => 42" ;;
    *) echo "[FAIL] REPL output: $REPL_OUT"; exit 1 ;;
esac

echo
echo "=== 9. Native C++ Binary Gate ==="
CPP_OUT=$(bin/cpp/Main -e "(+ 1 2 3)")
if [ "$CPP_OUT" = "6" ]; then
    echo "[PASS] C++ binary eval (+ 1 2 3) => 6"
else
    echo "[FAIL] C++ binary returned: $CPP_OUT"
    exit 1
fi

echo
echo "=== 10. HashLink VM Gate ==="
if command -v hl >/dev/null 2>&1; then
    HL_OUT=$(hl bin/haxelisp.hl -e "(+ 1 2)")
    if [ "$HL_OUT" = "3" ]; then
        echo "[PASS] HashLink VM eval (+ 1 2) => 3"
    else
        echo "[FAIL] HashLink VM returned: $HL_OUT"
        exit 1
    fi
else
    echo "[SKIP] HashLink VM (hl) not installed — bytecode built, runtime skipped"
fi

echo
echo "========================================"
echo " All Gates Verified & Passed Successfully!"
echo "========================================"
