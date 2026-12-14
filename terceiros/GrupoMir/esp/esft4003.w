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
{include/i-prgvrs.i esft4003 2.00.00.000}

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
{cpp/cpapi301.i}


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
    FIELD tp-unidade      AS CHAR FORMAT "X(30)"
    FIELD tp-grupo        AS CHAR FORMAT "X(30)"
    FIELD qt-separada     AS DEC
    FIELD qt-reporte      AS DEC
    FIELD qt-embalagem    AS DEC
    FIELD qt-faturada     AS DEC
    FIELD qt-saldo-ped    AS DEC
    FIELD qt-disp-fat     AS DEC
    FIELD vl-disp-fat     AS DEC
    FIELD vl-sald-ped     AS DEC
    FIELD vl-faturado     AS DEC
    FIELD qt-embarcada    AS DEC
    FIELD id-item-pai     AS INT INITIAL 1
    INDEX pk IS UNIQUE PRIMARY
    nome-abrev nr-pedcli nr-sequencia nr-ord-prod DESC.

DEFINE TEMP-TABLE tt-item-sem-custo 
    FIELD nome-abrev      LIKE ped-item.nome-abrev
    FIELD nr-pedcli       LIKE ped-item.nr-pedcli   
    FIELD nr-sequencia    LIKE ped-item.nr-sequencia
    FIELD it-codigo       LIKE ped-item.it-codigo
    FIELD nr-ord-prod     LIKE ord-prod.nr-ord-produ
    FIELD cod-componente  AS CHAR
    FIELD desc-componente AS CHAR.

DEFINE TEMP-TABLE tt-ord-prod-custo LIKE ord-prod
    FIELD id-item-pai     AS INT
    INDEX ch-item-pai id-item-pai.

DEFINE TEMP-TABLE tt-ped-item-embal LIKE es-ped-item-embal
    FIELD qt-embarcada   AS DEC
    FIELD desc-embalagem AS CHAR
    FIELD c-situacao     AS CHAR.

//DEFINE TEMP-TABLE tt-ord-prod LIKE ord-prod.

DEFINE TEMP-TABLE tt-embarque LIKE embarque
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

DEF TEMP-TABLE tt-custo-reservas 
    FIELD nr-embalagem LIKE es-ped-item-embal.nr-embalagem
    FIELD vl-custo     AS DECIMAL.

DEFINE VARIABLE h-acomp AS HANDLE NO-UNDO.

DEFINE VARIABLE i-aux             AS INTEGER NO-UNDO.
DEFINE VARIABLE da-aux            AS DATE    NO-UNDO.
DEFINE VARIABLE l-dia-util        AS LOGICAL NO-UNDO.
DEFINE VARIABLE da-entrega        AS DATE    NO-UNDO.
DEFINE VARIABLE c_lista_sit       AS CHAR    NO-UNDO.
DEFINE VARIABLE v_des_lin_transp  AS CHAR    NO-UNDO.
DEFINE VARIABLE c-status          AS CHAR    NO-UNDO.
DEFINE VARIABLE c-lista-depos     AS CHAR    NO-UNDO.

DEF VAR i-seq AS INT NO-UNDO.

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
&Scoped-define BROWSE-NAME br-item-sem-custo

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES tt-item-sem-custo tt-ped-item

/* Definitions for BROWSE br-item-sem-custo                             */
&Scoped-define FIELDS-IN-QUERY-br-item-sem-custo tt-item-sem-custo.nome-abrev tt-item-sem-custo.nr-pedcli tt-item-sem-custo.nr-sequencia tt-item-sem-custo.it-codigo tt-item-sem-custo.nr-ord-prod tt-item-sem-custo.cod-componente tt-item-sem-custo.desc-componente   
&Scoped-define ENABLED-FIELDS-IN-QUERY-br-item-sem-custo   
&Scoped-define SELF-NAME br-item-sem-custo
&Scoped-define QUERY-STRING-br-item-sem-custo FOR EACH tt-item-sem-custo WHERE                                  tt-item-sem-custo.nome-abrev   = tt-ped-item.nome-abrev   AND                                  tt-item-sem-custo.nr-pedcli    = tt-ped-item.nr-pedcli    AND                                  tt-item-sem-custo.nr-sequencia = tt-ped-item.nr-sequencia
&Scoped-define OPEN-QUERY-br-item-sem-custo OPEN QUERY {&SELF-NAME} FOR EACH tt-item-sem-custo WHERE                                  tt-item-sem-custo.nome-abrev   = tt-ped-item.nome-abrev   AND                                  tt-item-sem-custo.nr-pedcli    = tt-ped-item.nr-pedcli    AND                                  tt-item-sem-custo.nr-sequencia = tt-ped-item.nr-sequencia.
&Scoped-define TABLES-IN-QUERY-br-item-sem-custo tt-item-sem-custo
&Scoped-define FIRST-TABLE-IN-QUERY-br-item-sem-custo tt-item-sem-custo


/* Definitions for BROWSE br-ped-item                                   */
&Scoped-define FIELDS-IN-QUERY-br-ped-item tt-ped-item.sel tt-ped-item.cod-estabel tt-ped-item.nr-pedcli tt-ped-item.nr-sequencia tt-ped-item.tp-pedido tt-ped-item.tp-unidade tt-ped-item.id tt-ped-item.nome-abrev tt-ped-item.no-ab-reppri tt-ped-item.nr-ord-prod tt-ped-item.it-codigo tt-ped-item.desc-item tt-ped-item.qt-pedida tt-ped-item.qt-faturada tt-ped-item.qt-embarcada tt-ped-item.qt-saldo-ped tt-ped-item.qt-separada tt-ped-item.qt-reporte tt-ped-item.qt-embalagem tt-ped-item.qt-disp-fat tt-ped-item.vl-tot-it tt-ped-item.vl-faturado tt-ped-item.vl-sald-ped tt-ped-item.vl-disp-fat tt-ped-item.dt-entrega   
&Scoped-define ENABLED-FIELDS-IN-QUERY-br-ped-item tt-ped-item.sel   
&Scoped-define ENABLED-TABLES-IN-QUERY-br-ped-item tt-ped-item
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-br-ped-item tt-ped-item
&Scoped-define SELF-NAME br-ped-item
&Scoped-define OPEN-QUERY-br-ped-item IF INPUT FRAME f-main tg-reporte-parcial THEN     OPEN QUERY {&SELF-NAME} FOR EACH tt-ped-item WHERE                                      tt-ped-item.tp-unidade >= INPUT FRAME f-main fi-unidade-ini AND                                      tt-ped-item.tp-unidade <= INPUT FRAME f-main fi-unidade-fim AND                                      ROUND(tt-ped-item.qt-separada, ~
      4) <> ROUND(tt-ped-item.qt-reporte, ~
      4) AND                                      tt-ped-item.nr-ord-prod <> ""                                   BY tt-ped-item.dt-entrega                                   BY tt-ped-item.id-item-pai. ELSE IF INPUT FRAME f-main tg-dif-embal THEN     OPEN QUERY {&SELF-NAME} FOR EACH tt-ped-item WHERE                                      tt-ped-item.tp-unidade >= INPUT FRAME f-main fi-unidade-ini AND                                      tt-ped-item.tp-unidade <= INPUT FRAME f-main fi-unidade-fim AND                                      ROUND(tt-ped-item.qt-reporte, ~
      4) <> ROUND(tt-ped-item.qt-embalagem, ~
      4) AND                                      tt-ped-item.nr-ord-prod <> ""                                   BY tt-ped-item.dt-entrega                                   BY tt-ped-item.id-item-pai. ELSE     OPEN QUERY {&SELF-NAME} FOR EACH tt-ped-item WHERE                                      tt-ped-item.tp-unidade >= INPUT FRAME f-main fi-unidade-ini AND                                      tt-ped-item.tp-unidade <= INPUT FRAME f-main fi-unidade-fim                                   BY tt-ped-item.dt-entrega                                   BY tt-ped-item.id-item-pai.
&Scoped-define TABLES-IN-QUERY-br-ped-item tt-ped-item
&Scoped-define FIRST-TABLE-IN-QUERY-br-ped-item tt-ped-item


/* Definitions for FRAME f-item-sem-cust                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-f-item-sem-cust ~
    ~{&OPEN-QUERY-br-item-sem-custo}

/* Definitions for FRAME F-Main                                         */
&Scoped-define OPEN-BROWSERS-IN-QUERY-F-Main ~
    ~{&OPEN-QUERY-br-ped-item}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS RECT-24 IMAGE-7 IMAGE-8 IMAGE-31 IMAGE-32 ~
IMAGE-33 IMAGE-34 IMAGE-35 IMAGE-36 IMAGE-39 IMAGE-40 fi-dt-entrega-ini ~
fi-dt-entrega-fim fi-nr-pedcli-ini fi-nr-pedcli-fim fi-no-ab-reppri-ini ~
fi-no-ab-reppri-fim fi-tp-pedido-ini fi-tp-pedido-fim fi-unidade-ini ~
fi-unidade-fim bt-atualizar tg-reporte-parcial tg-dif-embal br-ped-item ~
bt-marcar bt-ok 
&Scoped-Define DISPLAYED-OBJECTS fi-dt-entrega-ini fi-dt-entrega-fim ~
fi-nome-abrev fi-dt-emissao fi-nr-pedcli-ini fi-nr-pedcli-fim fi-nr-ped-cli ~
fi-nat-operacao fi-no-ab-reppri-ini fi-no-ab-reppri-fim fi-cod-estabel ~
fi-cod-canal-venda fi-tp-pedido-ini fi-tp-pedido-fim fi-unidade-ini ~
fi-unidade-fim tg-reporte-parcial tg-dif-embal 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VARIABLE w-window AS WIDGET-HANDLE NO-UNDO.

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-br-ped-item 
       MENU-ITEM m_Marcar_Pedido LABEL "Marcar Pedido" 
       MENU-ITEM m_Desmarcar_Pedido LABEL "Desmarcar Pedido".


/* Definitions of the field level widgets                               */
DEFINE BUTTON bt-confirma 
     LABEL "OK" 
     SIZE 10 BY 1.

DEFINE BUTTON bt-atualizar 
     IMAGE-UP FILE "image/toolbar/im-relo.bmp":U
     IMAGE-INSENSITIVE FILE "image/toolbar/ii-relo.bmp":U
     LABEL "Atualizar" 
     SIZE 5 BY 1.3 TOOLTIP "Atualizar".

DEFINE BUTTON bt-item-sem-custo AUTO-GO 
     LABEL "Itens sem Custo" 
     SIZE 15 BY 1.

DEFINE BUTTON bt-marcar AUTO-GO 
     LABEL "Marcar/Desmarcar" 
     SIZE 15 BY 1.

DEFINE BUTTON bt-ok AUTO-GO 
     LABEL "Sair" 
     SIZE 12 BY 1.

DEFINE BUTTON bt-reporta AUTO-GO 
     LABEL "Reporta OP Pedido" 
     SIZE 15 BY 1.

DEFINE VARIABLE fi-cod-canal-venda AS INTEGER FORMAT ">9":U INITIAL 0 
     LABEL "Canal Venda" 
     VIEW-AS FILL-IN 
     SIZE 4 BY .87 NO-UNDO.

DEFINE VARIABLE fi-cod-estabel AS CHARACTER FORMAT "X(256)":U 
     LABEL "Estabelecimento" 
     VIEW-AS FILL-IN 
     SIZE 8 BY .87 NO-UNDO.

DEFINE VARIABLE fi-dt-emissao AS DATE FORMAT "99/99/9999":U 
     LABEL "Dt Emiss∆o" 
     VIEW-AS FILL-IN 
     SIZE 12 BY .87 NO-UNDO.

DEFINE VARIABLE fi-dt-entrega-fim AS DATE FORMAT "99/99/9999":U INITIAL 12/31/9999 
     VIEW-AS FILL-IN 
     SIZE 11 BY .87 NO-UNDO.

DEFINE VARIABLE fi-dt-entrega-ini AS DATE FORMAT "99/99/9999":U INITIAL 01/01/001 
     LABEL "Data Entrega" 
     VIEW-AS FILL-IN 
     SIZE 11 BY .87 NO-UNDO.

DEFINE VARIABLE fi-nat-operacao AS CHARACTER FORMAT "X(256)":U 
     LABEL "Natureza Operaá∆o" 
     VIEW-AS FILL-IN 
     SIZE 12 BY .87 NO-UNDO.

DEFINE VARIABLE fi-no-ab-reppri-fim AS CHARACTER FORMAT "X(12)":U INITIAL "ZZZZZZZZZZZZ" 
     VIEW-AS FILL-IN 
     SIZE 12 BY .87 NO-UNDO.

DEFINE VARIABLE fi-no-ab-reppri-ini AS CHARACTER FORMAT "X(12)":U 
     LABEL "Repres" 
     VIEW-AS FILL-IN 
     SIZE 12 BY .87 NO-UNDO.

DEFINE VARIABLE fi-nome-abrev AS CHARACTER FORMAT "X(256)":U 
     LABEL "Cliente/Fornec" 
     VIEW-AS FILL-IN 
     SIZE 12 BY .87 NO-UNDO.

DEFINE VARIABLE fi-nr-ped-cli AS CHARACTER FORMAT "X(256)":U 
     LABEL "Pedido Cliente" 
     VIEW-AS FILL-IN 
     SIZE 12 BY .87 NO-UNDO.

DEFINE VARIABLE fi-nr-pedcli-fim AS CHARACTER FORMAT "X(12)":U INITIAL "ZZZZZZZZZZZZ" 
     VIEW-AS FILL-IN 
     SIZE 12 BY .87 NO-UNDO.

DEFINE VARIABLE fi-nr-pedcli-ini AS CHARACTER FORMAT "X(12)":U 
     LABEL "Pedido" 
     VIEW-AS FILL-IN 
     SIZE 12 BY .87 NO-UNDO.

DEFINE VARIABLE fi-tp-pedido-fim AS CHARACTER FORMAT "X(2)":U INITIAL "ZZ" 
     VIEW-AS FILL-IN 
     SIZE 4 BY .87 NO-UNDO.

DEFINE VARIABLE fi-tp-pedido-ini AS CHARACTER FORMAT "X(2)":U 
     LABEL "Tipo Pedido" 
     VIEW-AS FILL-IN 
     SIZE 4 BY .87 NO-UNDO.

DEFINE VARIABLE fi-unidade-fim AS CHARACTER FORMAT "X(30)":U INITIAL "ZZZZZZZZZZZZZZZZZZZZZZZZZZZZ" 
     VIEW-AS FILL-IN 
     SIZE 15 BY .87 NO-UNDO.

DEFINE VARIABLE fi-unidade-ini AS CHARACTER FORMAT "X(30)":U 
     LABEL "Unidade" 
     VIEW-AS FILL-IN 
     SIZE 15 BY .87 NO-UNDO.

DEFINE IMAGE IMAGE-31
     FILENAME "image\im-fir":U
     SIZE 3 BY .87.

DEFINE IMAGE IMAGE-32
     FILENAME "image\im-las":U
     SIZE 3 BY .87.

DEFINE IMAGE IMAGE-33
     FILENAME "image\im-fir":U
     SIZE 3 BY .87.

DEFINE IMAGE IMAGE-34
     FILENAME "image\im-las":U
     SIZE 3 BY .87.

DEFINE IMAGE IMAGE-35
     FILENAME "image\im-fir":U
     SIZE 3 BY .87.

DEFINE IMAGE IMAGE-36
     FILENAME "image\im-las":U
     SIZE 3 BY .87.

