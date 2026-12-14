/* =========================================================
   api_saldo_reposicao.i
   Include de definição das Temp-Tables
   Relatório de Saldo de Estoque e Reposição (dep. PRP) - CASP
   Substitui a extração manual do escp9955 por consulta em tempo real.
   ========================================================= */

/* -- FILTRO DE ENTRADA -----------------------------------------------------
   Todos os campos são opcionais. Vazio ("") = sem filtro naquele campo.
   it_codigo   -> filtra por INÍCIO do código do item   (BEGINS)
   desc_item   -> filtra por trecho contido na descrição (INDEX/contains)
   cod_localiz -> filtra por INÍCIO do código de localização (BEGINS)
   --------------------------------------------------------------------- */
DEFINE TEMP-TABLE tt_filtro NO-UNDO
    FIELD it_codigo   AS CHARACTER
    FIELD desc_item   AS CHARACTER
    FIELD cod_localiz AS CHARACTER.

/* -- LINHA DE RETORNO (1 registro por item + localização em PRP) ----------
   Antes era 1 linha por item com as localizações concatenadas num texto.
   Agora cada localização do item dentro do PRP vira sua própria linha,
   com a quantidade específica daquela localização (qtd_localizacao).
   Os campos de item (desc_item, saldo_geral, ordens etc.) se repetem em
   todas as linhas do mesmo item - é o mesmo padrão de "linha achatada"
   que uma planilha de Excel usaria.

   nr_linha e as colunas de ordens seguem CHARACTER porque no relatório
   original (escp9955RP.p) são concatenadas/exibidas como texto; sem o .df
   de item-uni-estab/ordem-compra/ord-prod não arrisco tipar como INTEGER.
   --------------------------------------------------------------------- */
DEFINE TEMP-TABLE tt_saldo_reposicao NO-UNDO
    FIELD it_codigo       AS CHARACTER
    FIELD desc_item       AS CHARACTER
    FIELD nr_linha        AS CHARACTER
    FIELD obtencao        AS CHARACTER   /* "Comprado" ou "Fabricado" */
    FIELD un              AS CHARACTER
    FIELD cod_localiz     AS CHARACTER   /* saldo-estoq.cod-localiz - "-" quando o item não tem saldo em nenhuma localização do PRP */
    FIELD qtd_localizacao AS DECIMAL     /* saldo-estoq.qtidade-atu daquela localização específica */
    FIELD saldo_prp       AS DECIMAL     /* soma de saldo-estoq no depósito PRP (todas as localizações) */
    FIELD saldo_geral     AS DECIMAL     /* soma de saldo-estoq em todos os depósitos */
    FIELD deposito_pad    AS CHARACTER
    FIELD qt_max          AS DECIMAL
    FIELD qt_rep          AS DECIMAL
    FIELD ordens_compra   AS CHARACTER FORMAT "x(500)"
    FIELD ordens_prod     AS CHARACTER FORMAT "x(500)"
    /* Só preenchido quando cod_localiz = "SEPARACAO_PRP" - lista de
       "cliente - pedido do cliente" (es-ped-item-separ) pra quem esse
       saldo já está reservado. */
    FIELD pedidos_separados AS CHARACTER FORMAT "x(500)".

/* -- RETORNO PADRÃO (mesmo espírito do tt_retorno usado no Recebimento) ---- */
DEFINE TEMP-TABLE tt_retorno NO-UNDO
    FIELD cod_erro   AS INTEGER
    FIELD desc_erro  AS CHARACTER FORMAT "x(256)"
    FIELD qtd_itens  AS INTEGER.

DEFINE SHARED VARIABLE c-seg-usuario AS CHARACTER NO-UNDO.
