/********************************************************************************
** Copyright DATASUL S.A. (1997)
** Todos os Direitos Reservados.
**
** Este fonte e de propriedade exclusiva da DATASUL, sua reproducao
** parcial ou total por qualquer meio, so podera ser feita mediante
** autorizacao expressa.
*******************************************************************************/
{include/i-prgvrs.i CC0415E 2.00.00.004 } /*** "010004" ***/

&IF "{&EMSFND_VERSION}" >= "1.00" &THEN
    {include/i-license-manager.i cc0415e MCC}
&ENDIF

DEFINE BUFFER empresa for mgcad.empresa.


{include/i_fnctrad.i}
/******************************************************************************
**  Programa: cc0415e.p
**  Data....: Abril de 2017
**  Objetivo: Relat¢rio de Ordem de Compra - Excel
**  Vers∆o..: 1.00.000 - Luiz Schroeder
******************************************************************************/
{cdp/cdcfgmat.i}

{ccp/escc0415.i}  /* Definiá∆o tt-param tt-digita e tt-raw-digita */
{ccp/escc0415.i2} /* Definiá∆o de vari†veis e form's */
{cep/ce1234.i}  /* Validaá∆o Decimais */

DEF INPUT PARAM  raw-param AS RAW NO-UNDO.
DEF INPUT PARAM  table FOR tt-raw-digita.

DEFINE TEMP-TABLE tt-param-planilha NO-UNDO
   FIELD descricao AS CHARACTER
   FIELD valor AS CHARACTER.

{include/i-rpvar.i}

CREATE tt-param.
RAW-TRANSFER raw-param TO tt-param. 

DEF VAR lb-total-ordem-clas AS CHAR     NO-UNDO.
DEF VAR lb-total-saldo-clas AS CHAR     NO-UNDO.
DEF VAR lb-destino          AS CHAR     NO-UNDO.
DEF VAR lb-classifica       AS CHAR     NO-UNDO.
DEF VAR lb-estab            AS CHAR     NO-UNDO.
DEF VAR lb-descricao-item   AS CHAR     NO-UNDO.
DEF VAR lb-descricao-ge     AS CHAR     NO-UNDO.
DEF VAR lb-descricao-gf     AS CHAR     NO-UNDO.
DEF VAR lb-descricao-ct     AS CHAR     NO-UNDO.
DEF VAR lb-descricao-cc     AS CHAR     NO-UNDO.
DEF VAR lb-descricao-cp     AS CHAR     NO-UNDO.
DEF VAR lb-descricao-estab  AS CHAR     NO-UNDO.
DEF VAR lb-descricao-un     AS CHAR     NO-UNDO.
DEF VAR lb-dt-entrega       AS CHAR     NO-UNDO.
DEF VAR lb-item             AS CHAR     NO-UNDO.
DEF VAR lb-un               AS CHAR     NO-UNDO.
DEF VAR lb-familia          AS CHAR     NO-UNDO.
DEF VAR lb-ordem            AS CHAR     NO-UNDO.
DEF VAR lb-pedido           AS CHAR     NO-UNDO.
DEF VAR lb-natureza         AS CHAR     NO-UNDO.
DEF VAR lb-situacao-ordem   AS CHAR     NO-UNDO.
DEF VAR lb-origem           AS CHAR     NO-UNDO.
DEF VAR lb-dt-emissao       AS CHAR     NO-UNDO.
DEF VAR lb-depos            AS CHAR     NO-UNDO.
DEF VAR lb-ge               AS CHAR     NO-UNDO.
DEF VAR lb-local-entr       AS CHAR     NO-UNDO.
DEF VAR lb-operac           AS CHAR     NO-UNDO.
DEF VAR lb-cond-pagto       AS CHAR     NO-UNDO.
DEF VAR lb-moeda            AS CHAR     NO-UNDO.
DEF VAR lb-requis           AS CHAR     NO-UNDO.
DEF VAR lb-comprador        AS CHAR     NO-UNDO.
DEF VAR lb-emit             AS CHAR     NO-UNDO.
DEF VAR lb-nome-emit        AS CHAR     NO-UNDO.
DEF VAR lb-gr-forn          AS CHAR     NO-UNDO.
DEF VAR lb-processo         AS CHAR     NO-UNDO.
DEF VAR lb-contrat          AS CHAR     NO-UNDO.
DEF VAR lb-conta            AS CHAR     NO-UNDO.
DEF VAR lb-ccusto           AS CHAR     NO-UNDO.
DEF VAR lb-nar-ordem        AS CHAR     NO-UNDO.
DEF VAR lb-nar-item         AS CHAR     NO-UNDO.
DEF VAR lb-parcela          AS CHAR     NO-UNDO.
DEF VAR lb-prazo-compra-enviada AS CHAR     NO-UNDO.
DEF VAR lb-qtd              AS CHAR     NO-UNDO.
DEF VAR lb-saldo            AS CHAR     NO-UNDO.
DEF VAR lb-qtd-receb        AS CHAR     NO-UNDO.
DEF VAR lb-preco-unit       AS CHAR     NO-UNDO.
DEF VAR lb-val-mercad       AS CHAR     NO-UNDO.
DEF VAR lb-perc-icms        AS CHAR     NO-UNDO.
DEF VAR lb-perc-ipi         AS CHAR     NO-UNDO.
DEF VAR lb-trib-ipi         AS CHAR     NO-UNDO.
DEF VAR lb-val-ipi          AS CHAR     NO-UNDO.
DEF VAR lb-total            AS CHAR     NO-UNDO.
DEF VAR lb-sit              AS CHAR     NO-UNDO.
DEF VAR lb-saldo-aberto     AS CHAR     NO-UNDO.
DEF VAR lb-total-ordem      AS CHAR     NO-UNDO.
DEF VAR lb-unid-neg         AS CHAR     NO-UNDO.
DEF VAR lb-perc-rat         AS CHAR     NO-UNDO.
DEF VAR lb-tot-saldo-estab  AS CHAR     NO-UNDO.
DEF VAR lb-tot-ordem-estab  AS CHAR     NO-UNDO.
DEF VAR lb-tot-geral-saldo  AS CHAR     NO-UNDO.
DEF VAR lb-tot-geral-ordem  AS CHAR     NO-UNDO.
DEF VAR c-date-time         AS CHAR     NO-UNDO.
DEF VAR c-hora-arquivo      AS CHAR     NO-UNDO.
DEF VAR c-cabecalho         AS CHAR     NO-UNDO.
DEF VAR c-arquivo-excel     AS CHAR     NO-UNDO.
DEF VAR c-numero-ordem      AS CHAR     NO-UNDO.
DEF VAR c-desc-origem       AS CHAR     NO-UNDO.
DEF VAR c-desc-cond-pagto   AS CHAR     NO-UNDO.
DEF VAR c-desc-ge-codigo    AS CHAR     NO-UNDO.
DEF VAR c-desc-gr-forn      AS CHAR     NO-UNDO.
DEF VAR c-desc-unid-negoc   AS CHAR     NO-UNDO.
DEF VAR l-imprime           AS LOG      NO-UNDO.
DEF VAR l-totaliza-ordem    AS LOG      NO-UNDO.
DEF VAR l-totaliza-parcela  AS LOG      NO-UNDO.
DEF VAR l-totaliza2         AS LOG      NO-UNDO.
DEF VAR l-totaliza-estab    AS LOG      NO-UNDO.
DEF VAR l-totaliza-geral    AS LOG      NO-UNDO.
DEF VAR i-coluna            AS INT      NO-UNDO.
DEF VAR h-utapi033          AS HANDLE   NO-UNDO.

DEF BUFFER bf-unid-neg-ordem FOR unid-neg-ordem.

IF NOT VALID-HANDLE(h-utapi033) THEN 
    RUN utp/utapi033.p PERSISTENT SET h-utapi033.
IF NOT VALID-HANDLE(h_api_cta_ctbl) THEN 
    RUN prgint/utb/utb743za.py PERSISTENT SET h_api_cta_ctbl.
IF NOT VALID-HANDLE(h_api_ccusto) THEN 
    RUN prgint/utb/utb742za.py PERSISTENT SET h_api_ccusto.

FIND FIRST tt-param NO-LOCK NO-ERROR.
FIND FIRST moeda NO-LOCK 
    WHERE moeda.mo-codigo = tt-param.i-moeda NO-ERROR.
IF AVAIL moeda THEN 
    ASSIGN tt-param.c-desc-moeda = moeda.descricao
           c-desc-moeda          = moeda.descricao.
    
FOR EACH tt-raw-digita:
    CREATE tt-digita.
    RAW-TRANSFER tt-raw-digita.raw-digita TO tt-digita.
END.

ASSIGN l-fornecedor = CAN-FIND(FIRST tt-digita WHERE tt-digita.indicador = "fornecedor")
       l-comprador  = CAN-FIND(FIRST tt-digita WHERE tt-digita.indicador = "comprador").
       l-deposito   = CAN-FIND(FIRST tt-digita WHERE tt-digita.indicador = "deposito").

FIND FIRST param-global NO-LOCK NO-ERROR.
FIND usuar_mestre NO-LOCK 
    WHERE usuar_mestre.cod_usuario = tt-param.usuario NO-ERROR.

IF AVAIL param-global THEN DO:
   FIND FIRST empresa NO-LOCK
        WHERE empresa.ep-codigo = param-global.empresa-prin NO-ERROR.
END.

ASSIGN c-titulo-relat = "Listagem de Ordens de Compra" 
       c-sistema      = "COMPRAS".

&if "{&FNC_MULTI_IDIOMA}" = "Yes" AND '{&bf_mat_versao_ems}' >= '2.06' &then
    {utp/ut-liter.i Listagem_de_Ordens_de_Compra *}
    ASSIGN c-titulo-relat = RETURN-VALUE.
    {utp/ut-liter.i COMPRAS *}
    ASSIGN c-sistema = RETURN-VALUE.
&endif

ASSIGN c-empresa      = IF AVAIL empresa THEN empresa.razao-social ELSE ""
       c-date-time    = STRING(TODAY, "99/99/9999") + " " + STRING(TIME, "HH:MM:SS")
       c-cabecalho    = c-empresa + " - " + c-titulo-relat + " - " + c-date-time.