DEFINE IMAGE IMAGE-39
     FILENAME "image\im-fir":U
     SIZE 3 BY .87.

DEFINE IMAGE IMAGE-40
     FILENAME "image\im-las":U
     SIZE 3 BY .87.

DEFINE IMAGE IMAGE-7
     FILENAME "image\im-fir":U
     SIZE 3 BY .87.

DEFINE IMAGE IMAGE-8
     FILENAME "image\im-las":U
     SIZE 3 BY .87.

DEFINE RECTANGLE RECT-24
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 137 BY 3.7.

DEFINE VARIABLE tg-dif-embal AS LOGICAL INITIAL no 
     LABEL "Dif.Qt.Embal" 
     VIEW-AS TOGGLE-BOX
     SIZE 10.88 BY .83 NO-UNDO.

DEFINE VARIABLE tg-reporte-parcial AS LOGICAL INITIAL no 
     LABEL "Necess†rio Reporte" 
     VIEW-AS TOGGLE-BOX
     SIZE 16.13 BY .83 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY br-item-sem-custo FOR 
      tt-item-sem-custo SCROLLING.

DEFINE QUERY br-ped-item FOR 
      tt-ped-item SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE br-item-sem-custo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS br-item-sem-custo w-window _FREEFORM
  QUERY br-item-sem-custo DISPLAY
      tt-item-sem-custo.nome-abrev      COLUMN-LABEL "Cliente"          WIDTH 12
      tt-item-sem-custo.nr-pedcli       COLUMN-LABEL "Pedido"           WIDTH 12
      tt-item-sem-custo.nr-sequencia    COLUMN-LABEL "Seq."             WIDTH 8
      tt-item-sem-custo.it-codigo       COLUMN-LABEL "Item Pedido"      WIDTH 16
      tt-item-sem-custo.nr-ord-prod     COLUMN-LABEL "Ord.Prod."        WIDTH 10
      tt-item-sem-custo.cod-componente  COLUMN-LABEL "Componente"       WIDTH 16 FORMAT "x(16)"
      tt-item-sem-custo.desc-componente COLUMN-LABEL "Desc Componente"  WIDTH 16 FORMAT "x(60)"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 136 BY 16 FIT-LAST-COLUMN.

DEFINE BROWSE br-ped-item
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS br-ped-item w-window _FREEFORM
  QUERY br-ped-item NO-LOCK DISPLAY
      tt-ped-item.sel          COLUMN-LABEL "Sel"                          WIDTH 5 VIEW-AS TOGGLE-BOX
      tt-ped-item.cod-estabel  COLUMN-LABEL "Estab."                       
      tt-ped-item.nr-pedcli    COLUMN-LABEL "Pedido"                       WIDTH 10
      tt-ped-item.nr-sequencia COLUMN-LABEL "Seq.!Ped."                    WIDTH 4
      tt-ped-item.tp-pedido    COLUMN-LABEL "Tipo!Pedido"                  WIDTH 4
      tt-ped-item.tp-unidade   COLUMN-LABEL "Unidade"                      WIDTH 18
      tt-ped-item.id           COLUMN-LABEL "ID"                           WIDTH 4
      tt-ped-item.nome-abrev   COLUMN-LABEL "Cliente"                      WIDTH 15 FORMAT "x(30)"
      tt-ped-item.no-ab-reppri COLUMN-LABEL "Representante"                WIDTH 12 FORMAT "x(30)"
      tt-ped-item.nr-ord-prod  COLUMN-LABEL "OP Pedido"                    WIDTH 20 FORMAT "x(60)"
      tt-ped-item.it-codigo    COLUMN-LABEL "Item"                         WIDTH 16
      tt-ped-item.desc-item    COLUMN-LABEL "Descriá∆o"                    WIDTH 35 FORMAT "x(60)"
      tt-ped-item.qt-pedida    COLUMN-LABEL "Quantidade!Pedido"            WIDTH 10 format "->>>,>>>,>>>,>>9.9999" 
      tt-ped-item.qt-faturada  COLUMN-LABEL "Quantidade!Faturada"          WIDTH 10 format "->>>,>>>,>>>,>>9.9999"   
      tt-ped-item.qt-embarcada COLUMN-LABEL "Quantidade!Embarcada"         WIDTH 10 format "->>>,>>>,>>>,>>9.9999"                     
      tt-ped-item.qt-saldo-ped COLUMN-LABEL "Quant. Saldo!Pedido"          WIDTH 10 format "->>>,>>>,>>>,>>9.9999" 
      tt-ped-item.qt-separada  COLUMN-LABEL "Quantidade!Processada"        WIDTH 10 format "->>>,>>>,>>>,>>9.9999" 
      tt-ped-item.qt-reporte   COLUMN-LABEL "Quantidade!Reportada"         WIDTH 10 format "->>>,>>>,>>>,>>9.9999"        
      tt-ped-item.qt-embalagem COLUMN-LABEL "Quantidade!Embalagem"         WIDTH 10 format "->>>,>>>,>>>,>>9.9999"        
      tt-ped-item.qt-disp-fat  COLUMN-LABEL "Qt. Dispon°vel!Faturamento"   WIDTH 10 format "->>>,>>>,>>>,>>9.9999"                   
      tt-ped-item.vl-tot-it    COLUMN-LABEL "Valor!Pedido"                 WIDTH 13 format "->>>,>>>,>>>,>>9.9999" 
      tt-ped-item.vl-faturado  COLUMN-LABEL "Valor!Faturado"               WIDTH 13 format "->>>,>>>,>>>,>>9.99"
      tt-ped-item.vl-sald-ped  COLUMN-LABEL "Valor!Saldo Pedido"           WIDTH 13 format "->>>,>>>,>>>,>>9.99"
      tt-ped-item.vl-disp-fat  COLUMN-LABEL "Valor!Disp. Fatur."           WIDTH 13 format "->>>,>>>,>>>,>>9.99"
      tt-ped-item.dt-entrega   COLUMN-LABEL "Data Entrega"
          ENABLE
          tt-ped-item.sel
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS MULTIPLE SIZE 185.63 BY 22.43
         FONT 4 ROW-HEIGHT-CHARS .57.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME F-Main
     fi-dt-entrega-ini AT ROW 1.17 COL 140.87 WIDGET-ID 440
     fi-dt-entrega-fim AT ROW 1.17 COL 168 NO-LABEL WIDGET-ID 438
     fi-nome-abrev AT ROW 1.77 COL 12.88 COLON-ALIGNED WIDGET-ID 394
     fi-dt-emissao AT ROW 1.77 COL 46 COLON-ALIGNED WIDGET-ID 400
     fi-nr-pedcli-ini AT ROW 2.13 COL 144.12 WIDGET-ID 448
     fi-nr-pedcli-fim AT ROW 2.13 COL 168 NO-LABEL WIDGET-ID 446
     fi-nr-ped-cli AT ROW 2.77 COL 12.88 COLON-ALIGNED WIDGET-ID 396
     fi-nat-operacao AT ROW 2.77 COL 46 COLON-ALIGNED WIDGET-ID 402
     fi-no-ab-reppri-ini AT ROW 3.07 COL 144 WIDGET-ID 444
     fi-no-ab-reppri-fim AT ROW 3.07 COL 168 NO-LABEL WIDGET-ID 442
     fi-cod-estabel AT ROW 3.77 COL 12.88 COLON-ALIGNED WIDGET-ID 398
     fi-cod-canal-venda AT ROW 3.77 COL 46 COLON-ALIGNED WIDGET-ID 404
     fi-tp-pedido-ini AT ROW 4.03 COL 148.62 WIDGET-ID 414
     fi-tp-pedido-fim AT ROW 4.03 COL 167.88 NO-LABEL WIDGET-ID 450
     fi-unidade-ini AT ROW 5 COL 140 WIDGET-ID 476
     fi-unidade-fim AT ROW 5 COL 167.88 NO-LABEL WIDGET-ID 474
     bt-atualizar AT ROW 5 COL 183.63 WIDGET-ID 436
     tg-reporte-parcial AT ROW 6.03 COL 150 WIDGET-ID 468
     tg-dif-embal AT ROW 6.03 COL 167.88 WIDGET-ID 472
     br-ped-item AT ROW 7.43 COL 2.63 WIDGET-ID 200
     bt-marcar AT ROW 30.07 COL 1.63 WIDGET-ID 416
     bt-reporta AT ROW 30.07 COL 16.63 WIDGET-ID 418
     bt-item-sem-custo AT ROW 30.07 COL 31.63 WIDGET-ID 470
     bt-ok AT ROW 30.07 COL 176.63 WIDGET-ID 406
     RECT-24 AT ROW 1.3 COL 2.25 WIDGET-ID 392
     IMAGE-7 AT ROW 1.17 COL 161.88 WIDGET-ID 460
     IMAGE-8 AT ROW 1.17 COL 165 WIDGET-ID 462
     IMAGE-31 AT ROW 4.03 COL 161.75 WIDGET-ID 452
     IMAGE-32 AT ROW 4.03 COL 164.88 WIDGET-ID 454
     IMAGE-33 AT ROW 2.13 COL 161.88 WIDGET-ID 456
     IMAGE-34 AT ROW 2.13 COL 165 WIDGET-ID 458
     IMAGE-35 AT ROW 3.07 COL 161.88 WIDGET-ID 432
     IMAGE-36 AT ROW 3.07 COL 165 WIDGET-ID 434
     IMAGE-39 AT ROW 5 COL 161.75 WIDGET-ID 478
     IMAGE-40 AT ROW 5 COL 164.88 WIDGET-ID 480
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COLUMN 1 ROW 1
         SIZE 187.63 BY 30.23
         FONT 4 WIDGET-ID 100.

DEFINE FRAME f-item-sem-cust
     br-item-sem-custo AT ROW 1.27 COL 2 WIDGET-ID 500
     bt-confirma AT ROW 17.43 COL 2 WIDGET-ID 432
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COLUMN 3 ROW 7.5
         SIZE 140 BY 18.5
         TITLE "Itens sem Custo" WIDGET-ID 400.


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
         HEIGHT             = 28.27
         WIDTH              = 188.63
         MAX-HEIGHT         = 41.33
         MAX-WIDTH          = 274.25
         VIRTUAL-HEIGHT     = 41.33
         VIRTUAL-WIDTH      = 274.25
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
ASSIGN FRAME f-item-sem-cust:FRAME = FRAME F-Main:HANDLE.

/* SETTINGS FOR FRAME f-item-sem-cust
   NOT-VISIBLE                                                          */
/* BROWSE-TAB br-item-sem-custo 1 f-item-sem-cust */
ASSIGN 
       FRAME f-item-sem-cust:HIDDEN           = TRUE
       FRAME f-item-sem-cust:SENSITIVE        = FALSE.

/* SETTINGS FOR FRAME F-Main
   FRAME-NAME                                                           */
/* BROWSE-TAB br-ped-item tg-dif-embal F-Main */
ASSIGN 
       br-ped-item:POPUP-MENU IN FRAME F-Main             = MENU POPUP-MENU-br-ped-item:HANDLE.

/* SETTINGS FOR BUTTON bt-item-sem-custo IN FRAME F-Main
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON bt-reporta IN FRAME F-Main
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN fi-cod-canal-venda IN FRAME F-Main
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN fi-cod-estabel IN FRAME F-Main
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN fi-dt-emissao IN FRAME F-Main
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN fi-dt-entrega-fim IN FRAME F-Main
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN fi-dt-entrega-ini IN FRAME F-Main
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN fi-nat-operacao IN FRAME F-Main
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN fi-no-ab-reppri-fim IN FRAME F-Main
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN fi-no-ab-reppri-ini IN FRAME F-Main
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN fi-nome-abrev IN FRAME F-Main
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN fi-nr-ped-cli IN FRAME F-Main
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN fi-nr-pedcli-fim IN FRAME F-Main
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN fi-nr-pedcli-ini IN FRAME F-Main
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN fi-tp-pedido-fim IN FRAME F-Main
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN fi-tp-pedido-ini IN FRAME F-Main
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN fi-unidade-fim IN FRAME F-Main
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN fi-unidade-ini IN FRAME F-Main
   ALIGN-L                                                              */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(w-window)
THEN w-window:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE br-item-sem-custo
/* Query rebuild information for BROWSE br-item-sem-custo
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH tt-item-sem-custo WHERE
                                 tt-item-sem-custo.nome-abrev   = tt-ped-item.nome-abrev   AND
                                 tt-item-sem-custo.nr-pedcli    = tt-ped-item.nr-pedcli    AND
                                 tt-item-sem-custo.nr-sequencia = tt-ped-item.nr-sequencia.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE br-item-sem-custo */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE br-ped-item
/* Query rebuild information for BROWSE br-ped-item
     _START_FREEFORM
IF INPUT FRAME f-main tg-reporte-parcial THEN
    OPEN QUERY {&SELF-NAME} FOR EACH tt-ped-item WHERE
                                     tt-ped-item.tp-unidade >= INPUT FRAME f-main fi-unidade-ini AND
                                     tt-ped-item.tp-unidade <= INPUT FRAME f-main fi-unidade-fim AND
                                     ROUND(tt-ped-item.qt-separada,4) <> ROUND(tt-ped-item.qt-reporte,4) AND
                                     tt-ped-item.nr-ord-prod <> ""
                                  BY tt-ped-item.dt-entrega
                                  BY tt-ped-item.id-item-pai.
ELSE IF INPUT FRAME f-main tg-dif-embal THEN
    OPEN QUERY {&SELF-NAME} FOR EACH tt-ped-item WHERE
                                     tt-ped-item.tp-unidade >= INPUT FRAME f-main fi-unidade-ini AND
                                     tt-ped-item.tp-unidade <= INPUT FRAME f-main fi-unidade-fim AND
                                     ROUND(tt-ped-item.qt-reporte,4) <> ROUND(tt-ped-item.qt-embalagem,4) AND
                                     tt-ped-item.nr-ord-prod <> ""
                                  BY tt-ped-item.dt-entrega
                                  BY tt-ped-item.id-item-pai.
ELSE
    OPEN QUERY {&SELF-NAME} FOR EACH tt-ped-item WHERE
                                     tt-ped-item.tp-unidade >= INPUT FRAME f-main fi-unidade-ini AND
                                     tt-ped-item.tp-unidade <= INPUT FRAME f-main fi-unidade-fim
                                  BY tt-ped-item.dt-entrega
                                  BY tt-ped-item.id-item-pai.
     _END_FREEFORM
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _Where[1]         = "mgesp.es-rep-prod.estado = 1"
     _Query            is OPENED
*/  /* BROWSE br-ped-item */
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

    br-ped-item :WIDTH-PIXELS  IN FRAME f-main = CURRENT-WINDOW:WIDTH-PIXELS  - 50.
    br-ped-item :HEIGHT-PIXELS IN FRAME f-main = CURRENT-WINDOW:HEIGHT-PIXELS - 250.
    //br-embarque :WIDTH-PIXELS  IN FRAME f-main = CURRENT-WINDOW:WIDTH-PIXELS  - 30.
    //br-embarque :HEIGHT-PIXELS IN FRAME f-main = CURRENT-WINDOW:HEIGHT-PIXELS - 180.

    bt-marcar        :ROW IN FRAME f-main = CURRENT-WINDOW:HEIGHT - 0.50.
    bt-reporta       :ROW IN FRAME f-main = CURRENT-WINDOW:HEIGHT - 0.50.
    bt-item-sem-custo:ROW IN FRAME f-main = CURRENT-WINDOW:HEIGHT - 0.50.
    bt-ok            :ROW IN FRAME f-main = CURRENT-WINDOW:HEIGHT - 0.50. 
    bt-ok            :COLUMN IN FRAME f-main = CURRENT-WINDOW:WIDTH - 15.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME br-ped-item
