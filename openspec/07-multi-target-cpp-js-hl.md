# OpenSpec 07: Multi-Target Build Matrix (C++, HashLink, JS)

> **Module**: `build.hxml`, `verify.sh`  
> **Status**: Approved for Implementation  

---

## 1. Goal
Configure Haxe compilation targets for production release and automated CI/CD gate checks.

---

## 2. Specification

- **JS Target**: `haxe -cp src -cp test -main test.TestMain -js bin/test.js`
- **HashLink Bytecode**: `haxe -cp src -cp test -main test.TestMain -hl bin/test.hl`
- **Native C++**: `haxe -cp src -cp test -main test.TestMain -cpp bin/cpp`

---

## 3. Verification Test Contract

Executing `./verify.sh` runs all target builds and asserts zero compilation or execution errors.
