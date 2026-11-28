#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Checks run records: spec_version, suite_version, implementation_version, commit (7 to 40 lowercase hex), a real date and result lines; a failing mandatory clause needs a defect row with an owner. It does not run the suite and is not a conformance claim.
# Every mandatory clause in clauses.tsv needs a result row in each run record, or an exclusion row in gaps.tsv (type column "exclusion" plus identifier, approver and reason all filled); otherwise the check fails. Rows of type "gap" (ordinary unresolved coverage gaps) never exempt a mandatory clause. The approver field is checked only to be filled in; the script does not check that the approver had authority.
# runs/ record lines: spec_version:, suite_version:, implementation_version:, commit:, date: YYYY-MM-DD, and one or more
#   result: <clause identifier> PASS|FAIL
. "$(dirname "$0")/lib/common.sh"
d=runs
[ -d "$d" ] || fail "$d is missing"
[ -f clauses.tsv ] || fail "clauses.tsv is missing"
[ -f defects.tsv ] || fail "defects.tsv is missing"
files=$(record_files "$d")
if [ -z "$files" ]; then
  [ "$(count_records tests)" -eq 0 ] || fail "tests exist but $d holds no run record"
  skip "$d holds no run record and tests/ holds no test"
fi
mand=$(mktemp) || exit 1
trap 'rm -f "$mand" "$mand.def" "$mand.gap"' EXIT
awk -F'\t' '/^#/ || /^[ \t\r]*$/ { next } !h { h = 1; for (i = 1; i <= NF; i++) { x = $i; gsub(/[ \t\r]/, "", x); c[x] = i } next } { id = $(c["identifier"]); lv = $(c["level"]); gsub(/^[ \t]+|[ \t\r]+$/, "", id); gsub(/^[ \t]+|[ \t\r]+$/, "", lv); print id "\t" lv }' clauses.tsv > "$mand"
awk -F'\t' '/^#/ || /^[ \t\r]*$/ { next } !h { h = 1; for (i = 1; i <= NF; i++) { x = $i; gsub(/[ \t\r]/, "", x); c[x] = i } if (!("identifier" in c) || !("owner" in c)) { print "FAIL: defects.tsv needs identifier and owner columns" > "/dev/stderr"; bad = 1; exit 1 } next } { id = $(c["identifier"]); gsub(/^[ \t]+|[ \t\r]+$/, "", id); if ($(c["owner"]) ~ /[^ \t\r]/) print id }' defects.tsv > "$mand.def" || exit 1
[ -f gaps.tsv ] || fail "gaps.tsv is missing"
awk -F'\t' '/^#/ || /^[ \t\r]*$/ { next } !h { h = 1; for (i = 1; i <= NF; i++) { x = $i; gsub(/[ \t\r]/, "", x); c[x] = i } if (!("type" in c) || !("identifier" in c) || !("approver" in c) || !("reason" in c)) { print "FAIL: gaps.tsv needs type, identifier, approver and reason columns" > "/dev/stderr"; exit 1 } next } { id = $(c["identifier"]); ty = $(c["type"]); gsub(/^[ \t]+|[ \t\r]+$/, "", id); gsub(/^[ \t]+|[ \t\r]+$/, "", ty); if (ty == "exclusion" && $(c["approver"]) ~ /[^ \t\r]/ && $(c["reason"]) ~ /[^ \t\r]/) print id }' gaps.tsv > "$mand.gap" || exit 1
for f in $files; do
  r=$(resolve_in_repo "$f") || fail "$f is not a file inside the repository"
  for k in spec_version suite_version implementation_version; do
    grep -Eq "^$k:[[:space:]]*[^[:space:]]" "$r" || fail "$f has no $k value"
  done
  grep -Eq '^commit:[[:space:]]*[0-9a-f]{7,40}[[:space:]]*$' "$r" || fail "$f has no commit (7 to 40 lowercase hex)"
  dt=$(sed -n 's/^date:[[:space:]]*\([^[:space:]]*\)[[:space:]]*$/\1/p' "$r" | sed -n 1p)
  is_date "$dt" || fail "$f has no valid date"
  awk -F'\t' '
  FILENAME == ARGV[1] { lv[$1] = $2; next }
  FILENAME == ARGV[2] { own[$1] = 1; next }
  FILENAME == ARGV[3] { gap[$1] = 1; next }
  /^result:/ {
    if ($0 !~ /^result:[ \t]*[^ \t]+[ \t]+(PASS|FAIL)[ \t\r]*$/) { printf "FAIL: %s line %d is not: result: <clause> PASS|FAIL\n", FILENAME, FNR; bad = 1; exit 1 }
    split($0, p, /[ \t]+/); id = p[2]; res = p[3]; sub(/\r$/, "", res); n++; seen[id] = 1
    if (!(id in lv)) { printf "FAIL: %s names clause %s, which is not in clauses.tsv\n", FILENAME, id; bad = 1; exit 1 }
    if (res == "FAIL" && lv[id] == "mandatory" && !(id in own)) { printf "FAIL: %s: failing mandatory clause %s has no defect row with an owner\n", FILENAME, id; bad = 1; exit 1 }
  }
  END { if (bad) exit 1; if (!n) { printf "FAIL: %s has no result line\n", FILENAME; bad = 1; exit 1 }
    for (id in lv) if (lv[id] == "mandatory" && !(id in seen) && !(id in gap)) { printf "FAIL: %s has no result for mandatory clause %s and gaps.tsv has no exclusion row (type exclusion, approver, reason)\n", FILENAME, id; bad = 1; exit 1 } }' "$mand" "$mand.def" "$mand.gap" "$r" || exit 1
done
pass "$d (run records well formed; the suite was not run)"