&Scoped-define SELF-NAME br-ped-item
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL br-ped-item w-window
ON ENTRY OF br-ped-item IN FRAME F-Main
DO:
  
END.

On 'VALUE-CHANGED':U Of tt-ped-item.sel In Browse {&browse-name}
DO:

    FOR EACH tt-ped-item WHERE
             tt-ped-item.nome-abrev   = INPUT BROWSE {&browse-name} tt-ped-item.nome-abrev   AND
             tt-ped-item.nr-pedcli    = INPUT BROWSE {&browse-name} tt-ped-item.nr-pedcli    AND
             tt-ped-item.nr-sequencia = INPUT BROWSE {&browse-name} tt-ped-item.nr-sequencia EXCLUSIVE-LOCK:

        ASSIGN tt-ped-item.sel = INPUT BROWSE {&browse-name} tt-ped-item.sel.
            
    END.

    br-ped-item:REFRESH() IN FRAME f-main.
    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL br-ped-item w-window
ON MOUSE-SELECT-CLICK OF br-ped-item IN FRAME F-Main
DO:
    /*
    def var hBrowse    as handle no-undo.
    def var iRow         as int       no-undo.
    
    hBrowse = browse br-ped-item:handle.
    do iRow = 1 to hBrowse:num-selected-rows:
        hBrowse:fetch-selected-row(iRow).
        /* Executar sua l¬¢gica neste ponto */

        IF INPUT BROWSE br-ped-item tt-ped-item.sel THEN
            ASSIGN tt-ped-item.sel = NO.
        ELSE
            ASSIGN tt-ped-item.sel = YES.

    END.

    br-ped-item:REFRESH().
    */

    ASSIGN fi-nome-abrev     :SCREEN-VALUE IN FRAME f-main = tt-ped-item.nome-abrev     
           fi-nr-ped-cli     :SCREEN-VALUE IN FRAME f-main = tt-ped-item.nr-pedcli     
           fi-cod-estabel    :SCREEN-VALUE IN FRAME f-main = tt-ped-item.cod-estabel    
           fi-dt-emissao     :SCREEN-VALUE IN FRAME f-main = STRING(tt-ped-item.dt-emissao)
           fi-nat-operacao   :SCREEN-VALUE IN FRAME f-main = tt-ped-item.nat-operacao   
           fi-cod-canal-venda:SCREEN-VALUE IN FRAME f-main = STRING(tt-ped-item.cod-canal-venda).

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL br-ped-item w-window
ON ROW-DISPLAY OF br-ped-item IN FRAME F-Main
DO:

    IF tt-ped-item.qt-pedida = tt-ped-item.qt-separada THEN
        ASSIGN tt-ped-item.sel         :BGCOLOR  IN BROWSE br-ped-item = 2 
               tt-ped-item.cod-estabel :BGCOLOR  IN BROWSE br-ped-item = 2 
               tt-ped-item.nr-pedcli   :BGCOLOR  IN BROWSE br-ped-item = 2 
               tt-ped-item.nr-sequencia:BGCOLOR  IN BROWSE br-ped-item = 2 
               tt-ped-item.tp-pedido   :BGCOLOR  IN BROWSE br-ped-item = 2 
               tt-ped-item.tp-unidade  :BGCOLOR  IN BROWSE br-ped-item = 2 
               tt-ped-item.id          :BGCOLOR  IN BROWSE br-ped-item = 2 
               tt-ped-item.nome-abrev  :BGCOLOR  IN BROWSE br-ped-item = 2 
               tt-ped-item.no-ab-reppr :BGCOLOR  IN BROWSE br-ped-item = 2
               tt-ped-item.nr-ord-prod :BGCOLOR  IN BROWSE br-ped-item = 2 
               tt-ped-item.it-codigo   :BGCOLOR  IN BROWSE br-ped-item = 2 
               tt-ped-item.desc-item   :BGCOLOR  IN BROWSE br-ped-item = 2 
               tt-ped-item.qt-pedida   :BGCOLOR  IN BROWSE br-ped-item = 2 
               tt-ped-item.qt-separada :BGCOLOR  IN BROWSE br-ped-item = 2 
               tt-ped-item.vl-tot-it   :BGCOLOR  IN BROWSE br-ped-item = 2 
               tt-ped-item.dt-entrega  :BGCOLOR  IN BROWSE br-ped-item = 2
               tt-ped-item.vl-disp-fat :BGCOLOR  IN BROWSE br-ped-item = 2  
               tt-ped-item.vl-sald-ped :BGCOLOR  IN BROWSE br-ped-item = 2
               tt-ped-item.vl-faturado :BGCOLOR  IN BROWSE br-ped-item = 2
               tt-ped-item.qt-reporte  :BGCOLOR  IN BROWSE br-ped-item = 2
               tt-ped-item.qt-faturada :BGCOLOR  IN BROWSE br-ped-item = 2
               tt-ped-item.qt-embalagem :BGCOLOR  IN BROWSE br-ped-item = 2
               tt-ped-item.qt-embarcada:BGCOLOR  IN BROWSE br-ped-item = 2
               tt-ped-item.qt-saldo-ped:BGCOLOR  IN BROWSE br-ped-item = 2
               tt-ped-item.qt-disp-fat :BGCOLOR  IN BROWSE br-ped-item = 2
               
               tt-ped-item.sel         :FGCOLOR  IN BROWSE br-ped-item = 15 
               tt-ped-item.cod-estabel :FGCOLOR  IN BROWSE br-ped-item = 15 
               tt-ped-item.nr-pedcli   :FGCOLOR  IN BROWSE br-ped-item = 15 
               tt-ped-item.nr-sequencia:FGCOLOR  IN BROWSE br-ped-item = 15
               tt-ped-item.tp-pedido   :FGCOLOR  IN BROWSE br-ped-item = 15 
               tt-ped-item.tp-unidade  :FGCOLOR  IN BROWSE br-ped-item = 15
               tt-ped-item.id          :FGCOLOR  IN BROWSE br-ped-item = 15 
               tt-ped-item.nome-abrev  :FGCOLOR  IN BROWSE br-ped-item = 15 
               tt-ped-item.no-ab-reppr :FGCOLOR  IN BROWSE br-ped-item = 15
               tt-ped-item.nr-ord-prod :FGCOLOR  IN BROWSE br-ped-item = 15 
               tt-ped-item.it-codigo   :FGCOLOR  IN BROWSE br-ped-item = 15 
               tt-ped-item.desc-item   :FGCOLOR  IN BROWSE br-ped-item = 15 
               tt-ped-item.qt-pedida   :FGCOLOR  IN BROWSE br-ped-item = 15 
               tt-ped-item.qt-separada :FGCOLOR  IN BROWSE br-ped-item = 15 
               tt-ped-item.vl-tot-it   :FGCOLOR  IN BROWSE br-ped-item = 15 
               tt-ped-item.dt-entrega  :FGCOLOR  IN BROWSE br-ped-item = 15
               tt-ped-item.vl-disp-fat :FGCOLOR  IN BROWSE br-ped-item = 15  
               tt-ped-item.vl-sald-ped :FGCOLOR  IN BROWSE br-ped-item = 15
               tt-ped-item.vl-faturado :FGCOLOR  IN BROWSE br-ped-item = 15
               tt-ped-item.qt-embalagem :FGCOLOR  IN BROWSE br-ped-item = 15
               tt-ped-item.qt-embarcada:FGCOLOR  IN BROWSE br-ped-item = 15
               tt-ped-item.qt-reporte  :FGCOLOR  IN BROWSE br-ped-item = 15
               tt-ped-item.qt-faturada :FGCOLOR  IN BROWSE br-ped-item = 15
               tt-ped-item.qt-saldo-ped:FGCOLOR  IN BROWSE br-ped-item = 15
               tt-ped-item.qt-disp-fat :FGCOLOR  IN BROWSE br-ped-item = 15.
               
    ELSE IF tt-ped-item.qt-separada < tt-ped-item.qt-pedida AND 
            tt-ped-item.qt-separada > 0                     THEN
        ASSIGN tt-ped-item.sel         :BGCOLOR  IN BROWSE br-ped-item = 14 
               tt-ped-item.cod-estabel :BGCOLOR  IN BROWSE br-ped-item = 14 
               tt-ped-item.nr-pedcli   :BGCOLOR  IN BROWSE br-ped-item = 14 
               tt-ped-item.nr-sequencia:BGCOLOR  IN BROWSE br-ped-item = 14
               tt-ped-item.tp-pedido   :BGCOLOR  IN BROWSE br-ped-item = 14 
               tt-ped-item.tp-unidade  :BGCOLOR  IN BROWSE br-ped-item = 14
               tt-ped-item.id          :BGCOLOR  IN BROWSE br-ped-item = 14 
               tt-ped-item.nome-abrev  :BGCOLOR  IN BROWSE br-ped-item = 14 
               tt-ped-item.no-ab-reppr :BGCOLOR  IN BROWSE br-ped-item = 14
               tt-ped-item.nr-ord-prod :BGCOLOR  IN BROWSE br-ped-item = 14 
               tt-ped-item.it-codigo   :BGCOLOR  IN BROWSE br-ped-item = 14 
               tt-ped-item.desc-item   :BGCOLOR  IN BROWSE br-ped-item = 14 
               tt-ped-item.qt-pedida   :BGCOLOR  IN BROWSE br-ped-item = 14 
               tt-ped-item.qt-separada :BGCOLOR  IN BROWSE br-ped-item = 14 
               tt-ped-item.vl-tot-it   :BGCOLOR  IN BROWSE br-ped-item = 14 
               tt-ped-item.dt-entrega  :BGCOLOR  IN BROWSE br-ped-item = 14
               tt-ped-item.vl-disp-fat :BGCOLOR  IN BROWSE br-ped-item = 14  
               tt-ped-item.vl-sald-ped :BGCOLOR  IN BROWSE br-ped-item = 14
               tt-ped-item.vl-faturado :BGCOLOR  IN BROWSE br-ped-item = 14
               tt-ped-item.qt-reporte  :BGCOLOR  IN BROWSE br-ped-item = 14
               tt-ped-item.qt-faturada :BGCOLOR  IN BROWSE br-ped-item = 14
               tt-ped-item.qt-saldo-ped:BGCOLOR  IN BROWSE br-ped-item = 14
               tt-ped-item.qt-disp-fat :BGCOLOR  IN BROWSE br-ped-item = 14
               tt-ped-item.qt-embalagem :BGCOLOR  IN BROWSE br-ped-item = 14
               tt-ped-item.qt-embarcada :BGCOLOR  IN BROWSE br-ped-item = 14
               .

    IF INPUT FRAME f-main tg-reporte-parcial                                      AND 
       CAN-FIND (FIRST tt-item-sem-custo WHERE
                       tt-item-sem-custo.nome-abrev   = tt-ped-item.nome-abrev    AND
                       tt-item-sem-custo.nr-pedcli    = tt-ped-item.nr-pedcli     AND
                       tt-item-sem-custo.nr-sequencia = tt-ped-item.nr-sequencia) THEN
        ASSIGN tt-ped-item.sel         :BGCOLOR  IN BROWSE br-ped-item = 12 
               tt-ped-item.cod-estabel :BGCOLOR  IN BROWSE br-ped-item = 12 
               tt-ped-item.nr-pedcli   :BGCOLOR  IN BROWSE br-ped-item = 12 
               tt-ped-item.nr-sequencia:BGCOLOR  IN BROWSE br-ped-item = 12 
               tt-ped-item.tp-pedido   :BGCOLOR  IN BROWSE br-ped-item = 12 
               tt-ped-item.tp-unidade  :BGCOLOR  IN BROWSE br-ped-item = 12
               tt-ped-item.id          :BGCOLOR  IN BROWSE br-ped-item = 12 
               tt-ped-item.nome-abrev  :BGCOLOR  IN BROWSE br-ped-item = 12 
               tt-ped-item.no-ab-reppr :BGCOLOR  IN BROWSE br-ped-item = 12
               tt-ped-item.nr-ord-prod :BGCOLOR  IN BROWSE br-ped-item = 12 
               tt-ped-item.it-codigo   :BGCOLOR  IN BROWSE br-ped-item = 12 
               tt-ped-item.desc-item   :BGCOLOR  IN BROWSE br-ped-item = 12 
               tt-ped-item.qt-pedida   :BGCOLOR  IN BROWSE br-ped-item = 12 
               tt-ped-item.qt-separada :BGCOLOR  IN BROWSE br-ped-item = 12 
               tt-ped-item.vl-tot-it   :BGCOLOR  IN BROWSE br-ped-item = 12 
               tt-ped-item.dt-entrega  :BGCOLOR  IN BROWSE br-ped-item = 12
               tt-ped-item.vl-disp-fat :BGCOLOR  IN BROWSE br-ped-item = 12  
               tt-ped-item.vl-sald-ped :BGCOLOR  IN BROWSE br-ped-item = 12
               tt-ped-item.vl-faturado :BGCOLOR  IN BROWSE br-ped-item = 12
               tt-ped-item.qt-reporte  :BGCOLOR  IN BROWSE br-ped-item = 12
               tt-ped-item.qt-faturada :BGCOLOR  IN BROWSE br-ped-item = 12
               tt-ped-item.qt-saldo-ped:BGCOLOR  IN BROWSE br-ped-item = 12
               tt-ped-item.qt-disp-fat :BGCOLOR  IN BROWSE br-ped-item = 12
               tt-ped-item.qt-embalagem:BGCOLOR  IN BROWSE br-ped-item = 12
               tt-ped-item.qt-embarcada:BGCOLOR  IN BROWSE br-ped-item = 12

               
               tt-ped-item.sel         :FGCOLOR  IN BROWSE br-ped-item = 15 
               tt-ped-item.cod-estabel :FGCOLOR  IN BROWSE br-ped-item = 15 
               tt-ped-item.nr-pedcli   :FGCOLOR  IN BROWSE br-ped-item = 15 
               tt-ped-item.nr-sequencia:FGCOLOR  IN BROWSE br-ped-item = 15
               tt-ped-item.tp-pedido   :FGCOLOR  IN BROWSE br-ped-item = 15 
               tt-ped-item.tp-pedido   :FGCOLOR  IN BROWSE br-ped-item = 15
               tt-ped-item.tp-unidade  :FGCOLOR  IN BROWSE br-ped-item = 15
               tt-ped-item.id          :FGCOLOR  IN BROWSE br-ped-item = 15 
               tt-ped-item.nome-abrev  :FGCOLOR  IN BROWSE br-ped-item = 15 
               tt-ped-item.no-ab-reppr :FGCOLOR  IN BROWSE br-ped-item = 15
               tt-ped-item.nr-ord-prod :FGCOLOR  IN BROWSE br-ped-item = 15 
               tt-ped-item.it-codigo   :FGCOLOR  IN BROWSE br-ped-item = 15 
               tt-ped-item.desc-item   :FGCOLOR  IN BROWSE br-ped-item = 15 
               tt-ped-item.qt-pedida   :FGCOLOR  IN BROWSE br-ped-item = 15 
               tt-ped-item.qt-separada :FGCOLOR  IN BROWSE br-ped-item = 15 
               tt-ped-item.vl-tot-it   :FGCOLOR  IN BROWSE br-ped-item = 15 
               tt-ped-item.dt-entrega  :FGCOLOR  IN BROWSE br-ped-item = 15
               tt-ped-item.vl-disp-fat :FGCOLOR  IN BROWSE br-ped-item = 15  
               tt-ped-item.vl-sald-ped :FGCOLOR  IN BROWSE br-ped-item = 15
               tt-ped-item.vl-faturado :FGCOLOR  IN BROWSE br-ped-item = 15
               tt-ped-item.qt-reporte  :FGCOLOR  IN BROWSE br-ped-item = 15
               tt-ped-item.qt-faturada :FGCOLOR  IN BROWSE br-ped-item = 15
               tt-ped-item.qt-saldo-ped:FGCOLOR  IN BROWSE br-ped-item = 15
               tt-ped-item.qt-disp-fat :FGCOLOR  IN BROWSE br-ped-item = 15
               tt-ped-item.qt-embalagem:FGCOLOR  IN BROWSE br-ped-item = 15
               tt-ped-item.qt-embarcada:FGCOLOR  IN BROWSE br-ped-item = 15
               .

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-atualizar
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-atualizar w-window
ON CHOOSE OF bt-atualizar IN FRAME F-Main /* Atualizar */
DO:
    RUN pi-atualizar.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-item-sem-cust
