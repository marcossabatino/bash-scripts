#!/usr/bin/env bash
# 06_main.sh
# Carrega um arquivo com funções e usa no fluxo principal.

set -euo pipefail

# Descobre o diretório do script para importar lib.sh com caminho estável
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
source "${script_dir}/lib.sh"

log "INFO" "Checando comandos..."

if has_cmd kubectl; then
  log "OK" "kubectl instalado"
else
  log "WARN" "kubectl não encontrado (ok se o teste não exigir)"
fi

log "INFO" "Fim"
