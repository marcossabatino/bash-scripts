#!/usr/bin/env bash
# 02_create_100_dirs.sh
# Cria 100 diretórios com padding (001..100).
# mkdir -p não falha se já existir.

set -euo pipefail

base="./labs"
mkdir -p "$base"

for i in $(seq 1 100); do
  mkdir -p "${base}/dir_$(printf "%03d" "$i")"
  #rmdir -v --ignore-fail-on-non-empty "${base}/dir_$(printf "%03d" "$i")"
done

echo "OK: 100 dirs criados em $base"
