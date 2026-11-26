
#!/bin/bash

# [FLUXO] Configurar endereço da API e arquivo de saída
BASE_URL="http://localhost:${PORT:-3014}/api/v1"
ARQUIVO="dataset_analitico.csv"
TMP=$(mktemp)

# [FLUXO] Remover arquivo temporário ao finalizar
trap 'rm -f "$TMP"' EXIT

echo "=========================================="
echo " PIPELINE ETL - CHAMADOS DE SUPORTE T.I."
echo "=========================================="

# [FLUXO] EXTRACT - Buscar chamados na API
echo ""
echo "[FLUXO] Extraindo dados da API..."

if ! curl -fsS "$BASE_URL/chamados" -o "$TMP"; then
    echo "[ERRO] Falha ao conectar com a API."
    exit 1
fi

# [ERRO] Verificar se o retorno é um JSON válido em formato de lista
if ! jq -e 'type == "array"' "$TMP" > /dev/null; then
    echo "[ERRO] Resposta da API inválida."
    exit 1
fi

echo "[PASSOU] Dados extraídos com sucesso!"

# [TRANSF] TRANSFORM - Converter JSON em formato CSV
echo ""
echo "[TRANSF] Convertendo dados para CSV..."

jq -r '
    (["ID","TITULO","PRIORIDADE","STATUS"] | @csv),
    (.[] | [
        .id,
        .titulo,
        .prioridade,
        .status
    ] | @csv)
' "$TMP" > "$ARQUIVO"

echo "[PASSOU] Dados transformados com sucesso!"

# [FLUXO] LOAD - Salvar dataset analítico
echo ""
echo "[FLUXO] Arquivo gerado: $ARQUIVO"

# [TRANSF] Calcular indicadores dos chamados
TOTAL=$(jq 'length' "$TMP")
ABERTOS=$(jq '[.[] | select(.status == "ABERTO")] | length' "$TMP")
RESOLVIDOS=$(jq '[.[] | select(.status == "RESOLVIDO")] | length' "$TMP")
EM_ANDAMENTO=$(jq '[.[] | select(.status == "EM_ANDAMENTO")] | length' "$TMP")

# [FLUXO] Exibir relatório estatístico
echo ""
echo "========== RELATÓRIO ANALÍTICO =========="
echo "Total de chamados: $TOTAL"
echo "Chamados abertos: $ABERTOS"
echo "Chamados resolvidos: $RESOLVIDOS"
echo "Chamados em andamento: $EM_ANDAMENTO"
echo "========================================="

echo ""
echo "[PASSOU] Pipeline ETL finalizado!"
echo "Arquivo disponível: $ARQUIVO"
