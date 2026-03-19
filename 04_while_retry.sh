#!/usr/bin/env bash
# 04_while_retry.sh
# Padrão SRE: tentar N vezes antes de falhar.
# Exemplo: checar se um endpoint responde (troque curl por outro comando se quiser).

set -euo pipefail

url="${1:-https://www.clickbus.com.br}"
max=5
attempt=1
sleep_s=1

while (( attempt <= max )); do
  echo "Tentativa $attempt/$max -> $url"
  if curl -fsS --max-time 3 "$url" >/dev/null; then
    echo "OK: respondeu"
    exit 0
  fi

  echo "Falhou. Aguardando ${sleep_s}s..."
  sleep "$sleep_s"
  ((attempt++))
  ((sleep_s*=2))   # backoff exponencial
done

echo "ERRO: excedeu tentativas"
exit 1
