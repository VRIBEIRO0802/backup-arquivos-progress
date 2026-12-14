/****************************************************************************
** Programa: ESPD0609 - Listagem de Pedidos Resumidos
** Autor: Claiton Luis Perin
** Data: 09/11/2005
** Alterado: 07/08/2006 - Claiton Luis Perin
** Obs: Criado l¢gica para imprimir subtotal e total. TambÇm foi criado 
** logica para substituir caracteres especiais do campo ped-venda.cond-esp
** por espaáo em branco. Neste mesmo programa foi implementado logica
** para classificacao.
** Alterado: 31/10/2006 - Claiton Luis Perin
** Obs: Incluido l¢gica para imprimir o caracter '*' ao final da linha caso
** o pedido esteja aprovado.
** Alterado: 17/01/2008 - Claiton Luis Perin
** Obs: Programa alterado conforme SST n£mero 1994 aberta em 17/01/2008.
** Alterado: 14/10/2009 - Claiton Luis Perin
** Obs: Programa alterado conforme SST n£mero 3278 aberta em 14/10/2009.
** Alterado: 29/06/2012 - Claiton Luis Perin (Migraá∆o EMS 206)

** Alterado: 06/09/2012 - Claiton Luis Perin (Migraá∆o EMS 206 para TOTVS 11.52)
** Alterado: 11/11/2013 - Clkaiton Luis Perin (Chamado nr. 5588)
** Alterado: 05/12/2013 - Clkaiton Luis Perin (Chamado nr. 5725)

** Alterado: 18/05/2026 - Vitor Ribeiro (Chamado nr. 1340 - GLPI)
***************************************************************************/

{include/i-prgvrs.i ESPD0609RP 12.01.04.000}

&GLOBAL-DEFINE RTF NO

&SCOPED-DEFINE pagesize 42   

/* ==========================================================================
   DEFINIÄÂES DE DADOS (TEMP-TABLES)
   ========================================================================== */
define temp-table tt-param no-undo
    field destino          as integer
    field arquivo          as char format "x(35)"
    field usuario          as char format "x(12)"
    field data-exec        as date
    field hora-exec        as INTEGER
    field classifica       as integer
    field desc-classifica  as char format "x(40)"
    field modelo-rtf       as char format "x(35)"
    field l-habilitaRtf    as LOG
    FIELD dt-ini-emissao      LIKE ped-venda.dt-emissao
    FIELD dt-fim-emissao      LIKE ped-venda.dt-emissao
    FIELD dt-ini-implantacao  LIKE ped-venda.dt-emissao
    FIELD dt-fim-implantacao  LIKE ped-venda.dt-emissao
    FIELD dt-ini-entrega      LIKE ped-venda.dt-emissao
    FIELD dt-fim-entrega      LIKE ped-venda.dt-emissao
    FIELD c-ini-tp            LIKE ped-venda.tp-pedido
    FIELD c-fim-tp            LIKE ped-venda.tp-pedido
    FIELD i-ini-prioridade    LIKE ped-venda.cod-priori
    FIELD i-fim-prioridade    LIKE ped-venda.cod-priori
    FIELD c-aberto            AS CHARACTER FORMAT 'X(3)'
    FIELD c-atende-total      AS CHARACTER FORMAT 'X(3)'
    FIELD c-atende-parcial    AS CHARACTER FORMAT 'X(3)'
    FIELD c-pendentes         AS CHARACTER FORMAT 'X(3)'
    FIELD c-suspensos         AS CHARACTER FORMAT 'X(3)'
    FIELD c-cancelados        AS CHARACTER FORMAT 'X(3)'
    FIELD c-ini-estabel       LIKE ped-venda.cod-estabel
    FIELD c-fim-estabel       LIKE ped-venda.cod-estabel
    FIELD c-repre-inicial     LIKE ped-venda.no-ab-reppri
    FIELD c-repre-final       LIKE ped-venda.no-ab-reppri
    FIELD l-sit-1             AS LOGICAL
    FIELD l-sit-2             AS LOGICAL
    FIELD l-sit-3             AS LOGICAL
    FIELD l-sit-4             AS LOGICAL
    FIELD l-sit-5             AS LOGICAL
    FIELD ini-nr-pedcli       LIKE ped-venda.nr-pedcli
    FIELD fim-nr-pedcli       LIKE ped-venda.nr-pedcli
    FIELD l-xml AS LOGICAL INIT NO
    FIELD l-xml-item AS LOGICAL INIT NO
    FIELD cod-portador-ini LIKE ped-venda.cod-portador
    FIELD cod-portador-fim LIKE ped-venda.cod-portador
    
    field l-listar-cotacao as log
    field l-listar-pedido as log
    field i-ped-completo as int.

DEFINE TEMP-TABLE tt-raw-digita NO-UNDO
    FIELD raw-digita       AS RAW.

DEFINE TEMP-TABLE tt-ped-venda NO-UNDO
    FIELD tt-nr-pedido     LIKE ped-venda.nr-pedido 
    FIELD tt-nr-pedcli     LIKE ped-venda.nr-pedcli 
    FIELD tt-cod-emitente  LIKE ped-venda.cod-emitente
    FIELD tt-nome-abrev    LIKE ped-venda.nome-abrev
    FIELD tt-estado        LIKE emitente.estado
    FIELD tt-cidade        LIKE emitente.cidade
    FIELD tt-no-ab-reppri  LIKE ped-venda.no-ab-reppri
    FIELD tt-dt-implant    LIKE ped-venda.dt-implant
    FIELD tt-dt-entorig    LIKE ped-venda.dt-entorig
    FIELD tt-dt-entrega    LIKE ped-venda.dt-entrega
    FIELD tt-tp-pedido     LIKE ped-venda.tp-pedido
    FIELD tt-vl-tot-ped    LIKE ped-venda.vl-tot-ped
    FIELD tt-vl-liq-abe    LIKE ped-venda.vl-liq-abe
    FIELD tt-c-situacao    AS CHARACTER FORMAT "x(08)"
    FIELD tt-cod-priori    LIKE ped-venda.cod-priori
    FIELD tt-c-descrcp     AS CHARACTER FORMAT "x(02)"
    FIELD tt-c-descrce     AS CHARACTER FORMAT "x(07)" INIT ''
    FIELD tt-condicao      AS CHARACTER FORMAT 'x(01)'
    FIELD tt-portador-ped  LIKE ped-venda.cod-portador
    FIELD tt-modalidade-ped LIKE ped-venda.modalidade
    FIELD tt-portador-cli  LIKE emitente.portador
    FIELD tt-modalidade-cli LIKE emitente.modalidade
    FIELD tt-credito       AS CHARACTER FORMAT "x(20)"
    FIELD tt-unidade       AS CHARACTER FORMAT "x(40)"
    FIELD tt-dt-alteracao  AS DATE
    FIELD tt-dt-apr-cred   AS DATE.

/* ==========================================================================
   RECEBIMENTO DE PAR∂METROS E INCLUDES
   ========================================================================== */
DEFINE INPUT PARAMETER raw-param AS RAW NO-UNDO.
DEFINE INPUT PARAMETER TABLE FOR tt-raw-digita.

CREATE tt-param.
RAW-TRANSFER raw-param TO tt-param.

{include/i-rpvar.i}
{"includes\xml-excel-com-formula.i"}

DEFINE VARIABLE h-acomp   AS HANDLE     NO-UNDO.
DEFINE VARIABLE v-num-reg-lidos AS INTEGER NO-UNDO.
DEFINE VARIABLE c-descred      AS CHARACTER FORMAT "x(80)" NO-UNDO.
DEFINE VARIABLE c-descrcp      AS CHARACTER FORMAT "x(02)" NO-UNDO.
DEFINE VARIABLE c-situacao     AS CHARACTER FORMAT "x(08)" NO-UNDO.
DEFINE VARIABLE c-descrce      AS CHARACTER FORMAT "x(07)" NO-UNDO.
DEFINE VARIABLE i-cont         AS INTEGER FORMAT "99"      NO-UNDO.
DEFINE VARIABLE c-credito-ped  AS CHARACTER FORMAT "x(20)" NO-UNDO.
DEFINE VARIABLE c-unidade-ped  AS CHARACTER FORMAT "x(40)" NO-UNDO.

DEFINE VARIABLE i-tp-pedido-numero AS INTEGER NO-UNDO.

/* ==========================================================================
   FRAMES DE IMPRESS«O (MODO TEXTO)
   ========================================================================== */
