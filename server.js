const express = require('express');
const app = express();
const PORT = process.env.PORT || 3014;

// [FLUXO] Importar rotas
const tecnicosRouter = require('./src/routes/tecnicos');
const chamadosRouter = require('./src/routes/chamados');
const dashboardRouter = require('./src/routes/dashboard');

// [FLUXO] Middleware para interpretar JSON
app.use(express.json());

// [FLUXO] Rota de saúde da API
app.get('/api/v1/health', (req, res) => {
    // [TRANSF] Estruturar dados de resposta
    res.status(200).json({
        status: 'OK',
        servico: 'API de Chamados de Suporte T.I.',
        timestamp: new Date()
    });
});

// [FLUXO] Encaminhar requisições de técnicos
app.use('/api/v1/tecnicos', tecnicosRouter);

// [FLUXO] Encaminhar requisições de chamados
app.use('/api/v1/chamados', chamadosRouter);
// [FLUXO] Encaminhar requisições do dashboard
app.use('/api/v1/dashboard', dashboardRouter);

// [ERRO] Tratar rotas inexistentes (404)
app.use((req, res) => {
    res.status(404).json({
        erro: 'Rota nao encontrada.'
    });
});

// [ERRO] Tratamento global de erros
app.use((err, req, res, next) => {
    // [ERRO] Identificar JSON malformado (400)
    if (
        err instanceof SyntaxError &&
        err.status === 400 &&
        'body' in err
    ) {
        return res.status(400).json({
            erro: 'JSON malformado no corpo da requisicao.'
        });
    }

    // [ERRO] Registrar erro no terminal
    console.error(err);

    // [ERRO] Retornar erro interno (500)
    res.status(500).json({
        erro: 'Erro interno do servidor.'
    });
});

// [FLUXO] Iniciar servidor
app.listen(PORT, () => {
    console.log(`[Chamados T.I.] API rodando na porta ${PORT}`);
});