&Scoped-define SELF-NAME bt-confirma
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-confirma w-window
ON CHOOSE OF bt-confirma IN FRAME f-item-sem-cust /* OK */
DO:

    FRAME f-item-sem-cust:VISIBLE   = NO. 
    FRAME f-item-sem-cust:SENSITIVE = NO. 
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME F-Main
&Scoped-define SELF-NAME bt-item-sem-custo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-item-sem-custo w-window
ON CHOOSE OF bt-item-sem-custo IN FRAME F-Main /* Itens sem Custo */
DO:

    {&open-query-br-item-sem-custo}

    FRAME f-item-sem-cust:VISIBLE   = YES. 
    FRAME f-item-sem-cust:SENSITIVE = YES. 
    APPLY "entry":U TO br-item-sem-custo IN FRAME f-item-sem-cust.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-marcar
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-marcar w-window
ON CHOOSE OF bt-marcar IN FRAME F-Main /* Marcar/Desmarcar */
DO:

    IF l-marcado THEN DO:

        FOR EACH tt-ped-item:

            ASSIGN tt-ped-item.sel = NO.

        END.

        ASSIGN l-marcado = NO.

    END.
    ELSE DO:

        FOR EACH tt-ped-item:

            ASSIGN tt-ped-item.sel = YES.

        END.

        ASSIGN l-marcado = YES.

    END.

    br-ped-item:REFRESH().
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-reporta
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-reporta w-window
ON CHOOSE OF bt-reporta IN FRAME F-Main /* Reporta OP Pedido */
DO:

    RUN pi-reportar.
    RUN pi-atualizar.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME fi-dt-entrega-ini
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fi-dt-entrega-ini w-window
ON LEAVE OF fi-dt-entrega-ini IN FRAME F-Main /* Data Entrega */
DO:
    
    /*IF DAY(INPUT FRAME f-main fi-dt-entrega-ini) = 01 THEN
        ASSIGN fi-dt-entrega-fim:SCREEN-VALUE IN FRAME f-main = STRING(fn-last-day-current-month(INPUT FRAME f-cad fi-dt-entrega-ini),'99/99/9999').*/

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME fi-no-ab-reppri-fim
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fi-no-ab-reppri-fim w-window
ON MOUSE-SELECT-DBLCLICK OF fi-no-ab-reppri-fim IN FRAME F-Main
DO:

    {include/zoomvar.i &prog-zoom=adzoom/z01ad229.w
                       &campo=fi-no-ab-reppri-ini
                       &campozoom=nome-abrev
                       &frame=F-Main}
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME fi-no-ab-reppri-ini
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fi-no-ab-reppri-ini w-window
ON LEAVE OF fi-no-ab-reppri-ini IN FRAME F-Main /* Repres */
DO:
    
    /*IF DAY(INPUT FRAME f-main fi-dt-entrega-ini) = 01 THEN
        ASSIGN fi-dt-entrega-fim:SCREEN-VALUE IN FRAME f-main = STRING(fn-last-day-current-month(INPUT FRAME f-cad fi-dt-entrega-ini),'99/99/9999').*/

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fi-no-ab-reppri-ini w-window
ON MOUSE-SELECT-DBLCLICK OF fi-no-ab-reppri-ini IN FRAME F-Main /* Repres */
DO:

    {include/zoomvar.i &prog-zoom=adzoom/z01ad229.w
                       &campo=fi-no-ab-reppri-ini
                       &campozoom=nome-abrev
                       &frame=F-Main}
  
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


&Scoped-define SELF-NAME fi-tp-pedido-ini
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fi-tp-pedido-ini w-window
ON LEAVE OF fi-tp-pedido-ini IN FRAME F-Main /* Tipo Pedido */
DO:
    
    /*IF DAY(INPUT FRAME f-main fi-dt-entrega-ini) = 01 THEN
        ASSIGN fi-dt-entrega-fim:SCREEN-VALUE IN FRAME f-main = STRING(fn-last-day-current-month(INPUT FRAME f-cad fi-dt-entrega-ini),'99/99/9999').*/

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME fi-unidade-fim
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fi-unidade-fim w-window
ON MOUSE-SELECT-DBLCLICK OF fi-unidade-fim IN FRAME F-Main
DO:

    {include/zoomvar.i &prog-zoom=cdp/escd5004-z01.w
                       &campo=fi-unidade-fim
                       &campozoom=unidade
                       &frame=F-Main}
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME fi-unidade-ini
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fi-unidade-ini w-window
ON LEAVE OF fi-unidade-ini IN FRAME F-Main /* Unidade */
DO:
    
    /*IF DAY(INPUT FRAME f-main fi-dt-entrega-ini) = 01 THEN
        ASSIGN fi-dt-entrega-fim:SCREEN-VALUE IN FRAME f-main = STRING(fn-last-day-current-month(INPUT FRAME f-cad fi-dt-entrega-ini),'99/99/9999').*/

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fi-unidade-ini w-window
ON LEFT-MOUSE-DBLCLICK OF fi-unidade-ini IN FRAME F-Main /* Unidade */
DO:

    {include/zoomvar.i &prog-zoom=cdp/escd5004-z01.w
                       &campo=fi-unidade-ini
                       &campozoom=unidade
                       &frame=F-Main}
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Desmarcar_Pedido
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Desmarcar_Pedido w-window
ON CHOOSE OF MENU-ITEM m_Desmarcar_Pedido /* Desmarcar Pedido */
DO:

    DEF BUFFER b-tt-ped-item FOR tt-ped-item.

    FOR EACH b-tt-ped-item WHERE
             b-tt-ped-item.nome-abrev = tt-ped-item.nome-abrev AND
             b-tt-ped-item.nr-pedcli  = tt-ped-item.nr-pedcli  EXCLUSIVE-LOCK:

        ASSIGN b-tt-ped-item.sel = NO.

    END.

    br-ped-item:REFRESH() IN FRAME f-main.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Marcar_Pedido
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Marcar_Pedido w-window
ON CHOOSE OF MENU-ITEM m_Marcar_Pedido /* Marcar Pedido */
DO:

    DEF BUFFER b-tt-ped-item FOR tt-ped-item.

    FOR EACH b-tt-ped-item WHERE
             b-tt-ped-item.nome-abrev = tt-ped-item.nome-abrev AND
             b-tt-ped-item.nr-pedcli  = tt-ped-item.nr-pedcli  EXCLUSIVE-LOCK:

        ASSIGN b-tt-ped-item.sel = YES.

    END.

    br-ped-item:REFRESH() IN FRAME f-main.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME tg-dif-embal
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL tg-dif-embal w-window
ON VALUE-CHANGED OF tg-dif-embal IN FRAME F-Main /* Dif.Qt.Embal */
DO:

        RUN pi-atualizar.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME tg-reporte-parcial
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL tg-reporte-parcial w-window
ON VALUE-CHANGED OF tg-reporte-parcial IN FRAME F-Main /* Necess†rio Reporte */
DO:

    IF INPUT FRAME f-main tg-reporte-parcial THEN
        ASSIGN br-ped-item:GET-BROWSE-COLUMN(1 ):VISIBLE = TRUE   //sel          
               br-ped-item:GET-BROWSE-COLUMN(2 ):VISIBLE = TRUE   //cod-estabel  
               br-ped-item:GET-BROWSE-COLUMN(3 ):VISIBLE = TRUE   //nr-pedcli    
               br-ped-item:GET-BROWSE-COLUMN(4 ):VISIBLE = TRUE   //nr-sequencia 
               br-ped-item:GET-BROWSE-COLUMN(5 ):VISIBLE = TRUE   //tp-pedido    
               br-ped-item:GET-BROWSE-COLUMN(6 ):VISIBLE = TRUE   //tp-unidade   
               br-ped-item:GET-BROWSE-COLUMN(7 ):VISIBLE = TRUE   //id           
               br-ped-item:GET-BROWSE-COLUMN(8 ):VISIBLE = TRUE   //nome-abrev   
               br-ped-item:GET-BROWSE-COLUMN(9 ):VISIBLE = TRUE   //no-ab-reppri 
               br-ped-item:GET-BROWSE-COLUMN(10):VISIBLE = TRUE   //nr-ord-prod  
               br-ped-item:GET-BROWSE-COLUMN(11):VISIBLE = TRUE   //it-codigo    
               br-ped-item:GET-BROWSE-COLUMN(12):VISIBLE = TRUE   //desc-item    
               br-ped-item:GET-BROWSE-COLUMN(13):VISIBLE = TRUE   //qt-pedida    
               br-ped-item:GET-BROWSE-COLUMN(14):VISIBLE = FALSE  //qt-faturada  
               br-ped-item:GET-BROWSE-COLUMN(15):VISIBLE = FALSE  //qt-embarcada 
               br-ped-item:GET-BROWSE-COLUMN(16):VISIBLE = FALSE  //qt-saldo-ped 
               br-ped-item:GET-BROWSE-COLUMN(17):VISIBLE = TRUE   //qt-separada  
               br-ped-item:GET-BROWSE-COLUMN(18):VISIBLE = TRUE   //qt-reporte   
               br-ped-item:GET-BROWSE-COLUMN(19):VISIBLE = FALSE  //qt-embalagem 
               br-ped-item:GET-BROWSE-COLUMN(20):VISIBLE = FALSE  //qt-disp-fat  
               br-ped-item:GET-BROWSE-COLUMN(21):VISIBLE = FALSE  //vl-tot-it    
               br-ped-item:GET-BROWSE-COLUMN(22):VISIBLE = FALSE  //vl-faturado  
               br-ped-item:GET-BROWSE-COLUMN(23):VISIBLE = FALSE  //vl-sald-ped  
               br-ped-item:GET-BROWSE-COLUMN(24):VISIBLE = FALSE  //vl-disp-fat  
               br-ped-item:GET-BROWSE-COLUMN(25):VISIBLE = TRUE   //dt-entrega   
               bt-reporta  :SENSITIVE IN FRAME f-main      = TRUE    
               bt-item-sem-custo:SENSITIVE IN FRAME f-main = TRUE.
    ELSE
        ASSIGN br-ped-item:GET-BROWSE-COLUMN(1 ):VISIBLE = TRUE   //sel             
               br-ped-item:GET-BROWSE-COLUMN(2 ):VISIBLE = TRUE   //cod-estabel     
               br-ped-item:GET-BROWSE-COLUMN(3 ):VISIBLE = TRUE   //nr-pedcli       
               br-ped-item:GET-BROWSE-COLUMN(4 ):VISIBLE = TRUE   //nr-sequencia    
               br-ped-item:GET-BROWSE-COLUMN(5 ):VISIBLE = TRUE   //tp-pedido       
               br-ped-item:GET-BROWSE-COLUMN(6 ):VISIBLE = TRUE   //tp-unidade      
               br-ped-item:GET-BROWSE-COLUMN(7 ):VISIBLE = TRUE   //id              
               br-ped-item:GET-BROWSE-COLUMN(8 ):VISIBLE = TRUE   //nome-abrev      
               br-ped-item:GET-BROWSE-COLUMN(9 ):VISIBLE = TRUE   //no-ab-reppri    
               br-ped-item:GET-BROWSE-COLUMN(10):VISIBLE = TRUE   //nr-ord-prod     
               br-ped-item:GET-BROWSE-COLUMN(11):VISIBLE = TRUE   //it-codigo       
               br-ped-item:GET-BROWSE-COLUMN(12):VISIBLE = TRUE   //desc-item       
               br-ped-item:GET-BROWSE-COLUMN(13):VISIBLE = TRUE   //qt-pedida       
               br-ped-item:GET-BROWSE-COLUMN(14):VISIBLE = TRUE   //qt-faturada  
               br-ped-item:GET-BROWSE-COLUMN(15):VISIBLE = TRUE   //qt-embarcada 
               br-ped-item:GET-BROWSE-COLUMN(16):VISIBLE = TRUE   //qt-saldo-ped    
               br-ped-item:GET-BROWSE-COLUMN(17):VISIBLE = TRUE   //qt-separada     
               br-ped-item:GET-BROWSE-COLUMN(18):VISIBLE = TRUE   //qt-reporte   
               br-ped-item:GET-BROWSE-COLUMN(19):VISIBLE = TRUE   //qt-embalagem    
               br-ped-item:GET-BROWSE-COLUMN(20):VISIBLE = TRUE   //qt-disp-fat     
               br-ped-item:GET-BROWSE-COLUMN(21):VISIBLE = TRUE   //vl-tot-it       
               br-ped-item:GET-BROWSE-COLUMN(22):VISIBLE = TRUE   //vl-faturado     
               br-ped-item:GET-BROWSE-COLUMN(23):VISIBLE = TRUE   //vl-sald-ped      
               br-ped-item:GET-BROWSE-COLUMN(24):VISIBLE = TRUE   //vl-disp-fat      
               br-ped-item:GET-BROWSE-COLUMN(25):VISIBLE = TRUE   //dt-entrega       
               bt-reporta       :SENSITIVE IN FRAME f-main = FALSE
               bt-item-sem-custo:SENSITIVE IN FRAME f-main = TRUE.

    RUN pi-atualizar.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME br-item-sem-custo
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
  DISPLAY fi-dt-entrega-ini fi-dt-entrega-fim fi-nome-abrev fi-dt-emissao 
          fi-nr-pedcli-ini fi-nr-pedcli-fim fi-nr-ped-cli fi-nat-operacao 
          fi-no-ab-reppri-ini fi-no-ab-reppri-fim fi-cod-estabel 
          fi-cod-canal-venda fi-tp-pedido-ini fi-tp-pedido-fim fi-unidade-ini 
          fi-unidade-fim tg-reporte-parcial tg-dif-embal 
      WITH FRAME F-Main IN WINDOW w-window.
  ENABLE RECT-24 IMAGE-7 IMAGE-8 IMAGE-31 IMAGE-32 IMAGE-33 IMAGE-34 IMAGE-35 
         IMAGE-36 IMAGE-39 IMAGE-40 fi-dt-entrega-ini fi-dt-entrega-fim 
         fi-nr-pedcli-ini fi-nr-pedcli-fim fi-no-ab-reppri-ini 
         fi-no-ab-reppri-fim fi-tp-pedido-ini fi-tp-pedido-fim fi-unidade-ini 
         fi-unidade-fim bt-atualizar tg-reporte-parcial tg-dif-embal 
         br-ped-item bt-marcar bt-ok 
      WITH FRAME F-Main IN WINDOW w-window.
  {&OPEN-BROWSERS-IN-QUERY-F-Main}
  ENABLE br-item-sem-custo bt-confirma 
      WITH FRAME f-item-sem-cust IN WINDOW w-window.
  {&OPEN-BROWSERS-IN-QUERY-f-item-sem-cust}
  FRAME f-item-sem-cust:SENSITIVE = NO.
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

  {utp/ut9000.i "esft4003" "2.00.00.000"}

  /* Dispatch standard ADM method.                             */
  RUN dispatch IN THIS-PROCEDURE ( INPUT 'initialize':U ) .

  fi-no-ab-reppri-ini:load-mouse-pointer("image/lupa.cur":u) IN FRAME f-main.
  fi-no-ab-reppri-fim:load-mouse-pointer("image/lupa.cur":u) IN FRAME f-main.
  fi-unidade-ini     :load-mouse-pointer("image/lupa.cur":u) IN FRAME f-main.
  fi-unidade-fim     :load-mouse-pointer("image/lupa.cur":u) IN FRAME f-main.

  FRAME f-item-sem-cust:BGCOLOR = FRAME f-main:BGCOLOR.
  FRAME f-item-sem-cust:FONT    = FRAME f-main:FONT.

  ASSIGN {&WINDOW-NAME}:MAX-HEIGHT   = ?
         {&WINDOW-NAME}:MAX-WIDTH    = ?
         {&WINDOW-NAME}:WINDOW-STATE = WINDOW-MAXIMIZED.  

  APPLY "WINDOW-RESIZED":U TO w-window.

  /* Code placed here will execute AFTER standard behavior.    */
  run pi-after-initialize.

  RUN pi-inicializar.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-alocar-reporte w-window 