FORM
    SKIP(2)
    "*--------------------  PARAMETROS  -----------------*"              AT 01
    "*-------------------------   SELECAO   -------------------------*" AT 057
    tt-param.c-ini-estabel        LABEL "Estabelecimento de"     COLON 80
    tt-param.c-fim-estabel        LABEL "ate"                    COLON 96
    tt-param.c-aberto             LABEL "Abertos"                COLON 30
    tt-param.dt-ini-emissao       LABEL "Data de Emissao de"     COLON 80
    tt-param.dt-fim-emissao       LABEL "ate"                    COLON 96

    tt-param.c-atende-total       LABEL "Atend.Total"            COLON 30
    tt-param.dt-ini-implantacao   LABEL "Data de Implantacao de" COLON 80
    tt-param.dt-fim-implantacao   LABEL "ate"                    COLON 96
    tt-param.c-atende-parcial     LABEL "Atend.Parcial"          COLON 30
    tt-param.dt-ini-entrega       LABEL "Data de Entrega de"     COLON 80
    tt-param.dt-fim-entrega       LABEL "ate"                    COLON 96
    tt-param.c-pendentes          LABEL "Pendentes"              COLON 31
    tt-param.c-suspenso           LABEL "Suspensos"              COLON 31
    tt-param.c-ini-tp             LABEL "Tipo de"                COLON 80
    tt-param.c-fim-tp             LABEL "ate"                    COLON 96
    tt-param.c-cancela            LABEL "Cancelados"             COLON 31
    tt-param.i-ini-prioridade     LABEL "Prioridade de"          COLON 80
    tt-param.i-fim-prioridade     LABEL "ate"                    COLON 96
    c-descred                     LABEL "Credito"                COLON 30 
    SKIP(1)
    tt-param.desc-classifica      LABEL "Classificaá∆o"          COLON 31 
    SKIP(2)
WITH DOWN WIDTH 136 NO-BOX SIDE-LABELS STREAM-IO FRAME f-par-imp.

FORM 
                                                  SKIP(2)
  SPACE(086) "---------------- ----------------"  SKIP
  SPACE(086) tt-ped-venda.tt-vl-tot-ped
  tt-ped-venda.tt-vl-liq-abe                            SKIP(1)
WITH DOWN WIDTH 136 NO-LABELS NO-BOX STREAM-IO FRAME f-tot-ped.

FORM
  SPACE(086) "---------------- ----------------" SKIP
  SPACE(086) tt-ped-venda.tt-vl-tot-ped 
  tt-ped-venda.tt-vl-liq-abe                           SKIP(1)
WITH DOWN WIDTH 136 NO-LABELS NO-BOX STREAM-IO FRAME f-tot-tp.

FORM
   tt-ped-venda.tt-nr-pedcli    COLUMN-LABEL "Ped Cliente"
   tt-ped-venda.tt-cod-emitente COLUMN-LABEL "Codigo"
   tt-ped-venda.tt-nome-abrev   COLUMN-LABEL "Cliente"
   tt-ped-venda.tt-no-ab-reppri COLUMN-LABEL "Representant"
   tt-ped-venda.tt-dt-implant   COLUMN-LABEL "Implatacao"   
   tt-ped-venda.tt-dt-entorig   COLUMN-LABEL "Entr Orig"
   tt-ped-venda.tt-dt-entrega   COLUMN-LABEL "Entrega"
   tt-ped-venda.tt-tp-pedido    COLUMN-LABEL "TP"
   tt-ped-venda.tt-vl-tot-ped   COLUMN-LABEL "Valor Pedido"
   tt-ped-venda.tt-vl-liq-abe   COLUMN-LABEL "Vl.Liq.Aberto"
   tt-ped-venda.tt-c-situacao   COLUMN-LABEL "Situacao"
   tt-ped-venda.tt-cod-priori   COLUMN-LABEL "PR"
   tt-ped-venda.tt-c-descrcp    COLUMN-LABEL "CP"
   tt-ped-venda.tt-c-descrce    COLUMN-LABEL "It. Ped" SPACE(001)
   tt-ped-venda.tt-condicao     NO-LABEL      
WITH DOWN WIDTH 180 NO-BOX STREAM-IO NO-ATTR-SPACE FRAME f-reg.


{include/i-rpout.i &STREAM="stream str-rp"}
{include/i-rpcab.i &STREAM="str-rp"}


/* ==========================================================================
   BLOCO PRINCIPAL
   ========================================================================== */
ASSIGN  
    c-programa      = "ESPD0609"
    c-versao        = "2.00"
    c-revisao       = ".00.000"
    c-empresa       = "Casp S/A Industria e Comercio"
    c-sistema       = "EMS"
    c-titulo-relat  = "Listagem de Pedidos Resumidos".

/* Oculta cabeáalho/rodapÇ se RTF n∆o habilitado */
IF tt-param.l-habilitaRTF <> YES THEN DO:
    VIEW STREAM str-rp FRAME f-cabec.
    VIEW STREAM str-rp FRAME f-rodape.
END.

/* Inicializa a tela de progresso */
run utp/ut-acomp.p persistent set h-acomp.
run pi-inicializar in h-acomp(input "Acompanhamento Relat¢rio").
assign v-num-reg-lidos = 0.

RUN gera-relatorio.


/* ==========================================================================
   ROTINA PRINCIPAL: GERA-RELATORIO
   Respons†vel por varrer a base de dados (ped-venda), aplicar regras de
   neg¢cio e popular a Temp-Table (tt-ped-venda).
   ========================================================================== */
