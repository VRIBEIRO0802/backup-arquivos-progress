

USING Progress.Json.ObjectModel.JsonObject.
USING Progress.Json.ObjectModel.JsonArray.
USING Progress.Json.ObjectModel.ObjectModelParser.

{prghur/stp/st0760ctt.i}

DEFINE INPUT  PARAMETER p-json-entrada  AS LONGCHAR NO-UNDO.
DEFINE OUTPUT PARAMETER p-json-retorno  AS LONGCHAR NO-UNDO.

DEFINE TEMP-TABLE tt-resultado NO-UNDO
    FIELD c-id               AS CHARACTER
    FIELD c-id-movimentacao  AS CHARACTER
    FIELD c-id-entrega-epi   AS CHARACTER
    FIELD c-status           AS CHARACTER
    FIELD c-mensagem         AS CHARACTER.

DEFINE VARIABLE oParser         AS ObjectModelParser NO-UNDO.
DEFINE VARIABLE oJsonEntrada    AS JsonObject        NO-UNDO.
DEFINE VARIABLE oArrayResultado AS JsonArray         NO-UNDO.
DEFINE VARIABLE oItem           AS JsonObject        NO-UNDO.
DEFINE VARIABLE oJsonSaida      AS JsonObject        NO-UNDO.
DEFINE VARIABLE oArraySaida     AS JsonArray         NO-UNDO.
DEFINE VARIABLE oItemSaida      AS JsonObject        NO-UNDO.

DEFINE VARIABLE i               AS INTEGER  NO-UNDO.
DEFINE VARIABLE v-total-sucesso  AS INTEGER  NO-UNDO.
DEFINE VARIABLE v-total-erro     AS INTEGER  NO-UNDO.
DEFINE VARIABLE v-total-ignorado AS INTEGER  NO-UNDO.

/* ------------------------------------------------------------------- */
/* Remove acentuacao comum do portugues, para nao depender de codepage */
/* ------------------------------------------------------------------- */
FUNCTION fn-sem-acento RETURNS CHARACTER (INPUT p-texto AS CHARACTER):

    DEFINE VARIABLE v-texto AS CHARACTER NO-UNDO.

    IF p-texto = ? THEN
        RETURN ?.

    v-texto = p-texto.
    v-texto = REPLACE(v-texto, CHR(225), "a"). /* a */
    v-texto = REPLACE(v-texto, CHR(224), "a"). /* a */
    v-texto = REPLACE(v-texto, CHR(226), "a"). /* a */
    v-texto = REPLACE(v-texto, CHR(227), "a"). /* a */
    v-texto = REPLACE(v-texto, CHR(233), "e"). /* e */
    v-texto = REPLACE(v-texto, CHR(234), "e"). /* e */
    v-texto = REPLACE(v-texto, CHR(237), "i"). /* i */
    v-texto = REPLACE(v-texto, CHR(243), "o"). /* o */
    v-texto = REPLACE(v-texto, CHR(244), "o"). /* o */
    v-texto = REPLACE(v-texto, CHR(245), "o"). /* o */
    v-texto = REPLACE(v-texto, CHR(250), "u"). /* u */
    v-texto = REPLACE(v-texto, CHR(231), "c"). /* c cedilha */
    v-texto = REPLACE(v-texto, CHR(193), "A").
    v-texto = REPLACE(v-texto, CHR(192), "A").
    v-texto = REPLACE(v-texto, CHR(194), "A").
    v-texto = REPLACE(v-texto, CHR(195), "A").
    v-texto = REPLACE(v-texto, CHR(201), "E").
    v-texto = REPLACE(v-texto, CHR(202), "E").
    v-texto = REPLACE(v-texto, CHR(205), "I").
    v-texto = REPLACE(v-texto, CHR(211), "O").
    v-texto = REPLACE(v-texto, CHR(212), "O").
    v-texto = REPLACE(v-texto, CHR(213), "O").
    v-texto = REPLACE(v-texto, CHR(218), "U").
    v-texto = REPLACE(v-texto, CHR(199), "C").

    RETURN v-texto.

END FUNCTION.

