/* =========================================================
   api_saldo_reposicaoRP.p - Regras de Negócio
   Relatório de Saldo de Estoque e Reposição (dep. PRP) - CASP

   Baseado 1:1 na lógica de dados do escp9955RP.p, com estas
   diferenças deliberadas:
   - FIND FIRST item-uni-estab agora usa NO-LOCK (o original não usava
     NO-LOCK nesse FIND específico, o que deixava um share-lock aberto
     sem necessidade).
   - Adiciona filtro opcional por it_codigo / desc_item / cod_localiz.
   - Grão da consulta agora é ITEM + LOCALIZAÇÃO: cada saldo-estoq do
     item dentro do PRP vira sua própria linha na saída, com a
     quantidade daquela localização específica (qtd_localizacao). Os
     campos de item (desc_item, saldo_geral, ordens etc.) se repetem
     em todas as linhas do mesmo item.
   - tt_retorno.qtd_itens conta ITENS distintos, não linhas (um item
     com 3 localizações gera 3 linhas mas conta 1 item).
   ========================================================= */

{include/api_saldo_reposicao.i}

PROCEDURE pi-listarSaldoReposicao:
    DEFINE INPUT  PARAMETER TABLE FOR tt_filtro.
    DEFINE OUTPUT PARAMETER TABLE FOR tt_saldo_reposicao.
    DEFINE OUTPUT PARAMETER TABLE FOR tt_retorno.

    DEFINE VARIABLE c-filtro-item    AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-filtro-desc    AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-filtro-localiz AS CHARACTER NO-UNDO.

    DEFINE VARIABLE c-ordens-compra    AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-ordens-prod      AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-pedidos-separados AS CHARACTER NO-UNDO.

    DEFINE VARIABLE d-saldo-prp     AS DECIMAL   NO-UNDO INITIAL 0.
    DEFINE VARIABLE d-saldo-geral   AS DECIMAL   NO-UNDO INITIAL 0.

    DEFINE VARIABLE l-tem-localiz-valida AS LOGICAL NO-UNDO. /* item tem >=1 localização batendo o filtro */
    DEFINE VARIABLE l-criou-linha        AS LOGICAL NO-UNDO. /* controla o fallback "sem localização" */
    DEFINE VARIABLE l-tem-separacao      AS LOGICAL NO-UNDO. /* item tem >=1 saldo em SEPARACAO_PRP - evita consultar es-ped-item-separ à toa */
    DEFINE VARIABLE i-qtd-itens          AS INTEGER NO-UNDO INITIAL 0.

    DEFINE VARIABLE c-desc-item-item AS CHARACTER NO-UNDO. /* descrição/campos do item, resolvidos 1x */
    DEFINE VARIABLE c-nr-linha       AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-obtencao       AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-un             AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-deposito-pad   AS CHARACTER NO-UNDO.

    EMPTY TEMP-TABLE tt_saldo_reposicao.
    EMPTY TEMP-TABLE tt_retorno.

    /* Normaliza o filtro recebido (maiúsculo + sem espaços nas pontas) */
    FIND FIRST tt_filtro NO-LOCK NO-ERROR.
    IF AVAILABLE tt_filtro THEN
        ASSIGN
            c-filtro-item    = CAPS(TRIM(tt_filtro.it_codigo))
            c-filtro-desc    = CAPS(TRIM(tt_filtro.desc_item))
            c-filtro-localiz = CAPS(TRIM(tt_filtro.cod_localiz)).

    /* =====================================================================
       BLOCO PRINCIPAL - mesma varredura do escp9955RP.p (es-item-local
       pelo depósito PRP), com o filtro de item aplicado já no WHERE para
       aproveitar o índice existente e não trazer registro à toa.
       ===================================================================== */
    FOR EACH es-item-local NO-LOCK
       WHERE es-item-local.cod-depos = "PRP"
         AND (c-filtro-item = "" OR es-item-local.it-codigo BEGINS c-filtro-item):

        FIND FIRST item NO-LOCK
             WHERE item.it-codigo = es-item-local.it-codigo NO-ERROR.

        IF NOT AVAILABLE item THEN NEXT.

        /* Filtro por descrição - não há índice para "contém", então só
           entra aqui depois de já termos restringido por depósito/item */
        IF c-filtro-desc <> "" AND INDEX(CAPS(item.desc-item), c-filtro-desc) = 0 THEN NEXT.

        ASSIGN
            c-ordens-compra       = ""
            c-ordens-prod         = ""
            c-pedidos-separados   = ""
            d-saldo-prp           = 0
            d-saldo-geral         = 0
            l-tem-separacao       = NO
            l-tem-localiz-valida  = (c-filtro-localiz = "").

        /* PASSO 1 - soma saldo PRP/geral e verifica se existe alguma
           localização que bata com o filtro (sem criar linha ainda) */
        FOR EACH saldo-estoq FIELDS(qtidade-atu cod-depos cod-localiz) NO-LOCK
           WHERE saldo-estoq.it-codigo = es-item-local.it-codigo:

            ASSIGN d-saldo-geral = d-saldo-geral + saldo-estoq.qtidade-atu.

            IF saldo-estoq.cod-depos = "PRP" THEN DO:
                ASSIGN d-saldo-prp = d-saldo-prp + saldo-estoq.qtidade-atu.

                IF saldo-estoq.cod-localiz = "SEPARACAO_PRP" THEN
                    ASSIGN l-tem-separacao = YES.

                IF c-filtro-localiz <> "" AND saldo-estoq.cod-localiz BEGINS c-filtro-localiz THEN
                    ASSIGN l-tem-localiz-valida = YES.
            END.
        END.

        /* Filtrou por localização e o item não tem nenhuma que bata -> pula o item inteiro */
        IF NOT l-tem-localiz-valida THEN NEXT.

        /* Ordens de Compra pendentes no PRP (Situação <= 3) - igual ao original */
        FOR EACH ordem-compra FIELDS(numero-ordem) NO-LOCK
           WHERE ordem-compra.it-codigo   = es-item-local.it-codigo
             AND ordem-compra.dep-almoxar = es-item-local.cod-depos
             AND ordem-compra.situacao   <= 3:

            ASSIGN c-ordens-compra = c-ordens-compra + STRING(ordem-compra.numero-ordem) + ", ".
        END.

        IF c-ordens-compra <> "" THEN
            ASSIGN c-ordens-compra = RIGHT-TRIM(c-ordens-compra, ", ").

        /* Ordens de Produção ativas no PRP (Estado < 7) - igual ao original */
        FOR EACH ord-prod FIELDS(nr-ord-produ) NO-LOCK
           WHERE ord-prod.it-codigo = es-item-local.it-codigo
             AND ord-prod.cod-depos = es-item-local.cod-depos
             AND ord-prod.estado    < 7:

            ASSIGN c-ordens-prod = c-ordens-prod + STRING(ord-prod.nr-ord-produ) + ", ".
        END.

        IF c-ordens-prod <> "" THEN
            ASSIGN c-ordens-prod = RIGHT-TRIM(c-ordens-prod, ", ").

        /* Pedidos com saldo já separado (es-ped-item-separ) - só consulta
           quando o item TEM saldo em SEPARACAO_PRP (l-tem-separacao, já
           verificado no PASSO 1); rodar isso pra todo item do relatório
           deixava a consulta bem mais lenta à toa. Um mesmo cliente+pedido
           pode ter várias linhas em es-ped-item-separ (por
           sequência/embalagem), então agrupa por nome-abrev+nr-pedcli pra
           não repetir o mesmo pedido na lista. */
        IF l-tem-separacao THEN DO:
            FOR EACH es-ped-item-separ FIELDS(nome-abrev nr-pedcli it-codigo qt-separada) NO-LOCK
               WHERE es-ped-item-separ.it-codigo = es-item-local.it-codigo
                 AND es-ped-item-separ.qt-separada > 0
               BREAK BY es-ped-item-separ.nome-abrev
                     BY es-ped-item-separ.nr-pedcli:

                IF FIRST-OF(es-ped-item-separ.nr-pedcli) THEN
                    ASSIGN c-pedidos-separados = c-pedidos-separados +
                        es-ped-item-separ.nome-abrev + " - " + es-ped-item-separ.nr-pedcli + ", ".
            END.

            IF c-pedidos-separados <> "" THEN
                ASSIGN c-pedidos-separados = RIGHT-TRIM(c-pedidos-separados, ", ").
        END.

        /* NO-LOCK adicionado aqui de propósito (ver comentário no topo do arquivo) */
        FIND FIRST item-uni-estab NO-LOCK
             WHERE item-uni-estab.it-codigo = es-item-local.it-codigo NO-ERROR.

        ASSIGN
            c-nr-linha     = (IF AVAILABLE item-uni-estab THEN STRING(item-uni-estab.nr-linha) ELSE "")
            c-obtencao     = (IF item.compr-fabric = 1 THEN "Comprado" ELSE "Fabricado")
            c-un           = item.un
            c-deposito-pad = item.deposito-pad
            l-criou-linha  = NO.

        /* PASSO 2 - agora sim, uma linha por localização que bate o filtro */
        FOR EACH saldo-estoq FIELDS(qtidade-atu cod-depos cod-localiz) NO-LOCK
           WHERE saldo-estoq.it-codigo = es-item-local.it-codigo
             AND saldo-estoq.cod-depos = "PRP"
             AND (c-filtro-localiz = "" OR saldo-estoq.cod-localiz BEGINS c-filtro-localiz):

            /* "Localização fantasma": registro de saldo-estoq com localização em
               branco e quantidade zero. Só descarta quando o item TEM saldo de
               verdade em alguma localização (d-saldo-prp <> 0) - senão o item
               desapareceria do relatório por completo. */
            IF TRIM(saldo-estoq.cod-localiz) = "" AND saldo-estoq.qtidade-atu = 0 AND d-saldo-prp <> 0 THEN NEXT.

            CREATE tt_saldo_reposicao.
            ASSIGN
                tt_saldo_reposicao.it_codigo       = item.it-codigo
                tt_saldo_reposicao.desc_item       = item.desc-item
                tt_saldo_reposicao.nr_linha        = c-nr-linha
                tt_saldo_reposicao.obtencao        = c-obtencao
                tt_saldo_reposicao.un              = c-un
                tt_saldo_reposicao.cod_localiz     = saldo-estoq.cod-localiz
                tt_saldo_reposicao.qtd_localizacao = saldo-estoq.qtidade-atu
                tt_saldo_reposicao.saldo_prp       = d-saldo-prp
                tt_saldo_reposicao.saldo_geral     = d-saldo-geral
                tt_saldo_reposicao.deposito_pad    = c-deposito-pad
                tt_saldo_reposicao.qt_max          = es-item-local.qt-max
                tt_saldo_reposicao.qt_rep          = es-item-local.qt-rep
                tt_saldo_reposicao.ordens_compra   = c-ordens-compra
                tt_saldo_reposicao.ordens_prod     = c-ordens-prod
                tt_saldo_reposicao.pedidos_separados = (IF saldo-estoq.cod-localiz = "SEPARACAO_PRP"
                                                          THEN c-pedidos-separados ELSE "").

            ASSIGN l-criou-linha = YES.
        END.

        /* Item sem nenhum saldo-estoq no PRP (sem lote/localização) - só cai
           aqui quando não há filtro de localização, já que com filtro o item
           teria sido descartado lá em cima. Mantém o item visível mesmo
           sem estoque físico, igual ao relatório original fazia. */
        IF NOT l-criou-linha THEN DO:
            CREATE tt_saldo_reposicao.
            ASSIGN
                tt_saldo_reposicao.it_codigo       = item.it-codigo
                tt_saldo_reposicao.desc_item       = item.desc-item
                tt_saldo_reposicao.nr_linha        = c-nr-linha
                tt_saldo_reposicao.obtencao        = c-obtencao
                tt_saldo_reposicao.un              = c-un
                tt_saldo_reposicao.cod_localiz     = "-"
                tt_saldo_reposicao.qtd_localizacao = 0
                tt_saldo_reposicao.saldo_prp       = d-saldo-prp
                tt_saldo_reposicao.saldo_geral     = d-saldo-geral
                tt_saldo_reposicao.deposito_pad    = c-deposito-pad
                tt_saldo_reposicao.qt_max          = es-item-local.qt-max
                tt_saldo_reposicao.qt_rep          = es-item-local.qt-rep
                tt_saldo_reposicao.ordens_compra   = c-ordens-compra
                tt_saldo_reposicao.ordens_prod     = c-ordens-prod.
        END.

        ASSIGN i-qtd-itens = i-qtd-itens + 1.
    END.

    CREATE tt_retorno.
    ASSIGN
        tt_retorno.cod_erro  = 0
        tt_retorno.desc_erro = "OK"
        tt_retorno.qtd_itens = i-qtd-itens.

END PROCEDURE.
