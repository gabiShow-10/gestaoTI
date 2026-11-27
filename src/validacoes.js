
// [FLUXO] Definir os valores permitidos para cada campo
const STATUS_TECNICO = ['ATIVO', 'INATIVO'];
const PRIORIDADES = ['BAIXA', 'MEDIA', 'ALTA', 'CRITICA'];
const STATUS_CHAMADO = ['ABERTO', 'EM_ANDAMENTO', 'RESOLVIDO', 'FECHADO'];

// [FLUXO] Verificar se o valor recebido é um texto não vazio
const texto = (v) => typeof v === 'string' && v.trim() !== '';

// [TRANSF] Transformar textos em letras maiúsculas e remover espaços
const maiusculo = (v) => (typeof v === 'string' ? v.trim().toUpperCase() : v);

// [FLUXO] Definir o tipo de validação conforme a requisição
// parcial = false -> exige todos os campos obrigatórios (POST e PUT)
// parcial = true -> valida só os campos que vieram no body (PATCH)


// [FLUXO] Função responsável por validar os dados de um técnico
function validarTecnico(body, parcial = false) {
    const erros = [];
    const { nome, email, especialidade, status } = body;

    // [FLUXO] Verificar se o nome foi informado
    if (!parcial || nome !== undefined) {
        // [ERRO] Identificar nome vazio ou inválido
        if (!texto(nome)) erros.push("'nome' é obrigatório e deve ser um texto não vazio.");
    }

    // [FLUXO] Verificar se o email foi informado
    if (!parcial || email !== undefined) {
        // [ERRO] Identificar email vazio ou sem o caractere '@'
        if (!texto(email) || !email.includes('@')) erros.push("'email' é obrigatório e deve conter '@'.");
    }

    // [FLUXO] Verificar se a especialidade foi informada
    if (!parcial || especialidade !== undefined) {
        // [ERRO] Identificar especialidade vazia ou inválida
        if (!texto(especialidade)) erros.push("'especialidade' é obrigatória.");
    }

    // [FLUXO] Verificar se o status foi informado
    if (status !== undefined && !STATUS_TECNICO.includes(maiusculo(status))) {
        // [ERRO] Identificar status diferente dos valores permitidos
        erros.push(`'status' deve ser um destes: ${STATUS_TECNICO.join(', ')}.`);
    }

    // [FLUXO] Retornar a lista de erros encontrados
    return erros;
}


// [FLUXO] Função responsável por validar os dados de um chamado
function validarChamado(body, parcial = false) {
    const erros = [];
    const { titulo, descricao, prioridade, solicitante, status, tecnicoId } = body;

    // [FLUXO] Verificar se o título foi informado
    if (!parcial || titulo !== undefined) {
        // [ERRO] Identificar título vazio ou inválido
        if (!texto(titulo)) erros.push("'titulo' é obrigatório e deve ser um texto não vazio.");
    }

    // [FLUXO] Verificar se a descrição foi informada
    if (!parcial || descricao !== undefined) {
        // [ERRO] Identificar descrição vazia ou inválida
        if (!texto(descricao)) erros.push("'descricao' é obrigatória.");
    }

    // [FLUXO] Verificar se o solicitante foi informado
    if (!parcial || solicitante !== undefined) {
        // [ERRO] Identificar solicitante vazio ou inválido
        if (!texto(solicitante)) erros.push("'solicitante' é obrigatório.");
    }

    // [FLUXO] Verificar se a prioridade foi informada
    if (!parcial || prioridade !== undefined) {
        // [ERRO] Identificar prioridade diferente dos valores permitidos
        if (!PRIORIDADES.includes(maiusculo(prioridade))) {
            erros.push(`'prioridade' é obrigatória e deve ser uma destas: ${PRIORIDADES.join(', ')}.`);
        }
    }

    // [FLUXO] Verificar se o status foi informado
    if (status !== undefined && !STATUS_CHAMADO.includes(maiusculo(status))) {
        // [ERRO] Identificar status diferente dos valores permitidos
        erros.push(`'status' deve ser um destes: ${STATUS_CHAMADO.join(', ')}.`);
    }

    // [FLUXO] Verificar se o ID do técnico foi informado
    if (tecnicoId !== undefined && tecnicoId !== null && !Number.isInteger(tecnicoId)) {
        // [ERRO] Identificar ID que não seja um número inteiro ou null
        erros.push("'tecnicoId' deve ser um número inteiro ou null.");
    }

    // [FLUXO] Retornar a lista de erros encontrados
    return erros;
}


// [FLUXO] Exportar as funções de validação e transformação
module.exports = { validarTecnico, validarChamado, maiusculo };

