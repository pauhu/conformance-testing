#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Checks clauses.tsv: required columns, no blank field, unique identifiers, level and keyword from the allowed sets. Does not prove the reading of any clause was right.
. "$(dirname "$0")/lib/common.sh"
f=clauses.tsv
[ -f "$f" ] || fail "$f is missing"
[ "$(data_rows "$f")" -gt 0 ] || skip "$f has no clause rows"
awk -F'\t' "$AWK_FUNCS"'
BEGIN { cols = "identifier level classification_reason specification_version" }
/^#/ || /^[ \t\r]*$/ { next }
!h {
  h = 1; n = split(cols, w, " ")
  for (i = 1; i <= NF; i++) c[trim($i)] = i
  for (k = 1; k <= n; k++) if (!(w[k] in c)) { printf "FAIL: %s has no %s column\n", FILENAME, w[k]; exit 1 }
  kw = ("keyword" in c) ? c["keyword"] : 0
  next
}
{
  for (k = 1; k <= n; k++) if (!nb($(c[w[k]]))) { printf "FAIL: %s line %d has a blank %s\n", FILENAME, NR, w[k]; exit 1 }
  id = trim($(c["identifier"])); lv = trim($(c["level"]))
  if (id in seen) { printf "FAIL: %s line %d repeats identifier %s\n", FILENAME, NR, id; exit 1 }
  seen[id] = 1
  if (lv !~ /^(mandatory|recommended|optional|informative)$/) { printf "FAIL: %s line %d has level %s (mandatory, recommended, optional or informative)\n", FILENAME, NR, lv; exit 1 }
  if (kw && nb($kw) && trim($kw) !~ /^(MUST|MUST NOT|SHOULD|SHOULD NOT|MAY)$/) { printf "FAIL: %s line %d has keyword %s\n", FILENAME, NR, trim($kw); exit 1 }
}' "$f" || exit 1
pass "$f"
