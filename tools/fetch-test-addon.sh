#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."
revision=f2e4f8679ebd28e27ef523a4fb7b09e8337bfce9 # gdUnit4 v6.2.3
curl --fail --silent --show-error --location --retry 3 \
  "https://codeload.github.com/MikeSchulze/gdUnit4/tar.gz/${revision}" |
  tar -xz --strip-components=1 "gdUnit4-${revision}/addons/gdUnit4"
