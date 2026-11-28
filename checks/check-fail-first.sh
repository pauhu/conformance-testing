#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Checks the records, not the tests: every file in wrong-impls/ names a failure type, the test it must break and the recorded result FAIL, and every test in tests/ is named by one. Does NOT run anything, so it cannot prove a test fails against its wrong implementation.
# wrong-impls/ record lines: "failure_type: <text>", "test: <TEST id>", "result: FAIL"
. "$(dirname "$0")/lib/common.sh"
d=wrong-impls
[ -d "$d" ] || fail "$d is missing"
[ -d tests ] || fail "tests is missing"
wi=$(record_files "$d")
tests=$(mktemp) || exit 1
named=$(mktemp) || exit 1
trap 'rm -f "$tests" "$named"' EXIT
for t in $(record_files tests); do
  r=$(resolve_in_repo "$t") || fail "$t is not a file inside the repository"
  awk '/^[ \t]*#/ { next } /^test:[ \t]*[^ \t]/ { v = $0; sub(/^test:[ \t]*/, "", v); sub(/[ \t\r]+$/, "", v); print v }' "$r" >> "$tests"
done
if [ -z "$wi" ]; then
  [ ! -s "$tests" ] || fail "tests exist but $d holds no planted wrong implementation"
  skip "$d holds no record and tests/ holds no test"
fi
for f in $wi; do
  r=$(resolve_in_repo "$f") || fail "$f is not a file inside the repository"
  grep -Eq '^failure_type:[[:space:]]*[^[:space:]]' "$r" || fail "$f has no failure_type value"
  grep -Eq '^result:[[:space:]]*FAIL[[:space:]]*$' "$r" || fail "$f records no failing run (result: FAIL)"
  v=$(sed -n 's/^test:[[:space:]]*\([^[:space:]].*[^[:space:]]\)[[:space:]]*$/\1/p; s/^test:[[:space:]]*\([^[:space:]]\)$/\1/p' "$r")
  [ -n "$v" ] || fail "$f names no test"
  printf '%s\n' "$v" | while IFS= read -r x; do grep -qxF -- "$x" "$tests" || { echo "FAIL: $f names test $x, which is not in tests/"; exit 1; }; done || exit 1
  printf '%s\n' "$v" >> "$named"
done
while IFS= read -r x; do
  grep -qxF -- "$x" "$named" || fail "test $x has no planted wrong implementation record"
done < "$tests"
pass "$d (records present for every test; execution not verified)"
