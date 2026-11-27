#!/usr/bin/env bash

# [FLUXO] Inclui .venv local e ~/.local/bin no PATH
export PATH="$PWD/.venv/bin:$HOME/.local/bin:$PATH"

ARQUIVO_CSV="${1:-dataset_chamados.csv}"
TMP_PRIORIDADE=$(mktemp)
TMP_STATUS=$(mktemp)

# [FLUXO] Limpa temporários ao sair
trap 'rm -f "$TMP_PRIORIDADE" "$TMP_STATUS"' EXIT

# [ERRO] Verifica instalação do termgraph
if ! command -v termgraph >/dev/null 2>&1; then
  echo "[ERRO] 'termgraph' não encontrado. Instale com: python3 -m pip install --user --break-system-packages termgraph" >&2
  exit 1
fi

# [ERRO] Valida CSV
if [ ! -s "$ARQUIVO_CSV" ]; then
  echo "[ERRO] Arquivo '$ARQUIVO_CSV' não encontrado ou vazio." >&2
  exit 1
fi

# [TRANSF] Agrega PRIORIDADE no formato "CHAVE,QTD"
awk -F',' 'NR > 1 && NF >= 4 { k = $(NF - 1); gsub(/"|\r/, "", k); if (k != "") c[k]++ } END { for (k in c) print k "," c[k] }' "$ARQUIVO_CSV" > "$TMP_PRIORIDADE"

# [TRANSF] Agrega STATUS no formato "CHAVE,QTD"
awk -F',' 'NR > 1 && NF >= 4 { k = $NF; gsub(/"|\r/, "", k); if (k != "") c[k]++ } END { for (k in c) print k "," c[k] }' "$ARQUIVO_CSV" > "$TMP_STATUS"

# [ERRO] Verifica se os arquivos agregados têm dados
if [ ! -s "$TMP_PRIORIDADE" ] || [ ! -s "$TMP_STATUS" ]; then
  echo "[ERRO] Não foi possível extrair métricas do CSV." >&2
  exit 1
fi

# [FLUXO] Plota os gráficos com termgraph
echo ""
termgraph "$TMP_PRIORIDADE" --title "Chamados por Prioridade" --delim "," --color red --width 40 --format '{:.0f}'
echo ""
termgraph "$TMP_STATUS" --title "Chamados por Status" --delim "," --color cyan --width 40 --format '{:.0f}'
