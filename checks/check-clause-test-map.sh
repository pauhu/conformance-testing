#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Proves each mandatory clause is named by a test or listed as a gap. Does not prove the test is sufficient.
cd "$(dirname "$0")/.." || exit 1
f=clauses.tsv
g=gaps.tsv
[ -f "$f" ] || { echo "FAIL: $f is missing"; exit 1; }
[ -f "$g" ] || { echo "FAIL: $g is missing"; exit 1; }
ids=$(awk -F'\t' 'NR > 1 && $3 == "mandatory" && $1 != "" { print $1 }' "$f")
for id in $ids; do
  grep -rqF -- "$id" tests 2>/dev/null && continue
  awk -F'\t' -v id="$id" '$1 == id { found = 1 } END { exit !found }' "$g" && continue
  echo "FAIL: mandatory clause $id has no test and no gap"; exit 1
done
echo "PASS: $f"
