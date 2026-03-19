#!/usr/bin/env bash
# lib.sh
# Biblioteca de funções reutilizáveis (helper).
# Normalmente você dá "source lib.sh" no script principal.

set -euo pipefail

log() {
  # Uso: log "INFO" "mensagem"
  local level="$1"
  local msg="$2"
  printf "[%s] %s\n" "$level" "$msg"
}

has_cmd() {
  # Retorna 0 se comando existe, 1 se não existe.
  command -v "$1" >/dev/null 2>&1
}
