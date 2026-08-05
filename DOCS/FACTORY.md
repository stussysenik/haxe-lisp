# Factory Operating Manual (FACTORY.md)

This document is the operating manual for building, testing, and expanding **Haxe-Lisp** as a solo human programmer (offline or online).

---

## 1. Operating Rules

1. **Self-Contained Specs**: Everything needed to implement a feature lives in `DOCS/` and `openspec/`.
2. **Zero Ambient Knowledge Required**: You do not need to memorize API nuances. Read the relevant `openspec/XX-*.md` file before touching code.
3. **The 100% Verification Rule**: After making any edit, execute `./verify.sh`. If it fails, fix the code before committing.

---

## 2. The Development Loop

```
Read OpenSpec → Write Tests in test/ → Implement Code in src/ → Run ./verify.sh → Gate Passed
```

1. **Step 1: Read OpenSpec**: Pick a task from `openspec/`. Read its requirements, grammar rules, and expected invariants.
2. **Step 2: Write Failing Test**: Add test cases to `test/TestMain.hx` asserting the desired behavior.
3. **Step 3: Implement Feature**: Modify or create files in `src/lisp/`.
4. **Step 4: Verify**: Execute `./verify.sh` in your terminal.
5. **Step 5: Commit**: Save clean state in `git`.

---

## 3. Verification Gates

Running `./verify.sh` runs three checks automatically:
- **Gate 1**: `haxe --interp` (Instant macro/interpreter test run).
- **Gate 2**: `haxe build.hxml` (JS cross-compilation check).
- **Gate 3**: `node bin/test.js` (V8 environment runtime validation).