PROCEDURE gera-relatorio:

    EMPTY TEMP-TABLE tt-ped-venda.

    IF tt-param.l-sit-1 THEN c-descred = '(Nao Avaliados) '.
    IF tt-param.l-sit-2 THEN c-descred = c-descred + '(Avaliados) '.
    IF tt-param.l-sit-3 THEN c-descred = c-descred + '(Aprovados) '.
    IF tt-param.l-sit-4 THEN c-descred = c-descred + '(Nao Aprovados) '.
    IF tt-param.l-sit-5 THEN c-descred = c-descred + '(Pend.de Informacoes)'.

    /* Imprime cabeáalho de parÉmetros na sa°da texto */
    DISPLAY STREAM str-rp
        tt-param.c-ini-estabel
        tt-param.c-fim-estabel
        tt-param.c-aberto            
        tt-param.dt-ini-emissao       
        tt-param.dt-fim-emissao      
        tt-param.c-atende-total       
        tt-param.dt-ini-implantacao   
        tt-param.dt-fim-implantacao  
        tt-param.c-atende-parcial    
        tt-param.dt-ini-entrega       
        tt-param.dt-fim-entrega       
        tt-param.c-pendentes          
        tt-param.c-suspenso         
        tt-param.c-ini-tp             
        tt-param.c-fim-tp            
        tt-param.c-cancela            
        tt-param.i-ini-prioridade     
        tt-param.i-fim-prioridade     
        c-descred  
        tt-param.desc-classifica WITH STREAM-IO FRAME f-par-imp.

    /* Busca os pedidos filtrando pelos parÉmetros da tela */
    FOR EACH ped-venda USE-INDEX ch-estcli 
                        WHERE ((ped-venda.log-cotacao = NO AND tt-param.l-listar-cotacao = TRUE) OR 
                               (ped-venda.log-cotacao = YES AND tt-param.l-listar-pedido = TRUE)) 
                         AND (
                            (tt-param.i-ped-completo <> 2 AND ped-venda.completo = TRUE) OR
                            (tt-param.i-ped-completo <> 1 AND ped-venda.completo = FALSE)
                         )
                         AND  ped-venda.cod-estabel >= tt-param.c-ini-estabel
                         AND  ped-venda.cod-estabel <= tt-param.c-fim-estabel
                         AND  ped-venda.cod-portador >= tt-param.cod-portador-ini
                         AND  ped-venda.cod-portador <= tt-param.cod-portador-fim
                         AND  ped-venda.dt-emissao >= tt-param.dt-ini-emissao
                         AND  ped-venda.dt-emissao <= tt-param.dt-fim-emissao
                         AND  ped-venda.dt-implant >= tt-param.dt-ini-implantacao
                         AND  ped-venda.dt-implant <= tt-param.dt-fim-implantacao
                         AND  ped-venda.dt-entrega >= tt-param.dt-ini-entrega
                         AND  ped-venda.dt-entrega <= tt-param.dt-fim-entrega
                         AND  ped-venda.cod-priori >= tt-param.i-ini-prioridade
                         AND  ped-venda.cod-priori <= tt-param.i-fim-prioridade
                         AND  ped-venda.tp-pedido  >= tt-param.c-ini-tp
                         AND  ped-venda.tp-pedido  <= tt-param.c-fim-tp
                         AND  ped-venda.no-ab-reppri >= tt-param.c-repre-inicial
                         AND  ped-venda.no-ab-reppri <= tt-param.c-repre-final
                         AND  ped-venda.nr-pedcli >= ini-nr-pedcli AND ped-venda.nr-pedcli <= fim-nr-pedcli
                         AND((ped-venda.cod-sit-aval = 1 AND tt-param.l-sit-1 = TRUE) OR (ped-venda.cod-sit-aval = 2 AND tt-param.l-sit-2 = TRUE) OR
                             (ped-venda.cod-sit-aval = 3 AND tt-param.l-sit-3 = TRUE) OR (ped-venda.cod-sit-aval = 4 AND tt-param.l-sit-4 = TRUE) OR
                             (ped-venda.cod-sit-aval = 5 AND tt-param.l-sit-5 = TRUE)) NO-LOCK BREAK BY ped-venda.tp-pedido
                                                                                         BY ped-venda.dt-implant
                                                                                         BY ped-venda.nr-pedcli:
                                                                                         
        /* Regras de Situaá∆o de Atendimento do Pedido */
        c-situacao = "?".
    
        IF ped-venda.cod-sit-ped = 1 THEN
            IF tt-param.c-aberto = 'N∆o' THEN NEXT.
            ELSE c-situacao = "Aberto  ".
    
        IF ped-venda.cod-sit-ped = 2 THEN
            IF tt-param.c-atende-parcial = 'N∆o' THEN NEXT.
            ELSE c-situacao = "Atd Parc".
    
        IF ped-venda.cod-sit-ped = 3 THEN
            IF tt-param.c-atende-total  = 'N∆o' THEN NEXT.
            ELSE c-situacao = "Atd Tot ".
    
        IF ped-venda.cod-sit-ped = 4 THEN
           IF ped-venda.vl-liq-abe > 0 THEN
              IF tt-param.c-atende-parcial = 'N∆o' THEN NEXT.
              ELSE c-situacao = "Atd Parc".
           ELSE
              IF tt-param.c-pendente = 'N∆o' THEN NEXT.
              ELSE c-situacao = "Pendente".
    
        IF ped-venda.cod-sit-ped = 5 THEN
            IF tt-param.c-suspensos = 'N∆o' THEN NEXT.
            ELSE c-situacao = "Suspenso".
    
        IF ped-venda.cod-sit-ped = 6 THEN
            IF tt-param.c-cancelados = 'N∆o' THEN NEXT.
            ELSE c-situacao = "Cancel  ".
    
        /* Regras de Condiá∆o de Pagamento */
        FIND cond-pagto WHERE cond-pagto.cod-cond-pag = ped-venda.cod-cond-pag NO-LOCK NO-ERROR.

        IF AVAILABLE cond-pagto THEN DO:
            IF cond-pagto.cod-cond-pag = 150 THEN c-descrcp = "FI".
            ELSE IF cond-pagto.cod-cond-pag = 151 THEN c-descrcp = "PR".
            ELSE IF cond-pagto.cod-cond-pag = 152 THEN c-descrcp = "CR".
            ELSE c-descrcp = "RP".
        END.
        ELSE c-descrcp = "RP".

        ASSIGN v-num-reg-lidos = v-num-reg-lidos + 1.
        RUN pi-acompanhar IN h-acomp(INPUT STRING(v-num-reg-lidos)). 

        c-descrce = "".
        DO i-cont = 1 TO 7:
            IF ASC(SUBSTRING(ped-venda.cond-espec, i-cont, 1)) = 10 THEN
                c-descrce = c-descrce + CHR(32).
            ELSE
                c-descrce = c-descrce + SUBSTRING(ped-venda.cond-espec, i-cont, 1).        
        END.

        FIND FIRST emitente WHERE emitente.cod-emitente = ped-venda.cod-emitente NO-LOCK NO-ERROR.

        /* --------------------------------------------------------------------
           Avaliaá∆o de CrÇdito e Definiá∆o de Unidade 
           -------------------------------------------------------------------- */
        c-credito-ped = "".
        c-unidade-ped = "".

        /* Traduá∆o do status de crÇdito */
        CASE ped-venda.cod-sit-aval:
            WHEN 1 THEN c-credito-ped = "N∆o Avaliado".
            WHEN 2 THEN c-credito-ped = "Avaliado".
            WHEN 3 THEN c-credito-ped = "Aprovado".
            WHEN 4 THEN c-credito-ped = "N∆o Aprovado".
            WHEN 5 THEN c-credito-ped = "Pendente".
            OTHERWISE   c-credito-ped = "N∆o Avaliado".
        END CASE.

        i-tp-pedido-numero = INTEGER(ped-venda.tp-pedido) NO-ERROR.

        CASE i-tp-pedido-numero:
            WHEN 1 THEN c-unidade-ped = "PEÄAS INCUBAÄ«O".
            WHEN 2 THEN c-unidade-ped = "PEÄAS MATRIZ".
            WHEN 3 THEN c-unidade-ped = "PEÄAS CORTE".
            WHEN 4 THEN c-unidade-ped = "PEÄAS ARMAZENAGEM".
            WHEN 5 THEN c-unidade-ped = "PEÄAS SUINOCULTURA".
            WHEN 6 THEN c-unidade-ped = "SUINOCULTURA".
            WHEN 11 THEN c-unidade-ped = "EQUIP. MATRIZ".
            WHEN 12 THEN c-unidade-ped = "EQUIP. CORTE".
            WHEN 13 THEN c-unidade-ped = "EQUIP. ARMAZENAGEM".
            WHEN 14 THEN c-unidade-ped = "EQUIP. PERUS".
            WHEN 15 THEN c-unidade-ped = "EQUIP. AVESTRUZ".
            WHEN 18 THEN c-unidade-ped = "EQUIP. SUINOCULTURA".
            WHEN 20 THEN c-unidade-ped = "BONIFICAÄ«O INCUBAÄ«O".
            WHEN 21 THEN c-unidade-ped = "BONIFICAÄ«O CORTE".
            WHEN 22 THEN c-unidade-ped = "BONIFICAÄ«O ARMAZENAGEM".
            WHEN 23 THEN c-unidade-ped = "BONIFICAÄ«O SUINOCULTURA".
            WHEN 24 THEN c-unidade-ped = "BONIFICAÄ«O MATRIZES".
            WHEN 25 THEN c-unidade-ped = "BONIFICAÄ«O ARMAZENAGEM".
            WHEN 26 THEN c-unidade-ped = "BONIFICAÄ«O MATRIZES".
            WHEN 27 THEN c-unidade-ped = "BONIFICAÄ«O INCUBAÄ«O".
            WHEN 28 THEN c-unidade-ped = "BONIFICAÄ«O INCUBAÄ«O".
            WHEN 29 THEN c-unidade-ped = "BONIFICAÄ«O SUINOCULTURA".
            WHEN 30 THEN c-unidade-ped = "EQUIP. INCUBAÄ«O PRATELEIRA".
            WHEN 31 THEN c-unidade-ped = "EQUIP. INCUBAÄ«O CARRINHO".
            WHEN 32 THEN c-unidade-ped = "EQUIP. INCUBAÄ«O".
            WHEN 33 THEN c-unidade-ped = "EQUIP. MATRIZ".
            WHEN 34 THEN c-unidade-ped = "EQUIP. CORTE".
            WHEN 35 THEN c-unidade-ped = "EQUIP. ARMAZENAGEM".
            WHEN 36 THEN c-unidade-ped = "EQUIP. SUINOCULTURA".
            WHEN 42 THEN c-unidade-ped = "PEÄAS INCUBAÄ«O".
            WHEN 43 THEN c-unidade-ped = "PEÄAS MATRIZ".
            WHEN 44 THEN c-unidade-ped = "PEÄAS CORTE".
            WHEN 45 THEN c-unidade-ped = "PEÄAS ARMAZENAGEM".
            WHEN 46 THEN c-unidade-ped = "PEÄAS SUINOCULTURA".
            WHEN 49 THEN c-unidade-ped = "EMPRESTIMOS DE BENS DO ATIVO IMOBILIZADO".
            WHEN 50 THEN c-unidade-ped = "CORTE".
            WHEN 51 THEN c-unidade-ped = "INCUBAÄ«O".
            WHEN 52 THEN c-unidade-ped = "MATRIZ".
            WHEN 53 THEN c-unidade-ped = "ARMAZENAGEM".
            WHEN 54 THEN c-unidade-ped = "SUINOCULTURA".
            WHEN 55 THEN c-unidade-ped = "TRANFERENCIAS DE BENS DO ATIVO IMOBILIZADO".
            WHEN 56 THEN c-unidade-ped = "TRANSFERENCIAS DE ESTOQUES P/ FILIAL - MT".
            WHEN 57 THEN c-unidade-ped = "TRANSFERENCIAS DE ESTOQUES P/ FILIAL - PR".
            WHEN 58 THEN c-unidade-ped = "TRANSFERENCIAS DE ESTOQUES P/ FILIAL - GO".
            WHEN 59 THEN c-unidade-ped = "TRANSFERENCIAS DE ESTOQUES P/ FILIAL AMPARO (8)".
            WHEN 60 THEN c-unidade-ped = "SERVIÄO INCUBAÄ«O PRATELEIRA".
            WHEN 61 THEN c-unidade-ped = "SERVIÄO INCUBAÄ«O CARRIMHO".
            WHEN 62 THEN c-unidade-ped = "SERVIÄO MATRIZ".
            WHEN 63 THEN c-unidade-ped = "SERVIÄO CORTE".
            WHEN 64 THEN c-unidade-ped = "SERVIÄO ARMAZENAGEM".
            WHEN 65 THEN c-unidade-ped = "SERVIÄO SUINOCULTURA".
            WHEN 70 THEN c-unidade-ped = "SERVIÄO INCUBAÄ«O PRATELEIRA".
            WHEN 71 THEN c-unidade-ped = "SERVIÄO INCUBAÄ«O CARRINHO".
            WHEN 72 THEN c-unidade-ped = "SERVIÄO MATRIZ".
            WHEN 73 THEN c-unidade-ped = "SERVIÄO CORTE".
            WHEN 74 THEN c-unidade-ped = "SERVIÄO ARMAZENAGEM".
            WHEN 75 THEN c-unidade-ped = "SERVIÄO SUINOCULTURA".
            WHEN 82 THEN c-unidade-ped = "SERVIÄO INCUBAÄ«O".
            WHEN 83 THEN c-unidade-ped = "SERVIÄO MATRIZ".
            WHEN 84 THEN c-unidade-ped = "SERVIÄO CORTE".
            WHEN 85 THEN c-unidade-ped = "SERVIÄO ARMAZENAGEM".
            WHEN 86 THEN c-unidade-ped = "SERVIÄO SUINOCULURA".
            WHEN 87 THEN c-unidade-ped = "BONIFICAÄ«O PROTE÷NA ANIMAL".
            WHEN 88 THEN c-unidade-ped = "BONIFICAÄ«O ARMAZENAGEM".
            WHEN 90 THEN c-unidade-ped = "DEVOLUÄ«O VENDA E RETORNO EMPRESTIMO - CORTE".
            WHEN 91 THEN c-unidade-ped = "DEVOLUÄ«O VENDA E RETORNO EMPRESTIMO - INCUBAÄ«O".
            WHEN 92 THEN c-unidade-ped = "DEVOLUÄ«O VENDA E RETORNO EMPRESTIMO - MATRIZ".
            WHEN 93 THEN c-unidade-ped = "DEVOLUÄ«O VENDA E RETORNO EMPRESTIMO - ARMAZENAGEM".
            WHEN 94 THEN c-unidade-ped = "DEVOLUÄ«O VENDA E RETORNO EMPRESTIMO - SUINOCULTURA".
            OTHERWISE c-unidade-ped = "".
        END CASE.

        CREATE tt-ped-venda.
        ASSIGN
            tt-ped-venda.tt-nr-pedido      = ped-venda.nr-pedido 
            tt-ped-venda.tt-nr-pedcli      = ped-venda.nr-pedcli 
            tt-ped-venda.tt-cod-emitente   = ped-venda.cod-emitente
            tt-ped-venda.tt-nome-abrev     = ped-venda.nome-abrev
            tt-ped-venda.tt-estado         = emitente.estado
            tt-ped-venda.tt-cidade         = emitente.cidade
            tt-ped-venda.tt-no-ab-reppri   = ped-venda.no-ab-reppri
            tt-ped-venda.tt-dt-implant     = ped-venda.dt-implant
            tt-ped-venda.tt-dt-entorig     = ped-venda.dt-entorig
            tt-ped-venda.tt-dt-entrega     = ped-venda.dt-entrega
            tt-ped-venda.tt-tp-pedido      = ped-venda.tp-pedido
            tt-ped-venda.tt-vl-tot-ped     = ped-venda.vl-tot-ped
            tt-ped-venda.tt-vl-liq-abe     = ped-venda.vl-liq-abe
            tt-ped-venda.tt-c-situacao     = c-situacao
            tt-ped-venda.tt-cod-priori     = ped-venda.cod-priori
            tt-ped-venda.tt-c-descrcp      = c-descrcp
            tt-ped-venda.tt-c-descrce      = c-descrce
            tt-ped-venda.tt-condicao       = '*' WHEN ped-venda.cod-sit-aval = 3
            tt-ped-venda.tt-portador-ped   = ped-venda.cod-portador
            tt-ped-venda.tt-modalidade-ped = ped-venda.modalidade
            tt-ped-venda.tt-portador-cli   = emitente.portador
            tt-ped-venda.tt-modalidade-cli = emitente.modalidade
            tt-ped-venda.tt-credito        = c-credito-ped
            tt-ped-venda.tt-unidade        = c-unidade-ped
            tt-ped-venda.tt-dt-alteracao   = ped-venda.dt-useralt
            tt-ped-venda.tt-dt-apr-cred    = ped-venda.dt-apr-cred.
    END.

    IF tt-param.l-xml THEN DO:
        RUN gera-excel.
    END.
    ELSE IF tt-param.l-xml-item THEN DO:
        RUN gera-excel-item.
    END.
    ELSE DO:
        CASE (tt-param.classifica):
            WHEN 1 THEN RUN ord-cliente.
            WHEN 2 THEN RUN ord-pedido.
            WHEN 3 THEN RUN ord-entrega.
            WHEN 4 THEN RUN ord-representante.
            WHEN 5 THEN RUN ord-tipo-pedido.
            WHEN 6 THEN RUN ord-tipo-entrega.
            WHEN 7 THEN RUN ord-mes-tipo-entrega.
        END CASE.
    END.
