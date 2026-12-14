/* =========================================================================
   Sistema: ERP TOTVS Datasul | Projeto: Webhook Compras (CASP x Odoo)
   Programa: escc1010rp.p (Chamado via RPW/.w - escc1010.w)
   Objetivo: Extracao de dados de Compras em arquivos CSV para a API do
             Webhook: itens, fornecedores, item x fornecedor (CC0207) e
             ordens de compra (logica do ESCC0415)
   ========================================================================= */
{include/i-prgvrs.i ESCC1010RP 1.00.00.000}
{include/i_fnctrad.i}
{cdp/cdcfgmat.i}
{cep/ce1234.i}

DEFINE TEMP-TABLE tt-raw-digita NO-UNDO
    FIELD raw-digita AS RAW.

DEFINE INPUT PARAMETER raw-param AS RAW NO-UNDO.
DEFINE INPUT PARAMETER TABLE FOR tt-raw-digita.

DEFINE TEMP-TABLE tt-param NO-UNDO
    FIELD destino          AS INTEGER
    FIELD arquivo          AS CHARACTER FORMAT "x(35)"
    FIELD usuario          AS CHARACTER FORMAT "x(12)"
    FIELD data-exec        AS DATE
    FIELD hora-exec        AS INTEGER
    FIELD classifica       AS INTEGER
    FIELD desc-classifica  AS CHARACTER FORMAT "x(40)"
    FIELD modelo-rtf       AS CHARACTER FORMAT "x(35)"
    FIELD l-habilitaRtf    AS LOGICAL
    FIELD c-dir-saida      AS CHARACTER FORMAT "x(256)"
    FIELD l-ordens         AS LOGICAL
    FIELD l-item-fornec    AS LOGICAL
    FIELD l-itens          AS LOGICAL
    FIELD l-fornecedores   AS LOGICAL.

DEFINE TEMP-TABLE tt-digita NO-UNDO
    FIELD ordem            AS INTEGER   FORMAT ">>>>9"
    FIELD exemplo          AS CHARACTER FORMAT "x(30)"
    INDEX id ordem.

DEFINE VARIABLE c-diretorio AS CHARACTER NO-UNDO.
DEFINE VARIABLE c-delim     AS CHARACTER NO-UNDO INITIAL ";".
DEFINE VARIABLE l-log       AS LOGICAL   NO-UNDO.

DEFINE STREAM s-csv.
DEFINE STREAM s-log.

FUNCTION fn-texto RETURNS CHARACTER (INPUT p-valor AS CHARACTER):
    IF p-valor = ? THEN
        ASSIGN p-valor = "".
    ASSIGN p-valor = REPLACE(p-valor, CHR(13), " ")
           p-valor = REPLACE(p-valor, CHR(10), " ")
           p-valor = REPLACE(p-valor, CHR(9), " ")
           p-valor = TRIM(p-valor).
    RETURN '"' + REPLACE(p-valor, '"', '""') + '"'.
END FUNCTION.

FUNCTION fn-decimal RETURNS CHARACTER (INPUT p-valor AS DECIMAL):
    DEFINE VARIABLE c-valor AS CHARACTER NO-UNDO.
    IF p-valor = ? THEN
        RETURN "".
    ASSIGN c-valor = TRIM(STRING(p-valor, "->>>>>>>>>>>>>>>>9.9999999999"))
           c-valor = REPLACE(c-valor, SESSION:NUMERIC-DECIMAL-POINT, ".")
           c-valor = RIGHT-TRIM(RIGHT-TRIM(c-valor, "0"), ".").
    RETURN c-valor.
END FUNCTION.

FUNCTION fn-inteiro RETURNS CHARACTER (INPUT p-valor AS INT64):
    IF p-valor = ? THEN
        RETURN "".
    RETURN TRIM(STRING(p-valor, "->>>>>>>>>>>>>>>>>9")).
END FUNCTION.

FUNCTION fn-data-iso RETURNS CHARACTER (INPUT p-data AS DATE):
    IF p-data = ? THEN
        RETURN "".
    RETURN STRING(YEAR(p-data), "9999") + "-" + STRING(MONTH(p-data), "99") + "-" + STRING(DAY(p-data), "99").
END FUNCTION.

FUNCTION fn-logico RETURNS CHARACTER (INPUT p-valor AS LOGICAL):
    RETURN IF p-valor = YES THEN "Sim" ELSE "NÆo".
END FUNCTION.

FUNCTION fn-cnpj-cpf RETURNS CHARACTER (INPUT p-valor AS CHARACTER):
    DEFINE VARIABLE c-digitos AS CHARACTER NO-UNDO.
    DEFINE VARIABLE i-pos     AS INTEGER   NO-UNDO.
    IF p-valor = ? THEN
        RETURN "".
    DO i-pos = 1 TO LENGTH(p-valor):
        IF INDEX("0123456789", SUBSTRING(p-valor, i-pos, 1)) > 0 THEN
            ASSIGN c-digitos = c-digitos + SUBSTRING(p-valor, i-pos, 1).
    END.
    IF LENGTH(c-digitos) = 14 THEN
        RETURN STRING(c-digitos, "99.999.999/9999-99").
    IF LENGTH(c-digitos) = 11 THEN
        RETURN STRING(c-digitos, "999.999.999-99").
    RETURN TRIM(p-valor).