/* --------------------------------------------------------------- */
/* Converte data no formato ISO ("aaaa-mm-dd") vinda do JSON       */
/* --------------------------------------------------------------- */
FUNCTION fn-data-iso RETURNS DATE (INPUT p-data-iso AS CHARACTER):

    DEFINE VARIABLE v-data AS DATE NO-UNDO.

    IF p-data-iso = ? OR p-data-iso = "" OR LENGTH(p-data-iso) < 10 THEN
        RETURN ?.

    v-data = DATE(INTEGER(SUBSTRING(p-data-iso, 6, 2)),
                  INTEGER(SUBSTRING(p-data-iso, 9, 2)),
                  INTEGER(SUBSTRING(p-data-iso, 1, 4))) NO-ERROR.

    IF ERROR-STATUS:ERROR THEN
        RETURN ?.

    RETURN v-data.

END FUNCTION.


PROCEDURE pi-calcula-dat-subst:
    DEFINE INPUT  PARAMETER p-dat-entrega   AS DATE    NO-UNDO.
    DEFINE INPUT  PARAMETER p-qtd-vida-util AS INTEGER NO-UNDO.
    DEFINE INPUT  PARAMETER p-idi-period    AS INTEGER NO-UNDO.
    DEFINE OUTPUT PARAMETER p-dat-subst     AS DATE    NO-UNDO.

    DEFINE VARIABLE v-hora  AS INTEGER NO-UNDO.
    DEFINE VARIABLE v-dia   AS INTEGER NO-UNDO.
    DEFINE VARIABLE v-meses AS INTEGER NO-UNDO.
    DEFINE VARIABLE v-anos  AS INTEGER NO-UNDO.
    DEFINE VARIABLE v-ano   AS INTEGER NO-UNDO.

    CASE p-idi-period:
        WHEN 1 THEN DO:                                     /* MINUTOS */
            v-hora = p-qtd-vida-util / 60.
            v-dia  = v-hora / 24.
            p-dat-subst = p-dat-entrega + v-dia.
        END.
        WHEN 2 THEN DO:                                     /* HORAS */
            v-hora = p-qtd-vida-util / 24.
            p-dat-subst = p-dat-entrega + v-hora.
        END.
        WHEN 3 THEN                                         /* DIAS */
            p-dat-subst = p-dat-entrega + p-qtd-vida-util.
        WHEN 4 THEN DO:                                      /* MESES */
            v-meses = p-qtd-vida-util.
            DO WHILE v-meses > 12:
                v-meses = v-meses - 12.
                v-anos  = v-anos + 1.
            END.
            v-meses = MONTH(p-dat-entrega) + v-meses.
            IF v-meses > 12 THEN DO:
                v-meses = v-meses - 12.
                v-anos  = YEAR(p-dat-entrega) + v-anos + 1.
                IF DAY(p-dat-entrega) > 28 AND v-meses = 2 THEN
                    p-dat-subst = DATE(3, 1, v-anos) - 1.
                ELSE IF DAY(p-dat-entrega) > 30 AND
                        (v-meses = 4 OR v-meses = 6 OR v-meses = 9 OR v-meses = 11) THEN
                    p-dat-subst = DATE(v-meses, 30, v-anos).
                ELSE
                    p-dat-subst = DATE(v-meses, DAY(p-dat-entrega), v-anos).
            END.
            ELSE DO:
                v-ano = YEAR(p-dat-entrega) + v-anos.
                IF DAY(p-dat-entrega) > 28 AND v-meses = 2 THEN
                    p-dat-subst = DATE(3, 1, v-ano) - 1.
                ELSE IF DAY(p-dat-entrega) > 30 AND
                        (v-meses = 4 OR v-meses = 6 OR v-meses = 9 OR v-meses = 11) THEN
                    p-dat-subst = DATE(v-meses, 30, v-ano).
                ELSE
                    p-dat-subst = DATE(v-meses, DAY(p-dat-entrega), v-ano).
            END.
        END.
        WHEN 5 THEN DO:                                      /* ANOS */
            v-ano = YEAR(p-dat-entrega) + p-qtd-vida-util.
            IF MONTH(p-dat-entrega) = 2 AND DAY(p-dat-entrega) = 29 THEN
                p-dat-subst = DATE(3, 1, v-ano) - 1.
            ELSE
                p-dat-subst = DATE(MONTH(p-dat-entrega), DAY(p-dat-entrega), v-ano).
        END.
    END CASE.

END PROCEDURE.

