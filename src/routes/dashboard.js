const express = require('express');
const router = express.Router();
const db = require('../db');

// [TRANSF] Agrupa uma lista por campo e calcula quantidade e percentual
function agruparComPercentual(lista, campo) {
  const total = lista.length;
  const contagens = lista.reduce((acc, item) => {
    const chave = item[campo] || 'NAO_INFORMADO';
    acc[chave] = (acc[chave] || 0) + 1;
    return acc;
  }, {});

  return Object.entries(contagens).reduce((resultado, [chave, quantidade]) => {
    resultado[chave] = {
      quantidade,
      percentual: total > 0 ? Number(((quantidade / total) * 100).toFixed(1)) : 0,
    };
    return resultado;
  }, {});
}

// [FLUXO] GET /api/v1/dashboard - Consolida indicadores em tempo real de db.chamados
router.get('/', (req, res) => {
  try {
    const chamados = db.chamados;

    // [ERRO] Valida se a coleção de chamados está no formato esperado
    if (!Array.isArray(chamados)) {
      return res.status(500).json({ erro: '[ERRO] Coleção de chamados inválida.' });
    }

    // [TRANSF] Calcula totais, agrupamentos por prioridade/status e críticos abertos
    const total = chamados.length;
    const porPrioridade = agruparComPercentual(chamados, 'prioridade');
    const porStatus = agruparComPercentual(chamados, 'status');
    const criticosAbertos = chamados.filter(
      (c) => ['CRITICA', 'CRÍTICA'].includes(c.prioridade) && c.status === 'ABERTO'
    ).length;

    // [FLUXO] Retorna o JSON consolidado do dashboard
    return res.status(200).json({
      gerado_em: typeof db.agora === 'function' ? db.agora() : new Date().toISOString(),
      resumo: {
        total_chamados: total,
        total_tecnicos: Array.isArray(db.tecnicos) ? db.tecnicos.length : 0,
        criticos_abertos: criticosAbertos,
      },
      por_prioridade: porPrioridade,
      por_status: porStatus,
    });
  } catch (err) {
    // [ERRO] Captura falhas inesperadas ao consolidar indicadores
    console.error('[ERRO] Falha no dashboard:', err.message);
    return res.status(500).json({ erro: 'Erro interno ao processar dashboard.' });
  }
});

module.exports = router;