PROCEDURE pi-alocar-reporte :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
/*definicao de variaveis*/
DEFINE VARIABLE h-aloc      AS HANDLE   NO-UNDO.

DEF VAR de-saldo-disponivel as decimal no-undo.

/* ***** Desalocaªío para pedidos calsse maior que 1 ***** */
EMPTY TEMP-TABLE tt-api-param.
EMPTY TEMP-TABLE tt-aloc-ped-venda.
EMPTY TEMP-TABLE tt-aloc-ped-ent.
EMPTY TEMP-TABLE tt-erro.

RUN pdp/pdapi002.p PERSISTENT SET h-aloc.  

FOR FIRST ord-prod WHERE
          ord-prod.nr-ord-prod = tt-rep-prod.nr-ord-prod NO-LOCK,
    FIRST ped-item WHERE
          ped-item.nome-abrev   = ord-prod.nome-abrev   AND
          ped-item.nr-pedcli    = ord-prod.nr-pedido    AND
          ped-item.nr-sequencia = ord-prod.nr-sequencia AND
          ped-item.it-codigo    = ord-prod.it-codigo    EXCLUSIVE-LOCK,
    EACH ped-ent OF ped-item EXCLUSIVE-LOCK,
    FIRST emitente where 
          emitente.nome-abrev = ped-ent.nome-abrev NO-LOCK:

    CREATE tt-api-param.
    ASSIGN tt-api-param.alocacao-pedidos = IF tt-rep-prod.qt-reporte > 0 THEN 2 ELSE 3 /* 1-Mantem 2-Aloca 3-Desaloca */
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
           tt-aloc-ped-ent.qt-a-alocar  = tt-rep-prod.qt-reporte.
           
           
    IF CAN-FIND (FIRST tt-aloc-ped-ent) THEN
        RUN pi-alocacao IN h-aloc (INPUT 1,
                                   INPUT TABLE tt-api-param,
                                   INPUT TABLE tt-aloc-ped-venda,
                                   INPUT TABLE tt-aloc-ped-ent,
                                   OUTPUT TABLE tt-erro).

    DELETE PROCEDURE h-aloc.

    IF CAN-FIND (FIRST tt-erro) THEN DO:

        FOR EACH tt-erro:

            RUN utp/ut-msgs.p (INPUT 'show',
                               INPUT 17006,
                               INPUT 'Erro Alocaá∆o Pedido: ' + tt-ped-item.nome-abrev + '-' + tt-ped-item.nr-pedcli + '~~' + string(tt-erro.cd-erro) + " - " + tt-erro.mensagem).

        END.

        RETURN 'NOK':U.

    END.

END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-alocar-reporte-old w-window 
PROCEDURE pi-alocar-reporte-old :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
def var de-saldo                    AS DEC NO-UNDO.
def var de-quant-aux                AS DEC NO-UNDO.
def var de-qt-a-alocar              AS DEC NO-UNDO.
DEF VAR de-saldo-disponivel         AS DEC NO-UNDO.

FOR FIRST ord-prod WHERE
          ord-prod.nr-ord-prod = tt-rep-prod.nr-ord-prod NO-LOCK,
    FIRST ped-item WHERE
          ped-item.nome-abrev   = ord-prod.nome-abrev   AND
          ped-item.nr-pedcli    = ord-prod.nr-pedido    AND
          ped-item.nr-sequencia = ord-prod.nr-sequencia AND
          ped-item.it-codigo    = ord-prod.it-codigo    EXCLUSIVE-LOCK,
    FIRST ped-venda OF ped-item NO-LOCK,
    EACH ped-ent OF ped-item EXCLUSIVE-LOCK,
    FIRST emitente where 
          emitente.nome-abrev = ped-ent.nome-abrev NO-LOCK:

    ASSIGN de-saldo-disponivel = 0.

    FOR EACH saldo-estoq no-lock where 
             saldo-estoq.it-codigo   = ped-item.it-codigo 
         and saldo-estoq.cod-estabel = ped-venda.cod-estabel :

        ASSIGN  de-saldo-disponivel = de-saldo-disponivel + (saldo-estoq.qtidade-atu - saldo-estoq.qt-aloc-ped).

    END.

    de-qt-a-alocar = tt-rep-prod.qt-reporte.

    if  de-qt-a-alocar > (ped-ent.qt-pedida -  ped-ent.qt-alocada - ped-ent.qt-log-aloca) THEN
         assign de-quant-aux   = de-qt-a-alocar
                de-qt-a-alocar = ped-ent.qt-pedida - ped-ent.qt-alocada - ped-ent.qt-log-aloca.

    if de-qt-a-alocar <= 0 then do: /* Se estò alocando a menor */

        RUN esp/ut-msgs.p (INPUT 1,                             
                           INPUT 0,                                  
                           INPUT "Item do Pedido j† Alocado").

        RETURN 'NOK':U.

     end.
     else do: /* Se estò alocando a maior */

         IF ped-ent.qt-pedida < (de-quant-aux + ped-ent.qt-log-aloca + ped-ent.qt-alocada) THEN DO:

             /* Se o que estò sendo alocado ˝ menor que o percentual a maior permitido no cliente */
             IF de-quant-aux < ((ped-ent.qt-pedida * emitente.perc-fat-ped) / 100) THEN
                 ASSIGN de-qt-a-alocar = de-quant-aux.

             ELSE DO:

                 IF  de-quant-aux > (ped-ent.qt-log-aloca + ped-ent.qt-alocada) + de-quant-aux then
                     ASSIGN de-qt-a-alocar = ((ped-ent.qt-pedida * emitente.perc-fat-ped) / 100).
                 else
                     ASSIGN de-qt-a-alocar = de-quant-aux.

             END.

         END.

     END.

     IF de-saldo-disponivel < de-qt-a-alocar THEN DO:

         RUN esp/ut-msgs.p (INPUT 1,                             
                            INPUT 0,                                  
                            INPUT "N∆o possui Saldo Estoque suficiente para Alocar Item do Pedido").

         RETURN 'NOK':U.

     END.

    FOR EACH saldo-estoq no-lock where 
             saldo-estoq.it-codigo   = ped-item.it-codigo 
         AND saldo-estoq.cod-estabel = ped-venda.cod-estabel :

        ASSIGN de-saldo = (saldo-estoq.qtidade-atu -
                          (saldo-estoq.qt-alocada  +
                           saldo-estoq.qt-aloc-ped  +
                           saldo-estoq.qt-aloc-prod)).

        FIND ped-saldo WHERE
             ped-saldo.cod-depos   = saldo-estoq.cod-depos   AND
             ped-saldo.cod-estabel = saldo-estoq.cod-estabel AND
             ped-saldo.cod-localiz = saldo-estoq.cod-localiz AND
             ped-saldo.lote        = saldo-estoq.lote        AND
             ped-saldo.nome-abrev  = ped-ent.nome-abrev      AND
             ped-saldo.nr-pedcli   = ped-ent.nr-pedcli       AND
             ped-saldo.nr-seq-item = ped-ent.nr-sequencia    AND
             ped-saldo.it-codigo   = ped-ent.it-codigo       AND
             ped-saldo.cod-refer   = ped-ent.cod-refer       AND
             ped-saldo.nr-entrega  = ped-ent.nr-entrega EXCLUSIVE-LOCK NO-ERROR.

        if  not available(ped-saldo) then do:
            create ped-saldo.
            assign ped-saldo.cod-depos   = saldo-estoq.cod-depos
                   ped-saldo.cod-estabel = saldo-estoq.cod-estabel
                   ped-saldo.cod-localiz = saldo-estoq.cod-localiz
                   ped-saldo.lote        = saldo-estoq.lote
                   ped-saldo.nome-abrev  = ped-ent.nome-abrev
                   ped-saldo.nr-pedcli   = ped-ent.nr-pedcli
                   ped-saldo.nr-seq-item = ped-ent.nr-sequencia
                   ped-saldo.it-codigo   = ped-ent.it-codigo
                   ped-saldo.cod-refer   = ped-ent.cod-refer
                   ped-saldo.nr-entrega  = ped-ent.nr-entrega.
        END.

        IF de-saldo >= de-qt-a-alocar THEN DO:

            FIND CURRENT saldo-estoq EXCLUSIVE-LOCK NO-ERROR.

            ASSIGN ped-ent.cod-sit-ent     = 1
                   saldo-estoq.qt-aloc-ped = saldo-estoq.qt-aloc-ped + de-qt-a-alocar
                   ped-saldo.qt-aloc-ped   = ped-saldo.qt-aloc-ped   + de-qt-a-alocar
                   ped-item.qt-log-aloca   = ped-item.qt-log-aloca   + de-qt-a-alocar 
                   ped-ent.qt-log-aloca    = ped-ent.qt-log-aloca    + de-qt-a-alocar 
                   de-qt-a-alocar          = de-qt-a-alocar          - de-qt-a-alocar.

            FIND CURRENT saldo-estoq NO-LOCK NO-ERROR.

        END.
        ELSE DO:

            FIND CURRENT saldo-estoq EXCLUSIVE-LOCK NO-ERROR.

            ASSIGN ped-ent.cod-sit-ent     = 1
                   saldo-estoq.qt-aloc-ped = saldo-estoq.qt-aloc-ped + de-saldo
                   ped-saldo.qt-aloc-ped   = ped-saldo.qt-aloc-ped   + de-saldo
                   ped-item.qt-log-aloca   = ped-item.qt-log-aloca   + de-saldo
                   ped-ent.qt-log-aloca    = ped-ent.qt-log-aloca    + de-saldo
                   de-qt-a-alocar          = de-qt-a-alocar          - de-saldo.

            FIND CURRENT saldo-estoq NO-LOCK NO-ERROR.

        END.

        RELEASE ped-saldo.

        IF de-qt-a-alocar = 0 THEN DO:
            LEAVE.
        END.

    END.

    RUN piMudaSitAlocacao(ped-item.nome-abrev, 
                          ped-item.nr-pedcli).
                          
    CREATE es-ped-item-separ.
    BUFFER-COPY tt-ped-item TO es-ped-item-separ.
    ASSIGN es-ped-item-separ.qt-separada  = tt-rep-prod.qt-reporte.

END.

RELEASE ped-ent.
RELEASE saldo-estoq.
RELEASE ped-item.
RELEASE ped-saldo.
RELEASE ped-venda.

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

EMPTY TEMP-TABLE tt-ped-item.
EMPTY TEMP-TABLE tt-ord-prod.
EMPTY TEMP-TABLE tt-item-sem-custo.

FOR LAST b-ped-item-fat USE-INDEX ch-id NO-LOCK:
END.
IF AVAIL b-ped-item-fat THEN
    ASSIGN i-id = b-ped-item-fat.id.
ELSE
    ASSIGN i-id = 0.