IF AVAIL tt-param THEN DO:

    {ccp/escc0415.i1} /* carrega temp-table com ordens a serem impressas*/

    CASE tt-param.i-classifica2:
    
        WHEN 1 THEN /* Nome Abreviado Fornecedor */
            ASSIGN lb-total-ordem-clas = "Total Ordem do Fornecedor"
                   lb-total-saldo-clas = "Total Saldo do Fornecedor".
        WHEN 2 THEN /* Fornecedor */
            ASSIGN lb-total-ordem-clas = "Total Ordem do Fornecedor"
                   lb-total-saldo-clas = "Total Saldo do Fornecedor".
        WHEN 3 THEN /* Grupo Fornecedor */
            ASSIGN lb-total-ordem-clas = "Total Ordem do Grupo do Fornecedor"
                   lb-total-saldo-clas = "Total Saldo do Grupo do Fornecedor".
        WHEN 4 THEN /* Grupo Estoque */
            ASSIGN lb-total-ordem-clas = "Total Ordem do Grupo de Estoque"
                   lb-total-saldo-clas = "Total Saldo do Grupo de Estoque".
        WHEN 5 THEN /* Fam°lia */
            ASSIGN lb-total-ordem-clas = "Total Ordem da Fam°lia"
                   lb-total-saldo-clas = "Total Saldo da Fam°lia".
        WHEN 6 THEN /* Comprador */
            ASSIGN lb-total-ordem-clas = "Total Ordem do Comprador"
                   lb-total-saldo-clas = "Total Saldo do Comprador".
        WHEN 7 THEN /* Comprador/Nome Abreviado/Pedido */
            ASSIGN lb-total-ordem-clas = "Total Ordem do Comprador"
                   lb-total-saldo-clas = "Total Saldo do Comprador".
        WHEN 8 THEN /* Requisitante */
            ASSIGN lb-total-ordem-clas = "Total Ordem do Requisitante"
                   lb-total-saldo-clas = "Total Saldo do Requisitante".
        WHEN 9 THEN /* Processo */
            ASSIGN lb-total-ordem-clas = "Total Ordem do Processo"
                   lb-total-saldo-clas = "Total Saldo do Processo".
        WHEN 10 THEN /* Dep¢sito */
            ASSIGN lb-total-ordem-clas = "Total Ordem do Dep¢sito"
                   lb-total-saldo-clas = "Total Saldo do Dep¢sito".
        WHEN 11 THEN /* Centro Custo */
            &IF '{&bf_mat_versao_ems}' >= '2.06' &THEN
                ASSIGN lb-total-ordem-clas = "Total Ordem do Centro de Custo"
                       lb-total-saldo-clas = "Total Saldo do Centro de Custo".
            &ELSE
                ASSIGN lb-total-ordem-clas = "Total Ordem do Dep¢sito"
                       lb-total-saldo-clas = "Total Saldo do Dep¢sito".
            &ENDIF
        WHEN 12 THEN /* Nenhum */
            ASSIGN lb-total-ordem-clas = "Total Ordem"  /* N∆o utilizado */
                   lb-total-saldo-clas = "Total Saldo". /* N∆o utilizado */
    
    END CASE.
    
    RUN pi-traduz-label (INPUT-OUTPUT lb-total-ordem-clas).
    RUN pi-traduz-label (INPUT-OUTPUT lb-total-saldo-clas).

    /* Traduz labels das colunas: */
    ASSIGN lb-estab             = "Estab"
           lb-descricao-item    = "Descriá∆o Item"
           lb-descricao-ge      = "Descriá∆o GE"
           lb-descricao-gf      = "Descriá∆o GF"
           lb-descricao-ct      = "Descriá∆o Conta"
           lb-descricao-cc      = "Descriá∆o Centro Custo"
           lb-descricao-cp      = "Descriá∆o Cond Pagto"
           lb-descricao-estab   = "Descriá∆o Estab"
           lb-descricao-un      = "Descriá∆o UN"
           lb-dt-entrega        = "Dt Entrega"
           lb-item              = "Item"
           lb-un                = "Un"
           lb-familia           = "Fam°lia"
           lb-ordem             = "Ordem"
           lb-pedido            = "Pedido"
           lb-natureza          = "Natureza"
           lb-situacao-ordem    = "Situaá∆o Ordem"
           lb-origem            = "Origem"
           lb-dt-emissao        = "Dt Emiss∆o"
           lb-depos             = "Dep"
           lb-ge                = "GE"
           lb-local-entr        = "L/Entr"
           lb-operac            = "Operaá∆o"
           lb-cond-pagto        = "Cd Pag"
           lb-moeda             = "Moeda"
           lb-requis            = "Requisitante"
           lb-comprador         = "Comprador"
           lb-emit              = "Emitente"
           lb-nome-emit         = "Nome Abrev"
           lb-gr-forn           = "Gr Forn"
           lb-processo          = "Processo"
           lb-contrat           = "Contrato"
           lb-conta             = "Conta"
           lb-ccusto            = "Centro Custo"
           lb-nar-ordem         = "Narrativa Ordem"
           lb-nar-item          = "Narrativa Item"
           lb-parcela           = "Parcela"
           lb-prazo-compra-enviada = "Enviada"
           lb-qtd               = "Quantidade"
           lb-saldo             = "Saldo Parcela"
           lb-qtd-receb         = "Qtde Receb"
           lb-preco-unit        = "Preáo Unit"
           lb-val-mercad        = "Vlr Mercadoria"
           lb-perc-icms         = "% ICMS"
           lb-perc-ipi          = "% IPI"
           lb-trib-ipi          = "Trib"
           lb-val-ipi           = "Valor IPI"
           lb-total             = "Total"
           lb-sit               = "Situaá∆o Parcela"
           lb-saldo-aberto      = "Saldo em Aberto"
           lb-total-ordem       = "Total da Ordem"
           lb-unid-neg          = "Unid Neg"
           lb-perc-rat          = "% Rateio"
          /* lb-tot-saldo-estab   = "Total Saldo Estab"
           lb-tot-ordem-estab   = "Total Ordens Estab"
           lb-tot-geral-saldo   = "Total Geral dos Saldos"
           lb-tot-geral-ordem   = "Total Geral das Ordens" */.

    RUN pi-traduz-label (INPUT-OUTPUT lb-estab).
    RUN pi-traduz-label (INPUT-OUTPUT lb-descricao-item).
    RUN pi-traduz-label (INPUT-OUTPUT lb-descricao-ge).
    RUN pi-traduz-label (INPUT-OUTPUT lb-descricao-gf).
    RUN pi-traduz-label (INPUT-OUTPUT lb-descricao-ct).
    RUN pi-traduz-label (INPUT-OUTPUT lb-descricao-cc).
    RUN pi-traduz-label (INPUT-OUTPUT lb-descricao-cp).
    RUN pi-traduz-label (INPUT-OUTPUT lb-descricao-estab).
    RUN pi-traduz-label (INPUT-OUTPUT lb-descricao-un).
    RUN pi-traduz-label (INPUT-OUTPUT lb-dt-entrega).
    RUN pi-traduz-label (INPUT-OUTPUT lb-item).
    RUN pi-traduz-label (INPUT-OUTPUT lb-un).
    RUN pi-traduz-label (INPUT-OUTPUT lb-familia).
    RUN pi-traduz-label (INPUT-OUTPUT lb-ordem).
    RUN pi-traduz-label (INPUT-OUTPUT lb-pedido).
    RUN pi-traduz-label (INPUT-OUTPUT lb-natureza).
    RUN pi-traduz-label (INPUT-OUTPUT lb-situacao-ordem).
    RUN pi-traduz-label (INPUT-OUTPUT lb-origem).
    RUN pi-traduz-label (INPUT-OUTPUT lb-dt-emissao).
    RUN pi-traduz-label (INPUT-OUTPUT lb-depos).
    RUN pi-traduz-label (INPUT-OUTPUT lb-ge).
    RUN pi-traduz-label (INPUT-OUTPUT lb-local-entr).
    RUN pi-traduz-label (INPUT-OUTPUT lb-operac).
    RUN pi-traduz-label (INPUT-OUTPUT lb-cond-pagto).
    RUN pi-traduz-label (INPUT-OUTPUT lb-unid-neg).
    RUN pi-traduz-label (INPUT-OUTPUT lb-moeda).
    RUN pi-traduz-label (INPUT-OUTPUT lb-requis).
    RUN pi-traduz-label (INPUT-OUTPUT lb-comprador).
    RUN pi-traduz-label (INPUT-OUTPUT lb-emit).
    RUN pi-traduz-label (INPUT-OUTPUT lb-nome-emit).
    RUN pi-traduz-label (INPUT-OUTPUT lb-gr-forn).
    RUN pi-traduz-label (INPUT-OUTPUT lb-processo).
    RUN pi-traduz-label (INPUT-OUTPUT lb-contrat).
    RUN pi-traduz-label (INPUT-OUTPUT lb-conta).
    RUN pi-traduz-label (INPUT-OUTPUT lb-ccusto).
    RUN pi-traduz-label (INPUT-OUTPUT lb-nar-ordem).
    RUN pi-traduz-label (INPUT-OUTPUT lb-nar-item).
    RUN pi-traduz-label (INPUT-OUTPUT lb-parcela).
    RUN pi-traduz-label (INPUT-OUTPUT lb-prazo-compra-enviada).
    RUN pi-traduz-label (INPUT-OUTPUT lb-qtd).
    RUN pi-traduz-label (INPUT-OUTPUT lb-saldo).
    RUN pi-traduz-label (INPUT-OUTPUT lb-qtd-receb).
    RUN pi-traduz-label (INPUT-OUTPUT lb-preco-unit).
    RUN pi-traduz-label (INPUT-OUTPUT lb-val-mercad).
    RUN pi-traduz-label (INPUT-OUTPUT lb-perc-icms).
    RUN pi-traduz-label (INPUT-OUTPUT lb-perc-ipi).
    RUN pi-traduz-label (INPUT-OUTPUT lb-trib-ipi).
    RUN pi-traduz-label (INPUT-OUTPUT lb-val-ipi).
    RUN pi-traduz-label (INPUT-OUTPUT lb-total).
    RUN pi-traduz-label (INPUT-OUTPUT lb-sit).
    RUN pi-traduz-label (INPUT-OUTPUT lb-saldo-aberto).
    RUN pi-traduz-label (INPUT-OUTPUT lb-total-ordem).
    RUN pi-traduz-label (INPUT-OUTPUT lb-perc-rat).
   /* RUN pi-traduz-label (INPUT-OUTPUT lb-tot-saldo-estab).
    RUN pi-traduz-label (INPUT-OUTPUT lb-tot-ordem-estab).
    RUN pi-traduz-label (INPUT-OUTPUT lb-tot-geral-saldo).
    RUN pi-traduz-label (INPUT-OUTPUT lb-tot-geral-ordem). */
    
    /* Imprime cabeáalho. */
    RUN imprimeColunas.
    
    /* Classifica por estabelecimento. */
    IF tt-param.i-classifica1 = 2 THEN DO:  
        CASE tt-param.i-classifica2:
            WHEN 1 THEN
                RUN classificaEstNomeAbrev.
            WHEN 2 THEN
                RUN classificaEstEmitente.
            WHEN 3 THEN
                RUN classificaEstGrFornec.
            WHEN 4 THEN
                RUN classificaEstGeCodigo.
            WHEN 5 THEN
                RUN classificaEstFamilia.
            WHEN 6 THEN
                RUN classificaEstComprador.
            WHEN 7 THEN
                RUN classificaEstCompNomePedido.
            WHEN 8 THEN
                RUN classificaEstRequisitante.
            WHEN 9 THEN
                RUN classificaEstProcesso.
            WHEN 10 THEN
                RUN classificaEstDeposito.
            WHEN 11 THEN
                RUN classificaEstCCusto.
            WHEN 12 THEN
                RUN classificaEstNenhum.
        END CASE.
    END.
    /* N∆o classifica por estabelecimento. */
    ELSE DO: 
        CASE tt-param.i-classifica2:
            WHEN 1 THEN
                RUN classificaGerNomeAbrev.
            WHEN 2 THEN
                RUN classificaGerEmitente.
            WHEN 3 THEN
                RUN classificaGerGrFornec.
            WHEN 4 THEN
                RUN classificaGerGeCodigo.
            WHEN 5 THEN
                RUN classificaGerFamilia.
            WHEN 6 THEN
                RUN classificaGerComprador.
            WHEN 7 THEN
                RUN classificaGerCompNomePedido.
            WHEN 8 THEN
                RUN classificaGerRequisitante.
            WHEN 9 THEN
                RUN classificaGerProcesso.
            WHEN 10 THEN
                RUN classificaGerDeposito.
            WHEN 11 THEN
                RUN classificaGerCCusto.
            WHEN 12 THEN
                RUN classificaGerNenhum.
        END CASE.
    END.

    ASSIGN c-hora-arquivo  = STRING(TODAY, "99999999") + "-" + REPLACE(STRING(TIME,"HH:MM:SS"), ":", "")
           c-arquivo-excel = SUBSTR(tt-param.arquivo, 1, R-INDEX(tt-param.arquivo, ".") - 1)
           c-arquivo-excel = c-arquivo-excel + "-" + c-hora-arquivo + ".xml".

    /* Cria aba parÉmetros. */
    IF tt-param.l-imprime-param THEN
        RUN imprimeParametros.

    /* Gera o relat¢rio Excel. */
    RUN piProcessa IN h-utapi033 (INPUT-OUTPUT c-arquivo-excel,
                                  INPUT "CC0415", 
                                  INPUT c-cabecalho).
    