/* ------------------------------------------------------------------------
  Processa um item do array "resultado": resolve estab/fornecedor/unidade/
  tamanho a partir de outras tabelas do TOTVS (o JSON nao traz tudo),
  roda as mesmas validacoes de negocio do local-assign-record do
  v01pm294.w, cria epi_func e aciona a baixa de estoque via essggapi004.p.
------------------------------------------------------------------------ */
PROCEDURE pi-processa-item:
    DEFINE INPUT PARAMETER p-item AS JsonObject NO-UNDO.

    DEFINE VARIABLE c-id              AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-id-movimentacao AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-id-entrega-epi  AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-operacao        AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-entrega-epi     AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-ca              AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-tamanho         AS CHARACTER NO-UNDO.

    DEFINE VARIABLE v-cdn-empresa     LIKE epi_func.cdn_empresa     NO-UNDO.
    DEFINE VARIABLE v-cdn-funcionario LIKE epi_func.cdn_funcionario NO-UNDO.
    DEFINE VARIABLE v-id-func-sgg     LIKE epi_func.cdn_funcionario NO-UNDO.
    DEFINE VARIABLE v-cod-epi         LIKE epi_func.cod_epi         NO-UNDO.
    DEFINE VARIABLE v-dat-entrega     LIKE epi_func.dat_entreg_epi  NO-UNDO.
    DEFINE VARIABLE v-qtd-entrega     LIKE epi_func.qtd_entreg_epi  NO-UNDO.
    DEFINE VARIABLE v-dat-subst       LIKE epi_func.dat_subst_epi   NO-UNDO.

    DEFINE VARIABLE v-tip-movto-epi   AS INTEGER NO-UNDO.
    DEFINE VARIABLE l-erro            AS LOGICAL NO-UNDO INITIAL NO.
    DEFINE VARIABLE c-erro            AS CHARACTER NO-UNDO.
    DEFINE VARIABLE l-baixa-ok        AS LOGICAL NO-UNDO.
    DEFINE VARIABLE c-baixa-erro      AS CHARACTER NO-UNDO.

    /* -------- extracao bruta do JSON (tudo chega como texto) -------- */
    c-id              = p-item:GetCharacter("id")               NO-ERROR.
    c-id-movimentacao = p-item:GetCharacter("id_movimentacao")   NO-ERROR.
    c-id-entrega-epi  = p-item:GetCharacter("id_entrega_epi")    NO-ERROR.
    c-operacao        = fn-sem-acento(p-item:GetCharacter("operacao")) NO-ERROR.
    c-entrega-epi     = p-item:GetCharacter("entrega_EPI")       NO-ERROR.
    c-ca              = p-item:GetCharacter("CA")                NO-ERROR.
    c-tamanho         = p-item:GetCharacter("tamanho")           NO-ERROR.

    v-cdn-empresa     = '1'. //p-item:GetCharacter("id_empresa")              NO-ERROR.
    v-cdn-funcionario = INTEGER(p-item:GetCharacter("id_funcionario")) NO-ERROR.
    v-id-func-sgg     = v-cdn-funcionario.
    v-cod-epi         = p-item:GetCharacter("epi")                     NO-ERROR.
    v-dat-entrega     = fn-data-iso(p-item:GetCharacter("data"))       NO-ERROR.
    v-qtd-entrega     = DECIMAL(p-item:GetCharacter("qte"))            NO-ERROR.

    RUN sgg\essggapi001.p (INPUT 'funcionario?codigo=' + string(v-cdn-funcionario),
                           INPUT '',
                           OUTPUT v-cdn-funcionario).
    

    IF v-cdn-empresa <> ? AND v-cdn-empresa <> "" AND c-id-movimentacao <> "" AND c-id-movimentacao <> ? THEN DO:
        FIND FIRST es-sgg-movto-epi NO-LOCK
             WHERE es-sgg-movto-epi.cdn-empresa-char = v-cdn-empresa
               AND es-sgg-movto-epi.id-movimentacao  = c-id-movimentacao NO-ERROR.
        IF AVAILABLE es-sgg-movto-epi AND es-sgg-movto-epi.log-sucesso THEN DO:
            CREATE tt-resultado.
            ASSIGN tt-resultado.c-id              = c-id
                   tt-resultado.c-id-movimentacao = c-id-movimentacao
                   tt-resultado.c-id-entrega-epi  = c-id-entrega-epi
                   tt-resultado.c-status          = "ignorado"
                   tt-resultado.c-mensagem        = "Ja importado com sucesso em " +
                                                     STRING(es-sgg-movto-epi.dat-process, "99/99/9999").
            v-total-ignorado = v-total-ignorado + 1.
            RETURN.
        END.
    END.

    /* esta versao so trata entrega (saida) - devolucao/entrada exigiria
       localizar o epi_func original, o que nao da pra fazer com seguranca
       porque a tabela nao tem chave substituta (id) */
    IF UPPER(c-operacao) <> "SAIDA" OR c-entrega-epi <> "S" THEN
        ASSIGN l-erro = YES
               c-erro = "Tipo de movimentacao nao suportado por este programa (operacao/entrega_EPI)".

    IF NOT l-erro AND (v-cdn-empresa = ? OR v-cdn-empresa = "" OR v-cdn-funcionario = ? OR
                       v-cod-epi = "" OR v-dat-entrega = ? OR v-qtd-entrega = ? OR v-qtd-entrega = 0) THEN
        ASSIGN l-erro = YES
               c-erro = "JSON com campo obrigatorio ausente ou invalido (empresa/funcionario/epi/data/quantidade)".

    /* -------- funcionario / estabelecimento (nao vem no JSON) -------- */
    IF NOT l-erro THEN DO:
        FIND FIRST funcionario NO-LOCK
             WHERE funcionario.cdn_empresa     = v-cdn-empresa
               AND funcionario.cdn_funcionario = v-cdn-funcionario NO-ERROR.
        IF NOT AVAILABLE funcionario THEN
            ASSIGN l-erro = YES
                   c-erro = IF v-cdn-funcionario = 0
                            THEN "Funcionario nao encontrado: SGG nao retornou a matricula (id funcionario SGG " + STRING(v-id-func-sgg) + ")"
                            ELSE "Funcionario nao encontrado: matricula " + STRING(v-cdn-funcionario) + " nao cadastrada no HCM (id funcionario SGG " + STRING(v-id-func-sgg) + ")".
        ELSE IF funcionario.dat_desligto_func <> ? AND v-dat-entrega > funcionario.dat_desligto_func THEN
            ASSIGN l-erro = YES
                   c-erro = "Funcionario desligado antes da data de entrega".
    END.

    /* -------- EPI cadastrado e ativo -------- */
    IF NOT l-erro THEN DO:
        FIND FIRST eqpto_protec_indual NO-LOCK
             WHERE eqpto_protec_indual.cdn_empresa = v-cdn-empresa
               AND eqpto_protec_indual.cod_epi     = v-cod-epi NO-ERROR.
        IF NOT AVAILABLE eqpto_protec_indual THEN
            ASSIGN l-erro = YES
                   c-erro = "EPI nao cadastrado (eqpto_protec_indual)".
        ELSE IF eqpto_protec_indual.idi_sit_epi = 2 AND
                eqpto_protec_indual.dat_desativ_epi <= v-dat-entrega THEN
            ASSIGN l-erro = YES
                   c-erro = "EPI inativo na data da entrega".
    END.

    /* -------- fornecedor, resolvido pelo CA (nao vem no JSON) -------- */
    IF NOT l-erro THEN DO:
        FIND FIRST fornec_epi NO-LOCK
             WHERE fornec_epi.cdn_empresa             = v-cdn-empresa
               AND fornec_epi.cod_epi                 = v-cod-epi
               AND fornec_epi.cod_certific_aprovac_epi = c-ca NO-ERROR.
        IF NOT AVAILABLE fornec_epi THEN
            ASSIGN l-erro = YES
                   c-erro = "CA informado nao localizado em fornec_epi para este EPI".
        ELSE IF fornec_epi.idi_sit_epi = 2 AND
                fornec_epi.dat_desativ_epi <= v-dat-entrega THEN
            ASSIGN l-erro = YES
                   c-erro = "Fornecedor do EPI inativo na data da entrega".
    END.

    /* -------- avaliacao aprovada (CA vigente) -> unidade + vida util -------- */
    IF NOT l-erro THEN DO:
        FIND LAST avaliac_epi NO-LOCK
             WHERE avaliac_epi.cdn_empresa    = v-cdn-empresa
               AND avaliac_epi.cod_epi        = v-cod-epi
               AND avaliac_epi.cdn_fornecedor = fornec_epi.cdn_fornecedor
               AND avaliac_epi.log_epi_aprov  = YES
               AND (avaliac_epi.cdn_estab_func = funcionario.cdn_estab OR
                    avaliac_epi.cdn_estab_func = "*"                  OR
                    avaliac_epi.cdn_estab_func = " ") NO-ERROR.
        IF NOT AVAILABLE avaliac_epi THEN
            ASSIGN l-erro = YES
                   c-erro = "Nao ha avaliacao aprovada (CA vigente) para empresa+epi+fornecedor+estab".
    END.

    /* -------- numeracao / tamanho -------- */
    IF NOT l-erro THEN DO:
        FIND FIRST epi_numer NO-LOCK
             WHERE (UPPER(TRIM(epi_numer.des_epi_numer))) = fn-sem-acento(UPPER(TRIM(c-tamanho))) NO-ERROR.
        IF NOT AVAILABLE epi_numer THEN
            ASSIGN l-erro = YES
                   c-erro = "Tamanho '" + c-tamanho + "' nao localizado em epi_numer (confirmar descricao exata)".
    END.

    /* -------- duplicidade (mesma chave composta) -------- */
    IF NOT l-erro THEN DO:
        FIND FIRST epi_func NO-LOCK
             WHERE epi_func.cdn_empresa     = v-cdn-empresa
               AND epi_func.cdn_estab       = funcionario.cdn_estab
               AND epi_func.cdn_funcionario = v-cdn-funcionario
               AND epi_func.cod_epi         = v-cod-epi
               AND epi_func.cdn_fornecedor  = fornec_epi.cdn_fornecedor
               AND epi_func.dat_entreg_epi  = v-dat-entrega NO-ERROR.
        IF AVAILABLE epi_func THEN
            ASSIGN l-erro = YES
                   c-erro = "Ja existe entrega deste EPI para este funcionario nesta data (possivel duplicidade)".
    END.

    /* -------- grava epi_func + baixa de estoque -------- */
    IF NOT l-erro THEN DO:
        RUN pi-calcula-dat-subst (INPUT  v-dat-entrega,
                                   INPUT  avaliac_epi.qtd_temp_vida_util_epi,
                                   INPUT  avaliac_epi.idi_unid_medid_period,
                                   OUTPUT v-dat-subst).

        CREATE epi_func NO-ERROR.
        IF ERROR-STATUS:ERROR OR NOT AVAILABLE epi_func THEN
            ASSIGN l-erro = YES
                   c-erro = "Falha ao criar registro em epi_func".
        ELSE DO:
            ASSIGN epi_func.cdn_empresa                 = v-cdn-empresa
                   epi_func.cdn_estab                   = funcionario.cdn_estab
                   epi_func.cdn_funcionario             = v-cdn-funcionario
                   epi_func.cod_epi                     = v-cod-epi
                   epi_func.cdn_fornecedor              = fornec_epi.cdn_fornecedor
                   epi_func.dat_entreg_epi               = v-dat-entrega
                   epi_func.qtd_entreg_epi               = v-qtd-entrega
                   epi_func.cod_unid_med_epi             = avaliac_epi.cod_unid_med_epi
                   epi_func.cod_epi_numer                = epi_numer.cod_epi_numer
                   epi_func.log_epi_novo                 = YES
                   epi_func.log_trein_epi                = YES
                   epi_func.log_assin_recibo_entreg_epi  = NO
                   epi_func.dat_subst_epi                = v-dat-subst
                   NO-ERROR.

            IF ERROR-STATUS:ERROR THEN DO:
                ASSIGN l-erro = YES
                       c-erro = "Falha ao gravar campos de epi_func: " + ERROR-STATUS:GET-MESSAGE(1).
                DELETE epi_func.
            END.
            ELSE DO:
                VALIDATE epi_func NO-ERROR.
                IF ERROR-STATUS:ERROR THEN DO:
                    ASSIGN l-erro = YES
                           c-erro = "Validacao de epi_func falhou: " + ERROR-STATUS:GET-MESSAGE(1).
                    DELETE epi_func.
                END.
            END.
        END.
    END.

    IF NOT l-erro THEN DO:
        v-tip-movto-epi = 2. /* Entrega EPI - Saida, igual ST0760 faz para inclusao */

        EMPTY TEMP-TABLE tt-epi-func.
        CREATE tt-epi-func.
        BUFFER-COPY epi_func TO tt-epi-func.


        RUN sgg/essggapi004.p (INPUT TABLE tt-epi-func,
                            INPUT v-tip-movto-epi,
                            INPUT v-qtd-entrega,
                            INPUT "ESSGGAPI003",
                            OUTPUT l-baixa-ok,
                            OUTPUT c-baixa-erro).

        IF NOT l-baixa-ok THEN DO:
            ASSIGN l-erro = YES
                   c-erro = "Baixa de estoque: " + c-baixa-erro.
            IF AVAILABLE epi_func AND epi_func.log_livre_1 = NO AND epi_func.log_livre_2 = NO THEN
                DELETE epi_func.
        END.
    END.

    CREATE tt-resultado.
    ASSIGN tt-resultado.c-id              = c-id
           tt-resultado.c-id-movimentacao = c-id-movimentacao
           tt-resultado.c-id-entrega-epi  = c-id-entrega-epi
           tt-resultado.c-status          = IF l-erro THEN "erro" ELSE "sucesso"
           tt-resultado.c-mensagem        = IF l-erro THEN c-erro ELSE "Entrega registrada com sucesso".

    IF l-erro THEN
        v-total-erro = v-total-erro + 1.
    ELSE
        v-total-sucesso = v-total-sucesso + 1.

    /* -------- grava/atualiza controle de idempotencia -------- */
    IF v-cdn-empresa <> ? AND v-cdn-empresa <> "" AND c-id-movimentacao <> "" AND c-id-movimentacao <> ? THEN DO:
        FIND FIRST es-sgg-movto-epi EXCLUSIVE-LOCK
             WHERE es-sgg-movto-epi.cdn-empresa-char = v-cdn-empresa
               AND es-sgg-movto-epi.id-movimentacao  = c-id-movimentacao NO-ERROR.
        IF NOT AVAILABLE es-sgg-movto-epi THEN DO:
            CREATE es-sgg-movto-epi.
            ASSIGN es-sgg-movto-epi.cdn-empresa-char = v-cdn-empresa
                   es-sgg-movto-epi.id-movimentacao  = c-id-movimentacao.
        END.
        ASSIGN es-sgg-movto-epi.id-origem      = c-id
               es-sgg-movto-epi.id-entrega-epi = c-id-entrega-epi
               es-sgg-movto-epi.dat-process    = TODAY
               es-sgg-movto-epi.hra-process    = TIME
               es-sgg-movto-epi.log-sucesso    = NOT l-erro
               es-sgg-movto-epi.des-mensagem   = IF l-erro THEN c-erro ELSE "Entrega registrada com sucesso".
    END.