END.

/* ==========================================================================
   PROCEDIMENTOS DE IMPRESS«O
   ========================================================================== */

PROCEDURE ord-cliente:
    FOR EACH tt-ped-venda NO-LOCK BREAK BY tt-ped-venda.tt-cod-emitente
                                        BY tt-ped-venda.tt-dt-entrega
                                        BY tt-ped-venda.tt-dt-implant
                                        BY tt-ped-venda.tt-tp-pedido:
        DISPLAY STREAM str-rp 
            tt-ped-venda.tt-nr-pedcli    
            tt-ped-venda.tt-cod-emitente 
            tt-ped-venda.tt-nome-abrev   
            tt-ped-venda.tt-no-ab-reppri 
            tt-ped-venda.tt-dt-implant 
            tt-ped-venda.tt-dt-entorig
            tt-ped-venda.tt-dt-entrega   
            tt-ped-venda.tt-tp-pedido    
            tt-ped-venda.tt-vl-tot-ped  
            tt-ped-venda.tt-vl-liq-abe   
            tt-ped-venda.tt-c-situacao             
            tt-ped-venda.tt-cod-priori   
            tt-ped-venda.tt-c-descrcp             
            tt-ped-venda.tt-c-descrce 
            tt-ped-venda.tt-condicao WITH STREAM-IO FRAME f-reg.         

        DOWN STREAM str-rp WITH FRAME f-reg.

        ACCUMULATE
            tt-ped-venda.tt-vl-tot-ped(SUB-TOTAL BY tt-ped-venda.tt-cod-emitente)
            tt-ped-venda.tt-vl-liq-abe(SUB-TOTAL BY tt-ped-venda.tt-cod-emitente).

        ACCUMULATE
            tt-ped-venda.tt-vl-tot-ped(TOTAL)
            tt-ped-venda.tt-vl-liq-abe(TOTAL).
            
        IF LAST-OF(tt-ped-venda.tt-cod-emitente) THEN DO:
            DISPLAY STREAM str-rp
                (ACCUM SUB-TOTAL BY tt-ped-venda.tt-cod-emitente tt-ped-venda.tt-vl-tot-ped) @ tt-ped-venda.tt-vl-tot-ped 
                (ACCUM SUB-TOTAL BY tt-ped-venda.tt-cod-emitente tt-ped-venda.tt-vl-liq-abe) @ tt-ped-venda.tt-vl-liq-abe WITH STREAM-IO FRAME f-tot-tp.
            DOWN STREAM str-rp WITH FRAME f-tot-tp. 
        END.                             

    END.

    DISPLAY STREAM str-rp
        (ACCUM TOTAL tt-ped-venda.tt-vl-tot-ped) @ tt-ped-venda.tt-vl-tot-ped
        (ACCUM TOTAL tt-ped-venda.tt-vl-liq-abe) @ tt-ped-venda.tt-vl-liq-abe WITH STREAM-IO FRAME f-tot-ped.