END.

/* Fim do programa. */
IF VALID-HANDLE(h-utapi033) THEN 
    DELETE OBJECT h-utapi033.

IF VALID-HANDLE(h_api_cta_ctbl) THEN 
    DELETE OBJECT h_api_cta_ctbl.

IF VALID-HANDLE(h_api_ccusto) THEN 
    DELETE OBJECT h_api_ccusto.

/********************* Classificaá∆o por estabelecimento **********************/

PROCEDURE classificaEstNomeAbrev:
    
    CASE tt-param.i-classifica3:
        WHEN 1 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 2 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.nome-abrev" &clas4="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 3 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.nome-abrev" &clas4="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 4 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.nome-abrev" &clas4="by tt-impr-ordem.data-emissao"  &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 5 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.nome-abrev" &clas4="by tt-impr-ordem.it-codigo" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 6 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.nome-abrev" &clas4="by tt-impr-ordem.desc-item" &clas5="by tt-impr-ordem.it-codigo" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 7 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.nome-abrev" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.it-codigo" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 8 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.nome-abrev" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
    END CASE.
END.

PROCEDURE classificaEstEmitente:

    CASE tt-param.i-classifica3:
        WHEN 1 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.cod-emitente" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 2 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.cod-emitente" &clas4="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 3 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.cod-emitente" &clas4="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 4 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.cod-emitente" &clas4="by tt-impr-ordem.data-emissao"  &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 5 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.cod-emitente" &clas4="by tt-impr-ordem.it-codigo" &clas5="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 6 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.cod-emitente" &clas4="by tt-impr-ordem.desc-item" &clas5="by tt-impr-ordem.it-codigo"  &clas6="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 7 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.cod-emitente" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 8 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.cod-emitente" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
    END CASE.
END.

PROCEDURE classificaEstGrFornec:

    CASE tt-param.i-classifica3:
        WHEN 1 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.cod-gr-forn" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 2 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.cod-gr-forn" &clas4="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 3 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.cod-gr-forn" &clas4="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 4 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.cod-gr-forn" &clas4="by tt-impr-ordem.data-emissao"  &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 5 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.cod-gr-forn" &clas4="by tt-impr-ordem.it-codigo" &clas5="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 6 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.cod-gr-forn" &clas4="by tt-impr-ordem.desc-item" &clas5="by tt-impr-ordem.it-codigo"  &clas6="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 7 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.cod-gr-forn" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 8 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.cod-gr-forn" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
    END CASE.
END.

PROCEDURE classificaEstGeCodigo:

    CASE tt-param.i-classifica3:
        WHEN 1 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.ge-codigo" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 2 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.ge-codigo" &clas4="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 3 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.ge-codigo" &clas4="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 4 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.ge-codigo" &clas4="by tt-impr-ordem.data-emissao"  &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 5 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.ge-codigo" &clas4="by tt-impr-ordem.it-codigo" &clas5="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 6 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.ge-codigo" &clas4="by tt-impr-ordem.desc-item" &clas5="by tt-impr-ordem.it-codigo"  &clas6="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 7 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.ge-codigo" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 8 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.ge-codigo" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
    END CASE.
END.

PROCEDURE classificaEstFamilia:

    CASE tt-param.i-classifica3:
        WHEN 1 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.fm-codigo" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 2 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.fm-codigo" &clas4="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 3 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.fm-codigo" &clas4="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 4 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.fm-codigo" &clas4="by tt-impr-ordem.data-emissao"  &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 5 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.fm-codigo" &clas4="by tt-impr-ordem.it-codigo" &clas5="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 6 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.fm-codigo" &clas4="by tt-impr-ordem.desc-item" &clas5="by tt-impr-ordem.it-codigo"  &clas6="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 7 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.fm-codigo" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.it-codigo"  &byprevisao="BY" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 8 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.fm-codigo" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
    END CASE.
END.

PROCEDURE classificaEstComprador:

    CASE tt-param.i-classifica3:
        WHEN 1 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 2 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas4="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 3 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas4="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 4 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas4="by tt-impr-ordem.data-emissao"  &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 5 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas4="by tt-impr-ordem.it-codigo" &clas5="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 6 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas4="by tt-impr-ordem.desc-item" &clas5="by tt-impr-ordem.it-codigo"  &clas6="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 7 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 8 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
    END CASE.
END.

PROCEDURE classificaEstCompNomePedido:

    CASE tt-param.i-classifica3:
        WHEN 1 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas2="by tt-impr-ordem.nome-abrev" &clas3="by tt-impr-ordem.num-pedido" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 2 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas2="by tt-impr-ordem.nome-abrev" &clas3="by tt-impr-ordem.num-pedido" &clas4="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 3 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas2="by tt-impr-ordem.nome-abrev" &clas3="by tt-impr-ordem.num-pedido" &clas4="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 4 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas2="by tt-impr-ordem.nome-abrev" &clas3="by tt-impr-ordem.num-pedido" &clas4="by tt-impr-ordem.data-emissao"  &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 5 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas2="by tt-impr-ordem.nome-abrev" &clas3="by tt-impr-ordem.num-pedido" &clas4="by tt-impr-ordem.it-codigo" &clas5="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 6 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas2="by tt-impr-ordem.nome-abrev" &clas3="by tt-impr-ordem.num-pedido" &clas4="by tt-impr-ordem.desc-item" &clas5="by tt-impr-ordem.it-codigo"  &clas6="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 7 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas2="by tt-impr-ordem.nome-abrev" &clas3="by tt-impr-ordem.num-pedido" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 8 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas2="by tt-impr-ordem.nome-abrev" &clas3="by tt-impr-ordem.num-pedido" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
    END CASE.
END.

PROCEDURE classificaEstRequisitante:

    CASE tt-param.i-classifica3:
        WHEN 1 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.requisitante" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 2 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.requisitante" &clas4="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 3 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.requisitante" &clas4="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 4 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.requisitante" &clas4="by tt-impr-ordem.data-emissao"  &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 5 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.requisitante" &clas4="by tt-impr-ordem.it-codigo" &clas5="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 6 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.requisitante" &clas4="by tt-impr-ordem.desc-item" &clas5="by tt-impr-ordem.it-codigo"  &clas6="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 7 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.requisitante" &clas4="by tt-impr-ordem.fm-codigo"  &clas5="by tt-impr-ordem.it-codigo" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 8 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.requisitante" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
    END CASE.
END.

PROCEDURE classificaEstProcesso:

    CASE tt-param.i-classifica3:
        WHEN 1 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.nr-processo" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 2 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.nr-processo" &clas4="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 3 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.nr-processo" &clas4="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 4 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.nr-processo" &clas4="by tt-impr-ordem.data-emissao"  &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 5 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.nr-processo" &clas4="by tt-impr-ordem.it-codigo" &clas5="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 6 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.nr-processo" &clas4="by tt-impr-ordem.desc-item" &clas5="by tt-impr-ordem.it-codigo"  &clas6="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 7 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.nr-processo" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 8 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.nr-processo" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
    END CASE.
END.