END PROCEDURE.

/* ============================== MAIN ============================== */

oParser      = NEW ObjectModelParser().
oJsonEntrada = CAST(oParser:Parse(p-json-entrada), JsonObject) NO-ERROR.

IF NOT VALID-OBJECT(oJsonEntrada) THEN DO:
    oJsonSaida = NEW JsonObject().
    oJsonSaida:Add("statusCode", "D001").
    oJsonSaida:Add("statusMsg", "JSON de entrada invalido").
    oJsonSaida:Add("resultado", NEW JsonArray()).
    p-json-retorno = oJsonSaida:GetJsonText().
    RETURN.
END.

oArrayResultado = oJsonEntrada:GetJsonArray("resultado") NO-ERROR.

IF VALID-OBJECT(oArrayResultado) THEN DO i = 1 TO oArrayResultado:LENGTH:
    oItem = oArrayResultado:GetJsonObject(i).
    RUN pi-processa-item (INPUT oItem).
END.

oArraySaida = NEW JsonArray().
FOR EACH tt-resultado:
    oItemSaida = NEW JsonObject().
    oItemSaida:Add("id",              tt-resultado.c-id).
    oItemSaida:Add("id_movimentacao", tt-resultado.c-id-movimentacao).
    oItemSaida:Add("id_entrega_epi",  tt-resultado.c-id-entrega-epi).
    oItemSaida:Add("status",          tt-resultado.c-status).
    oItemSaida:Add("mensagem",        tt-resultado.c-mensagem).
    oArraySaida:Add(oItemSaida).
END.

oJsonSaida = NEW JsonObject().
oJsonSaida:Add("statusCode", IF v-total-erro > 0 THEN "D001" ELSE "D000").
oJsonSaida:Add("statusMsg",  IF v-total-erro > 0 THEN "Um ou mais itens nao foram processados - ver detalhe em resultado"
                                                  ELSE "Nenhum problema ocorrido no tratamento").
oJsonSaida:Add("totalProcessados", v-total-sucesso + v-total-erro + v-total-ignorado).
oJsonSaida:Add("totalSucesso",     v-total-sucesso).
oJsonSaida:Add("totalErro",        v-total-erro).
oJsonSaida:Add("totalIgnorado",    v-total-ignorado).
oJsonSaida:Add("resultado", oArraySaida).

p-json-retorno = oJsonSaida:GetJsonText().