END FUNCTION.

FUNCTION fn-campo RETURNS CHARACTER (INPUT p-buffer AS HANDLE, INPUT p-campo AS CHARACTER, INPUT p-extent AS INTEGER):
    DEFINE VARIABLE h-campo AS HANDLE    NO-UNDO.
    DEFINE VARIABLE c-valor AS CHARACTER NO-UNDO.
    ASSIGN h-campo = p-buffer:BUFFER-FIELD(p-campo) NO-ERROR.
    IF NOT VALID-HANDLE(h-campo) THEN
        RETURN "".
    IF h-campo:EXTENT = 0 THEN DO:
        IF p-extent <> 1 THEN
            RETURN "".
        ASSIGN c-valor = h-campo:BUFFER-VALUE.
    END.
    ELSE DO:
        IF p-extent > h-campo:EXTENT THEN
            RETURN "".
        ASSIGN c-valor = h-campo:BUFFER-VALUE(p-extent).
    END.
    RETURN IF c-valor = ? THEN "" ELSE c-valor.
END FUNCTION.

FUNCTION fn-msg-erro RETURNS CHARACTER (INPUT p-erro AS CLASS Progress.Lang.Error):
    DEFINE VARIABLE c-msg AS CHARACTER NO-UNDO.
    DEFINE VARIABLE i-msg AS INTEGER   NO-UNDO.
    DO i-msg = 1 TO p-erro:NumMessages:
        ASSIGN c-msg = c-msg + (IF c-msg = "" THEN "" ELSE " | ") + p-erro:GetMessage(i-msg).
    END.
    RETURN c-msg.
END FUNCTION.

CREATE tt-param.
RAW-TRANSFER raw-param TO tt-param.

FOR EACH tt-raw-digita:
    CREATE tt-digita.
    RAW-TRANSFER tt-raw-digita.raw-digita TO tt-digita.
END.

ASSIGN c-diretorio = TRIM(tt-param.c-dir-saida).
IF c-diretorio = "" OR c-diretorio = ? THEN
    ASSIGN c-diretorio = "\\10.10.1.43\odoo\".
IF SUBSTRING(c-diretorio, LENGTH(c-diretorio), 1) <> "\" AND
   SUBSTRING(c-diretorio, LENGTH(c-diretorio), 1) <> "/" THEN
    ASSIGN c-diretorio = c-diretorio + "\".

IF tt-param.arquivo <> "" AND tt-param.arquivo <> ? THEN
DO ON ERROR UNDO, LEAVE:
    OUTPUT STREAM s-log TO VALUE(tt-param.arquivo).
    ASSIGN l-log = YES.
    CATCH e-erro AS Progress.Lang.Error:
        ASSIGN l-log = NO.
    END CATCH.
END.

RUN pi-log (INPUT "In¡cio da extra‡Æo. Diret¢rio de sa¡da: " + c-diretorio).

IF tt-param.l-itens THEN
    RUN pi-gera-itens.
IF tt-param.l-fornecedores THEN
    RUN pi-gera-fornecedores.
IF tt-param.l-item-fornec THEN
    RUN pi-gera-item-fornec.
IF tt-param.l-ordens THEN
    RUN pi-gera-ordens.

RUN pi-log (INPUT "Fim da extra‡Æo.").

IF l-log THEN
    OUTPUT STREAM s-log CLOSE.

RETURN "OK":U.

PROCEDURE pi-log:
    DEFINE INPUT PARAMETER p-mensagem AS CHARACTER NO-UNDO.
    IF l-log THEN
        PUT STREAM s-log UNFORMATTED
            STRING(TODAY, "99/99/9999") " " STRING(TIME, "HH:MM:SS") " - " p-mensagem SKIP.
END PROCEDURE.

PROCEDURE pi-publica:
    DEFINE INPUT PARAMETER p-arq-tmp   AS CHARACTER NO-UNDO.
    DEFINE INPUT PARAMETER p-arq-final AS CHARACTER NO-UNDO.

    OS-DELETE VALUE(p-arq-final).
    OS-RENAME VALUE(p-arq-tmp) VALUE(p-arq-final).

    IF OS-ERROR <> 0 THEN
        UNDO, THROW NEW Progress.Lang.AppError("Falha ao renomear " + p-arq-tmp + " para " + p-arq-final + " (OS-ERROR " + STRING(OS-ERROR) + ").", 1).
END PROCEDURE.

