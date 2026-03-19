#!/usr/bin/env bash
# bash_template.sh
# Template “pronto pra coding test SRE”:
# - strict mode (segurança)
# - logging
# - parse de argumentos (getopts)
# - validações
# - traps (cleanup + debug de erro)
# - helpers (require_cmd, die, retry com backoff)
# - main() organizado

set -euo pipefail
IFS=$'\n\t'

# ----------------------------
# Config / Defaults
# ----------------------------
SCRIPT_NAME="$(basename "${BASH_SOURCE[0]}")"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

LOG_LEVEL="${LOG_LEVEL:-INFO}"   # DEBUG|INFO|WARN|ERROR
DRY_RUN=false
VERBOSE=false

# Exemplo de defaults para parâmetros
TARGET_URL="https://example.com"
RETRIES=5

# Arquivo temporário (exemplo)
TMP_FILE="$(mktemp -t "${SCRIPT_NAME}.XXXXXX")"

# ----------------------------
# Logging
# ----------------------------
_ts() { date +"%Y-%m-%dT%H:%M:%S%z"; }

# Níveis em ordem (para filtrar)
_level_to_num() {
  case "$1" in
    DEBUG) echo 10 ;;
    INFO)  echo 20 ;;
    WARN)  echo 30 ;;
    ERROR) echo 40 ;;
    *)     echo 20 ;;
  esac
}

log() {
  # Uso: log INFO "mensagem"
  local level="$1"; shift
  local msg="$*"
  local cur req
  cur="$(_level_to_num "$level")"
  req="$(_level_to_num "$LOG_LEVEL")"
  (( cur < req )) && return 0
  printf "[%s] %-5s %s\n" "$(_ts)" "$level" "$msg" >&2
}

die() {
  log ERROR "$*"
  exit 1
}

# ----------------------------
# Traps / Cleanup
# ----------------------------
cleanup() {
  # Remova artefatos temporários aqui
  rm -f -- "$TMP_FILE" 2>/dev/null || true
}
on_err() {
  local exit_code=$?
  local line_no="${1:-?}"
  log ERROR "Falhou (exit=$exit_code) na linha $line_no"
  exit "$exit_code"
}

trap cleanup EXIT
trap 'on_err $LINENO' ERR

# ----------------------------
# Helpers
# ----------------------------
usage() {
  cat <<EOF
Uso: $SCRIPT_NAME [opções]

Opções:
  -u <url>     URL alvo (default: $TARGET_URL)
  -r <n>       Número de retries (default: $RETRIES)
  -n           Dry-run (não executa ações destrutivas)
  -v           Verbose (LOG_LEVEL=DEBUG)
  -h           Ajuda

Exemplos:
  $SCRIPT_NAME -u https://example.com -r 3
  LOG_LEVEL=DEBUG $SCRIPT_NAME -n
EOF
}

require_cmd() {
  # Uso: require_cmd curl
  command -v "$1" >/dev/null 2>&1 || die "Comando obrigatório não encontrado: $1"
}

run() {
  # Wrapper para respeitar DRY_RUN
  # Uso: run rm -rf /algo
  if $DRY_RUN; then
    log INFO "[dry-run] $*"
    return 0
  fi
  log DEBUG "Exec: $*"
  "$@"
}

retry() {
  # retry <max> <sleep_inicial> <cmd...>
  # Ex: retry 5 1 curl -fsS https://example.com
  local max="$1"; shift
  local sleep_s="$1"; shift

  local attempt=1
  while (( attempt <= max )); do
    log INFO "Tentativa $attempt/$max: $*"
    if "$@"; then
      return 0
    fi
    log WARN "Falhou. Aguardando ${sleep_s}s antes do retry..."
    sleep "$sleep_s"
    ((attempt++))
    ((sleep_s*=2))  # backoff exponencial
  done
  return 1
}

# Exemplo: criar 100 diretórios (útil em teste)
make_100_dirs() {
  local base="${1:-./labs}"
  run mkdir -p "$base"
  for i in $(seq 1 100); do
    run mkdir -p "${base}/dir_$(printf "%03d" "$i")"
  done
  log INFO "Criados 100 diretórios em: $base"
}

# Exemplo: remover duplicados de array ordenado (in-place “lógico”)
sorted_unique_inplace_demo() {
  local -a arr=(1 1 2 2 2 3 4 4 5)
  log INFO "Array original: ${arr[*]}"

  if ((${#arr[@]} == 0)); then
    log INFO "Array vazio"
    return 0
  fi

  local write=0
  for ((read=1; read<${#arr[@]}; read++)); do
    if [[ "${arr[$read]}" != "${arr[$write]}" ]]; then
      ((write++))
      arr[$write]="${arr[$read]}"
    fi
  done

  local new_len=$((write+1))
  log INFO "Tamanho lógico: $new_len"
  local out=()
  for ((i=0; i<new_len; i++)); do out+=("${arr[$i]}"); done
  log INFO "Únicos: ${out[*]}"
}

# ----------------------------
# Arg parsing (getopts)
# ----------------------------
parse_args() {
  while getopts ":u:r:nvh" opt; do
    case "$opt" in
      u) TARGET_URL="$OPTARG" ;;
      r) RETRIES="$OPTARG" ;;
      n) DRY_RUN=true ;;
      v) VERBOSE=true ;;
      h) usage; exit 0 ;;
      :)
        die "Opção -$OPTARG requer um argumento. Use -h."
        ;;
      \?)
        die "Opção inválida: -$OPTARG. Use -h."
        ;;
    esac
  done

  if $VERBOSE; then
    LOG_LEVEL="DEBUG"
  fi

  # Validações típicas
  [[ "$RETRIES" =~ ^[0-9]+$ ]] || die "Retries (-r) deve ser número inteiro."
}

# ----------------------------
# Main
# ----------------------------
main() {
  parse_args "$@"

  log INFO "Iniciando $SCRIPT_NAME"
  log DEBUG "SCRIPT_DIR=$SCRIPT_DIR"
  log DEBUG "TARGET_URL=$TARGET_URL RETRIES=$RETRIES DRY_RUN=$DRY_RUN LOG_LEVEL=$LOG_LEVEL"
  log DEBUG "TMP_FILE=$TMP_FILE"

  # Dependências do exemplo
  require_cmd curl

  # Exemplo 1: retry com backoff para checar endpoint
  if retry "$RETRIES" 1 curl -fsS --max-time 3 "$TARGET_URL" >/dev/null; then
    log INFO "Endpoint OK: $TARGET_URL"
  else
    die "Endpoint falhou após $RETRIES tentativas: $TARGET_URL"
  fi

  # Exemplos utilitários (descomente se quiser usar no teste)
  # make_100_dirs "./labs"
  # sorted_unique_inplace_demo

  log INFO "Concluído com sucesso"
}

main "$@"

#Salve como bash_template.sh
#Dê permissão: chmod +x bash_template.sh
#Rode: ./bash_template.sh -u https://example.com -r 3 -v
#Dry-run: ./bash_template.sh -n