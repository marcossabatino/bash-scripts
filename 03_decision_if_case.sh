#!/usr/bin/env bash
# 03_decision_if_case.sh
# Mostra:
# - if / elif / else para decisões
# - case para opções múltiplas (geralmente mais limpo)

set -euo pipefail

env="${1:-}"

if [[ -z "$env" ]]; then
  echo "Uso: $0 <dev|staging|prod>"
  exit 2
elif [[ "$env" == "prod" ]]; then
  echo "PROD: execute com cautela!"
elif [[ "$env" == "staging" ]]; then
  echo "STAGING: validação intermediária"
else
  echo "DEV: execução rápida"
fi

case "$env" in
  dev)     echo "case: dev ok" ;;
  staging) echo "case: staging ok" ;;
  prod)    echo "case: prod ok" ;;
  *)       echo "case: opção desconhecida" ;;
esac
