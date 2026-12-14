&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI ADM1
&ANALYZE-RESUME
/* Connected Databases 
*/
&Scoped-define WINDOW-NAME w-window
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS w-window 
/*:T *******************************************************************************
** Copyright TOTVS S.A. (2009)
** Todos os Direitos Reservados.
**
** Este fonte e de propriedade exclusiva da TOTVS, sua reproducao
** parcial ou total por qualquer meio, so podera ser feita mediante
** autorizacao expressa.
*******************************************************************************/
{include/i-prgvrs.i esft4007 2.00.00.000}

/* Chamada a include do gerenciador de licen‚Ä°as. Necessario alterar os parametros */
/*                                                                                */
/* <programa>:  Informar qual o nome do programa.                                 */
/* <m¬¢dulo>:  Informar qual o m¬¢dulo a qual o programa pertence.                  */

&IF "{&EMSFND_VERSION}" >= "1.00" &THEN
    {include/i-license-manager.i <programa> <m¬¢dulo>}
&ENDIF

/* Create an unnamed pool to store all the widgets created 
     by this procedure. This is a good default which assures
     that this procedure's triggers and internal procedures 
     will execute in this procedure's storage, and that proper
     cleanup will occur on deletion of the procedure. */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */

{cdp/cdcfgmat.i}                    /* Variòvel preprocessador bf_mat_conta_estab */  
{cpp/cpapi001.i1}                   /* Temp-tables p/reporte producao cpapi001*/
{cpp/cpapi001.i}                    /* Temp-tables p/reporte producao cpapi001*/
{cdp/cd0666.i}                      /* Temp-table de erros   */
{cpp/cpapi012.i}   /* tt-requis */
{cpp/cpapi012.i19}
{cpp/cpapi002.i}

{cdp/cd0667.i -ftapi300}
{eqp/eqapi300.i}

def var h-cpapi012   as handle no-undo.

DEFINE VARIABLE c-cod-estabel-ini   AS CHARACTER   NO-UNDO.
DEFINE VARIABLE c-cod-estabel-fim   AS CHARACTER   NO-UNDO INITIAL "ZZZZ".
DEFINE VARIABLE c-nro-docto-ini     AS CHARACTER   NO-UNDO.
DEFINE VARIABLE c-nro-docto-fim     AS CHARACTER   NO-UNDO INITIAL "ZZZZZZZZZZ".
DEFINE VARIABLE c-serie-ini         AS CHARACTER   NO-UNDO.
DEFINE VARIABLE c-serie-fim         AS CHARACTER   NO-UNDO INITIAL "ZZZZZ".
DEFINE VARIABLE dt-trans-ini        AS DATE        NO-UNDO INITIAL 01/01/2001.
DEFINE VARIABLE dt-trans-fim        AS DATE        NO-UNDO INITIAL 12/31/2999.
DEFINE VARIABLE c-it-codigo-ini     AS CHAR        NO-UNDO.
DEFINE VARIABLE c-it-codigo-fim     AS CHAR        NO-UNDO INITIAL "ZZZZZZZZZZZZZZZZ".
DEFINE VARIABLE l-ok                AS LOG         NO-UNDO.

DEF VAR l-marcado AS LOG NO-UNDO.

DEFINE TEMP-TABLE tt-ped-item-separ LIKE es-ped-item-separ
    FIELD desc-item AS CHAR.

Define Temp-table tt-erro-btapi910za
    Field cod-erro  As Integer
    Field desc-erro As Character Format "x(256)":U
    Field desc-arq  As Character.

DEFINE TEMP-TABLE tt-api-param
    FIELD Alocacao-pedidos  AS INTEGER
    FIELD L-acomp           AS LOGICAL
    FIELD h-acomp           AS HANDLE.

DEFINE TEMP-TABLE tt-aloc-ped-venda
    FIELD I-sequen          AS INTEGER          
    FIELD Nome-abrev        AS CHARACTER    
    FIELD Nr-pedcli         AS CHARACTER        
    INDEX Ch-pedido         IS PRIMARY UNIQUE   Nome-abrev  Nr-pedcli.

DEFINE TEMP-TABLE tt-aloc-ped-ent
    FIELD Nome-abrev    AS CHARACTER
    FIELD Nr-pedcli         AS CHARACTER
    FIELD Nr-sequencia  AS INTEGER      
    FIELD It-codigo         AS CHARACTER
    FIELD Cod-refer         AS CHARACTER
    FIELD Nr-entrega    AS INTEGER      
    FIELD Qt-a-alocar   AS DECIMAL              
    INDEX Ch-item-ped   IS PRIMARY UNIQUE 
                        Nome-abrev  
                        Nr-pedcli       
                        Nr-sequencia    
                        It-codigo       
                        Cod-refer       
                        Nr-entrega.

DEFINE TEMP-TABLE tt-ped-item LIKE ped-item
    FIELD sel             AS LOG
    FIELD cod-estabel     AS CHAR
    FIELD no-ab-reppri    AS CHAR
    FIELD id              AS INT
    FIELD c-status        AS CHAR
    FIELD dt-emissao      AS DATE
    FIELD nr-ord-prod     AS CHAR
    FIELD desc-item       AS CHAR
    FIELD liberado        AS LOG
    FIELD separado        AS LOG
    FIELD cod-canal-venda AS INT
    FIELD tp-pedido       AS CHAR
    FIELD qt-separada     AS DEC
    FIELD qt-reporte      AS DEC
    FIELD qt-faturada     AS DEC
    FIELD qt-saldo-ped    AS DEC
    FIELD qt-disp-fat     AS DEC
    FIELD qt-embalagem    AS DEC
    FIELD vl-disp-fat     AS DEC
    FIELD vl-sald-ped     AS DEC
    FIELD vl-faturado     AS DEC
    FIELD id-item-pai     AS INT INITIAL 1
    INDEX pk IS UNIQUE PRIMARY
    nome-abrev nr-pedcli nr-sequencia nr-ord-prod DESC.

DEFINE TEMP-TABLE tt-ord-prod-custo LIKE ord-prod
    FIELD id-item-pai     AS INT
    INDEX ch-item-pai id-item-pai.

DEFINE TEMP-TABLE tt-ped-item-embal LIKE es-ped-item-embal
    FIELD sel            AS LOG
    FIELD qt-embalagem   AS DEC
    FIELD cubagem        AS DEC
    FIELD desc-embalagem AS CHAR
    FIELD c-situacao     AS CHAR
    FIELD it-codigo      AS CHAR FORMAT "x(16)"
    FIELD desc-item      AS CHAR FORMAT "x(60)".

DEFINE TEMP-TABLE tt-ord-prod LIKE ord-prod.

DEFINE TEMP-TABLE tt-embarque-fat LIKE embarque
    FIELD sel AS LOG.

DEF TEMP-TABLE tt-infor-item NO-UNDO
    field nr-pedcli          like ped-item.nr-pedcli    
    field nome-abrev         like ped-item.nome-abrev   
    field nr-sequencia       like ped-item.nr-sequencia 
    FIELD cod-refer          LIKE ITEM.cod-refer
    FIELD nr-ord-produ       LIKE ord-prod.nr-ord-produ
    FIELD it-codigo          LIKE ITEM.it-codigo 
    FIELD desc-item          LIKE ITEM.desc-item
    FIELD quantidade         LIKE tt-ord-prod.qt-ordem   
    FIELD qt-ordem           LIKE tt-ord-prod.qt-ordem 
    FIELD qt-produzida       LIKE  ord-prod.qt-produzida  
    FIELD sequencia          LIKE ord-prod.sequencia
    FIELD custo-total        AS DEC
    FIELD custo-tot-atendido AS DEC
    FIELD qtd-atendida       AS DEC.

DEF TEMP-TABLE tt-componente-ord-prod NO-UNDO
    FIELD item-pai             AS CHAR
    FIELD nr-ord-produ         LIKE ord-prod.nr-ord-produ
    FIELD cod-componente       LIKE ITEM.it-codigo 
    FIELD desc-item            LIKE ITEM.desc-item 
    FIELD cod-refer            LIKE ITEM.cod-refer
    FIELD qtd-reserva          AS DEC
    FIELD custo-reserva        AS DEC
    FIELD qtd-atendida         AS DEC
    FIELD custo-atendido       AS DEC
    FIELD qtd-saldo            AS DEC
    FIELD custo-saldo          AS DEC
    FIELD qtd-a-embarcar       AS DEC
    FIELD custo-a-embarcar     AS DEC
    FIELD qtd-embarcada        AS DEC
    FIELD custo-embarcada      AS DEC
    FIELD sdo-a-embarcar       AS DEC
    FIELD sdo-custo-a-embarcar AS DEC
    FIELD vl-medio             AS DEC.

DEFINE VARIABLE h-acomp AS HANDLE NO-UNDO.

