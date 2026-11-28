#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Checks that every test names exactly one clause that exists in clauses.tsv, and that every mandatory clause has a test (exact identifier match) or a gap row with owner and reason. A gap is documented, not covered. Does not prove a test is sufficient.
# tests/ line format: "test: TEST-<id>-<n>" then exactly one "clause: <identifier>" before the next test.
. "$(dirname "$0")/lib/common.sh"
f=clauses.tsv
g=gaps.tsv
[ -f "$f" ] || fail "$f is missing"
[ -f "$g" ] || fail "$g is missing"
[ -d tests ] || fail "tests is missing"
if [ "$(data_rows "$f")" -eq 0 ]; then
  [ "$(count_records tests)" -eq 0 ] || fail "tests/ holds files but $f has no clause"
  skip "$f has no clause rows"
fi
cl=$(mktemp) || exit 1
cov=$(mktemp) || exit 1
trap 'rm -f "$cl" "$cov"' EXIT
awk -F'\t' '
/^#/ || /^[ \t\r]*$/ { next }
!h { h = 1; for (i = 1; i <= NF; i++) { x = $i; gsub(/[ \t\r]/, "", x); c[x] = i } next }
{ id = $(c["identifier"]); lv = $(c["level"]); gsub(/^[ \t]+|[ \t\r]+$/, "", id); gsub(/^[ \t]+|[ \t\r]+$/, "", lv); print id "\t" lv }' "$f" > "$cl"
for t in $(record_files tests); do
  r=$(resolve_in_repo "$t") || fail "$t is not a file inside the repository"
  awk -v F="$t" '
  function close_test() { if (intest && cnt != 1) { printf "FAIL: %s: test %s names %d clauses (exactly one required)\n", F, tid, cnt > "/dev/stderr"; bad = 1 } }
  /^[ \t]*#/ { next }
  /^test:[ \t]*[^ \t]/ { close_test(); if (bad) exit 1; intest = 1; cnt = 0; tid = $0; sub(/^test:[ \t]*/, "", tid); sub(/[ \t\r]+$/, "", tid); nt++; next }
  /^clause:[ \t]*[^ \t]/ { v = $0; sub(/^clause:[ \t]*/, "", v); sub(/[ \t\r]+$/, "", v); if (!intest) { printf "FAIL: %s: clause line before any test\n", F > "/dev/stderr"; bad = 1; exit 1 } cnt++; print v; next }
  END { if (!bad) close_test(); if (bad) exit 1; if (!nt) { printf "FAIL: %s names no test\n", F > "/dev/stderr"; exit 1 } }' "$r" >> "$cov" || exit 1
done
awk -F'\t' '
FILENAME == ARGV[1] { known[$1] = 1; next }
{ if (!($1 in known)) { printf "FAIL: a test names clause %s, which is not in clauses.tsv\n", $1; exit 1 } }' "$cl" "$cov" || exit 1
awk -F'\t' '
FNR == 1 && !g { g = 1 }
/^#/ || /^[ \t\r]*$/ { next }
{ if (!hh) { hh = 1; for (i = 1; i <= NF; i++) { x = $i; gsub(/[ \t\r]/, "", x); c[x] = i } if (!("identifier" in c) || !("owner" in c) || !("reason" in c)) { print "FAIL: gaps.tsv needs identifier, owner and reason columns" > "/dev/stderr"; exit 1 } next }
  id = $(c["identifier"]); o = $(c["owner"]); rs = $(c["reason"]); gsub(/^[ \t]+|[ \t\r]+$/, "", id)
  if (id == "" || o !~ /[^ \t\r]/ || rs !~ /[^ \t\r]/) { printf "FAIL: gaps.tsv line %d needs identifier, owner and reason\n", NR > "/dev/stderr"; exit 1 }
  print id }' "$g" > "$cl.gap" || { rm -f "$cl.gap"; exit 1; }
trap 'rm -f "$cl" "$cov" "$cl.gap"' EXIT
awk -F'\t' '
FILENAME == ARGV[1] { known[$1] = $2; next }
FILENAME == ARGV[2] { tested[$1] = 1; next }
{ if (!($1 in known)) { printf "FAIL: gaps.tsv names clause %s, which is not in clauses.tsv\n", $1; exit 1 } gap[$1] = 1 }
END { for (id in known) if (known[id] == "mandatory" && !(id in tested) && !(id in gap)) { printf "FAIL: mandatory clause %s has no test and no gap\n", id; bad = 1 } exit bad }' "$cl" "$cov" "$cl.gap" || exit 1
pass "$f (mandatory clauses have a test or a recorded gap; a gap is not coverage)"
