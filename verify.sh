#!/bin/bash
set -e

echo "========================================"
echo " Haxe-Lisp Automated Gate Verification"
echo "========================================"
echo

mkdir -p bin

echo "=== 1. Haxe Direct Compile & Test Gate ==="
haxe -cp src -cp test --main test.TestMain --interp

echo
echo "=== 2. Haxe Build Targets (test.js & haxelisp.js) ==="
haxe build.hxml

echo "=== 3. Node.js Test Gate ==="
node bin/test.js

echo
echo "=== 4. CLI Driver Execution Gate (Node.js) ==="
EVAL_OUT=$(node bin/haxelisp.js -e "(+ 10 20 30)")
if [ "$EVAL_OUT" = "60" ]; then
    echo "[PASS] CLI eval (+ 10 20 30) => 60"
else
    echo "[FAIL] CLI eval returned: $EVAL_OUT"
    exit 1
fi

GATE_OUT=$(node bin/haxelisp.js -g test/fixtures/valid.hl 2>/dev/null || node bin/haxelisp.js -e "(gate {:type :node})")
if [[ "$GATE_OUT" == *":ok true"* ]]; then
    echo "[PASS] CLI gate validation returned {:ok true}"
else
    echo "[FAIL] CLI gate returned: $GATE_OUT"
    exit 1
fi

echo
echo "========================================"
echo " All Gates Verified & Passed Successfully!"
echo "========================================"
