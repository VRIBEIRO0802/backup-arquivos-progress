/* =========================================================
   api_pedidos_sequenciados.i
   Include de definicao das Temp-Tables
   Projeto: Pedidos Sequenciados | Logistica CASP

   Combina o retorno da ESPD0609 (cabecalho do pedido) com as
   informacoes de BOX/Cubagem/Peso/Situacao Embarque da ESFT9989
   e o indicador de saldo disponivel calculado de forma recursiva
   a partir da logica de itens faltantes da ESFT4006.
   ========================================================= */

/* -- LINHA DE RETORNO --------------------------------------------------- */
DEFINE TEMP-TABLE tt_linha NO-UNDO
    /* -- Identificacao / cabecalho do pedido (ESPD0609) ----------------- */
    FIELD nr_pedido          AS INTEGER
    FIELD nr_pedcli          AS CHARACTER
    FIELD cod_emitente       AS INTEGER
    FIELD nome_abrev         AS CHARACTER
    FIELD nome_emitente      AS CHARACTER
    FIELD representante      AS CHARACTER
    FIELD cod_estabel        AS CHARACTER
    FIELD dt_implant         AS DATE
    FIELD dt_entorig         AS DATE
    FIELD dt_entrega         AS DATE
    FIELD tp_pedido          AS CHARACTER
    FIELD unidade_negocio    AS CHARACTER
    FIELD cod_priori         AS INTEGER
    FIELD vl_tot_ped         AS DECIMAL
    FIELD vl_liq_abe         AS DECIMAL
    FIELD situacao_pedido    AS CHARACTER

    /* -- BOX / Cubagem / Peso / Situacao Embarque (ESFT9989) ------------ */
    FIELD valor_box          AS DECIMAL
    FIELD perc_box           AS DECIMAL
    FIELD cubagem            AS DECIMAL
    FIELD peso_bruto         AS DECIMAL
    FIELD situacao_embarque  AS CHARACTER

    /* -- Saldo disponivel (recursivo, baseado na ESFT4006) --------------- */
    FIELD saldo_disponivel   AS CHARACTER FORMAT "x(10)".

/* -- DETALHE DE ITENS DO PEDIDO (vinculado por nr_pedido) --------------- */
DEFINE TEMP-TABLE tt_item NO-UNDO
    FIELD nr_pedido            AS INTEGER
    FIELD it_codigo            AS CHARACTER
    FIELD desc_item            AS CHARACTER
    FIELD situacao_item        AS CHARACTER FORMAT "x(10)"   /* Atendido / Faltando */
    FIELD qt_falta             AS DECIMAL
    /* -- Saldo Total Disponivel = normal + PRP somados, mostrado pra
       qualquer pedido faltante. Saldo Disponivel PRP = so' o saldo do
       deposito PRP - preenchido (?  = vazio senao) apenas quando o
       pedido e' "revenda" (ver pi-usa-deposito-prp). Pedido revenda
       PODE consumir os dois somados (por isso pra ele
       saldo_disponivel_decisao = saldo_disponivel_item); os demais
       pedidos NUNCA podem consumir do PRP, entao pra eles
       saldo_disponivel_decisao = so' o normal (pode ser menor que o
       "Saldo Total" exibido, que inclui o PRP que eles nao podem usar).
       saldo_disponivel_decisao e' usado pelo filtro "saldo suficiente"
       da tela pra ficar consistente com a coluna Situacao do pedido. */
    FIELD saldo_disponivel_item     AS DECIMAL
    FIELD saldo_disponivel_prp      AS DECIMAL
    FIELD saldo_disponivel_decisao  AS DECIMAL.

/* -- ORIGEM DO ATENDIMENTO DE CADA ITEM FALTANTE (endpoint separado,
   pi-listar-origem-atendimento) - vinculado por (nr_pedido, it_codigo)
   aos registros "Faltando" de tt_item. Calculado a parte de pi-listar
   porque precisa de buscas extras de Ordem de Producao/Operacao que
   nao valem a pena rodar pra TODO item de TODO pedido do relatorio -
   o front carrega a listagem normal primeiro e busca isso depois, em
   segundo plano.
   Prioridade: 1) OP do Pedido - ja existe Ordem de Producao deste
   item vinculada a este pedido; 2) Saldo em Estoque - nao tem OP no
   pedido, mas o saldo disponivel cobre a quantidade faltante;
   3) OP Iniciada Disponivel - nao tem OP no pedido nem saldo, mas
   existe uma OP do mesmo item, ja Iniciada (estado 6), sem vinculo
   com nenhum pedido (cada OP livre so' e' oferecida a UM pedido,
   nunca repetida). Vazio = nenhuma das tres opcoes encontrada. ----- */