PROCEDURE classificaEstDeposito:
    
    CASE tt-param.i-classifica3:
        WHEN 1 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.dep-almoxar" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 2 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.dep-almoxar" &clas4="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 3 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.dep-almoxar" &clas4="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 4 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.dep-almoxar" &clas4="by tt-impr-ordem.data-emissao"  &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 5 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.dep-almoxar" &clas4="by tt-impr-ordem.it-codigo" &clas5="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 6 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.dep-almoxar" &clas4="by tt-impr-ordem.desc-item" &clas5="by tt-impr-ordem.it-codigo"  &clas6="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 7 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.dep-almoxar" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 8 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.dep-almoxar" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
    END CASE.
END.

PROCEDURE classificaEstCCusto:

    CASE tt-param.i-classifica3:
        WHEN 1 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.sc-codigo" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 2 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.sc-codigo" &clas4="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 3 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.sc-codigo" &clas4="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 4 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.sc-codigo" &clas4="by tt-impr-ordem.data-emissao"  &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 5 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.sc-codigo" &clas4="by tt-impr-ordem.it-codigo" &clas5="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 6 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.sc-codigo" &clas4="by tt-impr-ordem.desc-item" &clas5="by tt-impr-ordem.it-codigo"  &clas6="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 7 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.sc-codigo" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 8 THEN
            {ccp/escc0415e1.i  &by1="by" &clas1="tt-impr-ordem.sc-codigo" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
    END CASE.
END.

PROCEDURE classificaEstNenhum:  

    CASE tt-param.i-classifica3:
        WHEN 1 THEN
            {ccp/escc0415e1.i &by1="by" &clas1="tt-impr-ordem.numero-ordem" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 2 THEN
            {ccp/escc0415e1.i &by1="by" &clas1="tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 3 THEN
            {ccp/escc0415e1.i &by1="by" &clas1="tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 4 THEN
            {ccp/escc0415e1.i &by1="by" &clas1="tt-impr-ordem.data-emissao" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 5 THEN
            {ccp/escc0415e1.i &by1="by" &clas1="tt-impr-ordem.it-codigo" &clas4="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 6 THEN
            {ccp/escc0415e1.i &by1="by" &clas1="tt-impr-ordem.desc-item" &clas4="by tt-impr-ordem.it-codigo" &clas5="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 7 THEN
            {ccp/escc0415e1.i &by1="by" &clas1="tt-impr-ordem.fm-codigo" &clas4="by tt-impr-ordem.it-codigo" &clas5="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 8 THEN
            {ccp/escc0415e1.i &by1="by" &clas1="tt-impr-ordem.fm-codigo" &clas4="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
    END CASE.
END.

/**************************** Classificaá∆o geral *****************************/

PROCEDURE classificaGerNomeAbrev:

    CASE tt-param.i-classifica3:
        WHEN 1 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 2 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.nome-abrev" &clas4="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 3 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.nome-abrev" &clas4="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 4 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.nome-abrev" &clas4="by tt-impr-ordem.data-emissao"  &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 5 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.nome-abrev" &clas4="by tt-impr-ordem.it-codigo" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 6 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.nome-abrev" &clas4="by tt-impr-ordem.desc-item" &clas5="by tt-impr-ordem.it-codigo" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 7 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.nome-abrev" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.it-codigo" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 8 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.nome-abrev" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
    END CASE.
END. 

PROCEDURE classificaGerEmitente:

    CASE tt-param.i-classifica3:
        WHEN 1 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.cod-emitente" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 2 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.cod-emitente" &clas4="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 3 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.cod-emitente" &clas4="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 4 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.cod-emitente" &clas4="by tt-impr-ordem.data-emissao"  &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 5 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.cod-emitente" &clas4="by tt-impr-ordem.it-codigo" &clas5="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 6 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.cod-emitente" &clas4="by tt-impr-ordem.desc-item" &clas5="by tt-impr-ordem.it-codigo"  &clas6="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 7 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.cod-emitente" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 8 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.cod-emitente" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
    END CASE.
END.

PROCEDURE classificaGerGrFornec:

    CASE tt-param.i-classifica3:
        WHEN 1 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.cod-gr-forn" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 2 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.cod-gr-forn" &clas4="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 3 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.cod-gr-forn" &clas4="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 4 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.cod-gr-forn" &clas4="by tt-impr-ordem.data-emissao"  &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 5 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.cod-gr-forn" &clas4="by tt-impr-ordem.it-codigo" &clas5="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 6 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.cod-gr-forn" &clas4="by tt-impr-ordem.desc-item" &clas5="by tt-impr-ordem.it-codigo"  &clas6="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 7 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.cod-gr-forn" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 8 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.cod-gr-forn" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
    END CASE.
END.

PROCEDURE classificaGerGeCodigo:
    
    CASE tt-param.i-classifica3:
        WHEN 1 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.ge-codigo" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 2 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.ge-codigo" &clas4="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 3 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.ge-codigo" &clas4="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 4 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.ge-codigo" &clas4="by tt-impr-ordem.data-emissao"  &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 5 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.ge-codigo" &clas4="by tt-impr-ordem.it-codigo" &clas5="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 6 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.ge-codigo" &clas4="by tt-impr-ordem.desc-item" &clas5="by tt-impr-ordem.it-codigo"  &clas6="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 7 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.ge-codigo" &clas4="by tt-impr-ordem.fm-codigo"  &byprevisao="by" &clas5="by tt-impr-ordem.it-codigo" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 8 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.ge-codigo" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
    END CASE.
END.

procedure classificaGerFamilia:

    CASE tt-param.i-classifica3:
        WHEN 1 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.fm-codigo" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 2 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.fm-codigo" &clas4="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 3 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.fm-codigo" &clas4="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 4 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.fm-codigo" &clas4="by tt-impr-ordem.data-emissao"  &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 5 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.fm-codigo" &clas4="by tt-impr-ordem.it-codigo" &clas5="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 6 THEN    
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.fm-codigo" &clas4="by tt-impr-ordem.desc-item" &clas5="by tt-impr-ordem.it-codigo"  &clas6="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 7 THEN
            {ccp/escc0415e2.i    &by1="by" &clas1="tt-impr-ordem.fm-codigo" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.it-codigo"  &byprevisao="BY" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 8 THEN
            {ccp/escc0415e2.i    &by1="by" &clas1="tt-impr-ordem.fm-codigo" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
    END CASE.
END.

PROCEDURE classificaGerComprador:

    CASE tt-param.i-classifica3:
        WHEN 1 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 2 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas4="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 3 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas4="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 4 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas4="by tt-impr-ordem.data-emissao"  &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 5 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas4="by tt-impr-ordem.it-codigo" &clas5="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 6 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas4="by tt-impr-ordem.desc-item" &clas5="by tt-impr-ordem.it-codigo"  &clas6="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 7 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 8 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
    END CASE.
END.

PROCEDURE classificaGerCompNomePedido:

    CASE tt-param.i-classifica3:
        WHEN 1 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas2="by tt-impr-ordem.nome-abrev" &clas3="by tt-impr-ordem.num-pedido" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 2 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas2="by tt-impr-ordem.nome-abrev" &clas3="by tt-impr-ordem.num-pedido" &clas4="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 3 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas2="by tt-impr-ordem.nome-abrev" &clas3="by tt-impr-ordem.num-pedido" &clas4="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 4 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas2="by tt-impr-ordem.nome-abrev" &clas3="by tt-impr-ordem.num-pedido" &clas4="by tt-impr-ordem.data-emissao"  &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 5 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas2="by tt-impr-ordem.nome-abrev" &clas3="by tt-impr-ordem.num-pedido" &clas4="by tt-impr-ordem.it-codigo" &clas5="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 6 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas2="by tt-impr-ordem.nome-abrev" &clas3="by tt-impr-ordem.num-pedido" &clas4="by tt-impr-ordem.desc-item" &clas5="by tt-impr-ordem.it-codigo"  &clas6="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 7 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas2="by tt-impr-ordem.nome-abrev" &clas3="by tt-impr-ordem.num-pedido" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 8 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas2="by tt-impr-ordem.nome-abrev" &clas3="by tt-impr-ordem.num-pedido" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
    END CASE.
END.

PROCEDURE classificaGerRequisitante:

    CASE tt-param.i-classifica3:
        WHEN 1 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.requisitante" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 2 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.requisitante" &clas4="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 3 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.requisitante" &clas4="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 4 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.requisitante" &clas4="by tt-impr-ordem.data-emissao"  &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 5 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.requisitante" &clas4="by tt-impr-ordem.it-codigo" &clas5="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 6 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.requisitante" &clas4="by tt-impr-ordem.desc-item" &clas5="by tt-impr-ordem.it-codigo"  &clas6="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 7 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.requisitante" &clas4="by tt-impr-ordem.fm-codigo"  &clas5="by tt-impr-ordem.it-codigo" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 8 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.requisitante" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
    END CASE.
END.

PROCEDURE classificaGerProcesso:

    CASE tt-param.i-classifica3:
        WHEN 1 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.nr-processo" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 2 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.nr-processo" &clas4="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 3 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.nr-processo" &clas4="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 4 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.nr-processo" &clas4="by tt-impr-ordem.data-emissao"  &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 5 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.nr-processo" &clas4="by tt-impr-ordem.it-codigo" &clas5="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 6 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.nr-processo" &clas4="by tt-impr-ordem.desc-item" &clas5="by tt-impr-ordem.it-codigo"  &clas6="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 7 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.nr-processo" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 8 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.nr-processo" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
    END CASE.
END.

PROCEDURE classificaGerDeposito:

    CASE tt-param.i-classifica3:
        WHEN 1 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.dep-almoxar" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 2 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.dep-almoxar" &clas4="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 3 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.dep-almoxar" &clas4="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 4 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.dep-almoxar" &clas4="by tt-impr-ordem.data-emissao"  &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 5 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.dep-almoxar" &clas4="by tt-impr-ordem.it-codigo" &clas5="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 6 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.dep-almoxar" &clas4="by tt-impr-ordem.desc-item" &clas5="by tt-impr-ordem.it-codigo"  &clas6="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 7 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.dep-almoxar" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 8 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.dep-almoxar" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
    END CASE.
END.

PROCEDURE classificaGerCCusto:

    CASE tt-param.i-classifica3:
        WHEN 1 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.sc-codigo" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 2 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.sc-codigo" &clas4="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 3 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.sc-codigo" &clas4="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 4 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.sc-codigo" &clas4="by tt-impr-ordem.data-emissao"  &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 5 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.sc-codigo" &clas4="by tt-impr-ordem.it-codigo" &clas5="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 6 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.sc-codigo" &clas4="by tt-impr-ordem.desc-item" &clas5="by tt-impr-ordem.it-codigo"  &clas6="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 7 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.sc-codigo" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 8 THEN
            {ccp/escc0415e2.i  &by1="by" &clas1="tt-impr-ordem.sc-codigo" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
    END CASE.
END.

PROCEDURE classificaGerNenhum:

    CASE tt-param.i-classifica3:
        WHEN 1 THEN
            {ccp/escc0415e2.i &by1="by" &clas1="tt-impr-ordem.numero-ordem" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 2 THEN
            {ccp/escc0415e2.i &by1="by" &clas1="tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 3 THEN
            {ccp/escc0415e2.i &by1="by" &clas1="tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 4 THEN
            {ccp/escc0415e2.i &by1="by" &clas1="tt-impr-ordem.data-emissao" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
        WHEN 5 THEN
            {ccp/escc0415e2.i &by1="by" &clas1="tt-impr-ordem.it-codigo" &clas4="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 6 THEN
            {ccp/escc0415e2.i &by1="by" &clas1="tt-impr-ordem.desc-item" &clas4="by tt-impr-ordem.it-codigo" &clas5="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
        WHEN 7 THEN
            {ccp/escc0415e2.i &by1="by" &clas1="tt-impr-ordem.fm-codigo" &clas4="by tt-impr-ordem.it-codigo" &clas5="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
        WHEN 8 THEN
            {ccp/escc0415e2.i &by1="by" &clas1="tt-impr-ordem.fm-codigo" &clas4="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}
    END CASE.
END.  

PROCEDURE imprimeColunas:

    ASSIGN i-coluna = 0.
    
    /* Gera cabecalho */
    IF tt-param.i-classifica1 = 2 THEN DO: /* Classifica por estabelecimento. */
        ASSIGN i-coluna = i-coluna + 1.
        RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR", INPUT lb-estab,    INPUT "", INPUT 45).    
        ASSIGN i-coluna = i-coluna + 1.
        RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR", INPUT lb-descricao-estab, INPUT "", INPUT 120). 
    END.

    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR", INPUT lb-ordem,      INPUT "",           INPUT 80).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "INT",  INPUT lb-parcela,    INPUT ">>>>9",      INPUT 40).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR", INPUT lb-prazo-compra-enviada,           INPUT "",      INPUT 45).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR", INPUT lb-dt-entrega, INPUT "",           INPUT 70).

    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR", INPUT "Entr. original", INPUT "",        INPUT 70).

    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "INT",  INPUT lb-pedido,     INPUT ">>>>>,>>9",  INPUT 80).
    
    
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR", INPUT lb-item,       INPUT "",           INPUT 75).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR", INPUT lb-descricao-item,   INPUT "",           INPUT 120).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR", INPUT lb-un,         INPUT "",           INPUT 30).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR", INPUT lb-familia,    INPUT "",           INPUT 75).
    
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR", INPUT lb-natureza,   INPUT "",           INPUT 75).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR", INPUT lb-situacao-ordem,     INPUT "",           INPUT 90).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR", INPUT lb-origem,     INPUT "",           INPUT 75).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR", INPUT lb-dt-emissao, INPUT "",           INPUT 70).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR", INPUT lb-depos,      INPUT "",           INPUT 40).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "INT",  INPUT lb-ge,         INPUT ">9",         INPUT 40).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR", INPUT lb-descricao-ge,   INPUT ">9",         INPUT 130).
    
    IF tt-param.i-classifica1 = 1 THEN DO: /* N∆o classifica por estabelecimento. */
        ASSIGN i-coluna = i-coluna + 1.
        RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR", INPUT lb-estab, INPUT "", INPUT 45).
    END.
    
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR", INPUT lb-local-entr, INPUT "",          INPUT 140).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "INT",  INPUT lb-operac,     INPUT ">>>>9",     INPUT 75).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "INT",  INPUT lb-cond-pagto, INPUT ">>>9",      INPUT 50).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR", INPUT lb-descricao-cp,   INPUT "",          INPUT 130).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR", INPUT lb-unid-neg,   INPUT "",          INPUT 60).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR", INPUT lb-moeda,      INPUT "",          INPUT 75).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR", INPUT lb-requis,     INPUT "",          INPUT 75).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR", INPUT lb-comprador,  INPUT "",          INPUT 75).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "INT",  INPUT lb-emit,       INPUT ">>>>>>>>9", INPUT 65).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR", INPUT lb-nome-emit,  INPUT "",          INPUT 75).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "INT",  INPUT lb-gr-forn,    INPUT ">9",        INPUT 60).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR", INPUT lb-descricao-gf,   INPUT "",          INPUT 140).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "INT",  INPUT lb-processo,   INPUT "999,999",   INPUT 75).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "INT",  INPUT lb-contrat,    INPUT ">>>>>>>>9", INPUT 75).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR", INPUT lb-conta,      INPUT "",          INPUT 90).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR", INPUT lb-descricao-ct,   INPUT "",          INPUT 90).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR", INPUT lb-ccusto,     INPUT "",          INPUT 90).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR", INPUT lb-descricao-cc,   INPUT "",          INPUT 120).
    
    IF tt-param.l-nar-ordem THEN DO:
        ASSIGN i-coluna = i-coluna + 1.
        RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR", INPUT lb-nar-ordem, INPUT "", INPUT 350).
    END.
    
    IF tt-param.l-nar-item THEN DO:
        ASSIGN i-coluna = i-coluna + 1.
        RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR", INPUT lb-nar-item, INPUT "", INPUT 350).
    END.
    
    
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "DECIMAL", INPUT lb-qtd,          INPUT ">>>>,>>9.9999",       INPUT 80).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "DECIMAL", INPUT lb-saldo,        INPUT "->>>>,>>9.9999",      INPUT 80).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "DECIMAL", INPUT lb-qtd-receb,    INPUT ">>>>,>>9.9999",       INPUT 80).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "DECIMAL", INPUT lb-preco-unit,   INPUT ">>>>>,>>>,>>9.9999",  INPUT 80).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "DECIMAL", INPUT lb-val-mercad,   INPUT ">>>>>,>>>,>>9.99",    INPUT 90).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "DECIMAL", INPUT lb-perc-icms,    INPUT ">>9.99",              INPUT 40).
    ASSIGN i-coluna = i-coluna + 1. 
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "DECIMAL", INPUT lb-perc-ipi,     INPUT ">>9.99",              INPUT 40).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR",    INPUT lb-trib-ipi,     INPUT "",                    INPUT 40).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "DECIMAL", INPUT lb-val-ipi,      INPUT ">>>>>,>>>,>>9.99",    INPUT 80).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "DECIMAL", INPUT lb-total,        INPUT ">>>>>,>>>,>>9.99",    INPUT 80).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR",    INPUT lb-sit,          INPUT "",                    INPUT 90).
    
    /* NOVAS COLUNAS CRIADAS - TICKET 3639 - RFP INSTI - 03/03/2023 */
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR",    INPUT "Data Criaá∆o",  INPUT "",                    INPUT 70).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR",    INPUT "Data Atualiz",  INPUT "",                    INPUT 70).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR",    INPUT "Hora Atualiz",  INPUT "",                    INPUT 70).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR",    INPUT "Usuario",       INPUT "",                    INPUT 90).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR",    INPUT "Data Pedido",       INPUT "",                    INPUT 90).
    
    
    
    
    /*ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "DECIMAL", INPUT lb-saldo-aberto, INPUT ">>>>,>>>,>>>,>>9.99", INPUT 100).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "DECIMAL", INPUT lb-total-ordem,  INPUT ">>>>,>>>,>>>,>>9.99", INPUT 100).*/
    
    &IF '{&bf_mat_versao_ems}' >= '2.062' &THEN
        IF tt-param.l-impr-mat-uneg THEN DO:
            ASSIGN i-coluna = i-coluna + 1.
            RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR",    INPUT lb-unid-neg, INPUT "",       INPUT 60).
            ASSIGN i-coluna = i-coluna + 1.
            RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "CHAR",    INPUT lb-descricao-un, INPUT "",       INPUT 75).
            ASSIGN i-coluna = i-coluna + 1.
            RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "DECIMAL", INPUT lb-perc-rat, INPUT ">>9.99", INPUT 60).
        END.
    &ENDIF
    
    /* Se n∆o classifica por nenhum critÇrio, n∆o totaliza as informaá‰es. 
    IF tt-param.i-classifica2 <> 12 THEN DO:
        ASSIGN i-coluna = i-coluna + 1.
        RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "DECIMAL", INPUT lb-total-saldo-clas, INPUT ">>>>,>>>,>>>,>>9.99", INPUT 190).
        ASSIGN i-coluna = i-coluna + 1.
        RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "DECIMAL", INPUT lb-total-ordem-clas, INPUT ">>>>,>>>,>>>,>>9.99", INPUT 190).
    END.
    
    IF tt-param.i-classifica1 = 2 THEN DO: /* Classifica por estabelecimento. */
        ASSIGN i-coluna = i-coluna + 1.
        RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "DECIMAL", INPUT lb-tot-saldo-estab, INPUT ">>>>,>>>,>>>,>>9.99", INPUT 100).
        ASSIGN i-coluna = i-coluna + 1.
        RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "DECIMAL", INPUT lb-tot-ordem-estab, INPUT ">>>>,>>>,>>>,>>9.99", INPUT 100).
    END.
    
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "DECIMAL", INPUT lb-tot-geral-saldo, INPUT ">>>>,>>>,>>>,>>9.99", INPUT 120).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piColumn IN h-utapi033 (INPUT i-coluna, INPUT "DECIMAL", INPUT lb-tot-geral-ordem, INPUT ">>>>,>>>,>>>,>>9.99", INPUT 120).  */

