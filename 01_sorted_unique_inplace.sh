#!/usr/bin/env bash
# 01_sorted_unique_inplace.sh
# Ideia (in-place): como está ordenado, duplicados ficam adjacentes.
# Usamos 2 índices:
# - write: posição onde gravar o próximo valor único
# - read : posição que percorre o array
# Sem criar array auxiliar (sem espaço extra relevante).

set -euo pipefail

arr=(1 1 2 2 2 3 4 4 5)

if ((${#arr[@]} == 0)); then
  echo "Array vazio"
  exit 0
fi

write=0
for ((read=1; read<${#arr[@]}; read++)); do
  if [[ "${arr[$read]}" != "${arr[$write]}" ]]; then
    ((write++))
    arr[$write]="${arr[$read]}"
  fi
done

new_len=$((write+1))
echo "Tamanho lógico: $new_len"
echo -n "Únicos: "
for ((i=0; i<new_len; i++)); do
  printf "%s " "${arr[$i]}"
done
echo

