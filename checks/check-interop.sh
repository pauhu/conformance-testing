#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Checks interoperability event records: two distinct parties, a real date, the suite version, and at least one exchange with a result verified by each side. It cannot prove either party ran the suite unchanged.
# interop/ record lines: party_a:, party_b:, date: YYYY-MM-DD, suite_version:, and one or more
#   exchange: <id> a=PASS|FAIL b=PASS|FAIL
. "$(dirname "$0")/lib/common.sh"
d=interop
[ -d "$d" ] || fail "$d is missing"
files=$(record_files "$d")
[ -n "$files" ] || skip "$d holds no event record"
for f in $files; do
  r=$(resolve_in_repo "$f") || fail "$f is not a file inside the repository"
  awk "$AWK_FUNCS"'
  /^[ \t]*#/ { next }
  /^party_a:/ { a = $0; sub(/^party_a:[ \t]*/, "", a); a = trim(a) }
  /^party_b:/ { b = $0; sub(/^party_b:[ \t]*/, "", b); b = trim(b) }
  /^date:/ { dt = $0; sub(/^date:[ \t]*/, "", dt); dt = trim(dt) }
  /^suite_version:/ { sv = $0; sub(/^suite_version:[ \t]*/, "", sv); sv = trim(sv) }
  /^exchange:/ {
    if ($0 !~ /^exchange:[ \t]*[^ \t]+[ \t]+a=(PASS|FAIL)[ \t]+b=(PASS|FAIL)[ \t\r]*$/) { printf "FAIL: %s line %d is not: exchange: <id> a=PASS|FAIL b=PASS|FAIL\n", FILENAME, NR; bad = 1; exit 1 }
    ex++
  }
  END {
    if (bad) exit 1
    if (!nb(a) || !nb(b)) { printf "FAIL: %s needs party_a and party_b\n", FILENAME; bad = 1; exit 1 }
    if (a == b) { printf "FAIL: %s names the same party twice\n", FILENAME; bad = 1; exit 1 }
    if (!isdate(dt)) { printf "FAIL: %s has no valid date\n", FILENAME; bad = 1; exit 1 }
    if (!nb(sv)) { printf "FAIL: %s has no suite_version\n", FILENAME; bad = 1; exit 1 }
    if (!ex) { printf "FAIL: %s records no cross-party exchange\n", FILENAME; bad = 1; exit 1 }
  }' "$r" || exit 1
done
pass "$d (records well formed; exchanges themselves not verified)"