END.

PROCEDURE ord-pedido:
    FOR EACH tt-ped-venda NO-LOCK BREAK BY tt-ped-venda.tt-nr-pedcli
                                        BY tt-ped-venda.tt-dt-entrega
                                        BY tt-ped-venda.tt-dt-implant
                                        BY tt-ped-venda.tt-tp-pedido:
        DISPLAY STREAM str-rp 
            tt-ped-venda.tt-nr-pedcli    
            tt-ped-venda.tt-cod-emitente 
            tt-ped-venda.tt-nome-abrev   
            tt-ped-venda.tt-no-ab-reppri 
            tt-ped-venda.tt-dt-implant 
            tt-ped-venda.tt-dt-entorig
            tt-ped-venda.tt-dt-entrega   
            tt-ped-venda.tt-tp-pedido    
            tt-ped-venda.tt-vl-tot-ped  
            tt-ped-venda.tt-vl-liq-abe   
            tt-ped-venda.tt-c-situacao             
            tt-ped-venda.tt-cod-priori   
            tt-ped-venda.tt-c-descrcp             
            tt-ped-venda.tt-c-descrce 
            tt-ped-venda.tt-condicao WITH STREAM-IO FRAME f-reg.         

        DOWN STREAM str-rp WITH FRAME f-reg.

        ACCUMULATE
            tt-ped-venda.tt-vl-tot-ped(SUB-TOTAL BY tt-ped-venda.tt-nr-pedcli)
            tt-ped-venda.tt-vl-liq-abe(SUB-TOTAL BY tt-ped-venda.tt-nr-pedcli).

        ACCUMULATE
            tt-ped-venda.tt-vl-tot-ped(TOTAL)
            tt-ped-venda.tt-vl-liq-abe(TOTAL).
            
        IF LAST-OF(tt-ped-venda.tt-nr-pedcli) THEN DO:
            DISPLAY STREAM str-rp
                (ACCUM SUB-TOTAL BY tt-ped-venda.tt-nr-pedcli tt-ped-venda.tt-vl-tot-ped) @ tt-ped-venda.tt-vl-tot-ped 
                (ACCUM SUB-TOTAL BY tt-ped-venda.tt-nr-pedcli tt-ped-venda.tt-vl-liq-abe) @ tt-ped-venda.tt-vl-liq-abe WITH STREAM-IO FRAME f-tot-tp.
            DOWN STREAM str-rp WITH FRAME f-tot-tp. 
        END.                             

    END.

    DISPLAY STREAM str-rp
        (ACCUM TOTAL tt-ped-venda.tt-vl-tot-ped) @ tt-ped-venda.tt-vl-tot-ped
        (ACCUM TOTAL tt-ped-venda.tt-vl-liq-abe) @ tt-ped-venda.tt-vl-liq-abe WITH STREAM-IO FRAME f-tot-ped.

END.

PROCEDURE ord-entrega:
    FOR EACH tt-ped-venda NO-LOCK BREAK BY tt-ped-venda.tt-dt-entrega
                                        BY tt-ped-venda.tt-cod-emitente
                                        BY tt-ped-venda.tt-dt-implant
                                        BY tt-ped-venda.tt-tp-pedido:
        DISPLAY STREAM str-rp 
            tt-ped-venda.tt-nr-pedcli    
            tt-ped-venda.tt-cod-emitente 
            tt-ped-venda.tt-nome-abrev   
            tt-ped-venda.tt-no-ab-reppri 
            tt-ped-venda.tt-dt-implant 
            tt-ped-venda.tt-dt-entorig
            tt-ped-venda.tt-dt-entrega   
            tt-ped-venda.tt-tp-pedido    
            tt-ped-venda.tt-vl-tot-ped  
            tt-ped-venda.tt-vl-liq-abe   
            tt-ped-venda.tt-c-situacao             
            tt-ped-venda.tt-cod-priori   
            tt-ped-venda.tt-c-descrcp             
            tt-ped-venda.tt-c-descrce 
            tt-ped-venda.tt-condicao WITH STREAM-IO FRAME f-reg.         

        DOWN STREAM str-rp WITH FRAME f-reg.

        ACCUMULATE
            tt-ped-venda.tt-vl-tot-ped(SUB-TOTAL BY tt-ped-venda.tt-dt-entrega)
            tt-ped-venda.tt-vl-liq-abe(SUB-TOTAL BY tt-ped-venda.tt-dt-entrega).

        ACCUMULATE
            tt-ped-venda.tt-vl-tot-ped(TOTAL)
            tt-ped-venda.tt-vl-liq-abe(TOTAL).
            
        IF LAST-OF(tt-ped-venda.tt-dt-entrega) THEN DO:
            DISPLAY STREAM str-rp
                (ACCUM SUB-TOTAL BY tt-ped-venda.tt-dt-entrega tt-ped-venda.tt-vl-tot-ped) @ tt-ped-venda.tt-vl-tot-ped 
                (ACCUM SUB-TOTAL BY tt-ped-venda.tt-dt-entrega tt-ped-venda.tt-vl-liq-abe) @ tt-ped-venda.tt-vl-liq-abe WITH STREAM-IO FRAME f-tot-tp.
            DOWN STREAM str-rp WITH FRAME f-tot-tp. 
        END.                             

    END.

    DISPLAY STREAM str-rp
        (ACCUM TOTAL tt-ped-venda.tt-vl-tot-ped) @ tt-ped-venda.tt-vl-tot-ped
        (ACCUM TOTAL tt-ped-venda.tt-vl-liq-abe) @ tt-ped-venda.tt-vl-liq-abe WITH STREAM-IO FRAME f-tot-ped.

END.

PROCEDURE ord-representante:
    FOR EACH tt-ped-venda NO-LOCK BREAK BY tt-ped-venda.tt-no-ab-reppri
                                        BY tt-ped-venda.tt-tp-pedido
                                        BY tt-ped-venda.tt-dt-implant
                                        BY tt-ped-venda.tt-nr-pedcli:
        DISPLAY STREAM str-rp 
            tt-ped-venda.tt-nr-pedcli    
            tt-ped-venda.tt-cod-emitente 
            tt-ped-venda.tt-nome-abrev   
            tt-ped-venda.tt-no-ab-reppri 
            tt-ped-venda.tt-dt-implant 
            tt-ped-venda.tt-dt-entorig
            tt-ped-venda.tt-dt-entrega   
            tt-ped-venda.tt-tp-pedido    
            tt-ped-venda.tt-vl-tot-ped  
            tt-ped-venda.tt-vl-liq-abe   
            tt-ped-venda.tt-c-situacao             
            tt-ped-venda.tt-cod-priori   
            tt-ped-venda.tt-c-descrcp             
            tt-ped-venda.tt-c-descrce 
            tt-ped-venda.tt-condicao WITH STREAM-IO FRAME f-reg.         

        DOWN STREAM str-rp WITH FRAME f-reg.

        ACCUMULATE
            tt-ped-venda.tt-vl-tot-ped(SUB-TOTAL BY tt-ped-venda.tt-no-ab-reppri)
            tt-ped-venda.tt-vl-liq-abe(SUB-TOTAL BY tt-ped-venda.tt-no-ab-reppri).

        ACCUMULATE
            tt-ped-venda.tt-vl-tot-ped(TOTAL)
            tt-ped-venda.tt-vl-liq-abe(TOTAL).
            
        IF LAST-OF(tt-ped-venda.tt-no-ab-reppri) THEN DO:
            DISPLAY STREAM str-rp
                (ACCUM SUB-TOTAL BY tt-ped-venda.tt-no-ab-reppri tt-ped-venda.tt-vl-tot-ped) @ tt-ped-venda.tt-vl-tot-ped 
                (ACCUM SUB-TOTAL BY tt-ped-venda.tt-no-ab-reppri tt-ped-venda.tt-vl-liq-abe) @ tt-ped-venda.tt-vl-liq-abe WITH STREAM-IO FRAME f-tot-tp.
            DOWN STREAM str-rp WITH FRAME f-tot-tp. 
        END.                             

    END.

    DISPLAY STREAM str-rp
        (ACCUM TOTAL tt-ped-venda.tt-vl-tot-ped) @ tt-ped-venda.tt-vl-tot-ped
        (ACCUM TOTAL tt-ped-venda.tt-vl-liq-abe) @ tt-ped-venda.tt-vl-liq-abe WITH STREAM-IO FRAME f-tot-ped.

