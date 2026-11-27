#!/usr/bin/env bash

# [FLUXO] Define arquivo CSV de entrada
ARQUIVO_CSV="${1:-dataset_chamados.csv}"

# [ERRO] Valida existência e conteúdo do CSV
if [ ! -s "$ARQUIVO_CSV" ]; then
  echo -e "\033[1;31m[ERRO] Arquivo '$ARQUIVO_CSV' não encontrado ou vazio.\033[0m" >&2
  exit 1
fi

# [FLUXO] Função para agrupar coluna e desenhar barras coloridas em Bash puro
desenhar_grafico() {
  local titulo="$1"
  local offset_final="$2"

  echo ""
  echo -e "\033[1;35m============================================================\033[0m"
  echo -e "\033[1;36m  $titulo\033[0m"
  echo -e "\033[1;35m============================================================\033[0m"

  # [TRANSF] Agrupa valores, calcula percentuais e aplica cores ANSI por categoria
  awk -F',' -v offset="$offset_final" '
    BEGIN {
      reset    = "\033[0m"
      negrito  = "\033[1m"
      vermelho = "\033[1;31m"
      amarelo  = "\033[1;33m"
      verde    = "\033[1;32m"
      ciano    = "\033[1;36m"
      azul     = "\033[1;34m"
      cinza    = "\033[0;90m"
    }
    NR > 1 && NF >= 4 {
      chave = $(NF - offset)
      gsub(/"|\r/, "", chave)
      if (chave != "") {
        contagem[chave]++
        total++
      }
    }
    END {
      # [ERRO] Trata ausência de dados válidos
      if (total == 0) {
        print vermelho "[ERRO] Nenhum dado válido encontrado." reset > "/dev/stderr"
        exit 1
      }
      largura_max = 30
      for (k in contagem) {
        pct = (contagem[k] / total) * 100
        tam = int((contagem[k] / total) * largura_max)
        if (tam < 1) tam = 1

        cor = ciano
        if (k == "CRITICA" || k == "CRÍTICA") cor = vermelho
        else if (k == "ALTA" || k == "ABERTO") cor = amarelo
        else if (k == "BAIXA" || k == "RESOLVIDO" || k == "FECHADO") cor = verde
        else if (k == "EM_ANDAMENTO" || k == "MEDIA") cor = azul

        barra = ""; espacos = ""
        for (i = 0; i < tam; i++) barra = barra "█"
        for (i = tam; i < largura_max; i++) espacos = espacos " "

        printf "  %s%-15s%s | %s%s%s%s %s%d%s (%.1f%%)\n", negrito, k, reset, cor, barra, reset, espacos, cor, contagem[k], reset, pct
      }
      print cinza "------------------------------------------------------------" reset
      printf "  %sTotal de chamados: %d%s\n", verde, total, reset
    }
  ' "$ARQUIVO_CSV"
}

# [FLUXO] Renderiza gráficos por prioridade e status
desenhar_grafico "CHAMADOS POR PRIORIDADE" 1
desenhar_grafico "CHAMADOS POR STATUS" 0
echo ""