FOR EACH ped-item WHERE
         ped-item.cod-sit-item <= 2                                    AND
         ped-item.nr-pedcli    >= INPUT FRAME f-main fi-nr-pedcli-ini  AND
         ped-item.nr-pedcli    <= INPUT FRAME f-main fi-nr-pedcli-fim  AND
         ped-item.dt-entrega   >= INPUT FRAME f-main fi-dt-entrega-ini AND
         ped-item.dt-entrega   <= INPUT FRAME f-main fi-dt-entrega-fim NO-LOCK,
    FIRST ITEM WHERE 
          ITEM.it-codigo = ped-item.it-codigo NO-LOCK,
    FIRST es-ped-item-fat OF ped-item NO-LOCK,
    FIRST ped-venda OF ped-item WHERE 
          ped-venda.tp-pedido    >= INPUT FRAME f-main fi-tp-pedido-ini    AND
          ped-venda.tp-pedido    <= INPUT FRAME f-main fi-tp-pedido-fim    AND 
          ped-venda.no-ab-reppri >= INPUT FRAME f-main fi-no-ab-reppri-ini AND
          ped-venda.no-ab-reppri <= INPUT FRAME f-main fi-no-ab-reppri-fim NO-LOCK
    BREAK BY ped-item.dt-entrega ON ERROR UNDO, NEXT:

    ASSIGN d-proporcao       = 0
           d-qtd-total-op    = 0
           d-qtd-total-embal = 0.

    RUN pi-acompanhar IN h-acomp (INPUT "Pedido: " + ped-item.nr-pedcli + " - " + ped-item.it-codigo).

    FIND FIRST tt-ped-item WHERE 
               tt-ped-item.nome-abrev   = ped-item.nome-abrev AND
               tt-ped-item.nr-pedcli    = ped-item.nr-pedcli  AND
               tt-ped-item.nr-sequencia = ped-item.nr-sequencia NO-ERROR.
               
    IF NOT AVAIL tt-ped-item THEN DO:
        CREATE tt-ped-item NO-ERROR.
    END.
    
    BUFFER-COPY ped-item TO tt-ped-item NO-ERROR.

    ASSIGN tt-ped-item.id              = es-ped-item-fat.id
           tt-ped-item.liberado        = es-ped-item-fat.liberado
           tt-ped-item.separado        = es-ped-item-fat.separado
           tt-ped-item.desc-item       = ITEM.desc-item
           tt-ped-item.cod-estabel     = ped-venda.cod-estabel
           tt-ped-item.no-ab-reppri    = ped-venda.no-ab-reppri
           tt-ped-item.dt-emissao      = ped-venda.dt-emissao
           tt-ped-item.cod-canal-venda = ped-venda.cod-canal-venda
           tt-ped-item.tp-pedido       = ped-venda.tp-pedido
           tt-ped-item.qt-faturada     = ped-item.qt-atendida - ped-item.qt-devolvida.

    FIND FIRST es-segmento WHERE
               es-segmento.nr-segmento = INT(ped-venda.tp-pedido) NO-LOCK NO-ERROR.
    IF AVAIL es-segmento THEN
        ASSIGN tt-ped-item.tp-unidade = es-segmento.unidade
               tt-ped-item.tp-grupo   = es-segmento.grupo.
            
    FOR EACH es-ped-item-separ WHERE 
             es-ped-item-separ.nome-abrev   = ped-item.nome-abrev   AND
             es-ped-item-separ.nr-pedcli    = ped-item.nr-pedcli    AND
             es-ped-item-separ.nr-sequencia = ped-item.nr-sequencia NO-LOCK:
             
        ASSIGN tt-ped-item.qt-embalagem = tt-ped-item.qt-embalagem + es-ped-item-separ.qt-separada.
        
        FOR FIRST es-ped-item-embal WHERE
                  es-ped-item-embal.nome-abrev   = es-ped-item-separ.nome-abrev   AND
                  es-ped-item-embal.nr-pedcli    = es-ped-item-separ.nr-pedcli    AND
                  es-ped-item-embal.nr-embalagem = es-ped-item-separ.nr-embalagem AND
                  es-ped-item-embal.situacao     = 3                              NO-LOCK:

            ASSIGN tt-ped-item.qt-embarcada = tt-ped-item.qt-embarcada + es-ped-item-separ.qt-separada.                  
        END.
    END.
    
    RUN pi-calcula-qtde-reporte.

    IF NOT INPUT FRAME f-main tg-reporte-parcial THEN DO:
        FOR EACH ord-prod WHERE
                 ord-prod.nome-abrev   = ped-item.nome-abrev   AND
                 ord-prod.nr-pedido    = ped-item.nr-pedcli    AND
                 ord-prod.nr-sequencia = ped-item.nr-sequencia  NO-LOCK:
                     
            FIND FIRST es-integracao-param-atrib WHERE es-integracao-param-atrib.id = 26 AND 
                                                       es-integracao-param-atrib.chave-atributo = "linha_valida" NO-LOCK.
                                                       
            IF NOT CAN-DO (es-integracao-param-atrib.valor, STRING(ord-prod.nr-linha))  THEN NEXT.
            
            ASSIGN tt-ped-item.nr-ord-prod = IF tt-ped-item.nr-ord-prod = "" THEN STRING(ord-prod.nr-ord-prod) ELSE tt-ped-item.nr-ord-prod + "," + STRING(ord-prod.nr-ord-prod).

            IF ord-prod.it-codigo = ped-item.it-codigo THEN DO:
                FIND FIRST tt-infor-item WHERE
                           tt-infor-item.nr-ord-prod = ord-prod.nr-ord-prod NO-LOCK NO-ERROR.
                IF AVAIL tt-infor-item THEN
                    ASSIGN tt-ped-item.qt-separada = tt-infor-item.qtd-atendida
                           tt-ped-item.qt-reporte  = ord-prod.qt-produzida.
            END.
        
            CREATE tt-ord-prod NO-ERROR.
            BUFFER-COPY ord-prod TO tt-ord-prod NO-ERROR.
        END.
    END.
    ELSE DO:
        
        DEF VAR c-ultima-op AS CHAR NO-UNDO.
        c-ultima-op = "".

        FOR EACH ord-prod WHERE
                 ord-prod.nome-abrev   = ped-item.nome-abrev   AND
                 ord-prod.nr-pedido    = ped-item.nr-pedcli    AND
                 ord-prod.nr-sequencia = ped-item.nr-sequencia NO-LOCK,
            FIRST b-item WHERE
                  b-item.it-codigo = ord-prod.it-codigo NO-LOCK
            BREAK BY ord-prod.nr-ord-prod:
            
            FIND FIRST es-integracao-param-atrib WHERE es-integracao-param-atrib.id = 26 AND 
                                                       es-integracao-param-atrib.chave-atributo = "linha_valida" NO-LOCK.
                                                       
            IF NOT CAN-DO (es-integracao-param-atrib.valor, STRING(ord-prod.nr-linha)) THEN NEXT.
            
            IF c-ultima-op = STRING(ord-prod.nr-ord-prod) THEN NEXT.
            c-ultima-op = STRING(ord-prod.nr-ord-prod).
            
            IF tt-ped-item.nr-ord-prod = "" THEN DO:
                ASSIGN tt-ped-item.nr-ord-prod  = STRING(ord-prod.nr-ord-prod)
                       tt-ped-item.it-codigo    = ord-prod.it-codigo
                       tt-ped-item.desc-item    = b-item.desc-item
                       tt-ped-item.qt-reporte   = ord-prod.qt-produzida
                       tt-ped-item.qt-pedida    = ord-prod.qt-ordem.

                IF ord-prod.it-codigo = ped-item.it-codigo THEN
                    ASSIGN tt-ped-item.id-item-pai = 0
                           tt-ped-item.desc-item   = "*" + tt-ped-item.desc-item.
                ELSE  
                    ASSIGN tt-ped-item.id-item-pai = 1.

                FIND FIRST tt-infor-item WHERE
                           tt-infor-item.nr-ord-prod = ord-prod.nr-ord-prod NO-LOCK NO-ERROR.
                IF AVAIL tt-infor-item THEN
                    ASSIGN tt-ped-item.qt-separada = tt-infor-item.qtd-atendida.
            END.
            ELSE DO:
                FIND FIRST b-tt-ped-item WHERE 
                           b-tt-ped-item.nome-abrev   = ped-item.nome-abrev AND
                           b-tt-ped-item.nr-pedcli    = ped-item.nr-pedcli  AND
                           b-tt-ped-item.nr-sequencia = ped-item.nr-sequencia AND
                           b-tt-ped-item.nr-ord-prod  = STRING(ord-prod.nr-ord-prod) NO-ERROR.
                           
                IF NOT AVAIL b-tt-ped-item THEN DO:
                    CREATE b-tt-ped-item NO-ERROR.
                    ASSIGN b-tt-ped-item.nr-ord-prod = STRING(ord-prod.nr-ord-prod).
                    BUFFER-COPY tt-ped-item EXCEPT nr-ord-prod TO b-tt-ped-item NO-ERROR.
                    
                    ASSIGN b-tt-ped-item.it-codigo   = ord-prod.it-codigo
                           b-tt-ped-item.desc-item   = b-item.desc-item
                           b-tt-ped-item.qt-reporte  = ord-prod.qt-produzida
                           b-tt-ped-item.qt-pedida   = ord-prod.qt-ordem.

                    IF ord-prod.it-codigo = ped-item.it-codigo THEN
                        ASSIGN b-tt-ped-item.id-item-pai = 0
                               b-tt-ped-item.desc-item   = "*" + b-tt-ped-item.desc-item.
                    ELSE  
                        ASSIGN b-tt-ped-item.id-item-pai = 1.

                    FIND FIRST tt-infor-item WHERE
                               tt-infor-item.nr-ord-prod = ord-prod.nr-ord-prod NO-LOCK NO-ERROR.
                    IF AVAIL tt-infor-item THEN
                        ASSIGN b-tt-ped-item.qt-separada = tt-infor-item.qtd-atendida.
                END.
            END.
            
            CREATE tt-ord-prod NO-ERROR.
            BUFFER-COPY ord-prod TO tt-ord-prod NO-ERROR.
                  
        END.
    END.

    IF tt-ped-item.nr-ord-prod = "" THEN DO:
        FOR EACH es-ped-item-separ WHERE 
                 es-ped-item-separ.nome-abrev   = ped-item.nome-abrev   AND
                 es-ped-item-separ.nr-pedcli    = ped-item.nr-pedcli    AND
                 es-ped-item-separ.nr-sequencia = ped-item.nr-sequencia AND
                 es-ped-item-separ.it-codigo    = ped-item.it-codigo    NO-LOCK:
            ASSIGN tt-ped-item.qt-separada = tt-ped-item.qt-separada + es-ped-item-separ.qt-separada.
        END.
    END.

    FOR EACH es-ped-item-embal WHERE
             es-ped-item-embal.nome-abrev = ped-venda.nome-abrev AND
             es-ped-item-embal.nr-pedcli  = ped-venda.nr-pedcli  AND
             es-ped-item-embal.cadastrado                        NO-LOCK:

        FIND FIRST tt-ped-item-embal WHERE
                   tt-ped-item-embal.nome-abrev   = es-ped-item-embal.nome-abrev   AND
                   tt-ped-item-embal.nr-pedcli    = es-ped-item-embal.nr-pedcli    AND
                   tt-ped-item-embal.nr-embalagem = es-ped-item-embal.nr-embalagem NO-ERROR.
        IF NOT AVAIL tt-ped-item-embal THEN DO:
            CREATE tt-ped-item-embal NO-ERROR.
            BUFFER-COPY es-ped-item-embal TO tt-ped-item-embal NO-ERROR.
        END.

        FOR FIRST wm-embalagem WHERE 
                  wm-embalagem.cod-embalagem = es-ped-item-embal.sigla-emb NO-LOCK:
            ASSIGN tt-ped-item-embal.desc-embalagem = wm-embalagem.des-embalagem.
        END.
        
        IF es-ped-item-embal.situacao = 0 THEN
            tt-ped-item-embal.c-situacao = "Em Separaá∆o".
        ELSE IF es-ped-item-embal.situacao = 1 THEN
            tt-ped-item-embal.c-situacao = "Embalado".
        ELSE IF es-ped-item-embal.situacao = 3 THEN
            tt-ped-item-embal.c-situacao = "Embarcado".
        
    END.
    
    ASSIGN tt-ped-item.qt-saldo-ped = ped-item.qt-pedida - ped-item.qt-atendida + ped-item.qt-devolvida
           tt-ped-item.qt-disp-fat  = ROUND(tt-ped-item.qt-separada - ped-item.qt-atendida,4)
           tt-ped-item.vl-faturado  = ped-item.vl-preuni * (ped-item.qt-atendida - ped-item.qt-devolvida)
           tt-ped-item.vl-disp-fat  = ped-item.vl-preuni * tt-ped-item.qt-disp-fat
           tt-ped-item.vl-sald-ped  = tt-ped-item.vl-tot-it - tt-ped-item.vl-faturado.
           
END.

{&open-query-br-ped-item}

RUN pi-finalizar IN h-acomp.
    
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-atualizar-embarq w-window 
PROCEDURE pi-atualizar-embarq :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

FOR EACH es-embarque-fat NO-LOCK,
    FIRST embarque OF es-embarque-fat NO-LOCK:

    CREATE tt-embarque.
    BUFFER-COPY embarque TO tt-embarque.

END.

{&open-query-br-embarque}

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-calcula-qtde-reporte w-window 
PROCEDURE pi-calcula-qtde-reporte :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER b-tt-infor-item FOR tt-infor-item.

DEF BUFFER b-item FOR item.

EMPTY TEMP-TABLE tt-ord-prod-custo.
EMPTY TEMP-TABLE tt-infor-item.
EMPTY TEMP-TABLE tt-componente-ord-prod.

FOR EACH ord-prod WHERE
         ord-prod.nome-abrev   = ped-item.nome-abrev   AND
         ord-prod.nr-pedido    = ped-item.nr-pedcli    AND
         ord-prod.nr-sequencia = ped-item.nr-sequencia and 
            (ord-prod.nr-linha = 33   OR 
             ord-prod.nr-linha = 34   OR 
             ord-prod.nr-linha = 24   OR 
             ord-prod.nr-linha = 23   OR 
             ord-prod.nr-linha = 6 )  NO-LOCK:

    CREATE tt-ord-prod-custo.
    BUFFER-COPY ord-prod TO tt-ord-prod-custo.

    IF ord-prod.it-codigo = ped-item.it-codigo THEN
        ASSIGN tt-ord-prod-custo.id-item-pai = 1.                              

END.