END.

PROCEDURE ord-tipo-pedido:
    FOR EACH tt-ped-venda NO-LOCK BREAK BY tt-ped-venda.tt-tp-pedido
                                        BY tt-ped-venda.tt-no-ab-reppri
                                        BY tt-ped-venda.tt-dt-implant
                                        BY tt-ped-venda.tt-nr-pedcli:
        DISPLAY STREAM str-rp 
            tt-ped-venda.tt-nr-pedcli    
            tt-ped-venda.tt-cod-emitente 
            tt-ped-venda.tt-nome-abrev   
            tt-ped-venda.tt-no-ab-reppri 
            tt-ped-venda.tt-dt-implant 
            tt-ped-venda.tt-dt-entorig
            tt-ped-venda.tt-dt-entrega   
            tt-ped-venda.tt-tp-pedido    
            tt-ped-venda.tt-vl-tot-ped  
            tt-ped-venda.tt-vl-liq-abe   
            tt-ped-venda.tt-c-situacao             
            tt-ped-venda.tt-cod-priori   
            tt-ped-venda.tt-c-descrcp             
            tt-ped-venda.tt-c-descrce 
            tt-ped-venda.tt-condicao WITH STREAM-IO FRAME f-reg.         

        DOWN STREAM str-rp WITH FRAME f-reg.

        ACCUMULATE
            tt-ped-venda.tt-vl-tot-ped(SUB-TOTAL BY tt-ped-venda.tt-tp-pedido)
            tt-ped-venda.tt-vl-liq-abe(SUB-TOTAL BY tt-ped-venda.tt-tp-pedido).

        ACCUMULATE
            tt-ped-venda.tt-vl-tot-ped(TOTAL)
            tt-ped-venda.tt-vl-liq-abe(TOTAL).
            
        IF LAST-OF(tt-ped-venda.tt-tp-pedido) THEN DO:
            DISPLAY STREAM str-rp
                (ACCUM SUB-TOTAL BY tt-ped-venda.tt-tp-pedido tt-ped-venda.tt-vl-tot-ped) @ tt-ped-venda.tt-vl-tot-ped 
                (ACCUM SUB-TOTAL BY tt-ped-venda.tt-tp-pedido tt-ped-venda.tt-vl-liq-abe) @ tt-ped-venda.tt-vl-liq-abe WITH STREAM-IO FRAME f-tot-tp.
            DOWN STREAM str-rp WITH FRAME f-tot-tp. 
        END.                             

    END.

    DISPLAY STREAM str-rp
        (ACCUM TOTAL tt-ped-venda.tt-vl-tot-ped) @ tt-ped-venda.tt-vl-tot-ped
        (ACCUM TOTAL tt-ped-venda.tt-vl-liq-abe) @ tt-ped-venda.tt-vl-liq-abe WITH STREAM-IO FRAME f-tot-ped.

END.

PROCEDURE ord-tipo-entrega:
    FOR EACH tt-ped-venda NO-LOCK BREAK BY tt-ped-venda.tt-tp-pedido
                                        BY tt-ped-venda.tt-dt-entrega
                                        BY tt-ped-venda.tt-no-ab-reppri                                        
                                        BY tt-ped-venda.tt-nr-pedcli:
        DISPLAY STREAM str-rp 
            tt-ped-venda.tt-nr-pedcli    
            tt-ped-venda.tt-cod-emitente 
            tt-ped-venda.tt-nome-abrev   
            tt-ped-venda.tt-no-ab-reppri 
            tt-ped-venda.tt-dt-implant 
            tt-ped-venda.tt-dt-entorig
            tt-ped-venda.tt-dt-entrega   
            tt-ped-venda.tt-tp-pedido    
            tt-ped-venda.tt-vl-tot-ped  
            tt-ped-venda.tt-vl-liq-abe   
            tt-ped-venda.tt-c-situacao             
            tt-ped-venda.tt-cod-priori   
            tt-ped-venda.tt-c-descrcp             
            tt-ped-venda.tt-c-descrce 
            tt-ped-venda.tt-condicao WITH STREAM-IO FRAME f-reg.         

        DOWN STREAM str-rp WITH FRAME f-reg.

        ACCUMULATE
            tt-ped-venda.tt-vl-tot-ped(SUB-TOTAL BY tt-ped-venda.tt-tp-pedido)
            tt-ped-venda.tt-vl-liq-abe(SUB-TOTAL BY tt-ped-venda.tt-tp-pedido).

        ACCUMULATE
            tt-ped-venda.tt-vl-tot-ped(TOTAL)
            tt-ped-venda.tt-vl-liq-abe(TOTAL).
            
        IF LAST-OF(tt-ped-venda.tt-tp-pedido) THEN DO:
            DISPLAY STREAM str-rp
                (ACCUM SUB-TOTAL BY tt-ped-venda.tt-tp-pedido tt-ped-venda.tt-vl-tot-ped) @ tt-ped-venda.tt-vl-tot-ped 
                (ACCUM SUB-TOTAL BY tt-ped-venda.tt-tp-pedido tt-ped-venda.tt-vl-liq-abe) @ tt-ped-venda.tt-vl-liq-abe WITH STREAM-IO FRAME f-tot-tp.
            DOWN STREAM str-rp WITH FRAME f-tot-tp. 
        END.                             

    END.

    DISPLAY STREAM str-rp
        (ACCUM TOTAL tt-ped-venda.tt-vl-tot-ped) @ tt-ped-venda.tt-vl-tot-ped
        (ACCUM TOTAL tt-ped-venda.tt-vl-liq-abe) @ tt-ped-venda.tt-vl-liq-abe WITH STREAM-IO FRAME f-tot-ped.

END.

PROCEDURE ord-mes-tipo-entrega:
    FOR EACH tt-ped-venda NO-LOCK BREAK BY (STRING(MONTH(tt-ped-venda.tt-dt-entrega)) + STRING(YEAR(tt-ped-venda.tt-dt-entrega)))
                                        BY tt-ped-venda.tt-dt-entrega
                                        BY tt-ped-venda.tt-tp-pedido
                                        BY tt-ped-venda.tt-no-ab-reppri                                        
                                        BY tt-ped-venda.tt-nr-pedcli:
        DISPLAY STREAM str-rp 
            tt-ped-venda.tt-nr-pedcli    
            tt-ped-venda.tt-cod-emitente 
            tt-ped-venda.tt-nome-abrev   
            tt-ped-venda.tt-no-ab-reppri 
            tt-ped-venda.tt-dt-implant 
            tt-ped-venda.tt-dt-entorig
            tt-ped-venda.tt-dt-entrega   
            tt-ped-venda.tt-tp-pedido    
            tt-ped-venda.tt-vl-tot-ped  
            tt-ped-venda.tt-vl-liq-abe   
            tt-ped-venda.tt-c-situacao             
            tt-ped-venda.tt-cod-priori   
            tt-ped-venda.tt-c-descrcp             
            tt-ped-venda.tt-c-descrce 
            tt-ped-venda.tt-condicao WITH STREAM-IO FRAME f-reg.         

        DOWN STREAM str-rp WITH FRAME f-reg.

        ACCUMULATE
            tt-ped-venda.tt-vl-tot-ped(SUB-TOTAL BY (STRING(MONTH(tt-ped-venda.tt-dt-entrega)) + STRING(YEAR(tt-ped-venda.tt-dt-entrega))))
            tt-ped-venda.tt-vl-liq-abe(SUB-TOTAL BY (STRING(MONTH(tt-ped-venda.tt-dt-entrega)) + STRING(YEAR(tt-ped-venda.tt-dt-entrega)))).

        ACCUMULATE
            tt-ped-venda.tt-vl-tot-ped(TOTAL)
            tt-ped-venda.tt-vl-liq-abe(TOTAL).
            
        IF LAST-OF((STRING(MONTH(tt-ped-venda.tt-dt-entrega)) + STRING(YEAR(tt-ped-venda.tt-dt-entrega)))) THEN DO:
            DISPLAY STREAM str-rp
                (ACCUM SUB-TOTAL BY (STRING(MONTH(tt-ped-venda.tt-dt-entrega)) + STRING(YEAR(tt-ped-venda.tt-dt-entrega))) tt-ped-venda.tt-vl-tot-ped) @ tt-ped-venda.tt-vl-tot-ped 
                (ACCUM SUB-TOTAL BY (STRING(MONTH(tt-ped-venda.tt-dt-entrega)) + STRING(YEAR(tt-ped-venda.tt-dt-entrega))) tt-ped-venda.tt-vl-liq-abe) @ tt-ped-venda.tt-vl-liq-abe WITH STREAM-IO FRAME f-tot-tp.
            DOWN STREAM str-rp WITH FRAME f-tot-tp. 
        END.                             

    END.

    DISPLAY STREAM str-rp
        (ACCUM TOTAL tt-ped-venda.tt-vl-tot-ped) @ tt-ped-venda.tt-vl-tot-ped
        (ACCUM TOTAL tt-ped-venda.tt-vl-liq-abe) @ tt-ped-venda.tt-vl-liq-abe WITH STREAM-IO FRAME f-tot-ped.