DEFINE TEMP-TABLE tt_origem_item NO-UNDO
    FIELD nr_pedido           AS INTEGER
    FIELD it_codigo           AS CHARACTER
    FIELD origem_atendimento  AS CHARACTER FORMAT "x(22)"
    FIELD nr_ord_produ        AS INTEGER
    FIELD estado_ordem        AS CHARACTER FORMAT "x(20)"
    FIELD grupo_maquina       AS CHARACTER FORMAT "x(9)"
    /* -- Tempos da operacao ATUAL da OP (oper-ord.tempo-prepar/
       tempo-homem/tempo-maquin - mesmo registro de onde vem
       grupo_maquina) --------------------------------------------- */
    FIELD tempo_preparacao    AS DECIMAL
    FIELD tempo_homem         AS DECIMAL
    FIELD tempo_maquina       AS DECIMAL
    /* -- Alem da OP acima (do proprio item, quando existe), o item
       tambem pode estar reservado como MATERIA-PRIMA de uma OP de
       OUTRO item (item pai) do mesmo pedido - preenchido quando os
       dois casos ocorrem ao mesmo tempo, pra deixar isso visivel na
       tela em vez de esconder um atras do outro. --------------------- */
    FIELD nr_ord_produ_comp   AS INTEGER
    FIELD it_codigo_pai       AS CHARACTER
    FIELD desc_item_pai       AS CHARACTER.

/* -- RELACAO DE FALTAS DE UM PEDIDO (endpoint separado, sob demanda,
   chamado pelo botao "Imprimir Faltas" no modal de itens do pedido) -
   porte da ESFT4006 (esft4006rp.p, bloco i-relatorio = 1), restrito a
   UM pedido. tt_falta_op = cabecalho de cada Ordem de Producao (uma
   aba/folha por OP no Excel gerado no front, igual ao modelo Excel
   original); tt_falta_linha = cada linha de item faltante dentro da
   OP (ja com a quantidade dividida por local de estoque, quando o
   saldo de um so local nao cobre a falta toda - mesma logica de
   "cascata" de locais do relatorio original). ------------------------ */
DEFINE TEMP-TABLE tt_falta_op NO-UNDO
    FIELD nr_ord_prod   AS INTEGER FORMAT ">>>>>>>9"
    FIELD nr_pedcli     AS CHARACTER
    FIELD representante AS CHARACTER
    FIELD dt_entrega    AS DATE
    FIELD nome_emit     AS CHARACTER
    FIELD situacao      AS CHARACTER
    FIELD qt_ordem      AS DECIMAL
    FIELD item_pai      AS CHARACTER
    FIELD desc_item_pai AS CHARACTER
    /* Texto a codificar em Code128 no front (nr da OP, ou do pedido
       do cliente quando o item nao tem OP - nr_ord_prod = 0) -------- */
    FIELD codigo_barra  AS CHARACTER.

DEFINE TEMP-TABLE tt_falta_linha NO-UNDO
    FIELD nr_ord_prod  AS INTEGER FORMAT ">>>>>>>9"    /* liga com tt_falta_op.nr_ord_prod */
    FIELD it_codigo    AS CHARACTER
    FIELD desc_item    AS CHARACTER
    FIELD quantidade   AS DECIMAL
    FIELD un           AS CHARACTER
    FIELD peso         AS DECIMAL
    FIELD perc_falta   AS DECIMAL
    FIELD atende       AS CHARACTER FORMAT "x(3)"   /* Sim / Nao */
    FIELD saldo_estoq  AS DECIMAL
    FIELD local        AS CHARACTER
    FIELD observacao   AS CHARACTER.

/* -- RETORNO PADRAO (nao mexe) ------------------------------------------ */
DEFINE TEMP-TABLE tt_retorno NO-UNDO
    FIELD cod_erro   AS INTEGER
    FIELD desc_erro  AS CHARACTER FORMAT "x(256)"
    FIELD qtd_itens  AS INTEGER.