END PROCEDURE.

PROCEDURE imprimeOrdens:
    
    ASSIGN c-desc-origem = {ininc/i03in274.i 04 tt-impr-ordem.origem}.
    
    ASSIGN c-traducao-natureza = tt-impr-ordem.c-natureza
           c-traducao-situacao = tt-impr-ordem.c-situacao
           c-desc-cond-pagto = "Condiá∆o Pagto Espec°fica".
    
    RUN pi-traduz-label (INPUT-OUTPUT c-desc-origem).
    RUN pi-traduz-label (INPUT-OUTPUT c-traducao-natureza).
    RUN pi-traduz-label (INPUT-OUTPUT c-traducao-situacao).
    RUN pi-traduz-label (INPUT-OUTPUT c-desc-cond-pagto).
    
    FOR FIRST cond-pagto FIELDS (descricao)
        WHERE cond-pagto.cod-cond-pag = tt-impr-ordem.cod-cond-pag NO-LOCK: 
        ASSIGN c-desc-cond-pagto = cond-pagto.descricao.
    END.

    FOR FIRST grup-estoque FIELDS (descricao)
        WHERE grup-estoque.ge-codigo = tt-impr-ordem.ge-codigo NO-LOCK:
        ASSIGN c-desc-ge-codigo = grup-estoque.descricao.
    END.

    FOR FIRST grupo-fornec FIELDS (descricao)
        WHERE grupo-fornec.cod-gr-forn = tt-impr-ordem.cod-gr-forn NO-LOCK:
        ASSIGN c-desc-gr-forn = grupo-fornec.descricao.
    END.

    ASSIGN c-ct-codigo = tt-impr-ordem.ct-codigo.
    ASSIGN c-sc-codigo = tt-impr-ordem.sc-codigo.

    RUN pi-contas (INPUT-OUTPUT c-ct-codigo,
                   INPUT-OUTPUT c-ct-desc,
                   INPUT-OUTPUT c-sc-codigo,
                   INPUT-OUTPUT c-sc-desc,
                   INPUT tt-impr-ordem.data-emissao).

    ASSIGN tt-impr-ordem.ct-codigo = c-ct-codigo
           tt-impr-ordem.sc-codigo = c-sc-codigo.
    
    /* Imprime a linha da planilha */
    ASSIGN i-coluna = 0.

    RUN piNewLine IN h-utapi033.
    
    IF tt-param.i-classifica1 = 2 THEN DO: /* Classifica por estabelecimento. */
        ASSIGN i-coluna = i-coluna + 1.
        RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT tt-impr-ordem.cod-estabel).
        ASSIGN i-coluna = i-coluna + 1.
        RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT tt-impr-ordem.desc-estab). 
    END.

    /* O Excel n∆o aceita o formato original da ordem de compra. Converter para caracter. */
    ASSIGN c-numero-ordem = TRIM(STRING(tt-impr-ordem.numero-ordem, ">>>>>>9,99")).
    
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT c-numero-ordem).

    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT tt-impr-ordem.parcela).

    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT tt-impr-ordem.prazo-compra-enviada).

    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT STRING(tt-impr-ordem.data-entrega , "99/99/9999")).

    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT STRING(tt-impr-ordem.data-orig, "99/99/9999")).

    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT tt-impr-ordem.num-pedido). 
    
  


    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT tt-impr-ordem.it-codigo). 
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT tt-impr-ordem.desc-item). 
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT tt-impr-ordem.un). 
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT tt-impr-ordem.fm-codigo). 
    
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT c-traducao-natureza). 
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT c-traducao-situacao). 
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT c-desc-origem). 
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT STRING(tt-impr-ordem.data-emissao, "99/99/9999")).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT tt-impr-ordem.dep-almoxar). 
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT tt-impr-ordem.ge-codigo). 
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT c-desc-ge-codigo). 
    
    IF tt-param.i-classifica1 = 1 THEN DO: /* N∆o classifica por estabelecimento. */
        ASSIGN i-coluna = i-coluna + 1.
        RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT tt-impr-ordem.cod-estabel). 
    END.
    
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT tt-impr-ordem.end-entrega). 
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT tt-impr-ordem.op-codigo). 
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT tt-impr-ordem.cod-cond-pag). 
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT c-desc-cond-pagto). 
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT tt-impr-ordem.cod-unid-negoc). 
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT c-desc-moeda). 
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT tt-impr-ordem.requisitante). 
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT tt-impr-ordem.cod-comprado). 
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT tt-impr-ordem.cod-emitente). 
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT tt-impr-ordem.nome-abrev). 
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT tt-impr-ordem.cod-gr-forn). 
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT c-desc-gr-forn). 
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT tt-impr-ordem.nr-processo). 
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT tt-impr-ordem.nr-contrato). 
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT tt-impr-ordem.ct-codigo). 
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT c-ct-desc). 
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT tt-impr-ordem.sc-codigo). 
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT c-sc-desc). 

    IF  tt-param.l-nar-ordem THEN DO:
        ASSIGN i-coluna = i-coluna + 1.
        RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT tt-impr-ordem.narrativa). 
    END.
    
    IF tt-param.l-nar-item THEN DO:
        ASSIGN i-coluna = i-coluna + 1.
        RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT tt-impr-ordem.narrativa-item).
    END.