END.

/* ==========================================================================
   EXPORTAÄ«O EXCEL - Gera o arquivo com a sumarizaá∆o dos pedidos
   ========================================================================== */
PROCEDURE gera-excel:

    DEFINE VARIABLE linha-aba-1 AS INTEGER NO-UNDO INIT 1.
    DEFINE VARIABLE coluna-aba-1 AS INTEGER NO-UNDO INIT 1.
    DEFINE VARIABLE c-dt-alteracao AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-dt-apr-cred  AS CHARACTER NO-UNDO.

    nome-aba(1, "Rel. Detalhado").

    /* Criaá∆o do Cabeáalho das Colunas */
    create-cell(1, linha-aba-1, coluna-aba-1, "PEDIDO" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "EMITENTE" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "NOME ABREVIADO" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "UF" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "CIDADE" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "REPRESETANTE" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "DT. IMPLANTAÄ«O" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "DT. ENTR. ORIG." ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "DT. ENTR." ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "DT. ULTIMA ALTERAÄ«O" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "TP" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "PED. TOTAL" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "PED. ABERTO" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "SITUAÄ«O" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "CRêDITO" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "DT APROV CRêDITO" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "UNIDADE" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "PR" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "CP" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "ITEM PEDIDO" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "APROVADO" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "PORTADOR PEDIDO" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "PORTADOR CLIENTE" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.

    ASSIGN
        linha-aba-1 = linha-aba-1 + 1
        coluna-aba-1 = 1.

    FOR EACH tt-ped-venda NO-LOCK BREAK BY (STRING(MONTH(tt-ped-venda.tt-dt-entrega)) + STRING(YEAR(tt-ped-venda.tt-dt-entrega)))
                                        BY tt-ped-venda.tt-dt-entrega
                                        BY tt-ped-venda.tt-tp-pedido
                                        BY tt-ped-venda.tt-no-ab-reppri                                        
                                        BY tt-ped-venda.tt-nr-pedcli:

        ASSIGN
            c-dt-alteracao = IF tt-ped-venda.tt-dt-alteracao <> ? THEN STRING(tt-ped-venda.tt-dt-alteracao, "99/99/9999") ELSE ""
            c-dt-apr-cred  = IF tt-ped-venda.tt-dt-apr-cred <> ?  THEN STRING(tt-ped-venda.tt-dt-apr-cred, "99/99/9999")  ELSE "".

        create-cell(1, linha-aba-1, coluna-aba-1, STRING(tt-ped-venda.tt-nr-pedcli) ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
        create-cell(1, linha-aba-1, coluna-aba-1, STRING(tt-ped-venda.tt-cod-emitente) ,"Number", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
        create-cell(1, linha-aba-1, coluna-aba-1, STRING(tt-ped-venda.tt-nome-abrev) ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
        create-cell(1, linha-aba-1, coluna-aba-1, STRING(tt-ped-venda.tt-estado) ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
        create-cell(1, linha-aba-1, coluna-aba-1, STRING(tt-ped-venda.tt-cidade) ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
        create-cell(1, linha-aba-1, coluna-aba-1, STRING(tt-ped-venda.tt-no-ab-reppri) ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
        create-cell(1, linha-aba-1, coluna-aba-1, STRING(tt-ped-venda.tt-dt-implant, "99/99/9999") ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
        create-cell(1, linha-aba-1, coluna-aba-1, STRING(tt-ped-venda.tt-dt-entorig, "99/99/9999") ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
        create-cell(1, linha-aba-1, coluna-aba-1, STRING(tt-ped-venda.tt-dt-entrega, "99/99/9999") ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
        create-cell(1, linha-aba-1, coluna-aba-1, c-dt-alteracao ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
        create-cell(1, linha-aba-1, coluna-aba-1, STRING(tt-ped-venda.tt-tp-pedido) ,"Number", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
        create-cell(1, linha-aba-1, coluna-aba-1, STRING(tt-ped-venda.tt-vl-tot-ped) ,"Number", "#,##0.00", no, no). coluna-aba-1 = coluna-aba-1 + 1.
        create-cell(1, linha-aba-1, coluna-aba-1, STRING(tt-ped-venda.tt-vl-liq-abe) ,"Number", "#,##0.00", no, no). coluna-aba-1 = coluna-aba-1 + 1.
        create-cell(1, linha-aba-1, coluna-aba-1, STRING(tt-ped-venda.tt-c-situacao) ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
        create-cell(1, linha-aba-1, coluna-aba-1, STRING(tt-ped-venda.tt-credito) ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
        create-cell(1, linha-aba-1, coluna-aba-1, c-dt-apr-cred ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
        create-cell(1, linha-aba-1, coluna-aba-1, STRING(tt-ped-venda.tt-unidade) ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
        create-cell(1, linha-aba-1, coluna-aba-1, STRING(tt-ped-venda.tt-cod-priori) ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
        create-cell(1, linha-aba-1, coluna-aba-1, STRING(tt-ped-venda.tt-c-descrcp) ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
        create-cell(1, linha-aba-1, coluna-aba-1, STRING(tt-ped-venda.tt-c-descrce) ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
        create-cell(1, linha-aba-1, coluna-aba-1, STRING(tt-ped-venda.tt-condicao) ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.

        FIND FIRST mgcad.portador WHERE 
            portador.cod-portador = tt-ped-venda.tt-portador-ped AND
            portador.modalidade = tt-ped-venda.tt-modalidade-ped NO-LOCK NO-ERROR.

        IF AVAILABLE mgcad.portador THEN
        DO:
            create-cell(1, linha-aba-1, coluna-aba-1, STRING(STRING(mgcad.portador.cod-portador) + " - " + {adinc/i03ad209.i 4 mgcad.portador.modalidade} + " - " + mgcad.portador.nome) ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
        END.

        FIND FIRST mgcad.portador WHERE 
            portador.cod-portador = tt-ped-venda.tt-portador-cli AND
            portador.modalidade = tt-ped-venda.tt-modalidade-cli NO-LOCK NO-ERROR.

        IF AVAILABLE mgcad.portador THEN
        DO:
            create-cell(1, linha-aba-1, coluna-aba-1, STRING(STRING(mgcad.portador.cod-portador) + " - " + {adinc/i03ad209.i 4 mgcad.portador.modalidade} + " - " + mgcad.portador.nome) ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
        END.

        ASSIGN
            linha-aba-1 = linha-aba-1 + 1
            coluna-aba-1 = 1.
    END.

    /* Consolida os dados e salva na pasta tempor†ria do usu†rio */
    gerar-planilha(SESSION:TEMP-DIR + "Listagem_Pedidos.xml", TRUE).

END PROCEDURE.

/* ==========================================================================
   EXPORTAÄ«O EXCEL - Gera o arquivo detalhando as linhas/itens de cada pedido
   ========================================================================== */
PROCEDURE gera-excel-item:

    DEFINE VARIABLE linha-aba-1 AS INTEGER NO-UNDO INIT 1.
    DEFINE VARIABLE coluna-aba-1 AS INTEGER NO-UNDO INIT 1.
    DEFINE VARIABLE c-dt-alteracao AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-dt-apr-cred  AS CHARACTER NO-UNDO.

    nome-aba(1, "Rel. Detalhado").

    /* Criaá∆o do Cabeáalho das Colunas */
    create-cell(1, linha-aba-1, coluna-aba-1, "PEDIDO" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "EMITENTE" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "NOME ABREVIADO" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "UF" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "CIDADE" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "REPRESETANTE" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "DT. IMPLANTAÄ«O" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "DT. ENTR. ORIG." ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "DT. ENTR." ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "DT. ULTIMA ALTERAÄ«O" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "TP" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "ITEM. ABERTO" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "ITEM. TOTAL" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "PED. TOTAL" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "PED. ABERTO" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "SITUAÄ«O" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "CRêDITO" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "DT APROV CRêDITO" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "UNIDADE" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "PR" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "CP" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "QTD. PEDIDA" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "QTD. ATENDIDA" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "ITEM PEDIDO" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "DESCRIÄ«O" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "COD PRIOR" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "APROVADO" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "PORTADOR PEDIDO" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.
    create-cell(1, linha-aba-1, coluna-aba-1, "PORTADOR CLIENTE" ,"String", "", no, YES). coluna-aba-1 = coluna-aba-1 + 1.

    ASSIGN
        linha-aba-1 = linha-aba-1 + 1
        coluna-aba-1 = 1.

    /* Loop varrendo os pedidos e cada item ativo do pedido */
    FOR EACH tt-ped-venda NO-LOCK BREAK BY (STRING(MONTH(tt-ped-venda.tt-dt-entrega)) + STRING(YEAR(tt-ped-venda.tt-dt-entrega)))
                                        BY tt-ped-venda.tt-dt-entrega
                                        BY tt-ped-venda.tt-tp-pedido
                                        BY tt-ped-venda.tt-no-ab-reppri                                        
                                        BY tt-ped-venda.tt-nr-pedcli:

        FOR EACH ped-venda WHERE ped-venda.nr-pedido = tt-ped-venda.tt-nr-pedido AND ped-venda.log-cotacao = NO NO-LOCK,
                            EACH ped-item OF ped-venda NO-LOCK
                           WHERE ped-item.dt-canseq = ? AND (ped-item.dt-suspensao = ? OR ped-item.dt-reativ >= ped-item.dt-suspensao).
                           
            IF ped-venda.log-cotacao THEN NEXT.                

            FIND FIRST ITEM OF ped-item NO-LOCK NO-ERROR.

            ASSIGN
                c-dt-alteracao = IF tt-ped-venda.tt-dt-alteracao <> ? THEN STRING(tt-ped-venda.tt-dt-alteracao, "99/99/9999") ELSE ""
                c-dt-apr-cred  = IF tt-ped-venda.tt-dt-apr-cred <> ?  THEN STRING(tt-ped-venda.tt-dt-apr-cred, "99/99/9999")  ELSE "".

            create-cell(1, linha-aba-1, coluna-aba-1, STRING(tt-ped-venda.tt-nr-pedcli) ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
            create-cell(1, linha-aba-1, coluna-aba-1, STRING(tt-ped-venda.tt-cod-emitente) ,"Number", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
            create-cell(1, linha-aba-1, coluna-aba-1, STRING(tt-ped-venda.tt-nome-abrev) ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
            create-cell(1, linha-aba-1, coluna-aba-1, STRING(tt-ped-venda.tt-estado) ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
            create-cell(1, linha-aba-1, coluna-aba-1, STRING(tt-ped-venda.tt-cidade) ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
            create-cell(1, linha-aba-1, coluna-aba-1, STRING(tt-ped-venda.tt-no-ab-reppri) ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
            create-cell(1, linha-aba-1, coluna-aba-1, STRING(tt-ped-venda.tt-dt-implant, "99/99/9999") ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
            create-cell(1, linha-aba-1, coluna-aba-1, STRING(tt-ped-venda.tt-dt-entorig, "99/99/9999") ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
            create-cell(1, linha-aba-1, coluna-aba-1, STRING(ped-item.dt-entrega, "99/99/9999") ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
            create-cell(1, linha-aba-1, coluna-aba-1, c-dt-alteracao ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
            create-cell(1, linha-aba-1, coluna-aba-1, STRING(tt-ped-venda.tt-tp-pedido) ,"Number", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
            create-cell(1, linha-aba-1, coluna-aba-1, STRING(ped-item.vl-liq-abe) ,"Number", "#,##0.00", no, no). coluna-aba-1 = coluna-aba-1 + 1.
            create-cell(1, linha-aba-1, coluna-aba-1, STRING(ped-item.vl-tot-it) ,"Number", "#,##0.00", no, no). coluna-aba-1 = coluna-aba-1 + 1.
            create-cell(1, linha-aba-1, coluna-aba-1, STRING(tt-ped-venda.tt-vl-tot-ped) ,"Number", "#,##0.00", no, no). coluna-aba-1 = coluna-aba-1 + 1.
            create-cell(1, linha-aba-1, coluna-aba-1, STRING(tt-ped-venda.tt-vl-liq-abe) ,"Number", "#,##0.00", no, no). coluna-aba-1 = coluna-aba-1 + 1.
            create-cell(1, linha-aba-1, coluna-aba-1, STRING(tt-ped-venda.tt-c-situacao) ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.            
            create-cell(1, linha-aba-1, coluna-aba-1, STRING(tt-ped-venda.tt-credito) ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
            create-cell(1, linha-aba-1, coluna-aba-1, c-dt-apr-cred ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
            create-cell(1, linha-aba-1, coluna-aba-1, STRING(tt-ped-venda.tt-unidade) ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
            create-cell(1, linha-aba-1, coluna-aba-1, STRING(tt-ped-venda.tt-cod-priori) ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
            create-cell(1, linha-aba-1, coluna-aba-1, STRING(tt-ped-venda.tt-c-descrcp) ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.

            create-cell(1, linha-aba-1, coluna-aba-1, STRING(ped-item.qt-pedida) ,"Number", "#,##0.00", no, no). coluna-aba-1 = coluna-aba-1 + 1.
            create-cell(1, linha-aba-1, coluna-aba-1, STRING(ped-item.qt-atendida) ,"Number", "#,##0.00", no, no). coluna-aba-1 = coluna-aba-1 + 1.

            create-cell(1, linha-aba-1, coluna-aba-1, STRING(ped-item.it-codigo) ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
            create-cell(1, linha-aba-1, coluna-aba-1, STRING(ITEM.desc-item) ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
            create-cell(1, linha-aba-1, coluna-aba-1, STRING(tt-ped-venda.tt-c-descrce) ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
            create-cell(1, linha-aba-1, coluna-aba-1, STRING(tt-ped-venda.tt-condicao) ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
   
            FIND FIRST mgcad.portador WHERE 
                portador.cod-portador = tt-ped-venda.tt-portador-ped AND
                portador.modalidade = tt-ped-venda.tt-modalidade-ped NO-LOCK NO-ERROR.
    
            IF AVAILABLE mgcad.portador THEN
            DO:
                create-cell(1, linha-aba-1, coluna-aba-1, STRING(STRING(mgcad.portador.cod-portador) + " - " + {adinc/i03ad209.i 4 mgcad.portador.modalidade} + " - " + mgcad.portador.nome) ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
            END.
    
            FIND FIRST mgcad.portador WHERE 
                portador.cod-portador = tt-ped-venda.tt-portador-cli AND
                portador.modalidade = tt-ped-venda.tt-modalidade-cli NO-LOCK NO-ERROR.
    
            IF AVAILABLE mgcad.portador THEN
            DO:
                create-cell(1, linha-aba-1, coluna-aba-1, STRING(STRING(mgcad.portador.cod-portador) + " - " + {adinc/i03ad209.i 4 mgcad.portador.modalidade} + " - " + mgcad.portador.nome) ,"String", "", no, no). coluna-aba-1 = coluna-aba-1 + 1.
            END.
    
            ASSIGN
                linha-aba-1 = linha-aba-1 + 1
                coluna-aba-1 = 1.
        END.
    END.

    /* Consolida os dados e salva na pasta tempor†ria do usu†rio */
    gerar-planilha(SESSION:TEMP-DIR + "Listagem_Pedidos.xml", TRUE).

END PROCEDURE.

/* ==========================================================================
   FECHAMENTO
   ========================================================================== */
{include/i-rpclo.i &STREAM="stream str-rp"}
RUN pi-finalizar IN h-acomp.
RETURN "OK":U.