DEFINE VARIABLE i-aux             AS INTEGER NO-UNDO.
DEFINE VARIABLE da-aux            AS DATE    NO-UNDO.
DEFINE VARIABLE l-dia-util        AS LOGICAL NO-UNDO.
DEFINE VARIABLE da-entrega        AS DATE    NO-UNDO.
DEFINE VARIABLE c_lista_sit       AS CHAR    NO-UNDO.
DEFINE VARIABLE v_des_lin_transp  AS CHAR    NO-UNDO.
DEFINE VARIABLE c-status          AS CHAR    NO-UNDO.
DEFINE VARIABLE c-lista-depos     AS CHAR    NO-UNDO.


//DEF BUFFER b-es-porta-visitante FOR es-porta-visitante.

DEF VAR i-seq AS INT NO-UNDO.

DEF VAR l-gravou AS LOG NO-UNDO.

DEF BUFFER b-ord-prod    FOR ord-prod.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE JanelaDetalhe
&Scoped-define DB-AWARE no

&Scoped-define ADM-CONTAINER WINDOW

/* Name of designated FRAME-NAME and/or first browse and/or first query */
&Scoped-define FRAME-NAME F-Main
&Scoped-define BROWSE-NAME br-embalagem

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES tt-ped-item-embal tt-ped-item-separ

/* Definitions for BROWSE br-embalagem                                  */
&Scoped-define FIELDS-IN-QUERY-br-embalagem tt-ped-item-embal.sel tt-ped-item-embal.nome-abrev tt-ped-item-embal.nr-pedcli tt-ped-item-embal.nr-ord-prod tt-ped-item-embal.it-codigo tt-ped-item-embal.desc-item tt-ped-item-embal.nr-embalagem tt-ped-item-embal.cdd-embarq tt-ped-item-embal.nr-seq-embarq tt-ped-item-embal.sigla-emb tt-ped-item-embal.desc-embalagem tt-ped-item-embal.largura tt-ped-item-embal.altura tt-ped-item-embal.comprimento tt-ped-item-embal.cubagem tt-ped-item-embal.peso-emb tt-ped-item-embal.peso-liq tt-ped-item-embal.peso-bru tt-ped-item-embal.qt-embalagem tt-ped-item-embal.c-situacao   
&Scoped-define ENABLED-FIELDS-IN-QUERY-br-embalagem tt-ped-item-embal.sel   
&Scoped-define ENABLED-TABLES-IN-QUERY-br-embalagem tt-ped-item-embal
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-br-embalagem tt-ped-item-embal
&Scoped-define SELF-NAME br-embalagem
&Scoped-define QUERY-STRING-br-embalagem FOR EACH tt-ped-item-embal
&Scoped-define OPEN-QUERY-br-embalagem OPEN QUERY {&SELF-NAME} FOR EACH tt-ped-item-embal.
&Scoped-define TABLES-IN-QUERY-br-embalagem tt-ped-item-embal
&Scoped-define FIRST-TABLE-IN-QUERY-br-embalagem tt-ped-item-embal


/* Definitions for BROWSE br-itens-separ                                */
&Scoped-define FIELDS-IN-QUERY-br-itens-separ tt-ped-item-separ.nr-embalagem tt-ped-item-separ.nome-abrev tt-ped-item-separ.nr-pedcli tt-ped-item-separ.nr-sequencia tt-ped-item-separ.it-codigo tt-ped-item-separ.desc-item tt-ped-item-separ.qt-separada   
&Scoped-define ENABLED-FIELDS-IN-QUERY-br-itens-separ tt-ped-item-separ.nr-sequencia ~
  tt-ped-item-separ.qt-separada   
&Scoped-define ENABLED-TABLES-IN-QUERY-br-itens-separ tt-ped-item-separ
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-br-itens-separ tt-ped-item-separ
&Scoped-define SELF-NAME br-itens-separ
&Scoped-define QUERY-STRING-br-itens-separ FOR EACH tt-ped-item-separ
&Scoped-define OPEN-QUERY-br-itens-separ OPEN QUERY {&SELF-NAME} FOR EACH tt-ped-item-separ.
&Scoped-define TABLES-IN-QUERY-br-itens-separ tt-ped-item-separ
&Scoped-define FIRST-TABLE-IN-QUERY-br-itens-separ tt-ped-item-separ


/* Definitions for FRAME f-itens-separ                                  */
&Scoped-define OPEN-BROWSERS-IN-QUERY-f-itens-separ ~
    ~{&OPEN-QUERY-br-itens-separ}

/* Definitions for FRAME F-Main                                         */
&Scoped-define OPEN-BROWSERS-IN-QUERY-F-Main ~
    ~{&OPEN-QUERY-br-embalagem}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS IMAGE-33 IMAGE-34 IMAGE-37 IMAGE-38 IMAGE-39 ~
IMAGE-40 IMAGE-41 IMAGE-42 fi-nome-abrev-ini fi-nome-abrev-fim ~
fi-nr-pedcli-ini fi-nr-pedcli-fim fi-nr-ord-prod-ini fi-nr-ord-prod-fim ~
fi-nr-embalagem-ini fi-nr-embalagem-fim bt-atualizar br-embalagem bt-marcar ~
bt-fotos bt-itens-separ bt-recalcular bt-desembalar bt-ok 
&Scoped-Define DISPLAYED-OBJECTS fi-nome-abrev-ini fi-nome-abrev-fim ~
fi-nr-pedcli-ini fi-nr-pedcli-fim fi-nr-ord-prod-ini fi-nr-ord-prod-fim ~
fi-nr-embalagem-ini fi-nr-embalagem-fim 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VARIABLE w-window AS WIDGET-HANDLE NO-UNDO.

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-br-ped-item-2 
       MENU-ITEM m_Marcar_Pedido-2 LABEL "Marcar Pedido" 
       MENU-ITEM m_Desmarcar_Pedido-2 LABEL "Desmarcar Pedido".


/* Definitions of the field level widgets                               */
DEFINE BUTTON bt-confirma 
     LABEL "OK" 
     SIZE 10 BY 1.

DEFINE BUTTON bt-grava-alt 
     LABEL "Gravar Alteraá‰es" 
     SIZE 14.72 BY 1.

DEFINE BUTTON bt-inclui-item 
     LABEL "Inclui Item Volume" 
     SIZE 14.72 BY 1.

DEFINE BUTTON bt-atualizar 
     IMAGE-UP FILE "image/toolbar/im-relo.bmp":U
     IMAGE-INSENSITIVE FILE "image/toolbar/ii-relo.bmp":U
     LABEL "Atualizar" 
     SIZE 5 BY 1.29 TOOLTIP "Atualizar".

DEFINE BUTTON bt-desembalar AUTO-GO 
     LABEL "Desembalar" 
     SIZE 15 BY 1.

DEFINE BUTTON bt-fotos AUTO-GO 
     LABEL "Fotos Embalagens" 
     SIZE 15 BY 1.

DEFINE BUTTON bt-itens-separ AUTO-GO 
     LABEL "Itens Pedido Volume" 
     SIZE 15 BY 1.

DEFINE BUTTON bt-marcar AUTO-GO 
     LABEL "Marcar/Desmarcar" 
     SIZE 15 BY 1.

DEFINE BUTTON bt-ok AUTO-GO 
     LABEL "Sair" 
     SIZE 12 BY 1.

DEFINE BUTTON bt-recalcular AUTO-GO 
     LABEL "Recalcular Pesos" 
     SIZE 15 BY 1.

DEFINE VARIABLE fi-nome-abrev-fim AS CHARACTER FORMAT "X(12)":U INITIAL "ZZZZZZZZZZZZ" 
     VIEW-AS FILL-IN 
     SIZE 12 BY .88 NO-UNDO.

DEFINE VARIABLE fi-nome-abrev-ini AS CHARACTER FORMAT "X(12)":U 
     LABEL "Cliente" 
     VIEW-AS FILL-IN 
     SIZE 12 BY .88 NO-UNDO.

DEFINE VARIABLE fi-nr-embalagem-fim AS INTEGER FORMAT ">>>,>>>,>>9":U INITIAL 999999999 
     VIEW-AS FILL-IN 
     SIZE 12 BY .88 NO-UNDO.

DEFINE VARIABLE fi-nr-embalagem-ini AS INTEGER FORMAT ">>>,>>>,>>9":U INITIAL 0 
     LABEL "Embalagem" 
     VIEW-AS FILL-IN 
     SIZE 12 BY .88 NO-UNDO.

DEFINE VARIABLE fi-nr-ord-prod-fim AS INTEGER FORMAT ">>>,>>>,>>9":U INITIAL 999999999 
     VIEW-AS FILL-IN 
     SIZE 12 BY .88 NO-UNDO.

DEFINE VARIABLE fi-nr-ord-prod-ini AS INTEGER FORMAT ">>>,>>>,>>9":U INITIAL 0 
     LABEL "Ord. Prod." 
     VIEW-AS FILL-IN 
     SIZE 12 BY .88 NO-UNDO.