FOR EACH tt-ord-prod-custo USE-INDEX ch-item-pai NO-LOCK:

    CREATE tt-infor-item.
    BUFFER-COPY tt-ord-prod-custo TO tt-infor-item.

    FOR EACH reservas WHERE
             reservas.nr-ord-prod = tt-ord-prod-custo.nr-ord-prod NO-LOCK:

        CREATE tt-componente-ord-prod.
        BUFFER-COPY reservas TO tt-componente-ord-prod.
        ASSIGN tt-componente-ord-prod.cod-componente = reservas.it-codigo.
        
        FIND FIRST es-preco-base-it WHERE
                   es-preco-base-it.nome-abrev   = tt-ord-prod-custo.nome-abrev   AND
                   es-preco-base-it.nr-pedcli    = tt-ord-prod-custo.nr-pedido    AND
                   es-preco-base-it.nr-sequencia = tt-ord-prod-custo.nr-sequencia AND
                   es-preco-base-it.nr-ord-prod  = tt-ord-prod-custo.nr-ord-prod  AND
                   es-preco-base-it.it-codigo    = reservas.it-codigo             AND
                   es-preco-base-it.preco-base   > 0 NO-LOCK NO-ERROR.                   
        IF AVAIL es-preco-base-it THEN 
            ASSIGN tt-componente-ord-prod.vl-medio = es-preco-base-it.preco-base.
            
        ELSE DO:        
                
            FIND FIRST item-uni-estab WHERE
                       item-uni-estab.cod-estabel =  tt-ord-prod-custo.cod-estabel         AND
                       item-uni-estab.it-codigo   =  tt-componente-ord-prod.cod-componente AND 
                       item-uni-estab.data-base   >= TODAY - 180                           AND 
                       item-uni-estab.preco-base  > 0                                      NO-LOCK NO-ERROR.
            IF AVAIL item-uni-estab THEN DO:
                FIND FIRST es-preco-base-it WHERE  es-preco-base-it.nome-abrev   = tt-ord-prod-custo.nome-abrev   AND
                                                   es-preco-base-it.nr-pedcli    = tt-ord-prod-custo.nr-pedido    AND
                                                   es-preco-base-it.nr-sequencia = tt-ord-prod-custo.nr-sequencia AND
                                                   es-preco-base-it.nr-ord-prod  = tt-ord-prod-custo.nr-ord-prod  AND
                                                   es-preco-base-it.it-codigo    = reservas.it-codigo             EXCLUSIVE-LOCK NO-ERROR.
                IF NOT AVAIL es-preco-base-it THEN DO:
                    CREATE es-preco-base-it.
                    ASSIGN es-preco-base-it.nome-abrev   = tt-ord-prod-custo.nome-abrev   
                           es-preco-base-it.nr-pedcli    = tt-ord-prod-custo.nr-pedido    
                           es-preco-base-it.nr-sequencia = tt-ord-prod-custo.nr-sequencia 
                           es-preco-base-it.nr-ord-prod  = tt-ord-prod-custo.nr-ord-prod  
                           es-preco-base-it.it-codigo    = reservas.it-codigo.
                END.
                ASSIGN tt-componente-ord-prod.vl-medio = item-uni-estab.preco-base
                       es-preco-base-it.item-pai     = reservas.item-pai
                       es-preco-base-it.preco-base   = item-uni-estab.preco-base
                       es-preco-base-it.data-base    = item-uni-estab.data-base
                       es-preco-base-it.usuario      = c-seg-usuario
                       es-preco-base-it.data-base    = TODAY.                         
            END.                              
        END.           

        /*FIND FIRST  es-custo-item
             WHERE  es-custo-item.cod-estabel = tt-ord-prod-custo.cod-estabel
             AND    es-custo-item.it-codigo   = tt-componente-ord-prod.cod-componente
             NO-LOCK NO-ERROR.
             
        FOR LAST pr-it-per 
            WHERE pr-it-per.it-codigo = tt-componente-ord-prod.cod-componente
            AND   pr-it-per.cod-estabel = tt-ord-prod-custo.cod-estabel:
            
            IF pr-it-per.val-unit-ggf-m[1] + pr-it-per.val-unit-mat-m[1]+ pr-it-per.val-unit-mob-m[1]  <> 0 THEN
               ASSIGN tt-componente-ord-prod.vl-medio = pr-it-per.val-unit-ggf-m[1] + pr-it-per.val-unit-mat-m[1] + pr-it-per.val-unit-mob-m[1].
    
            ELSE IF pr-it-per.custo-pad[1] <> 0 THEN
               ASSIGN tt-componente-ord-prod.vl-medio = pr-it-per.custo-pad[1].
    
            ELSE IF pr-it-per.preco-ul-ent <> 0  THEN
               ASSIGN tt-componente-ord-prod.vl-medio = pr-it-per.preco-ul-ent.
    
            ELSE IF pr-it-per.preco-repos <> 0  THEN
               ASSIGN tt-componente-ord-prod.vl-medio = pr-it-per.preco-repos.
    
            ELSE IF pr-it-per.preco-base <> 0  THEN
               ASSIGN tt-componente-ord-prod.vl-medio =  pr-it-per.preco-base.
            /*ELSE
               ASSIGN tt-componente-ord-prod.vl-medio = 0.*/
               
        END. 
        
        IF tt-componente-ord-prod.vl-medio = 0 AND AVAIL es-custo-item THEN
           tt-componente-ord-prod.vl-medio = es-custo-item.valor.*/

        ASSIGN tt-componente-ord-prod.custo-reserva  = reservas.quant-orig  * tt-componente-ord-prod.vl-medio
               tt-componente-ord-prod.custo-atendido = reservas.quant-atend * tt-componente-ord-prod.vl-medio.

        IF tt-ord-prod-custo.id-item-pai = 1 THEN DO:
        
            FIND FIRST b-tt-infor-item WHERE
                       b-tt-infor-item.it-codigo = tt-componente-ord-prod.cod-componente NO-LOCK NO-ERROR.
            IF AVAIL b-tt-infor-item THEN
                ASSIGN tt-componente-ord-prod.custo-atendido = b-tt-infor-item.custo-tot-atendido
                       tt-componente-ord-prod.custo-reserva  = b-tt-infor-item.custo-total.
                       
        END.

        IF tt-componente-ord-prod.custo-reserva  = 0 AND 
           tt-componente-ord-prod.custo-atendido = 0 THEN DO:

            CREATE tt-item-sem-custo.
            ASSIGN tt-item-sem-custo.nome-abrev     = ped-item.nome-abrev
                   tt-item-sem-custo.nr-pedcli      = ped-item.nr-pedcli   
                   tt-item-sem-custo.nr-sequencia   = ped-item.nr-sequencia
                   tt-item-sem-custo.it-codigo      = ped-item.it-codigo
                   tt-item-sem-custo.nr-ord-prod    = tt-ord-prod-custo.nr-ord-prod
                   tt-item-sem-custo.cod-componente = tt-componente-ord-prod.cod-componente.

            FOR FIRST b-item WHERE
                      b-item.it-codigo = tt-componente-ord-prod.cod-componente NO-LOCK:

                ASSIGN tt-item-sem-custo.desc-componente = b-item.desc-item.

            END.

        END.
        
        ASSIGN tt-infor-item.custo-total        = tt-infor-item.custo-total         + tt-componente-ord-prod.custo-reserva
               tt-infor-item.custo-tot-atendido = tt-infor-item.custo-tot-atendido  + tt-componente-ord-prod.custo-atendido
               tt-infor-item.qtd-atendida       = (tt-infor-item.custo-tot-atendido / tt-infor-item.custo-total) * tt-ord-prod-custo.qt-ordem.

    END.
    
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-cria-item-separ w-window 
PROCEDURE pi-cria-item-separ :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR d-vl-medio         AS DECIMAL NO-UNDO.
DEF VAR d-proporcao        AS DECIMAL NO-UNDO.
DEF VAR d-vl-total-custo   AS DECIMAL NO-UNDO.
DEF VAR d-qt-separada-calc AS DECIMAL NO-UNDO.
DEF VAR d-qt-separada      AS DECIMAL NO-UNDO.
DEF VAR d-qt-reportada     AS DECIMAL NO-UNDO.


EMPTY TEMP-TABLE tt-custo-reservas.

assign d-qt-reportada = ROUND(tt-ped-item.qt-separada,4).

/*DEDUZIR AS QUANTIDADES COM SITUAÄ«O EMBARCADAS*/

FOR EACH es-ped-item-separ WHERE
         es-ped-item-separ.nome-abrev   = tt-ped-item.nome-abrev   and
         es-ped-item-separ.nr-pedcli    = tt-ped-item.nr-pedcli    and
         es-ped-item-separ.nr-sequencia = tt-ped-item.nr-sequencia NO-LOCK,
    FIRST es-ped-item-embal where
          es-ped-item-embal.nome-abrev   = es-ped-item-separ.nome-abrev   AND
          es-ped-item-embal.nr-pedcli    = es-ped-item-separ.nr-pedcli    AND
          es-ped-item-embal.nr-embalagem = es-ped-item-separ.nr-embalagem AND
          es-ped-item-embal.situacao     = 3                              no-lock:
          
    ASSIGN d-qt-reportada = d-qt-reportada - es-ped-item-separ.qt-separada.         
    
end.

/*PROCURAR POR RESERVAS COM SITUAÄ«O N«O EMBARCADAS*/
FOR EACH es-reservas-fat WHERE
         es-reservas-fat.nome-abrev        = tt-ped-item.nome-abrev   AND
         es-reservas-fat.nr-pedcli         = tt-ped-item.nr-pedcli    AND
         es-reservas-fat.nr-sequencia      = tt-ped-item.nr-sequencia /*AND 
         es-reservas-fat.reporte-calculado = NO*/                       EXCLUSIVE-LOCK,
   FIRST es-ped-item-embal WHERE
         es-ped-item-embal.nome-abrev   = es-reservas-fat.nome-abrev    AND
         es-ped-item-embal.nr-pedcli    = es-reservas-fat.nr-pedcli     AND
         es-ped-item-embal.nr-embalagem = es-reservas-fat.nr-embalagem  AND 
         es-ped-item-embal.situacao     < 3                             NO-LOCK,         
    FIRST reservas WHERE
          reservas.nr-ord-prod = es-reservas-fat.nr-ord-prod AND 
          reservas.it-codigo   = es-reservas-fat.it-codigo   AND 
          reservas.item-pai    = es-reservas-fat.item-pai     NO-LOCK,
    FIRST ord-prod WHERE
          ord-prod.nr-ord-prod = reservas.nr-ord-prod NO-LOCK
    BREAK BY es-reservas-fat.nr-embalagem:

    FIND FIRST tt-custo-reservas WHERE
               tt-custo-reservas.nr-embalagem = es-reservas-fat.nr-embalagem NO-ERROR.

    IF NOT AVAIL tt-custo-reservas THEN DO:

        CREATE tt-custo-reservas.
        ASSIGN tt-custo-reservas.nr-embalagem = es-reservas-fat.nr-embalagem.

    END.
    
    FIND FIRST es-custo-item
         WHERE es-custo-item.cod-estabel = ord-prod.cod-estabel
         AND   es-custo-item.it-codigo   = reservas.it-codigo
         NO-LOCK NO-ERROR.
         
    ASSIGN d-vl-medio = 0.         
         
    FOR LAST pr-it-per 
        WHERE pr-it-per.it-codigo = reservas.it-codigo
        AND   pr-it-per.cod-estabel = ord-prod.cod-estabel:
        
        IF pr-it-per.val-unit-ggf-m[1] + pr-it-per.val-unit-mat-m[1]+ pr-it-per.val-unit-mob-m[1]  <> 0 THEN
           ASSIGN d-vl-medio = pr-it-per.val-unit-ggf-m[1] + pr-it-per.val-unit-mat-m[1] + pr-it-per.val-unit-mob-m[1].

        ELSE IF pr-it-per.custo-pad[1] <> 0 THEN
           ASSIGN d-vl-medio = pr-it-per.custo-pad[1].

        ELSE IF pr-it-per.preco-ul-ent <> 0  THEN
           ASSIGN d-vl-medio = pr-it-per.preco-ul-ent.

        ELSE IF pr-it-per.preco-repos <> 0  THEN
           ASSIGN d-vl-medio = pr-it-per.preco-repos.

        ELSE IF pr-it-per.preco-base <> 0  THEN
           ASSIGN d-vl-medio =  pr-it-per.preco-base.
        ELSE
           ASSIGN d-vl-medio = 0.
           
    END. 

    IF d-vl-medio = 0 AND AVAIL es-custo-item THEN
        d-vl-medio = es-custo-item.valor.

    ASSIGN tt-custo-reservas.vl-custo = tt-custo-reservas.vl-custo + (d-vl-medio * es-reservas-fat.qt-separada).

    ASSIGN d-vl-total-custo = d-vl-total-custo + (d-vl-medio * es-reservas-fat.qt-separada).

    /*MARCAR COMO CALCULADO*/
    ASSIGN es-reservas-fat.reporte-calculado = YES.
    
END.


FOR EACH es-ped-item-separ WHERE
         es-ped-item-separ.nome-abrev   = tt-ped-item.nome-abrev   and
         es-ped-item-separ.nr-pedcli    = tt-ped-item.nr-pedcli    and
         es-ped-item-separ.nr-sequencia = tt-ped-item.nr-sequencia exclusive-lock,
    FIRST es-ped-item-embal where
          es-ped-item-embal.nome-abrev   = es-ped-item-separ.nome-abrev   AND
          es-ped-item-embal.nr-pedcli    = es-ped-item-separ.nr-pedcli    AND
          es-ped-item-embal.nr-embalagem = es-ped-item-separ.nr-embalagem AND
          es-ped-item-embal.situacao     < 3                              no-lock:
         
    DELETE es-ped-item-separ.
    
END.

FOR EACH tt-custo-reservas WHERE
         tt-custo-reservas.vl-custo > 0 NO-LOCK
    BREAK BY tt-custo-reservas.vl-custo:
    
    FIND FIRST es-ped-item-separ WHERE
               es-ped-item-separ.nome-abrev   = tt-ped-item.nome-abrev         AND
               es-ped-item-separ.nr-pedcli    = tt-ped-item.nr-pedcli          AND
               es-ped-item-separ.nr-sequencia = tt-ped-item.nr-sequencia       AND
               es-ped-item-separ.it-codigo    = tt-ped-item.it-codigo          AND
               es-ped-item-separ.cod-refer    = tt-ped-item.cod-refer          AND
               es-ped-item-separ.nr-embalagem = tt-custo-reservas.nr-embalagem NO-ERROR.
    IF NOT AVAIL es-ped-item-separ THEN DO:
    
        CREATE es-ped-item-separ.
        ASSIGN es-ped-item-separ.nome-abrev   = tt-ped-item.nome-abrev
               es-ped-item-separ.nr-pedcli    = tt-ped-item.nr-pedcli
               es-ped-item-separ.nr-sequencia = tt-ped-item.nr-sequencia
               es-ped-item-separ.it-codigo    = tt-ped-item.it-codigo
               es-ped-item-separ.cod-refer    = tt-ped-item.cod-refer
               es-ped-item-separ.nr-embalagem = tt-custo-reservas.nr-embalagem.
        
    END.

    ASSIGN d-proporcao = tt-custo-reservas.vl-custo / d-vl-total-custo.
    
    /*Ultimo fica com a diferenáa*/
    IF LAST(tt-custo-reservas.vl-custo) THEN DO:
        ASSIGN es-ped-item-separ.qt-separada  = es-ped-item-separ.qt-separada + ROUND(d-qt-reportada - d-qt-separada-calc,4)
               d-qt-separada                  = ROUND(d-qt-reportada - d-qt-separada-calc,4).
               
        IF es-ped-item-separ.qt-separada < 0 THEN
            MESSAGE "ALERTA: EMBALAGEM Nß " + STRING(es-ped-item-separ.nr-embalagem) + " COM QUANTIDADE NEGATIVA ATENÄ«O NO EMBARQUE!" VIEW-AS ALERT-BOX.
        
    END.        
    ELSE
        ASSIGN es-ped-item-separ.qt-separada  = es-ped-item-separ.qt-separada + ROUND(d-qt-reportada * d-proporcao,4)
               d-qt-separada                  = ROUND(d-qt-reportada * d-proporcao,4).
        
    ASSIGN d-qt-separada-calc = d-qt-separada-calc + es-ped-item-separ.qt-separada.
    
END.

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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-processa-reporte w-window 
PROCEDURE pi-processa-reporte :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR l-fraciona AS LOG NO-UNDO.
DEF BUFFER b-tt-ped-item FOR tt-ped-item.
def var h-handle  as handle no-undo.
DEF VAR h-cpapi301   AS HANDLE NO-UNDO.

empty temp-table tt-rep-prod.
empty temp-table tt-refugo.
empty temp-table tt-res-neg.
empty temp-table tt-apont-mob.
empty temp-table tt-erro.

