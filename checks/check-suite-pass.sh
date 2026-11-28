#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Proves each run record names its versions and commit. Does not prove the suite passed or that it certifies the implementation.
cd "$(dirname "$0")/.." || exit 1
d=runs
for p in 'versions:' 'commit:'; do
[ -d "$d" ] || { echo "FAIL: $d is missing"; exit 1; }
  find "$d" -type f ! -name .gitkeep | while IFS= read -r f; do
    grep -qE "$p" "$f" || { echo "FAIL: $f does not match $p"; exit 1; }
  done || exit 1
done
echo "PASS: $d"
