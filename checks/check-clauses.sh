#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Proves which clauses were read as requirements, each with a classification reason and a specification version. Does not prove the reading was right.
cd "$(dirname "$0")/.." || exit 1
f=clauses.tsv
[ -f "$f" ] || { echo "FAIL: $f is missing"; exit 1; }
awk -F'\t' -v cols="identifier level classification_reason specification_version" '
/^#/ || /^[[:space:]]*$/ { next }
!h {
  h = 1; n = split(cols, w, " ")
  for (i = 1; i <= NF; i++) c[$i] = i
  for (k = 1; k <= n; k++) if (!(w[k] in c)) { printf "FAIL: %s has no %s column\n", FILENAME, w[k]; exit 1 }
  next
}
{
  for (k = 1; k <= n; k++) if ($(c[w[k]]) ~ /^[[:space:]]*$/) { printf "FAIL: %s line %d has a blank %s\n", FILENAME, NR, w[k]; exit 1 }
}' "$f" || exit 1
echo "PASS: $f"