PROCEDURE pi-grava-bom:
    DEFINE INPUT PARAMETER p-arquivo AS CHARACTER NO-UNDO.
    DEFINE VARIABLE m-bom  AS MEMPTR    NO-UNDO.
    DEFINE VARIABLE l-erro AS LOGICAL   NO-UNDO.
    DEFINE VARIABLE c-erro AS CHARACTER NO-UNDO.

    SET-SIZE(m-bom) = 3.
    PUT-BYTE(m-bom, 1) = 239.
    PUT-BYTE(m-bom, 2) = 187.
    PUT-BYTE(m-bom, 3) = 191.

    COPY-LOB FROM m-bom TO FILE p-arquivo NO-ERROR.
    ASSIGN l-erro = ERROR-STATUS:ERROR
           c-erro = ERROR-STATUS:GET-MESSAGE(1).

    SET-SIZE(m-bom) = 0.

    IF l-erro THEN
        UNDO, THROW NEW Progress.Lang.AppError("Falha ao criar " + p-arquivo + ": " + c-erro, 1).
END PROCEDURE.

PROCEDURE pi-gera-itens:
    DEFINE VARIABLE c-arq-final AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-arq-tmp   AS CHARACTER NO-UNDO.
    DEFINE VARIABLE i-qtd       AS INTEGER   NO-UNDO.
    DEFINE VARIABLE c-desc-un   AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-desc-fm   AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-desc-ge   AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-compr-fab AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-situacao  AS CHARACTER NO-UNDO.

    ASSIGN c-arq-final = c-diretorio + "itens.csv"
           c-arq-tmp   = c-arq-final + ".tmp".

    RUN pi-grava-bom (INPUT c-arq-tmp).
    OUTPUT STREAM s-csv TO VALUE(c-arq-tmp) APPEND CONVERT TARGET "UTF-8".

    PUT STREAM s-csv UNFORMATTED
        "item"               c-delim
        "descricao_item"     c-delim
        "unidade"            c-delim
        "descricao_unidade"  c-delim
        "familia"            c-delim
        "descricao_familia"  c-delim
        "ge"                 c-delim
        "descricao_ge"       c-delim
        "comprado_fabricado" c-delim
        "situacao"           c-delim
        "comprador"          c-delim
        "class_fiscal"       c-delim
        "narrativa"          SKIP.

    FOR EACH item NO-LOCK
        BY item.it-codigo
        ON ERROR UNDO, THROW:

        FIND FIRST tab-unidade NO-LOCK
             WHERE tab-unidade.un = item.un NO-ERROR.
        FIND FIRST familia NO-LOCK
             WHERE familia.fm-codigo = item.fm-codigo NO-ERROR.
        FIND FIRST grup-estoque NO-LOCK
             WHERE grup-estoque.ge-codigo = item.ge-codigo NO-ERROR.

        ASSIGN c-desc-un   = IF AVAILABLE tab-unidade  THEN tab-unidade.descricao  ELSE ""
               c-desc-fm   = IF AVAILABLE familia      THEN familia.descricao      ELSE ""
               c-desc-ge   = IF AVAILABLE grup-estoque THEN grup-estoque.descricao ELSE ""
               c-compr-fab = IF item.compr-fabric = 1 THEN "Comprado"
                             ELSE IF item.compr-fabric = 2 THEN "Fabricado"
                             ELSE "".

        CASE item.cod-obsoleto:
            WHEN 1 THEN ASSIGN c-situacao = "Ativo".
            WHEN 2 THEN ASSIGN c-situacao = "Obsoleto Ordens Autom ticas".
            WHEN 3 THEN ASSIGN c-situacao = "Obsoleto Todas as Ordens".
            WHEN 4 THEN ASSIGN c-situacao = "Totalmente Obsoleto".
            OTHERWISE   ASSIGN c-situacao = "".
        END CASE.

        PUT STREAM s-csv UNFORMATTED
            fn-texto(item.it-codigo)    c-delim
            fn-texto(item.desc-item)    c-delim
            fn-texto(item.un)           c-delim
            fn-texto(c-desc-un)         c-delim
            fn-texto(item.fm-codigo)    c-delim
            fn-texto(c-desc-fm)         c-delim
            fn-inteiro(item.ge-codigo)  c-delim
            fn-texto(c-desc-ge)         c-delim
            fn-texto(c-compr-fab)       c-delim
            fn-texto(c-situacao)        c-delim
            fn-texto(item.cod-comprado) c-delim
            fn-texto(item.class-fiscal) c-delim
            fn-texto(item.narrativa)    SKIP.

        ASSIGN i-qtd = i-qtd + 1.
    END.

    OUTPUT STREAM s-csv CLOSE.

    RUN pi-publica (INPUT c-arq-tmp, INPUT c-arq-final).
    RUN pi-log (INPUT "itens.csv gerado com " + STRING(i-qtd) + " registros.").

    CATCH e-erro AS Progress.Lang.Error:
        OUTPUT STREAM s-csv CLOSE.
        OS-DELETE VALUE(c-arq-tmp).
        RUN pi-log (INPUT "ERRO ao gerar itens.csv: " + fn-msg-erro(e-erro)).
    END CATCH.
END PROCEDURE.

