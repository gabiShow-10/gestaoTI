#!/usr/bin/env bash

# [FLUXO] Define URL base na porta 3014
BASE_URL="${BASE_URL:-http://localhost:3014}"
export API_URL="${API_URL:-$BASE_URL/api/v1/chamados}"

echo "================ 1. EXPORTAR CSV ================"
./exportar_dataset.sh || exit 1
cat dataset_chamados.csv

echo ""
echo "================ 2. BASH PURO ==================="
./grafico_bash.sh

echo ""
echo "================ 3. TERMGRAPH ==================="
./grafico_termgraph.sh

echo ""
echo "================ 4. API DASHBOARD ==============="
TMP_DASH=$(mktemp)
trap 'rm -f "$TMP_DASH"' EXIT
DASH_STATUS=$(curl -s -w "%{http_code}" -o "$TMP_DASH" "$BASE_URL/api/v1/dashboard" || true)

# [ERRO] Valida HTTP 200 do dashboard
if [ "$DASH_STATUS" -ne 200 ]; then
  echo "[ERRO] Endpoint $BASE_URL/api/v1/dashboard retornou HTTP $DASH_STATUS." >&2
  cat "$TMP_DASH"
  exit 1
fi

jq . "$TMP_DASH"