END PROCEDURE.

PROCEDURE imprimeParcelas:

    ASSIGN i-ano = INT(YEAR(TODAY))
           i-mes = INT(MONTH(TODAY))
           i-dia = INT(DAY(TODAY))
           de-quant-saldo   = tt-impr-ordem.quant-saldo
           de-quantidade    = tt-impr-ordem.quantidade.

    IF de-quant-saldo < 0 THEN
        ASSIGN de-quant-saldo = 0.

    IF de-quantidade < 0 THEN
        ASSIGN de-quantidade = 0.

    IF NOT tt-impr-ordem.codigo-ipi THEN
        ASSIGN c-ipi = "N".
    ELSE
        ASSIGN c-ipi = "I".

    ASSIGN de-valor-ipi = 0.
    IF l-preco-bruto = NO THEN DO:
        ASSIGN de-valor-ipi  = fn_ajust_dec(((tt-impr-ordem.preco-unit * tt-impr-ordem.aliquota-ipi)
                              / (100 + tt-impr-ordem.aliquota-ipi)), tt-impr-ordem.mo-codigo).
    END.
    ELSE  DO:
        IF tt-impr-ordem.perc-descto > 0 THEN DO:
            ASSIGN de-preco-orig = (tt-impr-ordem.preco-unit * 100) / (100 - tt-impr-ordem.perc-descto).
                   de-valor-ipi  = fn_ajust_dec(((de-preco-orig * tt-impr-ordem.aliquota-ipi)
                                   / (100 + tt-impr-ordem.aliquota-ipi)),tt-impr-ordem.mo-codigo).
        END.
    END.

    ASSIGN de-preco-unit    = tt-impr-ordem.preco-unit - de-valor-ipi
           de-valor-ipi-aux = de-valor-ipi
           de-preco-merc    = de-quant-saldo * de-preco-unit
           de-valor-ipi     = de-quant-saldo * de-valor-ipi
           de-preco-total   = de-preco-merc  + de-valor-ipi.

    IF tt-impr-ordem.mo-codigo <> tt-param.i-moeda THEN DO:
        IF tt-param.i-conversao = 1 THEN DO:
            FIND FIRST cotacao-item NO-LOCK 
                WHERE cotacao-item.numero-ordem = tt-impr-ordem.numero-ordem
                AND   cotacao-item.cot-aprovada NO-ERROR.
            IF AVAIL cotacao-item THEN
               ASSIGN da-data = cotacao-item.data-cotacao.
        END.
        ELSE 
            ASSIGN da-data = tt-param.da-conv.

        IF (    tt-param.i-conversao = 1 
            AND AVAIL cotacao-item) 
        OR tt-param.i-conversao = 2 THEN DO:
            RUN cdp/cd0812.p (INPUT  tt-impr-ordem.mo-codigo,
                              INPUT  tt-param.i-moeda,
                              INPUT  de-preco-unit,
                              INPUT  da-data,
                              OUTPUT de-preco-unit).
            IF de-preco-unit = ? THEN 
                ASSIGN de-preco-unit = 0.

            RUN cdp/cd0812.p (INPUT  tt-impr-ordem.mo-codigo,
                              INPUT  tt-param.i-moeda,
                              INPUT  de-preco-merc,
                              INPUT  da-data,
                              OUTPUT de-preco-merc).
            IF de-preco-merc = ? THEN 
                ASSIGN de-preco-merc = 0.

            RUN cdp/cd0812.p (INPUT  tt-impr-ordem.mo-codigo,
                              INPUT  tt-param.i-moeda,
                              INPUT  de-preco-total,
                              INPUT  da-data,
                              OUTPUT de-preco-total).
            IF de-preco-total = ? THEN 
                ASSIGN de-preco-total = 0.

            RUN cdp/cd0812.p (INPUT  tt-impr-ordem.mo-codigo,
                              INPUT  tt-param.i-moeda,
                              INPUT  de-valor-ipi,
                              INPUT  da-data,
                              OUTPUT de-valor-ipi).
            IF de-valor-ipi = ? THEN 
                ASSIGN de-valor-ipi = 0.
        END.
    END.

    ASSIGN de-preco-total = fn_ajust_dec(de-preco-total,tt-param.i-moeda).
    
    IF l-totaliza-parcela THEN DO:

        ASSIGN de-tot-ordem = de-tot-ordem + ((de-quantidade * de-preco-unit)
                                           + (de-quantidade * de-valor-ipi)).

        IF tt-impr-ordem.situacao = 4 
        OR tt-impr-ordem.situacao = 6 THEN DO:
            IF tt-impr-ordem.situacao = 4 THEN
                ASSIGN de-quant-saldo = 0.
                   
            ASSIGN de-saldo-ordem = de-saldo-ordem + ((de-quant-saldo * de-preco-unit)
                                    + (de-quant-saldo * de-valor-ipi)).
        END.
        ELSE 
            ASSIGN de-saldo-ordem = de-saldo-ordem + de-preco-total.
    
        ASSIGN de-total-ordem = de-total-ordem + tt-impr-ordem.quantidade
               de-saldo-ordem = fn_ajust_dec(de-saldo-ordem,tt-param.i-moeda)
               de-total-ordem = fn_ajust_dec(de-total-ordem,tt-param.i-moeda).
    END.

    ASSIGN c-sit-prazo = {ininc/i02in274.i 04 tt-impr-ordem.situacao}.
    
    RUN pi-traduz-label (INPUT-OUTPUT c-sit-prazo).

   
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT de-quantidade).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT de-quant-saldo).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT tt-impr-ordem.quant-receb).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT de-preco-unit).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT de-preco-merc).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT tt-impr-ordem.aliquota-icm).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT tt-impr-ordem.aliquota-ipi).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT c-ipi).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT de-valor-ipi).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT de-preco-total).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT c-sit-prazo).
    
    
    /* NOVAS COLUNAS CRIADAS - TICKET 3639 - RFP INSTI - 03/03/2023 */
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT tt-impr-ordem.dat-ordem).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT tt-impr-ordem.data-atualiz).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT tt-impr-ordem.hora-atualiz).
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT tt-impr-ordem.usuario).    
    ASSIGN i-coluna = i-coluna + 1.
    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT tt-impr-ordem.data-pedido).    
    