PROCEDURE pi-gera-fornecedores:
    DEFINE VARIABLE c-arq-final AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-arq-tmp   AS CHARACTER NO-UNDO.
    DEFINE VARIABLE i-qtd       AS INTEGER   NO-UNDO.
    DEFINE VARIABLE c-natureza  AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-desc-gr   AS CHARACTER NO-UNDO.
    DEFINE VARIABLE h-emitente  AS HANDLE    NO-UNDO.

    ASSIGN c-arq-final = c-diretorio + "fornecedores.csv"
           c-arq-tmp   = c-arq-final + ".tmp"
           h-emitente  = BUFFER emitente:HANDLE.

    RUN pi-grava-bom (INPUT c-arq-tmp).
    OUTPUT STREAM s-csv TO VALUE(c-arq-tmp) APPEND CONVERT TARGET "UTF-8".

    PUT STREAM s-csv UNFORMATTED
        "cod_emitente"      c-delim
        "nome_abrev"        c-delim
        "nome"              c-delim
        "nome_fantasia"     c-delim
        "natureza"          c-delim
        "cnpj"              c-delim
        "ins_estadual"      c-delim
        "email"             c-delim
        "email_nfe"         c-delim
        "telefone_1"        c-delim
        "ramal_1"           c-delim
        "telefone_2"        c-delim
        "ramal_2"           c-delim
        "telefax"           c-delim
        "contato"           c-delim
        "gr_forn"           c-delim
        "descricao_gr_forn" c-delim
        "endereco"          c-delim
        "bairro"            c-delim
        "cidade"            c-delim
        "estado"            c-delim
        "cep"               c-delim
        "pais"              c-delim
        "data_implant"      c-delim
        "dt_atualiza"       SKIP.

    FOR EACH emitente NO-LOCK
       WHERE emitente.identific <> 1
       BY emitente.cod-emitente
       ON ERROR UNDO, THROW:

        FIND FIRST grupo-fornec NO-LOCK
             WHERE grupo-fornec.cod-gr-forn = emitente.cod-gr-forn NO-ERROR.

        ASSIGN c-desc-gr = IF AVAILABLE grupo-fornec THEN grupo-fornec.descricao ELSE "".

        CASE emitente.natureza:
            WHEN 1 THEN ASSIGN c-natureza = "Pessoa F¡sica".
            WHEN 2 THEN ASSIGN c-natureza = "Pessoa Jur¡dica".
            WHEN 3 THEN ASSIGN c-natureza = "Estrangeiro".
            WHEN 4 THEN ASSIGN c-natureza = "Trading".
            OTHERWISE   ASSIGN c-natureza = "".
        END CASE.

        PUT STREAM s-csv UNFORMATTED
            fn-inteiro(emitente.cod-emitente)             c-delim
            fn-texto(emitente.nome-abrev)                 c-delim
            fn-texto(emitente.nome-emit)                  c-delim
            fn-texto(emitente.nom-fantasia)               c-delim
            fn-texto(c-natureza)                          c-delim
            fn-texto(IF emitente.natureza = 1 OR emitente.natureza = 2
                     THEN fn-cnpj-cpf(emitente.cgc)
                     ELSE emitente.cgc)                   c-delim
            fn-texto(emitente.ins-estadual)               c-delim
            fn-texto(emitente.e-mail)                     c-delim
            fn-texto(emitente.cod-email-nfe)              c-delim
            fn-texto(fn-campo(h-emitente, "telefone", 1)) c-delim
            fn-texto(fn-campo(h-emitente, "ramal", 1))    c-delim
            fn-texto(fn-campo(h-emitente, "telefone", 2)) c-delim
            fn-texto(fn-campo(h-emitente, "ramal", 2))    c-delim
            fn-texto(fn-campo(h-emitente, "telefax", 1))  c-delim
            fn-texto(fn-campo(h-emitente, "contato", 1))  c-delim
            fn-inteiro(emitente.cod-gr-forn)              c-delim
            fn-texto(c-desc-gr)                           c-delim
            fn-texto(emitente.endereco)                   c-delim
            fn-texto(emitente.bairro)                     c-delim
            fn-texto(emitente.cidade)                     c-delim
            fn-texto(emitente.estado)                     c-delim
            fn-texto(emitente.cep)                        c-delim
            fn-texto(emitente.pais)                       c-delim
            fn-data-iso(emitente.data-implant)            c-delim
            fn-data-iso(emitente.dt-atualiza)             SKIP.

        ASSIGN i-qtd = i-qtd + 1.
    END.

    OUTPUT STREAM s-csv CLOSE.

    RUN pi-publica (INPUT c-arq-tmp, INPUT c-arq-final).
    RUN pi-log (INPUT "fornecedores.csv gerado com " + STRING(i-qtd) + " registros.").

    CATCH e-erro AS Progress.Lang.Error:
        OUTPUT STREAM s-csv CLOSE.
        OS-DELETE VALUE(c-arq-tmp).
        RUN pi-log (INPUT "ERRO ao gerar fornecedores.csv: " + fn-msg-erro(e-erro)).
    END CATCH.