DEFINE VARIABLE fi-nr-pedcli-fim AS CHARACTER FORMAT "X(12)":U INITIAL "ZZZZZZZZZZZZ" 
     VIEW-AS FILL-IN 
     SIZE 12 BY .88 NO-UNDO.

DEFINE VARIABLE fi-nr-pedcli-ini AS CHARACTER FORMAT "X(12)":U 
     LABEL "Pedido" 
     VIEW-AS FILL-IN 
     SIZE 12 BY .88 NO-UNDO.

DEFINE IMAGE IMAGE-33
     FILENAME "image\im-fir":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-34
     FILENAME "image\im-las":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-37
     FILENAME "image\im-fir":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-38
     FILENAME "image\im-las":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-39
     FILENAME "image\im-fir":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-40
     FILENAME "image\im-las":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-41
     FILENAME "image\im-fir":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-42
     FILENAME "image\im-las":U
     SIZE 3 BY .88.

DEFINE BUTTON bt-cancelar-seq 
     LABEL "Cancelar" 
     SIZE 10 BY 1.

DEFINE BUTTON bt-ok-seq 
     LABEL "OK" 
     SIZE 10 BY 1.

DEFINE VARIABLE fi-sequencia AS INTEGER FORMAT ">>>9":U INITIAL 0 
     LABEL "Sequencia" 
     VIEW-AS FILL-IN 
     SIZE 8.86 BY .79 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY br-embalagem FOR 
      tt-ped-item-embal SCROLLING.

DEFINE QUERY br-itens-separ FOR 
      tt-ped-item-separ SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE br-embalagem
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS br-embalagem w-window _FREEFORM
  QUERY br-embalagem NO-LOCK DISPLAY
      tt-ped-item-embal.sel            COLUMN-LABEL "Sel"              WIDTH 5 VIEW-AS TOGGLE-BOX
      tt-ped-item-embal.nome-abrev     COLUMN-LABEL "Cliente"          WIDTH 12
      tt-ped-item-embal.nr-pedcli      COLUMN-LABEL "Pedido"           WIDTH 12
      tt-ped-item-embal.nr-ord-prod    COLUMN-LABEL "Ord.Prod."        WIDTH 10
      tt-ped-item-embal.it-codigo      COLUMN-LABEL "Item"             WIDTH 16
      tt-ped-item-embal.desc-item      COLUMN-LABEL "Descriá∆o"        WIDTH 25
      tt-ped-item-embal.nr-embalagem   COLUMN-LABEL "Nr Embal"         WIDTH 10
      tt-ped-item-embal.cdd-embarq     COLUMN-LABEL "Embarque"         WIDTH 10
      tt-ped-item-embal.nr-seq-embarq  COLUMN-LABEL "Seq.Emb."         WIDTH 8
      tt-ped-item-embal.sigla-emb      COLUMN-LABEL "Codigo!Embalagem" WIDTH 10 FORMAT "x(10)"
      tt-ped-item-embal.desc-embalagem COLUMN-LABEL "Tipo!Embalagem"   WIDTH 8
      tt-ped-item-embal.largura        COLUMN-LABEL "Largura"          WIDTH 8
      tt-ped-item-embal.altura         COLUMN-LABEL "Altura"           WIDTH 8
      tt-ped-item-embal.comprimento    COLUMN-LABEL "Comprimento"      WIDTH 8
      tt-ped-item-embal.cubagem        COLUMN-LABEL "Cubagem"          WIDTH 8
      tt-ped-item-embal.peso-emb       COLUMN-LABEL "Peso"             WIDTH 8
      tt-ped-item-embal.peso-liq                                       WIDTH 8
      tt-ped-item-embal.peso-bru                                       WIDTH 8
      tt-ped-item-embal.qt-embalagem   COLUMN-LABEL "Qt Embal"         WIDTH 8
      tt-ped-item-embal.c-situacao     COLUMN-LABEL "Situaá∆o"         WIDTH 20 FORMAT "x(60)"
      ENABLE
      tt-ped-item-embal.sel
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS MULTIPLE SIZE 186 BY 23
         FONT 4.

DEFINE BROWSE br-itens-separ
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS br-itens-separ w-window _FREEFORM
  QUERY br-itens-separ DISPLAY
      tt-ped-item-separ.nr-embalagem    COLUMN-LABEL "Volume"          WIDTH 10
 tt-ped-item-separ.nome-abrev      COLUMN-LABEL "Cliente"         WIDTH 12
 tt-ped-item-separ.nr-pedcli       COLUMN-LABEL "Pedido"          WIDTH 12
 tt-ped-item-separ.nr-sequencia    COLUMN-LABEL "Seq"             WIDTH 5
 tt-ped-item-separ.it-codigo       COLUMN-LABEL "Item"            WIDTH 16
 tt-ped-item-separ.desc-item       COLUMN-LABEL "Descriá∆o"       WIDTH 50 FORMAT "x(60)"
 tt-ped-item-separ.qt-separada     COLUMN-LABEL "Quantidade"      WIDTH 10 format "->>>,>>>,>>>,>>9.9999"
          ENABLE
          tt-ped-item-separ.nr-sequencia
          tt-ped-item-separ.qt-separada
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 136 BY 19.25
         FONT 4 FIT-LAST-COLUMN.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME F-Main
     fi-nome-abrev-ini AT ROW 1.5 COL 6.57 WIDGET-ID 448
     fi-nome-abrev-fim AT ROW 1.5 COL 30.29 NO-LABEL WIDGET-ID 446
     fi-nr-pedcli-ini AT ROW 2.54 COL 6.43 WIDGET-ID 472
     fi-nr-pedcli-fim AT ROW 2.54 COL 30.29 NO-LABEL WIDGET-ID 470
     fi-nr-ord-prod-ini AT ROW 3.58 COL 4.28 WIDGET-ID 480
     fi-nr-ord-prod-fim AT ROW 3.58 COL 30.29 NO-LABEL WIDGET-ID 478
     fi-nr-embalagem-ini AT ROW 4.63 COL 3.28 WIDGET-ID 488
     fi-nr-embalagem-fim AT ROW 4.63 COL 30.29 NO-LABEL WIDGET-ID 486
     bt-atualizar AT ROW 4.63 COL 43 WIDGET-ID 436
     br-embalagem AT ROW 6.25 COL 2 WIDGET-ID 300
     bt-marcar AT ROW 30 COL 2 WIDGET-ID 416
     bt-fotos AT ROW 30 COL 17.43 WIDGET-ID 430
     bt-itens-separ AT ROW 30 COL 33 WIDGET-ID 494
     bt-recalcular AT ROW 30 COL 48.43 WIDGET-ID 498
     bt-desembalar AT ROW 30 COL 64 WIDGET-ID 496
     bt-ok AT ROW 34.25 COL 176 WIDGET-ID 406
     IMAGE-33 AT ROW 1.5 COL 24.14 WIDGET-ID 456
     IMAGE-34 AT ROW 1.5 COL 27.29 WIDGET-ID 458
     IMAGE-37 AT ROW 2.54 COL 24.14 WIDGET-ID 474
     IMAGE-38 AT ROW 2.54 COL 27.29 WIDGET-ID 476
     IMAGE-39 AT ROW 3.58 COL 24.14 WIDGET-ID 482
     IMAGE-40 AT ROW 3.58 COL 27.29 WIDGET-ID 484
     IMAGE-41 AT ROW 4.63 COL 24.14 WIDGET-ID 490
     IMAGE-42 AT ROW 4.63 COL 27.29 WIDGET-ID 492
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COLUMN 1 ROW 1
         SIZE 188.14 BY 35.25
         FONT 4 WIDGET-ID 100.

DEFINE FRAME f-itens-separ
     br-itens-separ AT ROW 1.25 COL 1.86 WIDGET-ID 500
     bt-confirma AT ROW 20.67 COL 2 WIDGET-ID 432
     bt-grava-alt AT ROW 20.67 COL 12.57 WIDGET-ID 434
     bt-inclui-item AT ROW 20.67 COL 27.57 WIDGET-ID 436
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COLUMN 20 ROW 6.25
         SIZE 138 BY 21.75
         FONT 4
         TITLE "Itens Volume Pedido Venda" WIDGET-ID 400.