END PROCEDURE.

PROCEDURE totalizaOrdem:

    DEF INPUT PARAM pl-totaliza AS LOG NO-UNDO.
    DEF INPUT PARAM pl-imprime  AS LOG NO-UNDO.
    
    /*IF pl-totaliza = YES THEN DO:*/
        ASSIGN de-tot-ordem     = fn_ajust_dec((de-preco-unit * de-total-ordem),tt-param.i-moeda)
               de-tot-geral     = de-tot-geral     + de-tot-ordem
               de-tot-estabel   = de-tot-estabel   + de-tot-ordem
               de-tot-clas2     = de-tot-clas2     + de-tot-ordem
               de-saldo-geral   = de-saldo-geral   + de-saldo-ordem    
               de-saldo-estabel = de-saldo-estabel + de-saldo-ordem
               de-saldo-clas2   = de-saldo-clas2   + de-saldo-ordem.
   /* END.*/

    /* No modelo excel Ç obrigat¢rio imprimir todas as colunas. */
  /*  IF pl-imprime = NO THEN DO:
        ASSIGN i-coluna = i-coluna + 1.
        RUN piLine IN h-utapi033 (INPUT i-coluna, 0).
        ASSIGN i-coluna = i-coluna + 1.
        RUN piLine IN h-utapi033 (INPUT i-coluna, 0).
    END.
    ELSE DO:*/
        /* Se for a £ltima ordem, imprime os totais da ordem. 
        ASSIGN i-coluna = i-coluna + 1.
        RUN piLine IN h-utapi033 (INPUT i-coluna, de-saldo-ordem).
        ASSIGN i-coluna = i-coluna + 1.
        RUN piLine IN h-utapi033 (INPUT i-coluna, de-tot-ordem).
        
        ASSIGN l-totaliza-parcela = NO.
    END.*/

END PROCEDURE.

PROCEDURE imprimeMatrizRateioUneg:
    
    DEF INPUT PARAM pl-imprime AS LOG NO-UNDO.

    &IF '{&bf_mat_versao_ems}' >= '2.062' &THEN
        IF tt-param.l-impr-mat-uneg THEN DO:
            IF pl-imprime = NO THEN DO:
                /* No modelo excel Ç obrigat¢rio imprimir todas as colunas. */
                ASSIGN i-coluna = i-coluna + 1.
                RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT "").
                ASSIGN i-coluna = i-coluna + 1.
                RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT "").
                ASSIGN i-coluna = i-coluna + 1.
                RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT 0).
            END.
            ELSE DO:
                IF CAN-FIND (FIRST unid-neg-ordem 
                             WHERE unid-neg-ordem.numero-ordem = tt-impr-ordem.numero-ordem) THEN DO:
                    
                    /* Posiciona o £ltimo registro da matriz para controlar quando quebra a nova linha. */
                    FIND LAST bf-unid-neg-ordem NO-LOCK
                        WHERE bf-unid-neg-ordem.numero-ordem = tt-impr-ordem.numero-ordem NO-ERROR.
                    
                    FOR EACH unid-neg-ordem NO-LOCK
                        WHERE unid-neg-ordem.numero-ordem = tt-impr-ordem.numero-ordem:
                        
                        FIND FIRST unid-negoc NO-LOCK
                             WHERE unid-negoc.cod-unid-negoc = unid-neg-ordem.cod_unid_negoc NO-ERROR.
                        IF AVAIL unid-negoc THEN DO:
                            ASSIGN c-desc-unid-negoc = unid-negoc.des-unid-negoc.
                        END.
                        
                        ASSIGN i-coluna = i-coluna + 1.
                        RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT unid-neg-ordem.cod_unid_negoc).
                        ASSIGN i-coluna = i-coluna + 1.
                        RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT c-desc-unid-negoc).
                        ASSIGN i-coluna = i-coluna + 1.
                        RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT unid-neg-ordem.perc-unid-neg).
                        
                        /* Caso n∆o seja a £ltima linha do rateio, gera uma     **
                        ** nova linha e imprime novamente os dados anteriores.  */
                        IF ROWID(unid-neg-ordem) <> ROWID(bf-unid-neg-ordem) THEN DO:
                            
                            /* Imprimir os campos restantes com valores vazios (zero).             */
                            /* Se n∆o classifica por nenhum critÇrio, n∆o totaliza as informaá‰es. */
                            IF tt-param.i-classifica2 <> 12 THEN DO:
                                RUN totaliza2Classificacao (INPUT NO). /* N∆o Imprime */
                            END.
                            
                            IF tt-param.i-classifica1 = 2 THEN DO: /* Classifica por estabelecimento. */
                                RUN totalizaEstabelecimento (INPUT NO). /* N∆o Imprime */
                            END.

                            RUN totalizaGeral (INPUT NO). /* N∆o Imprime */
        
                            RUN imprimeOrdens.
                            RUN imprimeParcelas.
                            RUN totalizaOrdem (INPUT NO,   /* N∆o Totaliza   */
                                               INPUT YES). /* Imprime Totais */
                        END.
                    END.
                END.
                ELSE DO:
                    /* No modelo excel Ç obrigat¢rio imprimir todas as colunas. */
                    ASSIGN i-coluna = i-coluna + 1.
                    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT "").
                    ASSIGN i-coluna = i-coluna + 1.
                    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT "").
                    ASSIGN i-coluna = i-coluna + 1.
                    RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT 0).
                END.
            END.
        END.
    &ENDIF

END PROCEDURE.

PROCEDURE totaliza2Classificacao:

    DEF INPUT PARAM pl-imprime  AS LOG NO-UNDO.

    IF pl-imprime = YES THEN DO:
        ASSIGN i-coluna = i-coluna + 1.
        RUN piLine IN h-utapi033 (INPUT i-coluna, de-saldo-clas2).
        ASSIGN i-coluna = i-coluna + 1.
        RUN piLine IN h-utapi033 (INPUT i-coluna, de-tot-clas2).
        
        ASSIGN de-tot-clas2   = 0
               de-saldo-clas2 = 0.
    END.
    ELSE DO:
        /* No modelo excel Ç obrigat¢rio imprimir todas as colunas. */
        ASSIGN i-coluna = i-coluna + 1.
        RUN piLine IN h-utapi033 (INPUT i-coluna, 0).
        ASSIGN i-coluna = i-coluna + 1.
        RUN piLine IN h-utapi033 (INPUT i-coluna, 0).
    END.

END PROCEDURE.

PROCEDURE totalizaGeral:

    DEF INPUT PARAM pl-imprime  AS LOG NO-UNDO.

    IF pl-imprime = YES THEN DO:
        ASSIGN i-coluna = i-coluna + 1.
        RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT de-saldo-geral).
        ASSIGN i-coluna = i-coluna + 1.
        RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT de-tot-geral).
        
        ASSIGN de-tot-geral   = 0
               de-saldo-geral = 0.
    END.
    ELSE DO:
        /* No modelo excel Ç obrigat¢rio imprimir todas as colunas. */
        ASSIGN i-coluna = i-coluna + 1.
        RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT 0).
        ASSIGN i-coluna = i-coluna + 1.
        RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT 0).
    END.

END PROCEDURE.

PROCEDURE totalizaEstabelecimento:
    
    DEF INPUT PARAM pl-imprime AS LOG NO-UNDO.

    IF tt-param.i-classifica1 = 2 THEN DO: /* Classifica por estabelecimento. */

        IF pl-imprime = YES THEN DO:
            ASSIGN i-coluna = i-coluna + 1.
            RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT de-saldo-estabel).
            ASSIGN i-coluna = i-coluna + 1.
            RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT de-tot-estabel).
            
            ASSIGN de-tot-estabel   = 0
                   de-saldo-estabel = 0.
        END.
        ELSE DO:
            ASSIGN i-coluna = i-coluna + 1.
            RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT 0).
            ASSIGN i-coluna = i-coluna + 1.
            RUN piLine IN h-utapi033 (INPUT i-coluna, INPUT 0).
        END.
    END.

END PROCEDURE.