END PROCEDURE.

PROCEDURE pi-gera-item-fornec:
    DEFINE VARIABLE c-arq-final    AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-arq-tmp      AS CHARACTER NO-UNDO.
    DEFINE VARIABLE i-qtd          AS INTEGER   NO-UNDO.
    DEFINE VARIABLE c-nome-abrev   AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-nome         AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-desc-item    AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-un           AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-desc-un      AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-desc-un-forn AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-cond-pagto   AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-reprog       AS CHARACTER NO-UNDO.

    ASSIGN c-arq-final = c-diretorio + "item_fornecedor.csv"
           c-arq-tmp   = c-arq-final + ".tmp".

    RUN pi-grava-bom (INPUT c-arq-tmp).
    OUTPUT STREAM s-csv TO VALUE(c-arq-tmp) APPEND CONVERT TARGET "UTF-8".

    PUT STREAM s-csv UNFORMATTED
        "cod_emitente"                 c-delim
        "nome_abrev"                   c-delim
        "nome"                         c-delim
        "item"                         c-delim
        "descricao_item"               c-delim
        "unidade"                      c-delim
        "descricao_unidade"            c-delim
        "item_fornecedor"              c-delim
        "unidade_fornecedor"           c-delim
        "descricao_unidade_fornecedor" c-delim
        "fator_conversao"              c-delim
        "num_casa_dec"                 c-delim
        "tempo_ressup"                 c-delim
        "ativo"                        c-delim
        "lote_minimo"                  c-delim
        "lote_multiplo"                c-delim
        "perc_compra"                  c-delim
        "cotacao_automatica"           c-delim
        "cd_pag"                       c-delim
        "cond_pagto"                   c-delim
        "classe_repro"                 c-delim
        "descricao_classe_repro"       SKIP.

    FOR EACH item-fornec NO-LOCK
       WHERE item-fornec.ativo = YES
       BY item-fornec.cod-emitente
       BY item-fornec.it-codigo
       ON ERROR UNDO, THROW:

        FIND FIRST emitente NO-LOCK
             WHERE emitente.cod-emitente = item-fornec.cod-emitente NO-ERROR.
        FIND FIRST item NO-LOCK
             WHERE item.it-codigo = item-fornec.it-codigo NO-ERROR.

        ASSIGN c-nome-abrev   = IF AVAILABLE emitente THEN emitente.nome-abrev ELSE "DESCONHECIDO"
               c-nome         = IF AVAILABLE emitente THEN emitente.nome-emit  ELSE "DESCONHECIDO"
               c-desc-item    = IF AVAILABLE item THEN item.desc-item ELSE ""
               c-un           = IF AVAILABLE item THEN item.un        ELSE ""
               c-desc-un      = ""
               c-desc-un-forn = ""
               c-cond-pagto   = "".

        FIND FIRST tab-unidade NO-LOCK
             WHERE tab-unidade.un = c-un NO-ERROR.
        IF AVAILABLE tab-unidade THEN
            ASSIGN c-desc-un = tab-unidade.descricao.

        FIND FIRST tab-unidade NO-LOCK
             WHERE tab-unidade.un = item-fornec.unid-med-for NO-ERROR.
        IF AVAILABLE tab-unidade THEN
            ASSIGN c-desc-un-forn = tab-unidade.descricao.

        FIND FIRST cond-pagto NO-LOCK
             WHERE cond-pagto.cod-cond-pag = item-fornec.cod-cond-pag NO-ERROR.
        IF AVAILABLE cond-pagto THEN
            ASSIGN c-cond-pagto = cond-pagto.descricao.

        CASE item-fornec.classe-repro:
            WHEN 1 THEN ASSIGN c-reprog = "Antecipa/Prorroga".
            WHEN 2 THEN ASSIGN c-reprog = "Prorroga".
            WHEN 3 THEN ASSIGN c-reprog = "Antecipa".
            WHEN 4 THEN ASSIGN c-reprog = "NÆo Reprograma".
            OTHERWISE   ASSIGN c-reprog = "".
        END CASE.

        PUT STREAM s-csv UNFORMATTED
            fn-inteiro(item-fornec.cod-emitente)     c-delim
            fn-texto(c-nome-abrev)                   c-delim
            fn-texto(c-nome)                         c-delim
            fn-texto(item-fornec.it-codigo)          c-delim
            fn-texto(c-desc-item)                    c-delim
            fn-texto(c-un)                           c-delim
            fn-texto(c-desc-un)                      c-delim
            fn-texto(item-fornec.item-do-forn)       c-delim
            fn-texto(item-fornec.unid-med-for)       c-delim
            fn-texto(c-desc-un-forn)                 c-delim
            fn-decimal(item-fornec.fator-conver)     c-delim
            fn-inteiro(item-fornec.num-casa-dec)     c-delim
            fn-inteiro(item-fornec.tempo-ressup)     c-delim
            fn-texto(fn-logico(item-fornec.ativo))   c-delim
            fn-decimal(item-fornec.lote-minimo)      c-delim
            fn-decimal(item-fornec.lote-mul-for)     c-delim
            fn-inteiro(item-fornec.perc-compra)      c-delim
            fn-texto(fn-logico(item-fornec.cot-aut)) c-delim
            fn-inteiro(item-fornec.cod-cond-pag)     c-delim
            fn-texto(c-cond-pagto)                   c-delim
            fn-inteiro(item-fornec.classe-repro)     c-delim
            fn-texto(c-reprog)                       SKIP.

        ASSIGN i-qtd = i-qtd + 1.
    END.

    OUTPUT STREAM s-csv CLOSE.

    RUN pi-publica (INPUT c-arq-tmp, INPUT c-arq-final).
    RUN pi-log (INPUT "item_fornecedor.csv gerado com " + STRING(i-qtd) + " registros.").

    CATCH e-erro AS Progress.Lang.Error:
        OUTPUT STREAM s-csv CLOSE.
        OS-DELETE VALUE(c-arq-tmp).
        RUN pi-log (INPUT "ERRO ao gerar item_fornecedor.csv: " + fn-msg-erro(e-erro)).
    END CATCH.
