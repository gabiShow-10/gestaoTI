#!/usr/bin/env bash

# [FLUXO] Códigos de cores ANSI para o terminal
VERDE='\033[1;32m'
CIANO='\033[1;36m'
AMARELO='\033[1;33m'
VERMELHO='\033[1;31m'
RESET='\033[0m'

# [FLUXO] Configurações de origem (API na porta 3014) e destino (CSV)
API_URL="${API_URL:-http://localhost:3014/api/v1/chamados}"
ARQUIVO_CSV="dataset_chamados.csv"
TMP_JSON=$(mktemp)

# [FLUXO] Remove o arquivo temporário ao encerrar o script
trap 'rm -f "$TMP_JSON"' EXIT

# [ERRO] Verifica se curl e jq estão instalados
for cmd in curl jq; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo -e "${VERMELHO}[ERRO] Dependência ausente: instale '$cmd'.${RESET}" >&2
    exit 1
  fi
done

# [FLUXO] Faz a requisição GET e captura o HTTP status
echo -e "${CIANO}[FLUXO]${RESET} Consultando endpoint: ${AMARELO}$API_URL${RESET}"
HTTP_STATUS=$(curl -s -w "%{http_code}" -o "$TMP_JSON" "$API_URL" || true)

# [ERRO] Valida resposta HTTP 200
if [ "$HTTP_STATUS" -ne 200 ]; then
  echo -e "${VERMELHO}[ERRO] Falha na API (HTTP $HTTP_STATUS). Verifique se o servidor está ativo.${RESET}" >&2
  exit 1
fi

# [ERRO] Valida JSON retornado
if ! jq empty "$TMP_JSON" 2>/dev/null; then
  echo -e "${VERMELHO}[ERRO] Retorno da API não é um JSON válido.${RESET}" >&2
  exit 1
fi

# [TRANSF] Converte JSON para CSV com cabeçalho
jq -r '
  ["ID", "TÍTULO", "PRIORIDADE", "STATUS"],
  (
    (if type == "array" then . else (.data // .chamados // []) end)[]
    | [.id, .titulo, .prioridade, .status]
  )
  | @csv
' "$TMP_JSON" > "$ARQUIVO_CSV"

# [ERRO] Garante que há registros além do cabeçalho
TOTAL_LINHAS=$(wc -l < "$ARQUIVO_CSV")
if [ "$TOTAL_LINHAS" -le 1 ]; then
  echo -e "${VERMELHO}[ERRO] O CSV foi gerado sem registros.${RESET}" >&2
  exit 1
fi

# [FLUXO] Confirma conclusão
echo -e "${VERDE}[FLUXO] Exportação concluída:${RESET} ${AMARELO}$ARQUIVO_CSV${RESET} ($((TOTAL_LINHAS - 1)) registros)."
