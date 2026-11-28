#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Proves each interoperability record names its parties and a two-sided verification. Does not prove either party ran the suite unchanged.
cd "$(dirname "$0")/.." || exit 1
d=interop
for p in 'parties:' 'verified on both sides'; do
[ -d "$d" ] || { echo "FAIL: $d is missing"; exit 1; }
  find "$d" -type f ! -name .gitkeep | while IFS= read -r f; do
    grep -qE "$p" "$f" || { echo "FAIL: $f does not match $p"; exit 1; }
  done || exit 1
done
echo "PASS: $d"