END PROCEDURE.

PROCEDURE pi-gera-ordens:
    DEFINE VARIABLE c-arq-final    AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-arq-tmp      AS CHARACTER NO-UNDO.
    DEFINE VARIABLE i-qtd          AS INTEGER   NO-UNDO.
    DEFINE VARIABLE c-desc-moeda   AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-desc-item    AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-natureza     AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-situacao     AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-origem       AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-sit-parcela  AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-desc-ge      AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-desc-gr      AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-cond-pagto   AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-enviada      AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-trib-ipi     AS CHARACTER NO-UNDO.
    DEFINE VARIABLE l-converte     AS LOGICAL   NO-UNDO.
    DEFINE VARIABLE da-cotacao     AS DATE      NO-UNDO.
    DEFINE VARIABLE de-qtd-saldo   AS DECIMAL   NO-UNDO.
    DEFINE VARIABLE de-quantidade  AS DECIMAL   NO-UNDO.
    DEFINE VARIABLE de-valor-ipi   AS DECIMAL   NO-UNDO.
    DEFINE VARIABLE de-preco-unit  AS DECIMAL   NO-UNDO.
    DEFINE VARIABLE de-preco-merc  AS DECIMAL   NO-UNDO.
    DEFINE VARIABLE de-preco-total AS DECIMAL   NO-UNDO.

    ASSIGN c-arq-final = c-diretorio + "ordens_compra.csv"
           c-arq-tmp   = c-arq-final + ".tmp".

    FIND FIRST moeda NO-LOCK
         WHERE moeda.mo-codigo = 0 NO-ERROR.
    ASSIGN c-desc-moeda = IF AVAILABLE moeda THEN moeda.descricao ELSE "".

    RUN pi-grava-bom (INPUT c-arq-tmp).
    OUTPUT STREAM s-csv TO VALUE(c-arq-tmp) APPEND CONVERT TARGET "UTF-8".

    PUT STREAM s-csv UNFORMATTED
        "ordem"               c-delim
        "parcela"             c-delim
        "enviada"             c-delim
        "dt_entrega"          c-delim
        "dt_entrega_original" c-delim
        "item"                c-delim
        "descricao_item"      c-delim
        "unidade"             c-delim
        "familia"             c-delim
        "natureza"            c-delim
        "situacao_ordem"      c-delim
        "origem"              c-delim
        "dt_emissao"          c-delim
        "dep"                 c-delim
        "ge"                  c-delim
        "descricao_ge"        c-delim
        "estab"               c-delim
        "operacao"            c-delim
        "cd_pag"              c-delim
        "cond_pagto"          c-delim
        "unid_neg"            c-delim
        "moeda"               c-delim
        "requisitante"        c-delim
        "comprador_totvs"     c-delim
        "cod_emitente"        c-delim
        "nome_abrev_emitente" c-delim
        "gr_forn"             c-delim
        "descricao_gr_forn"   c-delim
        "contrato"            c-delim
        "conta"               c-delim
        "centro_custo"        c-delim
        "narrativa"           c-delim
        "quantidade"          c-delim
        "saldo_parcela"       c-delim
        "qtde_receb"          c-delim
        "preco_referencia"    c-delim
        "vlr_mercadoria"      c-delim
        "perc_icms"           c-delim
        "perc_ipi"            c-delim
        "trib_ipi"            c-delim
        "valor_ipi"           c-delim
        "total"               c-delim
        "situacao_parcela"    c-delim
        "data_criacao"        c-delim
        "data_atualiz"        c-delim
        "hora_atualiz"        c-delim
        "usuario"             SKIP.

    FOR EACH ordem-compra NO-LOCK
       WHERE (ordem-compra.situacao = 1 OR ordem-compra.situacao = 3 OR ordem-compra.situacao = 5)
         AND (ordem-compra.origem   = 1 OR ordem-compra.origem   = 2 OR ordem-compra.origem   = 3)
       BY ordem-compra.numero-ordem
       ON ERROR UNDO, THROW:

        FIND FIRST emitente NO-LOCK
             WHERE emitente.cod-emitente = ordem-compra.cod-emitente
               AND emitente.identific   <> 1 NO-ERROR.
        IF NOT AVAILABLE emitente THEN
            NEXT.

        FIND FIRST item NO-LOCK
             WHERE item.it-codigo = ordem-compra.it-codigo NO-ERROR.
        IF NOT AVAILABLE item THEN
            NEXT.

        FIND FIRST item-mat NO-LOCK
             WHERE item-mat.it-codigo = item.it-codigo NO-ERROR.
        FIND FIRST grup-estoque NO-LOCK
             WHERE grup-estoque.ge-codigo = item.ge-codigo NO-ERROR.
        FIND FIRST grupo-fornec NO-LOCK
             WHERE grupo-fornec.cod-gr-forn = emitente.cod-gr-forn NO-ERROR.
        FIND FIRST cond-pagto NO-LOCK
             WHERE cond-pagto.cod-cond-pag = ordem-compra.cod-cond-pag NO-ERROR.

        ASSIGN c-desc-item  = IF AVAILABLE item-mat AND item-mat.log-1 = YES
                              THEN SUBSTRING(ordem-compra.narrativa, 1, 40)
                              ELSE item.desc-item
               c-desc-ge    = IF AVAILABLE grup-estoque THEN grup-estoque.descricao ELSE ""
               c-desc-gr    = IF AVAILABLE grupo-fornec THEN grupo-fornec.descricao ELSE ""
               c-cond-pagto = IF AVAILABLE cond-pagto   THEN cond-pagto.descricao   ELSE "Condi‡Æo Pagto Espec¡fica"
               c-natureza   = {ininc/i01in274.i 04 ordem-compra.natureza}
               c-situacao   = {ininc/i02in274.i 04 ordem-compra.situacao}
               c-origem     = {ininc/i03in274.i 04 ordem-compra.origem}
               c-trib-ipi   = IF ordem-compra.codigo-ipi = YES THEN "I" ELSE "N"
               l-converte   = NO
               da-cotacao   = ?.

        IF ordem-compra.mo-codigo <> 0 THEN DO:
            FIND FIRST cotacao-item NO-LOCK
                 WHERE cotacao-item.numero-ordem = ordem-compra.numero-ordem
                   AND cotacao-item.cot-aprovada = YES NO-ERROR.
            IF AVAILABLE cotacao-item THEN
                ASSIGN l-converte = YES
                       da-cotacao = cotacao-item.data-cotacao.
        END.

        FOR EACH prazo-compra NO-LOCK
           WHERE prazo-compra.numero-ordem = ordem-compra.numero-ordem
           BY prazo-compra.parcela
           ON ERROR UNDO, THROW:

            ASSIGN de-qtd-saldo = prazo-compra.quant-saldo.

            IF ordem-compra.nr-contrato <> 0 THEN DO:
                FOR FIRST item-contrat NO-LOCK
                    WHERE item-contrat.nr-contrato  = ordem-compra.nr-contrato
                      AND item-contrat.num-seq-item = ordem-compra.num-seq-item:
                    IF item-contrat.ind-tipo-control = 1 THEN DO:
                        ASSIGN de-qtd-saldo = 0.
                        FOR EACH medicao-contrat NO-LOCK
                           WHERE medicao-contrat.nr-contrato  = item-contrat.nr-contrato
                             AND medicao-contrat.num-seq-item = item-contrat.num-seq-item
                             AND medicao-contrat.numero-ordem = ordem-compra.numero-ordem
                             AND NOT medicao-contrat.log-rec-medicao:
                            ASSIGN de-qtd-saldo = de-qtd-saldo + medicao-contrat.qtd-prevista.
                        END.
                    END.
                END.
            END.

            IF de-qtd-saldo <= 0 THEN
                NEXT.

            ASSIGN c-sit-parcela  = {ininc/i02in274.i 04 prazo-compra.situacao}
                   c-enviada      = IF SUBSTRING(prazo-compra.char-1, 1, 1) = "S" THEN "SIM" ELSE "NÇO"
                   de-quantidade  = MAXIMUM(prazo-compra.quantidade, 0)
                   de-valor-ipi   = fn_ajust_dec(((ordem-compra.preco-unit * ordem-compra.aliquota-ipi) / (100 + ordem-compra.aliquota-ipi)), ordem-compra.mo-codigo)
                   de-preco-unit  = ordem-compra.preco-unit - de-valor-ipi
                   de-preco-merc  = de-qtd-saldo * de-preco-unit
                   de-valor-ipi   = de-qtd-saldo * de-valor-ipi
                   de-preco-total = de-preco-merc + de-valor-ipi.

            IF l-converte THEN DO:
                RUN cdp/cd0812.p (INPUT ordem-compra.mo-codigo, INPUT 0, INPUT de-preco-unit,  INPUT da-cotacao, OUTPUT de-preco-unit).
                RUN cdp/cd0812.p (INPUT ordem-compra.mo-codigo, INPUT 0, INPUT de-preco-merc,  INPUT da-cotacao, OUTPUT de-preco-merc).
                RUN cdp/cd0812.p (INPUT ordem-compra.mo-codigo, INPUT 0, INPUT de-preco-total, INPUT da-cotacao, OUTPUT de-preco-total).
                RUN cdp/cd0812.p (INPUT ordem-compra.mo-codigo, INPUT 0, INPUT de-valor-ipi,   INPUT da-cotacao, OUTPUT de-valor-ipi).
                ASSIGN de-preco-unit  = IF de-preco-unit  = ? THEN 0 ELSE de-preco-unit
                       de-preco-merc  = IF de-preco-merc  = ? THEN 0 ELSE de-preco-merc
                       de-preco-total = IF de-preco-total = ? THEN 0 ELSE de-preco-total
                       de-valor-ipi   = IF de-valor-ipi   = ? THEN 0 ELSE de-valor-ipi.
            END.

            ASSIGN de-preco-total = fn_ajust_dec(de-preco-total, 0).

            PUT STREAM s-csv UNFORMATTED
                fn-inteiro(ordem-compra.numero-ordem)  c-delim
                fn-inteiro(prazo-compra.parcela)       c-delim
                fn-texto(c-enviada)                    c-delim
                fn-data-iso(prazo-compra.data-entrega) c-delim
                fn-data-iso(prazo-compra.data-orig)    c-delim
                fn-texto(ordem-compra.it-codigo)       c-delim
                fn-texto(c-desc-item)                  c-delim
                fn-texto(item.un)                      c-delim
                fn-texto(item.fm-codigo)               c-delim
                fn-texto(c-natureza)                   c-delim
                fn-texto(c-situacao)                   c-delim
                fn-texto(c-origem)                     c-delim
                fn-data-iso(ordem-compra.data-emissao) c-delim
                fn-texto(ordem-compra.dep-almoxar)     c-delim
                fn-inteiro(item.ge-codigo)             c-delim
                fn-texto(c-desc-ge)                    c-delim
                fn-texto(ordem-compra.cod-estabel)     c-delim
                fn-inteiro(ordem-compra.op-codigo)     c-delim
                fn-inteiro(ordem-compra.cod-cond-pag)  c-delim
                fn-texto(c-cond-pagto)                 c-delim
                fn-texto(ordem-compra.cod-unid-negoc)  c-delim
                fn-texto(c-desc-moeda)                 c-delim
                fn-texto(ordem-compra.requisitante)    c-delim
                fn-texto(ordem-compra.cod-comprado)    c-delim
                fn-inteiro(ordem-compra.cod-emitente)  c-delim
                fn-texto(emitente.nome-abrev)          c-delim
                fn-inteiro(emitente.cod-gr-forn)       c-delim
                fn-texto(c-desc-gr)                    c-delim
                fn-inteiro(ordem-compra.nr-contrato)   c-delim
                fn-texto(ordem-compra.ct-codigo)       c-delim
                fn-texto(ordem-compra.sc-codigo)       c-delim
                fn-texto(ordem-compra.narrativa)       c-delim
                fn-decimal(de-quantidade)              c-delim
                fn-decimal(de-qtd-saldo)               c-delim
                fn-decimal(prazo-compra.quant-receb)   c-delim
                fn-decimal(de-preco-unit)              c-delim
                fn-decimal(de-preco-merc)              c-delim
                fn-decimal(ordem-compra.aliquota-icm)  c-delim
                fn-decimal(ordem-compra.aliquota-ipi)  c-delim
                fn-texto(c-trib-ipi)                   c-delim
                fn-decimal(de-valor-ipi)               c-delim
                fn-decimal(de-preco-total)             c-delim
                fn-texto(c-sit-parcela)                c-delim
                fn-data-iso(ordem-compra.dat-ordem)    c-delim
                fn-data-iso(ordem-compra.data-atualiz) c-delim
                fn-texto(ordem-compra.hora-atualiz)    c-delim
                fn-texto(ordem-compra.usuario)         SKIP.

            ASSIGN i-qtd = i-qtd + 1.
        END.
    END.

    OUTPUT STREAM s-csv CLOSE.

    RUN pi-publica (INPUT c-arq-tmp, INPUT c-arq-final).
    RUN pi-log (INPUT "ordens_compra.csv gerado com " + STRING(i-qtd) + " registros.").

    CATCH e-erro AS Progress.Lang.Error:
        OUTPUT STREAM s-csv CLOSE.
        OS-DELETE VALUE(c-arq-tmp).
        RUN pi-log (INPUT "ERRO ao gerar ordens_compra.csv: " + fn-msg-erro(e-erro)).
    END CATCH.
END PROCEDURE.