DO TRANS:

    /* API de Reporte */
    RUN cpp/cpapi001.p PERSISTENT SET h-handle (INPUT-OUTPUT TABLE tt-rep-prod,
                                                INPUT        TABLE tt-refugo,
                                                INPUT        TABLE tt-res-neg,
                                                INPUT        TABLE tt-apont-mob,
                                                INPUT-OUTPUT TABLE tt-erro,
                                                INPUT        YES).

    FIND FIRST ped-venda WHERE 
               ped-venda.nome-abrev    = tt-ped-item.nome-abrev AND
               ped-venda.nr-pedcli     = tt-ped-item.nr-pedcli  AND
               ped-venda.cod-sit-aval <> 3                      NO-LOCK NO-ERROR.
    IF AVAIL ped-venda THEN DO:

        RUN utp/ut-msgs.p (INPUT "show",
                           INPUT 17006, /*Erro*/
                           INPUT 'Erro Reporte Pedido/OP: ' + tt-ped-item.nr-pedcli + '-' + tt-ped-item.nr-ord-prod + '~~' + 'Pedido n∆o aprovado n∆o pode ser Reportado!').

        UNDO, RETURN "NOK".

    END.

    IF CAN-FIND (FIRST tt-item-sem-custo WHERE
                       tt-item-sem-custo.nome-abrev   = tt-ped-item.nome-abrev        AND
                       tt-item-sem-custo.nr-pedcli    = tt-ped-item.nr-pedcli         AND
                       tt-item-sem-custo.nr-sequencia = tt-ped-item.nr-sequencia      AND 
                       tt-item-sem-custo.nr-ord-prod  = INT(tt-ped-item.nr-ord-prod)) THEN DO:
    
        RUN utp/ut-msgs.p (INPUT 'show',
                           INPUT 17006,
                           INPUT 'Erro Reporte Pedido/OP: ' + tt-ped-item.nr-pedcli + '-' + tt-ped-item.nr-ord-prod + '~~' + 'Item sem Preáo Base~~Existe(m) Item(ns) sem Preáo Base Cadastrado, falar com Dpto Custo').
                           
        UNDO, RETURN "NOK".
    
    END.
    
    IF CAN-FIND(FIRST ord-prod WHERE
                      ord-prod.nr-ord-prod   = INT(tt-ped-item.nr-ord-prod)          AND
                      ROUND(ord-prod.qt-ordem,4) = ROUND(tt-ped-item.qt-separada,4)) AND       
       CAN-FIND (FIRST reservas WHERE
                       reservas.nr-ord-prod = INT(tt-ped-item.nr-ord-prod)   AND
                       reservas.quant-orig  > reservas.quant-atend)          THEN DO:

        RUN utp/ut-msgs.p (INPUT 'show',
                           INPUT 17006,
                           INPUT 'Erro Reporte Pedido/OP: ' + tt-ped-item.nr-pedcli + '-' + tt-ped-item.nr-ord-prod + '~~' + 'Item n∆o pode ser reportado totalmente, pois ainda existe pendencia no atendimento das Reservas!').
                           
        ASSIGN tt-ped-item.qt-separada = ROUND(tt-ped-item.qt-separada,4) - 0.0001.
        
        IF tt-ped-item.qt-separada - tt-ped-item.qt-reporte = 0 THEN
            UNDO, RETURN "NOK".        

    END.
    
    ASSIGN l-fraciona = NO.
    
    FOR FIRST item WHERE
              item.it-codigo = ord-prod.it-codigo AND 
              item.fraciona  = NO                 EXCLUSIVE-LOCK:
        ASSIGN item.fraciona = YES
               l-fraciona    = YES.
    END.                  
    
    CREATE tt-rep-prod.
    Assign tt-rep-prod.tipo                      = 1   /* ordem */
           tt-rep-prod.nr-ord-produ              = ord-prod.nr-ord-produ
           tt-rep-prod.cod-versao-integracao     = 001
           tt-rep-prod.it-codigo                 = ord-prod.it-codigo
           tt-rep-prod.carrega-reservas          = no
           tt-rep-prod.procura-saldos            = no
           tt-rep-prod.requis-automatica         = no
           tt-rep-prod.cod-depos-sai             = ? /* When Avail item-uni-estab*/
           tt-rep-prod.cod-local-sai             = ? 
           tt-rep-prod.data                      = today
           tt-rep-prod.un                        = ord-prod.un
           tt-rep-prod.qt-reporte                = ROUND(tt-ped-item.qt-separada - tt-ped-item.qt-reporte,4)
           tt-rep-prod.cod-depos                 = ord-prod.cod-depos 
           tt-rep-prod.nro-docto                 = STRING(ord-prod.nr-ord-prod)
           tt-rep-prod.serie                     = ""
           tt-rep-prod.dt-vali-lote              = ?
           tt-rep-prod.lote                      = ""
           tt-rep-prod.nr-reporte                = ?
           tt-rep-prod.cod-localiz               = ""
           tt-rep-prod.baixa-reservas            = 0
           tt-rep-prod.pto-controle              = 0
           tt-rep-prod.cod-refer                 = ord-prod.cod-refer
           tt-rep-prod.cod-roteiro               = ord-prod.cod-roteiro
           tt-rep-prod.it-oper                   = ord-prod.it-codigo
           tt-rep-prod.sequencia                 = ord-prod.sequencia
           tt-rep-prod.nro-ord-seq               = ord-prod.nr-sequencia 
           tt-rep-prod.op-codigo                 = 0
           tt-rep-prod.baixa-reservas            = 0
           tt-rep-prod.time-out                  = 30
           tt-rep-prod.tentativas                = 99
           tt-rep-prod.prog-seg                  = "ESFT4003"
           tt-rep-prod.finaliza-ordem            = no
           tt-rep-prod.finaliza-oper             = no
           tt-rep-prod.reserva                   = no
           tt-rep-prod.linha                     = 0
           tt-rep-prod.cod-versao-integracao     = 1.
           
    run pi-processa-reportes in h-handle (input-output table tt-rep-prod,
                                          input        table tt-refugo,
                                          input        table tt-res-neg,
                                          input-output table tt-erro,
                                          input yes,
                                          input YES).
           
    IF CAN-FIND(FIRST tt-erro) then do:
    
        FOR EACH tt-erro :
        
            RUN utp/ut-msgs.p (INPUT 'show',
                               INPUT 17006,
                               INPUT 'Erro Reporte Pedido/OP: ' + tt-ped-item.nr-pedcli + '-' + tt-ped-item.nr-ord-prod + '~~' + string(tt-erro.cd-erro) + ' - ' + tt-erro.mensagem).                                          
    
        END.
        
        /* Finaliza API */
        RUN pi-finalizar IN h-handle.
        
        UNDO, RETURN "NOK".
    
    END.
    
    IF ord-prod.qt-ordem - ord-prod.qt-produzida <= 0 THEN DO:
    
        if not valid-handle (h-cpapi301) then 
            run cpp/cpapi301.p persistent set h-cpapi301 (input-output table tt-ord-prod,
                                                          input-output table tt-reapro,
                                                          input-output table tt-erro,
                                                          input yes).
        
        find current ord-prod exclusive-lock no-error.
        
        run pi-finalizar-ordem-producao in h-cpapi301 (buffer ord-prod,
                                                       input yes). /* Altera estado da ordem */
        
        find current ord-prod no-lock no-error.                

    END.
    
    IF tt-ped-item.id-item-pai = 1 THEN DO:
    
        FOR FIRST b-tt-ped-item WHERE
                  b-tt-ped-item.nome-abrev   = tt-ped-item.nome-abrev   AND
                  b-tt-ped-item.nr-pedcli    = tt-ped-item.nr-pedcli    AND
                  b-tt-ped-item.nr-sequencia = tt-ped-item.nr-sequencia AND
                  b-tt-ped-item.id-item-pai  = 0                        NO-LOCK,
            FIRST b-ord-prod WHERE
                  b-ord-prod.nr-ord-prod = INT(b-tt-ped-item.nr-ord-prod) NO-LOCK:
    
            FIND FIRST tt-rep-prod NO-LOCK NO-ERROR.            
            
            RUN pi-requistar.
            IF RETURN-VALUE = "NOK" THEN DO:
            
                UNDO, RETURN "NOK".
                
            END.    
            
        END.
    
    END.
    
    /*ITEM PAI*/
    IF tt-ped-item.id-item-pai = 0 THEN DO:
    
        RELEASE ord-prod.
        RELEASE rep-prod.
    
        FIND FIRST tt-rep-prod NO-LOCK NO-ERROR.
        
        RUN pi-alocar-reporte.
        IF RETURN-VALUE = "NOK" THEN DO:
        
            MESSAGE "ERRO EM ALOCAR REPORTE!" VIEW-AS ALERT-BOX.            
            UNDO, RETURN "NOK".
            
        END.
    
        RUN pi-cria-item-separ.
    
    END.
    
    IF l-fraciona THEN DO:
    
        FOR FIRST item WHERE
                  item.it-codigo = ord-prod.it-codigo EXCLUSIVE-LOCK:
            ASSIGN item.fraciona = NO.
        END.
        
    END.
    
    /* Finaliza API */
    RUN pi-finalizar IN h-handle.
    
    RUN utp/ut-msgs.p (INPUT 'show',
                       INPUT 15825,
                       INPUT 'Ordem Produá∆o ' + string(ord-prod.nr-ord-prod) + ' Reportada!').


END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-reportar w-window 
PROCEDURE pi-reportar :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
RUN utp/ut-acomp.p PERSISTENT SET h-acomp.
RUN pi-inicializar in h-acomp (INPUT "Efetuando o Reporte...").

FOR FIRST param-cp EXCLUSIVE-LOCK:
    ASSIGN param-cp.ver-req = NO.
END.    

FOR EACH tt-ped-item WHERE
         tt-ped-item.sel = YES                                AND
         tt-ped-item.nr-ord-prod <> ""                        AND 
         round(tt-ped-item.qt-separada - tt-ped-item.qt-reporte,4) > 0 NO-LOCK,
    FIRST ord-prod WHERE
          ord-prod.nr-ord-prod = INT(tt-ped-item.nr-ord-prod) NO-LOCK
    BREAK BY tt-ped-item.id-item-pai DESC:
    
    RUN pi-processa-reporte.
    IF RETURN-VALUE = "NOK" THEN
        NEXT.
    
END.

FOR FIRST param-cp EXCLUSIVE-LOCK:
    ASSIGN param-cp.ver-req = YES.
END.    
RELEASE param-cp.                              
    
RUN pi-finalizar IN h-acomp.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-requistar w-window 
PROCEDURE pi-requistar :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
empty temp-table ttParam.
empty temp-table ttReqOrd.
empty temp-table tt-requis.

if not valid-handle(h-cpapi012) then
    run cpp/cpapi012.p persistent set h-cpapi012(input        table tt-requis,
                                                 input-output table tt-erro,
                                                 input        yes).     

create ttParam.
assign ttParam.nr-ord-produ = b-ord-prod.nr-ord-prod
       ttParam.data-requis  = TODAY
       ttParam.deleta-erros = true
       ttParam.ver-dt-saida = false
       ttParam.prog-orig    = ?.

find first item where item.it-codigo = tt-rep-prod.it-codigo no-lock no-error.

FOR FIRST item-uni-estab WHERE
          item-uni-estab.it-codigo   = tt-rep-prod.it-codigo  AND
          item-uni-estab.cod-estabel = b-ord-prod.cod-estabel NO-LOCK:
END.

create ttReqOrd.
assign ttReqOrd.dt-saida           = TODAY
       ttReqOrd.it-codigo          = tt-rep-prod.it-codigo
       ttReqOrd.cod-depos          = IF AVAIL item-uni-estab THEN item-uni-estab.deposito-pad ELSE ITEM.deposito-pad
       ttReqOrd.lote-serie         = ""
       //ttReqOrd.dt-vali-lote       = req-ord.dt-vali-lote
       ttReqOrd.cod-localiz        = IF AVAIL item-uni-estab THEN item-uni-estab.cod-localiz ELSE ITEM.cod-localiz
       ttReqOrd.tipo-trans         = 1
       ttReqOrd.nr-ord-produ       = b-ord-prod.nr-ord-prod
       ttReqOrd.item-pai           = b-ord-prod.it-codigo
       ttReqOrd.cod-estabel        = b-ord-prod.cod-estabel
       ttReqOrd.log-requisitado    = ?
       ttReqOrd.alternativo-de     = ""
       ttReqOrd.cod-refer          = ""
       ttReqOrd.qtd-requisitd-lote = tt-rep-prod.qt-reporte
       ttReqOrd.qt-requis          = tt-rep-prod.qt-reporte.

RUN esp/esce1001.p ("desaloca",                /*desaloca/aloca*/
                    ttReqOrd.nr-ord-produ,     /*ordProd*/
                    ttReqOrd.item-pai,         /*Item Pai*/
                    ttReqOrd.it-codigo,         /*item*/
                    "",                         /*Ref*/                            
                    ttReqOrd.cod-depos,         /*deposito*/
                    ttReqOrd.cod-localiz,       /*localizaá∆o*/
                    "",                         /*lote*/
                    ttReqOrd.qt-requis).        /*quantidade*/                    

run pi-requisita-manual in h-cpapi012(input table ttParam,
                                      input table ttReqOrd,
                                      input table ttReqAltern,
                                      input-output table tt-erro).

IF CAN-FIND(first tt-erro) THEN DO:
        
    FOR EACH tt-erro:

        RUN utp/ut-msgs.p (INPUT 'show',
                           INPUT 17006,
                           INPUT '#1 Erro Requisiá∆o OP Pai Pedido: ' + tt-ped-item.nome-abrev + '-' + tt-ped-item.nr-pedcli + ' OP: ' + STRING(ttReqOrd.nr-ord-produ) + ' Item: ' + ttReqOrd.it-codigo + '~~' + string(tt-erro.cd-erro) + " - " + tt-erro.mensagem).
                           
    END.

    RETURN "NOK".

END.

create tt-requis.
assign tt-requis.cod-versao-integracao  = 001
       tt-requis.tipo-trans             = ttReqOrd.tipo-trans
       tt-requis.nr-ord-prod            = ttReqOrd.nr-ord-produ
       tt-requis.procura-saldos         = TRUE
       tt-requis.carrega-reservas       = TRUE
       tt-requis.prog-seg               = "ESFT4003":U
       tt-requis.nro-docto              = STRING(ttReqOrd.nr-ord-produ) 
       tt-requis.serie-docto            = "".

run pi-processa-requis in h-cpapi012(input table tt-requis,
                                     input-output table tt-erro,
                                     input yes).

IF CAN-FIND(first tt-erro) THEN DO:
        
    FOR EACH tt-erro:

        RUN utp/ut-msgs.p (INPUT 'show',
                           INPUT 17006,
                           INPUT '#2 Erro Requisiá∆o OP Pai Pedido: ' + tt-ped-item.nome-abrev + '-' + tt-ped-item.nr-pedcli + '~~' + string(tt-erro.cd-erro) + " - " + tt-erro.mensagem).

    END.
    RETURN "NOK".

END.

if valid-handle(h-cpapi012) then
    delete procedure h-cpapi012.

if can-find(first tt-erro) THEN DO:

    RUN utp/ut-msgs.p (INPUT 'show',
                       INPUT 17006,
                       INPUT '#3 Erro Requisiá∆o OP Pai Pedido: ' + tt-ped-item.nome-abrev + '-' + tt-ped-item.nr-pedcli + '~~' + 'Erro Requisiá∆O OP Filho').

    RETURN "NOK".

END.
    

RETURN "OK".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE piMudaSitAlocacao w-window 
PROCEDURE piMudaSitAlocacao :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER p-nome-abrev    AS CHAR NO-UNDO.
DEF INPUT PARAMETER p-nr-pedcli     AS CHAR NO-UNDO.

DEF VAR l-nao-alocado      AS LOG NO-UNDO.
DEF VAR l-alocado-par      AS LOG NO-UNDO.
DEF VAR l-alocado-tot      AS LOG NO-UNDO.

DEF BUFFER b-ped-venda FOR ped-venda.
DEF BUFFER b-ped-item  FOR ped-item.

FIND b-ped-venda EXCLUSIVE-LOCK 
     WHERE b-ped-venda.nome-abrev = p-nome-abrev 
       AND b-ped-venda.nr-pedcli  = p-nr-pedcli   NO-ERROR.
IF AVAIL b-ped-venda THEN DO:

   ASSIGN l-nao-alocado = NO
          l-alocado-par = NO  
          l-alocado-tot = NO. 

   FOR EACH b-ped-item NO-LOCK OF b-ped-venda:
       CASE b-ped-item.cod-sit-pre:
           WHEN 1 THEN ASSIGN l-nao-alocado = YES.
           WHEN 2 THEN ASSIGN l-alocado-par = YES.
           WHEN 3 THEN ASSIGN l-alocado-tot = YES.
       END CASE.
   END.
   IF l-nao-alocado = NO AND 
      l-alocado-par = NO AND 
      l-alocado-tot = YES THEN
      ASSIGN b-ped-venda.cod-sit-pre = 3
             b-ped-venda.dsp-pre-fat = YES.

   IF (l-nao-alocado = YES OR 
       l-nao-alocado = NO) AND 
       l-alocado-par = YES AND 
       l-alocado-tot = NO THEN
      ASSIGN b-ped-venda.cod-sit-pre = 2
             b-ped-venda.dsp-pre-fat = YES.

   IF l-nao-alocado = YES AND 
      l-alocado-par = NO  AND 
      l-alocado-tot = NO  THEN
      ASSIGN b-ped-venda.cod-sit-pre = 1.

   IF l-nao-alocado = YES  AND 
      l-alocado-par = YES  AND 
      l-alocado-tot = YES  THEN
      ASSIGN b-ped-venda.cod-sit-pre = 2
             b-ped-venda.dsp-pre-fat = YES.

END.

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
  {src/adm/template/snd-list.i "tt-ped-item"}
  {src/adm/template/snd-list.i "tt-item-sem-custo"}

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

