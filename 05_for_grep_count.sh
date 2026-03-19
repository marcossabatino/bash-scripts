#!/bin/bash -x
# 05_for_grep_count.sh
# Para cada arquivo, conta quantas linhas têm o padrão.
# Bom para mini diagnósticos rápidos em logs.

set -euo pipefail

pattern="${1:-ERROR}"
shift || true

files=("$@")
if ((${#files[@]} == 0)); then
  # fallback: todos os *.log do diretório atual
  shopt -s nullglob
  files=(./*.log)
  shopt -u nullglob
fi

if ((${#files[@]} == 0)); then
  echo "Nenhum arquivo .log para analisar."
  exit 0
fi

for f in "${files[@]}"; do
  [[ -f "$f" ]] || continue
  # grep -c retorna exit 1 se não achar; por isso o "|| true"
  count=$(grep -c -- "$pattern" "$f" || true)
  printf "%s -> %d ocorrências de '%s'\n" "$f" "$count" "$pattern"
done