DEFINE FRAME f-sequencia
     fi-sequencia AT ROW 1.5 COL 9 COLON-ALIGNED WIDGET-ID 438
     bt-ok-seq AT ROW 3.25 COL 1.72 WIDGET-ID 436
     bt-cancelar-seq AT ROW 3.25 COL 12 WIDGET-ID 440
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COLUMN 56 ROW 9.5
         SIZE 23 BY 4.25
         FONT 4
         TITLE "Informar Sequencia" WIDGET-ID 600.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: JanelaDetalhe
   Allow: Basic,Browse,DB-Fields,Smart,Window,Query
   Container Links: 
   Add Fields to: Neither
   Other Settings: COMPILE
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW w-window ASSIGN
         HIDDEN             = YES
         TITLE              = "Painel Expediá∆o"
         HEIGHT             = 30.17
         WIDTH              = 188.14
         MAX-HEIGHT         = 41.33
         MAX-WIDTH          = 274.29
         VIRTUAL-HEIGHT     = 41.33
         VIRTUAL-WIDTH      = 274.29
         RESIZE             = no
         SCROLL-BARS        = no
         STATUS-AREA        = yes
         BGCOLOR            = ?
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _INCLUDED-LIB w-window 
/* ************************* Included-Libraries *********************** */

{src/adm/method/containr.i}
{include/w-window.i}
{utp/ut-glob.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME




/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW w-window
  VISIBLE,,RUN-PERSISTENT                                               */
/* REPARENT FRAME */
ASSIGN FRAME f-itens-separ:FRAME = FRAME F-Main:HANDLE
       FRAME f-sequencia:FRAME = FRAME f-itens-separ:HANDLE.

/* SETTINGS FOR FRAME f-itens-separ
   NOT-VISIBLE                                                          */

DEFINE VARIABLE XXTABVALXX AS LOGICAL NO-UNDO.

ASSIGN XXTABVALXX = FRAME f-sequencia:MOVE-AFTER-TAB-ITEM (br-itens-separ:HANDLE IN FRAME f-itens-separ)
       XXTABVALXX = FRAME f-sequencia:MOVE-BEFORE-TAB-ITEM (bt-confirma:HANDLE IN FRAME f-itens-separ)
/* END-ASSIGN-TABS */.

/* BROWSE-TAB br-itens-separ 1 f-itens-separ */
ASSIGN 
       FRAME f-itens-separ:HIDDEN           = TRUE
       FRAME f-itens-separ:SENSITIVE        = FALSE.

/* SETTINGS FOR FRAME F-Main
   FRAME-NAME                                                           */
/* BROWSE-TAB br-embalagem bt-atualizar F-Main */
ASSIGN 
       br-embalagem:POPUP-MENU IN FRAME F-Main             = MENU POPUP-MENU-br-ped-item-2:HANDLE.

/* SETTINGS FOR FILL-IN fi-nome-abrev-fim IN FRAME F-Main
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN fi-nome-abrev-ini IN FRAME F-Main
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN fi-nr-embalagem-fim IN FRAME F-Main
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN fi-nr-embalagem-ini IN FRAME F-Main
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN fi-nr-ord-prod-fim IN FRAME F-Main
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN fi-nr-ord-prod-ini IN FRAME F-Main
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN fi-nr-pedcli-fim IN FRAME F-Main
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN fi-nr-pedcli-ini IN FRAME F-Main
   ALIGN-L                                                              */
/* SETTINGS FOR FRAME f-sequencia
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME f-sequencia:HIDDEN           = TRUE
       FRAME f-sequencia:SENSITIVE        = FALSE.

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(w-window)
THEN w-window:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE br-embalagem
/* Query rebuild information for BROWSE br-embalagem
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH tt-ped-item-embal.
     _END_FREEFORM
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _Where[1]         = "mgesp.es-rep-prod.estado = 1"
     _Query            is OPENED
*/  /* BROWSE br-embalagem */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE br-itens-separ
/* Query rebuild information for BROWSE br-itens-separ
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH tt-ped-item-separ.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE br-itens-separ */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME w-window
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL w-window w-window
ON END-ERROR OF w-window /* Painel Expediá∆o */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL w-window w-window
ON WINDOW-CLOSE OF w-window /* Painel Expediá∆o */
DO:
  /* This ADM code must be left here in order for the SmartWindow
     and its descendents to terminate properly on exit. */
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL w-window w-window
ON WINDOW-RESIZED OF w-window /* Painel Expediá∆o */
DO:
    IF FRAME f-main :WIDTH-PIXELS < CURRENT-WINDOW:WIDTH-PIXELS THEN DO:
        FRAME f-main :WIDTH-PIXELS = CURRENT-WINDOW:WIDTH-PIXELS.
        FRAME f-main :HEIGHT-PIXELS = CURRENT-WINDOW:HEIGHT-PIXELS.
    END.

    br-embalagem:WIDTH-PIXELS  IN FRAME f-main = CURRENT-WINDOW:WIDTH-PIXELS  - 30.
    br-embalagem:HEIGHT-PIXELS IN FRAME f-main = CURRENT-WINDOW:HEIGHT-PIXELS - 160.
    
    bt-marcar     :ROW IN FRAME f-main = CURRENT-WINDOW:HEIGHT - 0.30.
    bt-fotos      :ROW IN FRAME f-main = CURRENT-WINDOW:HEIGHT - 0.30.
    bt-ok         :ROW IN FRAME f-main = CURRENT-WINDOW:HEIGHT - 0.30.
    bt-desembalar :ROW IN FRAME f-main = CURRENT-WINDOW:HEIGHT - 0.30.
    bt-recalcular :ROW IN FRAME f-main = CURRENT-WINDOW:HEIGHT - 0.30.
    bt-itens-separ:ROW IN FRAME f-main = CURRENT-WINDOW:HEIGHT - 0.30.
    

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME br-embalagem
&Scoped-define SELF-NAME br-embalagem
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL br-embalagem w-window
ON ENTRY OF br-embalagem IN FRAME F-Main
DO:
  
END.

On 'VALUE-CHANGED':U Of tt-ped-item-embal.sel In Browse {&browse-name}
DO:

    ASSIGN tt-ped-item-embal.sel = INPUT BROWSE {&browse-name} tt-ped-item-embal.sel.
    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL br-embalagem w-window
ON MOUSE-SELECT-DBLCLICK OF br-embalagem IN FRAME F-Main
DO:

    APPLY "choose":U TO bt-itens-separ IN FRAME F-Main.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME br-itens-separ
&Scoped-define FRAME-NAME f-itens-separ
&Scoped-define SELF-NAME br-itens-separ
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL br-itens-separ w-window
ON ENTRY OF br-itens-separ IN FRAME f-itens-separ
DO:
  
END.

On 'leave':U Of tt-ped-item-separ.qt-separada In Browse br-itens-separ
DO:

    IF AVAIL tt-ped-item-separ THEN
        ASSIGN tt-ped-item-separ.qt-separada = INPUT BROWSE br-itens-separ tt-ped-item-separ.qt-separada.

END.

On 'leave':U Of tt-ped-item-separ.nr-sequencia In Browse br-itens-separ
DO:

    IF AVAIL tt-ped-item-separ THEN
        ASSIGN tt-ped-item-separ.nr-sequencia = INPUT BROWSE br-itens-separ tt-ped-item-separ.nr-sequencia.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME F-Main
&Scoped-define SELF-NAME bt-atualizar
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-atualizar w-window
ON CHOOSE OF bt-atualizar IN FRAME F-Main /* Atualizar */
DO:
    RUN pi-atualizar.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-sequencia
&Scoped-define SELF-NAME bt-cancelar-seq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-cancelar-seq w-window
ON CHOOSE OF bt-cancelar-seq IN FRAME f-sequencia /* Cancelar */
DO:

    FRAME f-sequencia:VISIBLE   = NO. 
    FRAME f-sequencia:SENSITIVE = NO. 
    APPLY "entry":U TO br-itens-separ IN FRAME f-itens-separ.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-itens-separ
&Scoped-define SELF-NAME bt-confirma
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-confirma w-window
ON CHOOSE OF bt-confirma IN FRAME f-itens-separ /* OK */
DO:

    FRAME f-itens-separ:VISIBLE   = NO. 
    FRAME f-itens-separ:SENSITIVE = NO. 
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME F-Main
&Scoped-define SELF-NAME bt-desembalar
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-desembalar w-window
ON CHOOSE OF bt-desembalar IN FRAME F-Main /* Desembalar */
DO:

    run utp/ut-msgs.p (input "show":U,
                       input 27100,
                       input "Desembalagem~~Confirma Desembalagem ?").
    IF RETURN-VALUE <> "YES" THEN
        RETURN "NOK".

    RUN pi-desembalar.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-fotos
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-fotos w-window
ON CHOOSE OF bt-fotos IN FRAME F-Main /* Fotos Embalagens */
DO:

    RUN esp\esft4002-fotos.w (INPUT tt-ped-item-embal.nome-abrev,
                              INPUT tt-ped-item-embal.nr-pedcli,
                              INPUT tt-ped-item-embal.nr-embalagem).
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-itens-separ
&Scoped-define SELF-NAME bt-grava-alt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-grava-alt w-window
ON CHOOSE OF bt-grava-alt IN FRAME f-itens-separ /* Gravar Alteraá‰es */
DO:

    FOR EACH tt-ped-item-separ NO-LOCK:
    
        FIND FIRST es-ped-item-separ WHERE
                   es-ped-item-separ.nome-abrev   = tt-ped-item-separ.nome-abrev   AND 
                   es-ped-item-separ.nr-pedcli    = tt-ped-item-separ.nr-pedcli    AND
                   es-ped-item-separ.nr-sequencia = tt-ped-item-separ.nr-sequencia AND
                   es-ped-item-separ.nr-embalagem = tt-ped-item-separ.nr-embalagem NO-ERROR.
        IF AVAIL es-ped-item-separ THEN
            ASSIGN es-ped-item-separ.qt-separada  = tt-ped-item-separ.qt-separada
                   es-ped-item-separ.nr-sequencia = tt-ped-item-separ.nr-sequencia.

    END.
    
    RELEASE es-ped-item-separ.

    FRAME f-itens-separ:VISIBLE   = NO. 
    FRAME f-itens-separ:SENSITIVE = NO. 

    RUN pi-atualizar.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-inclui-item
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-inclui-item w-window
ON CHOOSE OF bt-inclui-item IN FRAME f-itens-separ /* Inclui Item Volume */
DO:

    FRAME f-sequencia:VISIBLE   = YES. 
    FRAME f-sequencia:SENSITIVE = YES. 
    APPLY "entry":U TO fi-sequencia IN FRAME f-sequencia.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME F-Main
&Scoped-define SELF-NAME bt-itens-separ
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-itens-separ w-window
ON CHOOSE OF bt-itens-separ IN FRAME F-Main /* Itens Pedido Volume */
DO:

    RUN pi-atualiza-itens-separ.

    FRAME f-itens-separ:VISIBLE   = YES. 
    FRAME f-itens-separ:SENSITIVE = YES. 
    APPLY "entry":U TO br-itens-separ IN FRAME f-itens-separ.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-marcar
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-marcar w-window
ON CHOOSE OF bt-marcar IN FRAME F-Main /* Marcar/Desmarcar */
DO:

    IF l-marcado THEN DO:

        FOR EACH tt-ped-item-embal:

            ASSIGN tt-ped-item-embal.sel = NO.

        END.

        ASSIGN l-marcado = NO.

    END.
    ELSE DO:

        FOR EACH tt-ped-item-embal:

            ASSIGN tt-ped-item-embal.sel = YES.

        END.

        ASSIGN l-marcado = YES.

    END.

    br-embalagem:REFRESH().
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-sequencia
&Scoped-define SELF-NAME bt-ok-seq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-ok-seq w-window
ON CHOOSE OF bt-ok-seq IN FRAME f-sequencia /* OK */
DO:

    FIND FIRST ped-item WHERE
               ped-item.nome-abrev   = tt-ped-item-embal.nome-abrev         AND 
               ped-item.nr-pedcli    = tt-ped-item-embal.nr-pedcli          AND 
               ped-item.nr-sequencia = INPUT FRAME f-sequencia fi-sequencia NO-LOCK NO-ERROR.


    IF NOT AVAIL ped-item THEN DO:

        MESSAGE "Sequencia n∆o encontrada para para o Pedido!"
            VIEW-AS ALERT-BOX INFO BUTTONS OK.

        RETURN "NOK".

    END.

    FIND FIRST es-ped-item-separ WHERE
               es-ped-item-separ.nome-abrev   = tt-ped-item-embal.nome-abrev   AND 
               es-ped-item-separ.nr-pedcli    = tt-ped-item-embal.nr-pedcli    AND
               es-ped-item-separ.nr-embalagem = tt-ped-item-embal.nr-embalagem NO-ERROR.
    IF NOT AVAIL es-ped-item-separ THEN DO:

        CREATE es-ped-item-separ.
        ASSIGN es-ped-item-separ.nome-abrev   = tt-ped-item-embal.nome-abrev  
               es-ped-item-separ.nr-pedcli    = tt-ped-item-embal.nr-pedcli   
               es-ped-item-separ.nr-sequencia = tt-ped-item-embal.nr-sequencia
               es-ped-item-separ.nr-embalagem = tt-ped-item-embal.nr-embalagem
               es-ped-item-separ.nr-sequencia = ped-item.nr-sequencia
               es-ped-item-separ.it-codigo    = ped-item.it-codigo
               es-ped-item-separ.cod-refer    = ped-item.cod-refer.

        RELEASE es-ped-item-separ.

    END.

    RUN pi-atualiza-itens-separ.

    FRAME f-sequencia:VISIBLE   = NO. 
    FRAME f-sequencia:SENSITIVE = NO. 
    APPLY "entry":U TO br-itens-separ IN FRAME f-itens-separ.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME F-Main
&Scoped-define SELF-NAME bt-recalcular
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-recalcular w-window
ON CHOOSE OF bt-recalcular IN FRAME F-Main /* Recalcular Pesos */
DO:

    FOR EACH tt-ped-item-embal WHERE
             tt-ped-item-embal.sel NO-LOCK,
        FIRST es-ped-item-embal WHERE
              es-ped-item-embal.nome-abrev   = tt-ped-item-embal.nome-abrev   AND
              es-ped-item-embal.nr-pedcli    = tt-ped-item-embal.nr-pedcli    AND
              es-ped-item-embal.nr-embalagem = tt-ped-item-embal.nr-embalagem EXCLUSIVE-LOCK:
              
        IF es-ped-item-embal.nr-ord-prod = 0 THEN DO:
        
            ASSIGN es-ped-item-embal.peso-liq = 0
                   es-ped-item-embal.peso-bru = es-ped-item-embal.peso-emb.
    
            FOR EACH es-ped-item-separ WHERE 
                     es-ped-item-separ.nome-abrev   = es-ped-item-embal.nome-abrev   AND
                     es-ped-item-separ.nr-pedcli    = es-ped-item-embal.nr-pedcli    AND
                     es-ped-item-separ.nr-embalagem = es-ped-item-embal.nr-embalagem NO-LOCK,
                FIRST ITEM WHERE
                      ITEM.it-codigo = es-ped-item-separ.it-codigo NO-LOCK:
    
                ASSIGN es-ped-item-embal.peso-liq = es-ped-item-embal.peso-liq + (es-ped-item-separ.qt-separada * ITEM.peso-liq)
                       es-ped-item-embal.peso-bru = es-ped-item-embal.peso-bru + (es-ped-item-separ.qt-separada * ITEM.peso-bru).
    
            END.
    
        END.
        ELSE DO:
        
            ASSIGN es-ped-item-embal.peso-liq = 0
                   es-ped-item-embal.peso-bru = es-ped-item-embal.peso-emb.
        
            FOR EACH es-reservas-fat WHERE 
                     es-reservas-fat.nome-abrev   = es-ped-item-embal.nome-abrev   AND     
                     es-reservas-fat.nr-pedcli    = es-ped-item-embal.nr-pedcli    AND     
                     es-reservas-fat.nr-embalagem = es-ped-item-embal.nr-embalagem NO-LOCK,
                FIRST ITEM WHERE
                      ITEM.it-codigo = es-reservas-fat.it-codigo NO-LOCK:
    
                ASSIGN es-ped-item-embal.peso-liq = es-ped-item-embal.peso-liq + (es-reservas-fat.qt-separada * ITEM.peso-liq)
                       es-ped-item-embal.peso-bru = es-ped-item-embal.peso-bru + (es-reservas-fat.qt-separada * ITEM.peso-bru).
                    
            END.
            
        END.
    
    END.

    RUN pi-atualizar.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME fi-nome-abrev-ini
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fi-nome-abrev-ini w-window
ON LEAVE OF fi-nome-abrev-ini IN FRAME F-Main /* Cliente */
DO:
    
    /*IF DAY(INPUT FRAME f-main fi-dt-entrega-ini) = 01 THEN
        ASSIGN fi-dt-entrega-fim:SCREEN-VALUE IN FRAME f-main = STRING(fn-last-day-current-month(INPUT FRAME f-cad fi-dt-entrega-ini),'99/99/9999').*/

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME fi-nr-embalagem-ini
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fi-nr-embalagem-ini w-window
ON LEAVE OF fi-nr-embalagem-ini IN FRAME F-Main /* Embalagem */
DO:
    
    /*IF DAY(INPUT FRAME f-main fi-dt-entrega-ini) = 01 THEN
        ASSIGN fi-dt-entrega-fim:SCREEN-VALUE IN FRAME f-main = STRING(fn-last-day-current-month(INPUT FRAME f-cad fi-dt-entrega-ini),'99/99/9999').*/

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME fi-nr-ord-prod-ini
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fi-nr-ord-prod-ini w-window
ON LEAVE OF fi-nr-ord-prod-ini IN FRAME F-Main /* Ord. Prod. */
DO:
    
    /*IF DAY(INPUT FRAME f-main fi-dt-entrega-ini) = 01 THEN
        ASSIGN fi-dt-entrega-fim:SCREEN-VALUE IN FRAME f-main = STRING(fn-last-day-current-month(INPUT FRAME f-cad fi-dt-entrega-ini),'99/99/9999').*/

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME fi-nr-pedcli-ini
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fi-nr-pedcli-ini w-window
ON LEAVE OF fi-nr-pedcli-ini IN FRAME F-Main /* Pedido */
DO:
    
    /*IF DAY(INPUT FRAME f-main fi-dt-entrega-ini) = 01 THEN
        ASSIGN fi-dt-entrega-fim:SCREEN-VALUE IN FRAME f-main = STRING(fn-last-day-current-month(INPUT FRAME f-cad fi-dt-entrega-ini),'99/99/9999').*/

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME br-embalagem
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK w-window 


/* ***************************  Main Block  *************************** */

/* Include custom  Main Block code for SmartWindows. */
{src/adm/template/windowmn.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE adm-create-objects w-window  _ADM-CREATE-OBJECTS
PROCEDURE adm-create-objects :
/*------------------------------------------------------------------------------
  Purpose:     Create handles for all SmartObjects used in this procedure.
               After SmartObjects are initialized, then SmartLinks are added.
  Parameters:  <none>
------------------------------------------------------------------------------*/

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE adm-row-available w-window  _ADM-ROW-AVAILABLE
PROCEDURE adm-row-available :
/*------------------------------------------------------------------------------
  Purpose:     Dispatched to this procedure when the Record-
               Source has a new row available.  This procedure
               tries to get the new row (or foriegn keys) from
               the Record-Source and process it.
  Parameters:  <none>
------------------------------------------------------------------------------*/

  /* Define variables needed by this internal procedure.             */
  {src/adm/template/row-head.i}

  /* Process the newly available records (i.e. display fields,
     open queries, and/or pass records on to any RECORD-TARGETS).    */
  {src/adm/template/row-end.i}

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI w-window  _DEFAULT-DISABLE
PROCEDURE disable_UI :
/*------------------------------------------------------------------------------
  Purpose:     DISABLE the User Interface
  Parameters:  <none>
  Notes:       Here we clean-up the user-interface by deleting
               dynamic widgets we have created and/or hide 
               frames.  This procedure is usually called when
               we are ready to "clean-up" after running.
------------------------------------------------------------------------------*/
  /* Delete the WINDOW we created */
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(w-window)
  THEN DELETE WIDGET w-window.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI w-window  _DEFAULT-ENABLE
PROCEDURE enable_UI :
/*------------------------------------------------------------------------------
  Purpose:     ENABLE the User Interface
  Parameters:  <none>
  Notes:       Here we display/view/enable the widgets in the
               user-interface.  In addition, OPEN all queries
               associated with each FRAME and BROWSE.
               These statements here are based on the "Other 
               Settings" section of the widget Property Sheets.
------------------------------------------------------------------------------*/
  DISPLAY fi-nome-abrev-ini fi-nome-abrev-fim fi-nr-pedcli-ini fi-nr-pedcli-fim 
          fi-nr-ord-prod-ini fi-nr-ord-prod-fim fi-nr-embalagem-ini 
          fi-nr-embalagem-fim 
      WITH FRAME F-Main IN WINDOW w-window.
  ENABLE IMAGE-33 IMAGE-34 IMAGE-37 IMAGE-38 IMAGE-39 IMAGE-40 IMAGE-41 
         IMAGE-42 fi-nome-abrev-ini fi-nome-abrev-fim fi-nr-pedcli-ini 
         fi-nr-pedcli-fim fi-nr-ord-prod-ini fi-nr-ord-prod-fim 
         fi-nr-embalagem-ini fi-nr-embalagem-fim bt-atualizar br-embalagem 
         bt-marcar bt-fotos bt-itens-separ bt-recalcular bt-desembalar bt-ok 
      WITH FRAME F-Main IN WINDOW w-window.
  {&OPEN-BROWSERS-IN-QUERY-F-Main}
  ENABLE br-itens-separ bt-confirma bt-grava-alt bt-inclui-item 
      WITH FRAME f-itens-separ IN WINDOW w-window.
  {&OPEN-BROWSERS-IN-QUERY-f-itens-separ}
  FRAME f-itens-separ:SENSITIVE = NO.
  DISPLAY fi-sequencia 
      WITH FRAME f-sequencia IN WINDOW w-window.
  ENABLE fi-sequencia bt-ok-seq bt-cancelar-seq 
      WITH FRAME f-sequencia IN WINDOW w-window.
  {&OPEN-BROWSERS-IN-QUERY-f-sequencia}
  FRAME f-sequencia:SENSITIVE = NO.
  VIEW w-window.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE local-destroy w-window 
PROCEDURE local-destroy :
/*------------------------------------------------------------------------------
  Purpose:     Override standard ADM method
  Notes:       
------------------------------------------------------------------------------*/

  /* Code placed here will execute PRIOR to standard behavior. */

  /* Dispatch standard ADM method.                             */
  RUN dispatch IN THIS-PROCEDURE ( INPUT 'destroy':U ) .
  {include/i-logfin.i}

  /* Code placed here will execute AFTER standard behavior.    */

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE local-exit w-window 
PROCEDURE local-exit :
/* -----------------------------------------------------------
  Purpose:  Starts an "exit" by APPLYing CLOSE event, which starts "destroy".
  Parameters:  <none>
  Notes:    If activated, should APPLY CLOSE, *not* dispatch adm-exit.   
-------------------------------------------------------------*/
   APPLY "CLOSE":U TO THIS-PROCEDURE.
   
   RETURN.
       
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE local-initialize w-window 
PROCEDURE local-initialize :
/*------------------------------------------------------------------------------
  Purpose:     Override standard ADM method
  Notes:       
------------------------------------------------------------------------------*/

  /* Code placed here will execute PRIOR to standard behavior. */
  //run pi-before-initialize.

  //{include/win-size.i}

  {utp/ut9000.i "esft4007" "2.00.00.000"}

  /* Dispatch standard ADM method.                             */
  RUN dispatch IN THIS-PROCEDURE ( INPUT 'initialize':U ) .

  ASSIGN {&WINDOW-NAME}:MAX-HEIGHT   = ?
         {&WINDOW-NAME}:MAX-WIDTH    = ?
         {&WINDOW-NAME}:WINDOW-STATE = WINDOW-MAXIMIZED.  

  APPLY "WINDOW-RESIZED":U TO w-window.

  FRAME f-itens-separ:BGCOLOR = FRAME f-main:BGCOLOR.
  FRAME f-itens-separ:FONT    = FRAME f-main:FONT.

  FRAME f-sequencia:BGCOLOR = FRAME f-main:BGCOLOR.
  FRAME f-sequencia:FONT    = FRAME f-main:FONT.

  
  /* Code placed here will execute AFTER standard behavior.    */
  run pi-after-initialize.

  RUN pi-inicializar.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-atualiza-itens-separ w-window 
PROCEDURE pi-atualiza-itens-separ :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
RUN utp/ut-acomp.p PERSISTENT SET h-acomp.
RUN pi-inicializar in h-acomp (INPUT "Processando").

EMPTY TEMP-TABLE tt-ped-item-separ.

FOR EACH es-ped-item-separ WHERE
         es-ped-item-separ.nome-abrev   = tt-ped-item-embal.nome-abrev   AND 
         es-ped-item-separ.nr-pedcli    = tt-ped-item-embal.nr-pedcli    AND
         es-ped-item-separ.nr-embalagem = tt-ped-item-embal.nr-embalagem NO-LOCK,
    FIRST ITEM WHERE
          ITEM.it-codigo = es-ped-item-separ.it-codigo NO-LOCK:

    CREATE tt-ped-item-separ.
    BUFFER-COPY es-ped-item-separ TO tt-ped-item-separ.

    ASSIGN tt-ped-item-separ.desc-item = ITEM.desc-item.

END.
    
{&open-query-br-itens-separ}

RUN pi-finalizar IN h-acomp.
    
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-atualizar w-window 
PROCEDURE pi-atualizar :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR i-id              AS INT     NO-UNDO.
DEF VAR d-qtd-total-op    AS DECIMAL NO-UNDO.
DEF VAR d-qtd-total-embal AS DECIMAL NO-UNDO.
DEF VAR d-proporcao       AS DECIMAL NO-UNDO.

DEF BUFFER b-ped-item-fat FOR es-ped-item-fat.
DEF BUFFER b-tt-ped-item  FOR tt-ped-item.    
DEF BUFFER b-item         FOR ITEM.

RUN utp/ut-acomp.p PERSISTENT SET h-acomp.
RUN pi-inicializar in h-acomp (INPUT "Processando").

EMPTY TEMP-TABLE tt-ped-item-embal.

FOR LAST b-ped-item-fat USE-INDEX ch-id NO-LOCK:
END.
IF AVAIL b-ped-item-fat THEN
    ASSIGN i-id = b-ped-item-fat.id.
ELSE
    ASSIGN i-id = 0.

FOR EACH es-ped-item-embal WHERE
         es-ped-item-embal.nome-abrev   >= INPUT FRAME f-main fi-nome-abrev-ini   AND
         es-ped-item-embal.nome-abrev   <= INPUT FRAME f-main fi-nome-abrev-fim   AND
         es-ped-item-embal.nr-pedcli    >= INPUT FRAME f-main fi-nr-pedcli-ini    AND
         es-ped-item-embal.nr-pedcli    <= INPUT FRAME f-main fi-nr-pedcli-fim    AND
         es-ped-item-embal.nr-ord-prod  >= INPUT FRAME f-main fi-nr-ord-prod-ini  AND
         es-ped-item-embal.nr-ord-prod  <= INPUT FRAME f-main fi-nr-ord-prod-fim  AND
         es-ped-item-embal.nr-embalagem >= INPUT FRAME f-main fi-nr-embalagem-ini AND
         es-ped-item-embal.nr-embalagem <= INPUT FRAME f-main fi-nr-embalagem-fim AND
         es-ped-item-embal.cadastrado                                             NO-LOCK:

    FIND FIRST tt-ped-item-embal WHERE
               tt-ped-item-embal.nome-abrev   = es-ped-item-embal.nome-abrev   AND
               tt-ped-item-embal.nr-pedcli    = es-ped-item-embal.nr-pedcli    AND
               tt-ped-item-embal.nr-embalagem = es-ped-item-embal.nr-embalagem NO-ERROR.
    IF NOT AVAIL tt-ped-item-embal THEN DO:

        CREATE tt-ped-item-embal.
        BUFFER-COPY es-ped-item-embal TO tt-ped-item-embal.

        ASSIGN tt-ped-item-embal.cubagem = (es-ped-item-embal.comprimento / 1000) * (es-ped-item-embal.largura / 1000) * (es-ped-item-embal.altura / 1000).

    END.

    FOR FIRST wm-embalagem WHERE 
              wm-embalagem.cod-embalagem = es-ped-item-embal.sigla-emb NO-LOCK:

        ASSIGN tt-ped-item-embal.desc-embalagem = wm-embalagem.des-embalagem.

    END.

    FOR FIRST es-ped-item-separ WHERE
              es-ped-item-separ.nome-abrev   = es-ped-item-embal.nome-abrev   AND
              es-ped-item-separ.nr-pedcli    = es-ped-item-embal.nr-pedcli    AND
              es-ped-item-separ.nr-embalagem = es-ped-item-embal.nr-embalagem NO-LOCK,
        FIRST b-item WHERE
              b-item.it-codigo = es-ped-item-separ.it-codigo NO-LOCK:

        ASSIGN tt-ped-item-embal.it-codigo = es-ped-item-separ.it-codigo
               tt-ped-item-embal.desc-item = b-item.desc-item.

    END.

    IF tt-ped-item-embal.it-codigo = "" THEN DO:
    
        FOR FIRST ord-prod WHERE
                  ord-prod.nr-ord-prod = es-ped-item-embal.nr-ord-prod NO-LOCK,
            FIRST b-item WHERE
                  b-item.it-codigo = ord-prod.it-codigo NO-LOCK:
    
            ASSIGN tt-ped-item-embal.it-codigo = ord-prod.it-codigo
                   tt-ped-item-embal.desc-item = b-item.desc-item. 
    
        END.

    END.
    
    IF es-ped-item-embal.situacao = 0 THEN
        tt-ped-item-embal.c-situacao = "Em Separaá∆o".
    ELSE IF es-ped-item-embal.situacao = 1 THEN
        tt-ped-item-embal.c-situacao = "Embalado".
    ELSE IF es-ped-item-embal.situacao = 3 THEN
        tt-ped-item-embal.c-situacao = "Embarcado".
        
    FOR EACH es-ped-item-separ WHERE
             es-ped-item-separ.nome-abrev   = tt-ped-item-embal.nome-abrev   AND 
             es-ped-item-separ.nr-pedcli    = tt-ped-item-embal.nr-pedcli    AND
             es-ped-item-separ.nr-embalagem = tt-ped-item-embal.nr-embalagem NO-LOCK:
   
       ASSIGN tt-ped-item-embal.qt-embalagem = tt-ped-item-embal.qt-embalagem + es-ped-item-separ.qt-separada.
   
   END.
   
   FOR FIRST es-pre-embarque-vol WHERE
             es-pre-embarque-vol.nome-abrev    = es-ped-item-embal.nome-abrev   AND
             es-pre-embarque-vol.nr-pedcli     = es-ped-item-embal.nr-pedcli    AND
             es-pre-embarque-vol.nr-embalagem  = es-ped-item-embal.nr-embalagem NO-LOCK:
            
       ASSIGN tt-ped-item-embal.nr-seq-embarq = es-pre-embarque-vol.nr-seq-embarq.
            
   END.

END.

{&open-query-br-embalagem}

RUN pi-finalizar IN h-acomp.
    
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-desaloca w-window 
PROCEDURE pi-desaloca :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
/*definicao de variaveis*/
DEFINE VARIABLE h-aloc      AS HANDLE   NO-UNDO.

/* ***** Desalocaªío para pedidos calsse maior que 1 ***** */
EMPTY TEMP-TABLE tt-api-param.
EMPTY TEMP-TABLE tt-aloc-ped-venda.
EMPTY TEMP-TABLE tt-aloc-ped-ent.
EMPTY TEMP-TABLE tt-erro.

RUN pdp/pdapi002.p PERSISTENT SET h-aloc.  

FOR FIRST ped-item OF es-ped-item-separ EXCLUSIVE-LOCK,
FIRST ped-venda OF ped-item NO-LOCK,
EACH ped-ent OF ped-item EXCLUSIVE-LOCK,
FIRST emitente where 
      emitente.nome-abrev = ped-ent.nome-abrev NO-LOCK:

    CREATE tt-api-param.
    ASSIGN tt-api-param.alocacao-pedidos = es-ped-item-separ.qt-separada
           tt-api-param.l-acomp          = VALID-HANDLE(h-acomp)
           tt-api-param.h-acomp          = h-acomp.

    CREATE tt-aloc-ped-venda.
    
    ASSIGN tt-aloc-ped-venda.i-sequen   = 1
           tt-aloc-ped-venda.nome-abrev = ped-ent.nome-abrev
           tt-aloc-ped-venda.nr-pedcli  = ped-ent.nr-pedcli.
    
    CREATE tt-aloc-ped-ent.
    ASSIGN tt-aloc-ped-ent.nome-abrev   = ped-ent.nome-abrev
           tt-aloc-ped-ent.nr-pedcli    = ped-ent.nr-pedcli
           tt-aloc-ped-ent.nr-sequencia = ped-ent.nr-sequencia
           tt-aloc-ped-ent.it-codigo    = ped-ent.it-codigo
           tt-aloc-ped-ent.cod-refer    = ped-ent.cod-refer
           tt-aloc-ped-ent.nr-entrega   = ped-ent.nr-entrega
           tt-aloc-ped-ent.qt-a-alocar  = es-ped-item-separ.qt-separada.

    IF CAN-FIND (FIRST tt-aloc-ped-ent) THEN
        RUN pi-alocacao IN h-aloc (INPUT 2,
                                   INPUT TABLE tt-api-param,
                                   INPUT TABLE tt-aloc-ped-venda,
                                   INPUT TABLE tt-aloc-ped-ent,
                                   OUTPUT TABLE tt-erro).

    DELETE PROCEDURE h-aloc.

    IF CAN-FIND (FIRST tt-erro) THEN DO:

        FOR EACH tt-erro:

            MESSAGE STRING(tt-erro.cd-erro) + "-" + tt-erro.mensagem
                VIEW-AS ALERT-BOX INFO BUTTONS OK.

        END.

        RETURN 'NOK':U.

    END.

    /*
    IF NOT CAN-FIND (first ped-saldo
                     where ped-saldo.nome-abrev  = ped-ent.nome-abrev
                       and ped-saldo.nr-pedcli   = ped-ent.nr-pedcli
                       and ped-saldo.nr-seq-item = ped-ent.nr-sequencia
                       and ped-saldo.it-codigo   = ped-ent.it-codigo
                       and ped-saldo.cod-refer   = ped-ent.cod-refer
                       and ped-saldo.nr-entrega  = ped-ent.nr-entrega) THEN DO:

        RUN esp/ut-msgs.p (INPUT 1,                             
                           INPUT 0,                                  
                           INPUT "Erro Alocaá∆o: Pedido n∆o Alocado! Verifique o Saldo do Item").

        RETURN 'NOK':U.

    END.

    FOR FIRST ped-saldo
        where ped-saldo.nome-abrev  = ped-ent.nome-abrev
          and ped-saldo.nr-pedcli   = ped-ent.nr-pedcli
          and ped-saldo.nr-seq-item = ped-ent.nr-sequencia
          and ped-saldo.it-codigo   = ped-ent.it-codigo
          and ped-saldo.cod-refer   = ped-ent.cod-refer
          and ped-saldo.nr-entrega  = ped-ent.nr-entrega
          NO-LOCK:

        IF ped-saldo.qt-aloc-ped < d-quantidade THEN DO:

            RUN esp/ut-msgs.p (INPUT 1,                             
                               INPUT 0,                                  
                               INPUT "Erro Alocaá∆o: Pedido n∆o Alocado! Verifique o Saldo do Item").
    
            RETURN 'NOK':U.

        END.

    END.
    */

END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-desembalar w-window 
PROCEDURE pi-desembalar :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

FOR EACH tt-ped-item-embal WHERE
         tt-ped-item-embal.sel NO-LOCK,
    FIRST es-ped-item-embal WHERE
          es-ped-item-embal.nome-abrev   = tt-ped-item-embal.nome-abrev   AND
          es-ped-item-embal.nr-pedcli    = tt-ped-item-embal.nr-pedcli    AND
          es-ped-item-embal.nr-embalagem = tt-ped-item-embal.nr-embalagem EXCLUSIVE-LOCK:

    IF es-ped-item-embal.nr-ord-prod = 0 THEN DO:

        FOR EACH es-ped-item-separ WHERE 
                 es-ped-item-separ.nome-abrev   = es-ped-item-embal.nome-abrev   AND
                 es-ped-item-separ.nr-pedcli    = es-ped-item-embal.nr-pedcli    AND
                 es-ped-item-separ.nr-embalagem = es-ped-item-embal.nr-embalagem EXCLUSIVE-LOCK:

            DELETE es-ped-item-separ.

        END.

        DELETE es-ped-item-embal.

    END.
    ELSE DO:
    
        FOR EACH es-ped-item-separ WHERE 
                 es-ped-item-separ.nome-abrev   = es-ped-item-embal.nome-abrev   AND
                 es-ped-item-separ.nr-pedcli    = es-ped-item-embal.nr-pedcli    AND
                 es-ped-item-separ.nr-embalagem = es-ped-item-embal.nr-embalagem EXCLUSIVE-LOCK:

            DELETE es-ped-item-separ.

        END.

        FOR EACH es-reservas-fat WHERE 
                 es-reservas-fat.nome-abrev   = es-ped-item-embal.nome-abrev   AND     
                 es-reservas-fat.nr-pedcli    = es-ped-item-embal.nr-pedcli    AND     
                 es-reservas-fat.nr-embalagem = es-ped-item-embal.nr-embalagem EXCLUSIVE-LOCK:

            DELETE es-reservas-fat.
                
        END.
        
        DELETE es-ped-item-embal.
        
    END.
        
END.

run utp/ut-msgs.p (input "show":U,
                   input 15825,
                   input "Desembaldo!!~~Necess†rio Desalocar no Pedido").
                
RUN pi-atualizar.                   

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-estornar-requis w-window 
PROCEDURE pi-estornar-requis :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR l-fraciona    AS LOG NO-UNDO.
DEF VAR i-id-leitura  AS INT NO-UNDO.
DEF VAR d-total-saldo AS DEC NO-UNDO.

DEF BUFFER b-es-reservas-fat FOR es-reservas-fat.

EMPTY temp-table ttParam.
EMPTY temp-table ttReqOrd.
EMPTY temp-table tt-requis.
EMPTY TEMP-TABLE tt-erro.

if not valid-handle(h-cpapi012) then
    run cpp/cpapi012.p persistent set h-cpapi012(input        table tt-requis,
                                                 input-output table tt-erro,
                                                 input        yes). 
                                                 
//DO TRANS:
RUN utp/ut-acomp.p PERSISTENT SET h-acomp.
RUN pi-inicializar IN h-acomp (INPUT "Estornando Requisiá∆o Item...").

ASSIGN l-fraciona = NO.

FOR FIRST item WHERE
          item.it-codigo = es-reservas-fat.item-pai AND 
          item.fraciona  = NO                   EXCLUSIVE-LOCK:
    ASSIGN item.fraciona = YES
           l-fraciona    = YES.
END.

RELEASE item.

FOR FIRST reservas WHERE  
          reservas.nr-ord-prod = es-reservas-fat.nr-ord-prod AND
          reservas.it-codigo   = es-reservas-fat.it-codigo   NO-LOCK,
    FIRST ord-prod WHERE
          ord-prod.nr-ord-prod = reservas.nr-ord-prod NO-LOCK,
    FIRST req-ord WHERE
          req-ord.nr-ord-produ = reservas.nr-ord-prod        AND
          req-ord.qt-requis    = es-reservas-fat.qt-separada NO-LOCK
    BREAK BY reservas.it-codigo:
    
    create ttReqOrd.
    assign ttReqOrd.dt-saida           = TODAY
           ttReqOrd.it-codigo          = reservas.it-codigo
           ttReqOrd.cod-depos          = req-ord.cod-depos
           ttReqOrd.lote-serie         = ""
           ttReqOrd.cod-localiz        = req-ord.cod-localiz
           ttReqOrd.tipo-trans         = 2
           ttReqOrd.nr-ord-produ       = reservas.nr-ord-prod
           ttReqOrd.item-pai           = reservas.item-pai
           ttReqOrd.cod-estabel        = ord-prod.cod-estabel
           ttReqOrd.log-requisitado    = ?
           ttReqOrd.alternativo-de     = ""
           ttReqOrd.cod-refer          = ""
           ttReqOrd.qtd-requisitd-lote = es-reservas-fat.qt-separada
           ttReqOrd.qt-requis          = es-reservas-fat.qt-separada.
           
    create tt-requis.
    assign tt-requis.cod-versao-integracao  = 001
           tt-requis.tipo-trans             = ttReqOrd.tipo-trans
           tt-requis.nr-ord-prod            = ttReqOrd.nr-ord-produ
           tt-requis.procura-saldos         = TRUE
           tt-requis.carrega-reservas       = TRUE
           tt-requis.prog-seg               = "ESFT4004":U
           tt-requis.nro-docto              = STRING(ttReqOrd.nr-ord-produ) 
           tt-requis.serie-docto            = "".

    run pi-requisita-manual in h-cpapi012(input table ttParam,
                                          input table ttReqOrd,
                                          input table ttReqAltern,
                                          input-output table tt-erro).
                                        
    IF CAN-FIND(first tt-erro) THEN DO:
    
        RELEASE item.
        RELEASE reservas.
        RELEASE ord-prod.
        
        RUN pi-finalizar IN h-acomp.
        
        UNDO, RETURN "NOK".
  
    END.
    
    run pi-processa-requis in h-cpapi012(input table tt-requis,
                                         input-output table tt-erro,
                                         input yes).

    IF CAN-FIND(first tt-erro) THEN DO:

        FOR EACH tt-erro:

            MESSAGE tt-erro.cd-erro SKIP tt-erro.mensagem
                VIEW-AS ALERT-BOX INFO BUTTONS OK.

        END.
    
        RELEASE item.
        RELEASE reservas.
        RELEASE ord-prod.

        RUN pi-finalizar IN h-acomp.
        
        UNDO, RETURN "NOK".
    
    END.
    
    IF l-fraciona THEN DO:

        FOR FIRST item WHERE
              item.it-codigo = es-reservas-fat.item-pai EXCLUSIVE-LOCK:
            ASSIGN item.fraciona = NO.
        END.
        
        RELEASE item.
        
    END.

END.
    
//END.

RELEASE reservas.
RELEASE ord-prod.
RELEASE item.    

if valid-handle(h-cpapi012) then
    delete procedure h-cpapi012.

RUN pi-finalizar IN h-acomp.

RETURN "OK".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-inicializar w-window 
PROCEDURE pi-inicializar :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

//RUN pi-atualizar.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE send-records w-window  _ADM-SEND-RECORDS
PROCEDURE send-records :
/*------------------------------------------------------------------------------
  Purpose:     Send record ROWID's for all tables used by
               this file.
  Parameters:  see template/snd-head.i
------------------------------------------------------------------------------*/

  /* Define variables needed by this internal procedure.               */
  {src/adm/template/snd-head.i}

  /* For each requested table, put it's ROWID in the output list.      */
  {src/adm/template/snd-list.i "tt-ped-item-embal"}
  {src/adm/template/snd-list.i "tt-ped-item-separ"}

  /* Deal with any unexpected table requests before closing.           */
  {src/adm/template/snd-end.i}

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE state-changed w-window 
PROCEDURE state-changed :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
  DEFINE INPUT PARAMETER p-issuer-hdl AS HANDLE NO-UNDO.
  DEFINE INPUT PARAMETER p-state AS CHARACTER NO-UNDO.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