PROCEDURE imprimeParametros:

    DEF VAR iParamColumnWidth   AS INT EXTENT 2 NO-UNDO.

    ASSIGN lb-moeda      = STRING(tt-param.i-moeda) + " - " + tt-param.c-desc-moeda
           lb-destino    = "Planilha - " + c-arquivo-excel
           lb-classifica = tt-param.c-desc-classifica2 + " - " + tt-param.c-desc-classifica3.

    RUN cria-tt-param-excel (INPUT "PAR∂METROS:",          INPUT "").
    RUN cria-tt-param-excel (INPUT "Situaá∆o das Ordens:", INPUT "").
    RUN cria-tt-param-excel (INPUT "N∆o Confirmadas:",     INPUT STRING(tt-param.l-naocot, "Sim/N∆o")).
    RUN cria-tt-param-excel (INPUT "Confirmadas:",         INPUT STRING(tt-param.l-confir, "Sim/N∆o")).
    RUN cria-tt-param-excel (INPUT "Em Cotaá∆o:",          INPUT STRING(tt-param.l-emcota, "Sim/N∆o")).
    RUN cria-tt-param-excel (INPUT "Cotadas:",             INPUT STRING(tt-param.l-cotada, "Sim/N∆o")).
    RUN cria-tt-param-excel (INPUT "Recebidas:",           INPUT STRING(tt-param.l-termin, "Sim/N∆o")).
    RUN cria-tt-param-excel (INPUT "Eliminadas:",          INPUT STRING(tt-param.l-elimin, "Sim/N∆o")).
    
    /* Pula linha */      
    RUN cria-tt-param-excel (INPUT "",                   INPUT "").
    RUN cria-tt-param-excel (INPUT "Saldos:",            INPUT "").
    RUN cria-tt-param-excel (INPUT "Saldo Zero:",        INPUT STRING(tt-param.l-zero, "Sim/N∆o")).
    RUN cria-tt-param-excel (INPUT "Pendentes Total:",   INPUT STRING(tt-param.l-total, "Sim/N∆o")).
    RUN cria-tt-param-excel (INPUT "Pendentes Parcial:", INPUT STRING(tt-param.l-parcial, "Sim/N∆o")).
    
    /* Pula linha */      
    RUN cria-tt-param-excel (INPUT "",              INPUT "").
    RUN cria-tt-param-excel (INPUT "Origem:",       INPUT "").
    RUN cria-tt-param-excel (INPUT "Manual:",       INPUT STRING(tt-param.l-manual, "Sim/N∆o")).
    RUN cria-tt-param-excel (INPUT "Dependente:",   INPUT STRING(tt-param.l-dep, "Sim/N∆o")).
    RUN cria-tt-param-excel (INPUT "Independente:", INPUT STRING(tt-param.l-indep, "Sim/N∆o")).
    
    /* Pula linha */      
    RUN cria-tt-param-excel (INPUT "",                    INPUT "").
    RUN cria-tt-param-excel (INPUT "Narrativa do Item:",  INPUT STRING(tt-param.l-nar-item, "Sim/N∆o")).
    RUN cria-tt-param-excel (INPUT "Narrativa da Ordem:", INPUT STRING(tt-param.l-nar-ordem, "Sim/N∆o")).
    &IF '{&bf_mat_versao_ems}' >= '2.062' &THEN  
        RUN cria-tt-param-excel (INPUT "Imprime Matriz de Unidade de Neg¢cio:", INPUT STRING(tt-param.l-impr-mat-uneg, "Sim/N∆o")).
    &ENDIF
    RUN cria-tt-param-excel (INPUT "Desconsidera Contratos:", INPUT STRING(tt-param.l-desconsidera-cn, "Sim/N∆o")).
    
    /* Pula linha */      
    RUN cria-tt-param-excel (INPUT "",                INPUT "").
    RUN cria-tt-param-excel (INPUT "Moeda:",          INPUT lb-moeda).
    RUN cria-tt-param-excel (INPUT "Convers∆o:",      INPUT tt-param.c-conversao).
    RUN cria-tt-param-excel (INPUT "Data Convers∆o:", INPUT STRING(tt-param.da-conv, "99/99/9999")).

    /* Pula linha */      
    RUN cria-tt-param-excel (INPUT "",                          INPUT "").
    RUN cria-tt-param-excel (INPUT "SELEÄ«O",                   INPUT "" ).
    RUN cria-tt-param-excel (INPUT "Estabelecimento Inicial:",  INPUT tt-param.c-estabelec-i).
    RUN cria-tt-param-excel (INPUT "Estabelecimento Final:",    INPUT tt-param.c-estabelec-f).
    RUN cria-tt-param-excel (INPUT "Fam°lia 1 Inicial:",        INPUT tt-param.c-familia1-i).
    RUN cria-tt-param-excel (INPUT "Fam°lia 1 Final:",          INPUT tt-param.c-familia1-f).
    RUN cria-tt-param-excel (INPUT "Fam°lia 2 Inicial:",        INPUT tt-param.c-familia2-i).
    RUN cria-tt-param-excel (INPUT "Fam°lia 2 Final:",          INPUT tt-param.c-familia2-f).
    RUN cria-tt-param-excel (INPUT "Grupo Estoque Inicial:",    INPUT STRING(tt-param.i-grupo-estoq-i)).
    RUN cria-tt-param-excel (INPUT "Grupo Estoque Final:",      INPUT STRING(tt-param.i-grupo-estoq-f)).
    RUN cria-tt-param-excel (INPUT "Item Inicial:",             INPUT tt-param.c-item-i).
    RUN cria-tt-param-excel (INPUT "Item Final:",               INPUT tt-param.c-item-f).
    RUN cria-tt-param-excel (INPUT "Descriá∆o Inicial:",        INPUT tt-param.c-descricao-i).
    RUN cria-tt-param-excel (INPUT "Descriá∆o Final:",          INPUT tt-param.c-descricao-f).
    RUN cria-tt-param-excel (INPUT "Grupo Fornecedor Inicial:", INPUT STRING(tt-param.i-grupo-fornec-i)).
    RUN cria-tt-param-excel (INPUT "Grupo Fornecedor Final:",   INPUT STRING(tt-param.i-grupo-fornec-f)).
    RUN cria-tt-param-excel (INPUT "Fornecedor Inicial:",       INPUT STRING(tt-param.i-fornec-i)).
    RUN cria-tt-param-excel (INPUT "Fornecedor Final:",         INPUT STRING(tt-param.i-fornec-f)).
    RUN cria-tt-param-excel (INPUT "Nome Abrev Inicial:",       INPUT tt-param.c-nome-abrev-i).
    RUN cria-tt-param-excel (INPUT "Nome Abrev Final:",         INPUT tt-param.c-nome-abrev-f).
    &IF '{&bf_mat_versao_ems}' >= '2.062' &THEN
        RUN cria-tt-param-excel (INPUT "UNeg Inicial:", INPUT tt-param.c-unid-neg-i).
        RUN cria-tt-param-excel (INPUT "UNeg Final:",   INPUT tt-param.c-unid-neg-f).
    &ENDIF
    RUN cria-tt-param-excel (INPUT "Comprador 1 Inicial:",      INPUT tt-param.c-comprador1-i).
    RUN cria-tt-param-excel (INPUT "Comprador 1 Final:",        INPUT tt-param.c-comprador1-f).
    RUN cria-tt-param-excel (INPUT "Comprador 2 Inicial:",      INPUT tt-param.c-comprador2-i).
    RUN cria-tt-param-excel (INPUT "Comprador 2 Final:",        INPUT tt-param.c-comprador2-f).
    RUN cria-tt-param-excel (INPUT "Processo Compra Inicial:",  INPUT STRING(tt-param.i-nr-processo-i)).
    RUN cria-tt-param-excel (INPUT "Processo Compra Final:",    INPUT STRING(tt-param.i-nr-processo-f)).
    RUN cria-tt-param-excel (INPUT "Requisitante Inicial:",     INPUT tt-param.c-requis-i).
    RUN cria-tt-param-excel (INPUT "Requisitante Final:",       INPUT tt-param.c-requis-f).
    RUN cria-tt-param-excel (INPUT "Ordem Inicial:",            INPUT STRING(tt-param.i-ordem-i)).
    RUN cria-tt-param-excel (INPUT "Ordem Final:",              INPUT STRING(tt-param.i-ordem-f)).
    RUN cria-tt-param-excel (INPUT "Data Emiss∆o Inicial:",     INPUT STRING(tt-param.da-emissao-i, "99/99/9999")).
    RUN cria-tt-param-excel (INPUT "Data Emiss∆o Final:",       INPUT STRING(tt-param.da-emissao-f, "99/99/9999")).
    RUN cria-tt-param-excel (INPUT "Data Pedido Inicial:",      INPUT STRING(tt-param.da-pedido-i, "99/99/9999")).
    RUN cria-tt-param-excel (INPUT "Data Pedido Final:",        INPUT STRING(tt-param.da-pedido-f, "99/99/9999")).
    RUN cria-tt-param-excel (INPUT "Data Entrega Inicial:",     INPUT STRING(tt-param.da-entrega-i, "99/99/9999")).
    RUN cria-tt-param-excel (INPUT "Data Entrega Final:",       INPUT STRING(tt-param.da-entrega-f, "99/99/9999")).
    RUN cria-tt-param-excel (INPUT "Dep¢sito Inicial:",         INPUT tt-param.c-depos-i).
    RUN cria-tt-param-excel (INPUT "Dep¢sito Final:",           INPUT tt-param.c-depos-f).
    RUN cria-tt-param-excel (INPUT "Centro Custo Inicial:",     INPUT tt-param.c-custo-i).
    RUN cria-tt-param-excel (INPUT "Centro Custo Final:",       INPUT tt-param.c-custo-f).
    
    /* Pula linha */      
    RUN cria-tt-param-excel (INPUT "",                          INPUT "").
    RUN cria-tt-param-excel (INPUT "CLASSIFICAÄ«O",             INPUT "").
    RUN cria-tt-param-excel (INPUT tt-param.c-desc-classifica1, INPUT lb-classifica).
    
    /* Pula linha */      
    RUN cria-tt-param-excel (INPUT "",          INPUT "").
    RUN cria-tt-param-excel (INPUT "IMPRESS«O", INPUT "").
    RUN cria-tt-param-excel (INPUT "Destino:",  INPUT lb-destino).
    RUN cria-tt-param-excel (INPUT "Usu†rio:",  INPUT tt-param.usuario).
            
    /* Pula linha */      
    RUN cria-tt-param-excel (INPUT "", INPUT "").

    /* Define largura das colunas */
    ASSIGN iParamColumnWidth[1] = 180
           iParamColumnWidth[2] = 380.
    
    /* Seta largura das colunas */
    RUN setParamColumnWidth IN h-utapi033 (INPUT iParamColumnWidth). 
    
    /* Cria aba parÉmetros */       
    RUN setTTParam IN h-utapi033 (INPUT TABLE tt-param-planilha).

END PROCEDURE.

PROCEDURE cria-tt-param-excel:

    DEF INPUT PARAM pc-descricao    AS CHAR NO-UNDO.
    DEF INPUT PARAM pc-valor        AS CHAR NO-UNDO.

    RUN pi-traduz-label (INPUT-OUTPUT pc-descricao).
    RUN pi-traduz-label (INPUT-OUTPUT pc-valor).

    /* Corrige formato dos campos Data quando vem vazios. */
    IF pc-valor = "?" THEN
        ASSIGN pc-valor = "".
    
    CREATE tt-param-planilha.
    ASSIGN tt-param-planilha.descricao = pc-descricao
           tt-param-planilha.valor     = pc-valor.

END PROCEDURE.

PROCEDURE pi-traduz-label:

    DEF INPUT-OUTPUT PARAM pc-label AS CHAR NO-UNDO.
    
    &IF "{&FNC_MULTI_IDIOMA}" = "Yes" AND '{&bf_mat_versao_ems}' >= '2.06' &THEN
        
        RUN utp/ut-liter.p (INPUT pc-label,
                            INPUT "", 
                            INPUT "").
        ASSIGN pc-label = RETURN-VALUE.
    &ENDIF
    
END PROCEDURE.
