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
{include/i-prgvrs.i esft4002 2.00.00.000}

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
    FIELD cod-canal-venda AS INT
    FIELD tp-pedido       AS CHAR
    FIELD nr-embalagem    AS INT
    FIELD qt-etiqueta     AS INT
    FIELD nr-embalagem-etq AS INT
    FIELD id-item-pai     AS INT INITIAL 1
    FIELD tp-unidade      AS CHAR FORMAT "X(30)"
    INDEX pk IS UNIQUE PRIMARY
    nome-abrev nr-pedcli nr-sequencia nr-ord-prod DESC.

DEFINE TEMP-TABLE tt-ord-prod LIKE ord-prod.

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

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE JanelaDetalhe
&Scoped-define DB-AWARE no

&Scoped-define ADM-CONTAINER WINDOW

/* Name of designated FRAME-NAME and/or first browse and/or first query */
&Scoped-define FRAME-NAME F-Main
&Scoped-define BROWSE-NAME br-ped-item

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES tt-ped-item

/* Definitions for BROWSE br-ped-item                                   */
&Scoped-define FIELDS-IN-QUERY-br-ped-item tt-ped-item.sel tt-ped-item.cod-estabel tt-ped-item.nr-pedcli tt-ped-item.nr-sequencia tt-ped-item.tp-pedido tt-ped-item.tp-unidade tt-ped-item.id tt-ped-item.nome-abrev tt-ped-item.no-ab-reppri tt-ped-item.nr-ord-prod tt-ped-item.it-codigo tt-ped-item.desc-item tt-ped-item.qt-pedida tt-ped-item.vl-tot-it tt-ped-item.dt-entrega tt-ped-item.nr-embalagem-etq tt-ped-item.qt-etiqueta   
&Scoped-define ENABLED-FIELDS-IN-QUERY-br-ped-item tt-ped-item.sel ~
  tt-ped-item.nr-embalagem-etq ~
  tt-ped-item.qt-etiqueta   
&Scoped-define ENABLED-TABLES-IN-QUERY-br-ped-item tt-ped-item
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-br-ped-item tt-ped-item
&Scoped-define SELF-NAME br-ped-item
&Scoped-define QUERY-STRING-br-ped-item FOR EACH tt-ped-item WHERE                                  tt-ped-item.tp-unidade >= INPUT FRAME f-main fi-unidade-ini AND                                  tt-ped-item.tp-unidade <= INPUT FRAME f-main fi-unidade-fim                               BY tt-ped-item.dt-entrega                               BY tt-ped-item.id-item-pai
&Scoped-define OPEN-QUERY-br-ped-item OPEN QUERY {&SELF-NAME} FOR EACH tt-ped-item WHERE                                  tt-ped-item.tp-unidade >= INPUT FRAME f-main fi-unidade-ini AND                                  tt-ped-item.tp-unidade <= INPUT FRAME f-main fi-unidade-fim                               BY tt-ped-item.dt-entrega                               BY tt-ped-item.id-item-pai.
&Scoped-define TABLES-IN-QUERY-br-ped-item tt-ped-item
&Scoped-define FIRST-TABLE-IN-QUERY-br-ped-item tt-ped-item


/* Definitions for FRAME F-Main                                         */
&Scoped-define OPEN-BROWSERS-IN-QUERY-F-Main ~
    ~{&OPEN-QUERY-br-ped-item}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS RECT-24 IMAGE-7 IMAGE-8 IMAGE-31 IMAGE-32 ~
IMAGE-33 IMAGE-34 IMAGE-35 IMAGE-36 IMAGE-39 IMAGE-40 fi-dt-entrega-ini ~
fi-dt-entrega-fim fi-nr-pedcli-ini fi-nr-pedcli-fim fi-no-ab-reppri-ini ~
fi-no-ab-reppri-fim fi-tp-pedido-ini fi-tp-pedido-fim fi-unidade-ini ~
fi-unidade-fim bt-atualizar br-ped-item bt-marcar bt-liberar bt-devolver ~
bt-retornar-pcp cb-impressora bt-imprimir bt-ok 
&Scoped-Define DISPLAYED-OBJECTS fi-dt-entrega-ini fi-dt-entrega-fim ~
fi-nome-abrev fi-dt-emissao fi-nr-pedcli-ini fi-nr-pedcli-fim fi-nr-ped-cli ~
fi-nat-operacao fi-no-ab-reppri-ini fi-no-ab-reppri-fim fi-cod-estabel ~
fi-cod-canal-venda fi-tp-pedido-ini fi-tp-pedido-fim fi-unidade-ini ~
fi-unidade-fim cb-impressora 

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
DEFINE BUTTON bt-atualizar 
     IMAGE-UP FILE "image/toolbar/im-relo.bmp":U
     IMAGE-INSENSITIVE FILE "image/toolbar/ii-relo.bmp":U
     LABEL "Atualizar" 
     SIZE 5 BY 1.3 TOOLTIP "Atualizar".

DEFINE BUTTON bt-devolver AUTO-GO 
     LABEL "Tirar Separaá∆o" 
     SIZE 14 BY 1.

DEFINE BUTTON bt-imprimir AUTO-GO 
     LABEL "Imprimir" 
     SIZE 8 BY 1.

DEFINE BUTTON bt-liberar AUTO-GO 
     LABEL "Liberar Separaá∆o" 
     SIZE 14 BY 1.

DEFINE BUTTON bt-marcar AUTO-GO 
     LABEL "Marcar/Desmarcar" 
     SIZE 14 BY 1.

DEFINE BUTTON bt-ok AUTO-GO 
     LABEL "Sair" 
     SIZE 12 BY 1.

DEFINE BUTTON bt-retornar-pcp AUTO-GO 
     LABEL "Retornar PCP" 
     SIZE 14 BY 1.

DEFINE VARIABLE cb-impressora AS CHARACTER FORMAT "X(256)":U 
     LABEL "" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEM-PAIRS "Proteina","\\10.10.0.60\ZT230",
                     "Armazenagem","\\10.10.0.88\GT800",
                     "Silo Ventilado", "\\10.10.1.107\silo_ventilado",
                     "Silo","\\10.10.0.186\silo",
                      "Separaá∆o Prote°na", "\\10.10.0.175\separacao_proteina",
                     "Quiosque Manufatura","\\10.10.0.73\gt800_man",
                     "Recebimento Materiais Expediá∆o","\\10.10.0.69\gt800_recebimento",
                     "Expediá∆o","\\10.10.1.119\gt800_exp",
                     "Balc∆o de Peáas","\\10.10.0.60\zt230",
                     "Recebimento Mezanino","\\10.10.0.70\gt800_recebm",
                     "Montagem","\\10.10.0.86\gt800_montagem",
                     "Recebimento Material 2"," \\10.10.0.74\zd220_recm03",
                     "Canalizaá∆o"," \\10.10.0.63\armaz-01",
                     "Reposiá∆o", "\\10.10.0.189\reposicao"
                     
     DROP-DOWN-LIST
     SIZE 16 BY 1 NO-UNDO.

DEFINE VARIABLE fi-cod-canal-venda AS INTEGER FORMAT ">>9":U INITIAL 0 
     LABEL "Canal Venda" 
     VIEW-AS FILL-IN 
     SIZE 5 BY .87 NO-UNDO.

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

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY br-ped-item FOR 
      tt-ped-item SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE br-ped-item
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS br-ped-item w-window _FREEFORM
  QUERY br-ped-item NO-LOCK DISPLAY
      tt-ped-item.sel          COLUMN-LABEL "Sel"               WIDTH 5 VIEW-AS TOGGLE-BOX
      tt-ped-item.cod-estabel  COLUMN-LABEL "Estab." 
      tt-ped-item.nr-pedcli    COLUMN-LABEL "Pedido"            WIDTH 14
      tt-ped-item.nr-sequencia COLUMN-LABEL "Seq.!Ped."         WIDTH 6
      tt-ped-item.tp-pedido    COLUMN-LABEL "Tipo!Pedido"       WIDTH 6
      tt-ped-item.tp-unidade   COLUMN-LABEL "Unidade"                      WIDTH 18
      tt-ped-item.id           COLUMN-LABEL "ID"
      tt-ped-item.nome-abrev   COLUMN-LABEL "Cliente"           WIDTH 14 FORMAT "x(30)"
      tt-ped-item.no-ab-reppri COLUMN-LABEL "Representante"     WIDTH 14 FORMAT "x(30)"
      tt-ped-item.nr-ord-prod  COLUMN-LABEL "OP Pedido"         WIDTH 20 FORMAT "x(30)"
      tt-ped-item.it-codigo    COLUMN-LABEL "Item"              WIDTH 16
      tt-ped-item.desc-item    COLUMN-LABEL "Descriá∆o"         WIDTH 35 FORMAT "x(60)"
      tt-ped-item.qt-pedida    COLUMN-LABEL "Quantidade"                 
      tt-ped-item.vl-tot-it    COLUMN-LABEL "Preáo"                 
      tt-ped-item.dt-entrega   COLUMN-LABEL "Data Entrega"
      tt-ped-item.nr-embalagem-etq COLUMN-LABEL "Volume"
      tt-ped-item.qt-etiqueta  COLUMN-LABEL "Qtde!Etiq."
          ENABLE
          tt-ped-item.sel
          tt-ped-item.nr-embalagem-etq
          tt-ped-item.qt-etiqueta
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS MULTIPLE SIZE 186 BY 27
         FONT 4 ROW-HEIGHT-CHARS .88.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME F-Main
     fi-dt-entrega-ini AT ROW 1.17 COL 140.87 WIDGET-ID 440
     fi-dt-entrega-fim AT ROW 1.17 COL 168 NO-LABEL WIDGET-ID 438
     fi-nome-abrev AT ROW 1.77 COL 12.88 COLON-ALIGNED WIDGET-ID 394
     fi-dt-emissao AT ROW 1.77 COL 46 COLON-ALIGNED WIDGET-ID 400
     fi-nr-pedcli-ini AT ROW 2.13 COL 144.12 WIDGET-ID 444
     fi-nr-pedcli-fim AT ROW 2.13 COL 168 NO-LABEL WIDGET-ID 442
     fi-nr-ped-cli AT ROW 2.77 COL 12.88 COLON-ALIGNED WIDGET-ID 396
     fi-nat-operacao AT ROW 2.77 COL 46 COLON-ALIGNED WIDGET-ID 402
     fi-no-ab-reppri-ini AT ROW 3.07 COL 144 WIDGET-ID 430
     fi-no-ab-reppri-fim AT ROW 3.07 COL 168 NO-LABEL WIDGET-ID 428
     fi-cod-estabel AT ROW 3.77 COL 12.88 COLON-ALIGNED WIDGET-ID 398
     fi-cod-canal-venda AT ROW 3.77 COL 46 COLON-ALIGNED WIDGET-ID 404
     fi-tp-pedido-ini AT ROW 4.03 COL 148.75 WIDGET-ID 446
     fi-tp-pedido-fim AT ROW 4.03 COL 168 NO-LABEL WIDGET-ID 412
     fi-unidade-ini AT ROW 5 COL 140 WIDGET-ID 476
     fi-unidade-fim AT ROW 5 COL 167.88 NO-LABEL WIDGET-ID 474
     bt-atualizar AT ROW 5 COL 183.63 WIDGET-ID 436
     br-ped-item AT ROW 6.77 COL 2 WIDGET-ID 200
     bt-marcar AT ROW 34.27 COL 2 WIDGET-ID 416
     bt-liberar AT ROW 34.27 COL 16 WIDGET-ID 414
     bt-devolver AT ROW 34.27 COL 30 WIDGET-ID 460
     bt-retornar-pcp AT ROW 34.27 COL 44.13 WIDGET-ID 462
     cb-impressora AT ROW 34.27 COL 64.88 COLON-ALIGNED WIDGET-ID 464
     bt-imprimir AT ROW 34.27 COL 83.25 WIDGET-ID 466
     bt-ok AT ROW 34.27 COL 176 WIDGET-ID 406
     RECT-24 AT ROW 1.3 COL 2.25 WIDGET-ID 392
     IMAGE-7 AT ROW 1.17 COL 161.88 WIDGET-ID 454
     IMAGE-8 AT ROW 1.17 COL 165 WIDGET-ID 456
     IMAGE-31 AT ROW 4.03 COL 161.88 WIDGET-ID 448
     IMAGE-32 AT ROW 4.03 COL 165 WIDGET-ID 418
     IMAGE-33 AT ROW 2.13 COL 161.88 WIDGET-ID 450
     IMAGE-34 AT ROW 2.13 COL 165 WIDGET-ID 452
     IMAGE-35 AT ROW 3.07 COL 161.88 WIDGET-ID 432
     IMAGE-36 AT ROW 3.07 COL 165 WIDGET-ID 434
     IMAGE-39 AT ROW 5 COL 161.75 WIDGET-ID 478
     IMAGE-40 AT ROW 5 COL 164.88 WIDGET-ID 480
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COLUMN 1 ROW 1
         SIZE 188.14 BY 35.25
         FONT 4 WIDGET-ID 100.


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
         HEIGHT             = 34.27
         WIDTH              = 189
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
/* SETTINGS FOR FRAME F-Main
   FRAME-NAME                                                           */
/* BROWSE-TAB br-ped-item bt-atualizar F-Main */
ASSIGN 
       br-ped-item:POPUP-MENU IN FRAME F-Main             = MENU POPUP-MENU-br-ped-item:HANDLE.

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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE br-ped-item
/* Query rebuild information for BROWSE br-ped-item
     _START_FREEFORM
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

    br-ped-item:WIDTH-PIXELS  IN FRAME f-main = CURRENT-WINDOW:WIDTH-PIXELS  - 30.
    br-ped-item:HEIGHT-PIXELS IN FRAME f-main = CURRENT-WINDOW:HEIGHT-PIXELS - 170.

    bt-liberar     :ROW IN FRAME f-main = CURRENT-WINDOW:HEIGHT - 0.50.
    bt-devolver    :ROW IN FRAME f-main = CURRENT-WINDOW:HEIGHT - 0.50.
    bt-marcar      :ROW IN FRAME f-main = CURRENT-WINDOW:HEIGHT - 0.50.
    bt-imprimir    :ROW IN FRAME f-main = CURRENT-WINDOW:HEIGHT - 0.50.
    bt-retornar-pcp:ROW IN FRAME f-main = CURRENT-WINDOW:HEIGHT - 0.50.
    bt-ok          :ROW IN FRAME f-main = CURRENT-WINDOW:HEIGHT - 0.50.
    cb-impressora  :ROW IN FRAME f-main = CURRENT-WINDOW:HEIGHT - 0.50.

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

    /*
    FOR EACH tt-ped-item WHERE
             tt-ped-item.nome-abrev   = INPUT BROWSE {&browse-name} tt-ped-item.nome-abrev   AND
             tt-ped-item.nr-pedcli    = INPUT BROWSE {&browse-name} tt-ped-item.nr-pedcli    AND
             tt-ped-item.nr-sequencia = INPUT BROWSE {&browse-name} tt-ped-item.nr-sequencia EXCLUSIVE-LOCK:

        ASSIGN tt-ped-item.sel = INPUT BROWSE {&browse-name} tt-ped-item.sel.
            
    END.

    br-ped-item:REFRESH() IN FRAME f-main.
    */
    
END.

On 'LEAVE':U Of tt-ped-item.nr-embalagem-etq In Browse {&browse-name}
DO:

    IF INPUT BROWSE {&browse-name} tt-ped-item.nr-embalagem-etq <> tt-ped-item.nr-embalagem-etq THEN DO:

        FIND FIRST es-ped-item-fat WHERE
                   es-ped-item-fat.nome-abrev   = tt-ped-item.nome-abrev   AND
                   es-ped-item-fat.nr-pedcli    = tt-ped-item.nr-pedcli    AND
                   es-ped-item-fat.nr-sequencia = tt-ped-item.nr-sequencia NO-ERROR.
    
        IF AVAIL es-ped-item-fat THEN DO:
        
            ASSIGN es-ped-item-fat.nr-embalagem-etq = INPUT BROWSE {&browse-name} tt-ped-item.nr-embalagem-etq.
    
        END.
    
    END.

END.

On 'LEAVE':U Of tt-ped-item.qt-etiqueta In Browse {&browse-name}
DO:

    IF INPUT BROWSE {&browse-name} tt-ped-item.qt-etiqueta <> tt-ped-item.qt-etiqueta THEN DO:
    
        FIND FIRST es-ped-item-fat WHERE
                   es-ped-item-fat.nome-abrev   = tt-ped-item.nome-abrev   AND
                   es-ped-item-fat.nr-pedcli    = tt-ped-item.nr-pedcli    AND
                   es-ped-item-fat.nr-sequencia = tt-ped-item.nr-sequencia NO-ERROR.
    
        IF AVAIL es-ped-item-fat THEN DO:
        
            ASSIGN es-ped-item-fat.qt-etiqueta = INPUT BROWSE {&browse-name} tt-ped-item.qt-etiqueta.
    
        END.

    END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL br-ped-item w-window
ON MOUSE-SELECT-CLICK OF br-ped-item IN FRAME F-Main
DO:

    IF AVAIL tt-ped-item THEN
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

    IF tt-ped-item.liberado THEN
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
               tt-ped-item.vl-tot-it   :BGCOLOR  IN BROWSE br-ped-item = 2 
               tt-ped-item.dt-entrega  :BGCOLOR  IN BROWSE br-ped-item = 2
               tt-ped-item.nr-embalagem-etq:BGCOLOR  IN BROWSE br-ped-item = 2     
               tt-ped-item.qt-etiqueta :BGCOLOR  IN BROWSE br-ped-item = 2
        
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
               tt-ped-item.vl-tot-it   :FGCOLOR  IN BROWSE br-ped-item = 15 
               tt-ped-item.dt-entrega  :FGCOLOR  IN BROWSE br-ped-item = 15
               tt-ped-item.nr-embalagem-etq:FGCOLOR  IN BROWSE br-ped-item = 15
               tt-ped-item.qt-etiqueta :FGCOLOR  IN BROWSE br-ped-item = 15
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


&Scoped-define SELF-NAME bt-devolver
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-devolver w-window
ON CHOOSE OF bt-devolver IN FRAME F-Main /* Tirar Separaá∆o */
DO:

    FOR EACH tt-ped-item WHERE
             tt-ped-item.sel NO-LOCK:

        FOR FIRST es-ped-item-fat OF tt-ped-item EXCLUSIVE-LOCK:

            ASSIGN es-ped-item-fat.liberado = NO.
            
        END.

    END.

    RUN pi-atualizar.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-imprimir
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-imprimir w-window
ON CHOOSE OF bt-imprimir IN FRAME F-Main /* Imprimir */
DO:

    DEF VAR i-cont   AS INT NO-UNDO.
    DEF VAR i-volume AS INT NO-UNDO.
    
    IF INPUT FRAME f-main cb-impressora = "" THEN DO:
    
        RUN utp/ut-msgs.p (INPUT "show":U, 
                           INPUT 17006, 
                           INPUT 'Etiqueta~~ Necess†rio informar uma Impressora!').
                           
        RETURN "NOK".
    
    END.
    
    RUN utp/ut-acomp.p PERSISTENT SET h-acomp.
    RUN pi-inicializar in h-acomp (INPUT "Imprimindo").


    FOR EACH tt-ped-item WHERE
             tt-ped-item.nr-embalagem-etq <> 0 AND
             tt-ped-item.sel               NO-LOCK,
        FIRST emitente WHERE
              emitente.nome-abrev = tt-ped-item.nome-abrev  NO-LOCK
        BREAK BY tt-ped-item.nr-embalagem:
        
        IF FIRST-OF (tt-ped-item.nr-embalagem) THEN DO:
        
            i-volume = tt-ped-item.nr-embalagem-etq - 1.
        
            REPEAT i-cont = 1 TO tt-ped-item.qt-etiqueta:
            
                ASSIGN i-volume = i-volume + 1.
            
                RUN pi-acompanhar IN h-acomp (INPUT "Etiqueta: " + string(i-cont) + "/" + string(tt-ped-item.qt-etiqueta)).
        
                RUN esp/esft4002-etiqueta.p (tt-ped-item.nr-pedcli,
                                             i-volume,
                                             emitente.nome-emit,
                                             tt-ped-item.desc-item,
                                             tt-ped-item.it-codigo,
                                             tt-ped-item.nr-ord-prod,
                                             INPUT FRAME f-main cb-impressora).
                                             
            END.                                 
                                             
        END.                                     

    END.
    
    RUN pi-finalizar IN h-acomp.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-liberar
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-liberar w-window
ON CHOOSE OF bt-liberar IN FRAME F-Main /* Liberar Separaá∆o */
DO:

    FOR EACH tt-ped-item WHERE
             tt-ped-item.sel NO-LOCK:

        FOR FIRST es-ped-item-fat OF tt-ped-item EXCLUSIVE-LOCK:

            ASSIGN es-ped-item-fat.liberado = YES.
            
        END.

    END.

    RUN pi-atualizar.
  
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


&Scoped-define SELF-NAME bt-retornar-pcp
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-retornar-pcp w-window
ON CHOOSE OF bt-retornar-pcp IN FRAME F-Main /* Retornar PCP */
DO:

    run utp/ut-msgs.p (input "show":U,
                       input 27100,
                       input "Retonar PCP~~Confirma retorno para o PCP ?").

    IF RETURN-VALUE <> "YES" THEN
        RETURN "NOK".

    FOR EACH tt-ped-item WHERE
             tt-ped-item.sel NO-LOCK:

       IF CAN-FIND (FIRST es-ped-item-embal WHERE
                           es-ped-item-embal.nome-abrev   = tt-ped-item.nome-abrev  AND
                           es-ped-item-embal.nr-pedcli     = tt-ped-item.nr-pedcli  AND
                           es-ped-item-embal.nr-sequencia   = tt-ped-item.nr-sequencia) THEN DO:

            RUN utp/ut-msgs.p (INPUT "show":U, 
                               INPUT 17006, 
                               INPUT 'Retonar PCP~~ Pedido ' + tt-ped-item.nr-pedcli + ' j† existe embalagem para o Pedido n∆o Ç poss°vel devolver para o PCP!').

            RETURN "NOK".

        END.

        FOR FIRST es-ped-item-fat OF tt-ped-item EXCLUSIVE-LOCK:

            DELETE es-ped-item-fat.
            
        END.

    END.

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
                       &campo=fi-no-ab-reppri-fim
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
          fi-unidade-fim cb-impressora 
      WITH FRAME F-Main IN WINDOW w-window.
  ENABLE RECT-24 IMAGE-7 IMAGE-8 IMAGE-31 IMAGE-32 IMAGE-33 IMAGE-34 IMAGE-35 
         IMAGE-36 IMAGE-39 IMAGE-40 fi-dt-entrega-ini fi-dt-entrega-fim 
         fi-nr-pedcli-ini fi-nr-pedcli-fim fi-no-ab-reppri-ini 
         fi-no-ab-reppri-fim fi-tp-pedido-ini fi-tp-pedido-fim fi-unidade-ini 
         fi-unidade-fim bt-atualizar br-ped-item bt-marcar bt-liberar 
         bt-devolver bt-retornar-pcp cb-impressora bt-imprimir bt-ok 
      WITH FRAME F-Main IN WINDOW w-window.
  {&OPEN-BROWSERS-IN-QUERY-F-Main}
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

  {utp/ut9000.i "esft4002" "2.00.00.000"}

  /* Dispatch standard ADM method.                             */
  RUN dispatch IN THIS-PROCEDURE ( INPUT 'initialize':U ) .

  fi-no-ab-reppri-ini:load-mouse-pointer("image/lupa.cur":u) IN FRAME f-main.
  fi-no-ab-reppri-fim:load-mouse-pointer("image/lupa.cur":u) IN FRAME f-main.
  fi-unidade-ini     :load-mouse-pointer("image/lupa.cur":u) IN FRAME f-main.
  fi-unidade-fim     :load-mouse-pointer("image/lupa.cur":u) IN FRAME f-main.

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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-atualizar w-window 
PROCEDURE pi-atualizar :

DEF VAR i-id     AS INT NO-UNDO.
DEF VAR l-tem-op AS LOG NO-UNDO.
DEF BUFFER b-ped-item-fat FOR es-ped-item-fat.
DEF BUFFER b-tt-ped-item  FOR tt-ped-item. 
DEF BUFFER b-item         FOR item.

RUN utp/ut-acomp.p PERSISTENT SET h-acomp.
RUN pi-inicializar in h-acomp (INPUT "Processando").

EMPTY TEMP-TABLE tt-ped-item.
EMPTY TEMP-TABLE tt-ord-prod.

FOR LAST b-ped-item-fat USE-INDEX ch-id NO-LOCK:
END.
IF AVAIL b-ped-item-fat THEN ASSIGN i-id = b-ped-item-fat.id.
ELSE ASSIGN i-id = 0.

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
    BREAK BY ped-item.dt-entrega:

    RUN pi-acompanhar IN h-acomp (INPUT "Pedido: " + ped-item.nr-pedcli + " - " + ped-item.it-codigo).

    ASSIGN l-tem-op = FALSE.
           
    FOR EACH ord-prod WHERE
             ord-prod.nome-abrev   = ped-item.nome-abrev   AND
             ord-prod.nr-pedido    = ped-item.nr-pedcli    AND
             ord-prod.nr-sequencia = ped-item.nr-sequencia NO-LOCK,
        FIRST b-item WHERE
              b-item.it-codigo = ord-prod.it-codigo NO-LOCK
        BREAK BY ord-prod.nr-ord-prod:
        
        FIND FIRST es-integracao-param-atrib 
            WHERE es-integracao-param-atrib.id = 26 
            AND es-integracao-param-atrib.chave-atributo = "linha_valida" 
            no-lock no-error.
         
        IF NOT AVAIL es-integracao-param-atrib THEN DO:
            MESSAGE 'Necess†rio o cadastro das linhas v†lidas no programa es253c01' VIEW-AS ALERT-BOX ERROR.    
            LEAVE. 
        END.
        ELSE DO:
            IF NOT CAN-DO (es-integracao-param-atrib.valor, STRING(ord-prod.nr-linha)) THEN NEXT.
        END.    

        ASSIGN l-tem-op = TRUE.

        CREATE tt-ped-item.
        BUFFER-COPY ped-item TO tt-ped-item.

        ASSIGN tt-ped-item.id               = es-ped-item-fat.id
               tt-ped-item.liberado         = es-ped-item-fat.liberado
               tt-ped-item.cod-estabel      = ped-venda.cod-estabel
               tt-ped-item.no-ab-reppri     = ped-venda.no-ab-reppri
               tt-ped-item.dt-emissao       = ped-venda.dt-emissao
               tt-ped-item.cod-canal-venda  = ped-venda.cod-canal-venda
               tt-ped-item.tp-pedido        = ped-venda.tp-pedido
               tt-ped-item.nr-embalagem-etq = es-ped-item-fat.nr-embalagem-etq
               tt-ped-item.qt-etiqueta      = es-ped-item-fat.qt-etiqueta.

        FIND FIRST es-segmento WHERE
                   es-segmento.nr-segmento = INT(ped-venda.tp-pedido) NO-LOCK NO-ERROR.
        IF AVAIL es-segmento THEN
            ASSIGN tt-ped-item.tp-unidade = es-segmento.unidade.

        ASSIGN tt-ped-item.nr-ord-prod = STRING(ord-prod.nr-ord-prod)
               tt-ped-item.it-codigo   = ord-prod.it-codigo
               tt-ped-item.desc-item   = b-item.desc-item
               tt-ped-item.qt-pedida   = ord-prod.qt-ordem.

        IF ord-prod.it-codigo = ped-item.it-codigo THEN
            ASSIGN tt-ped-item.id-item-pai = 0.
        
        CREATE tt-ord-prod.
        BUFFER-COPY ord-prod TO tt-ord-prod.  

    END. /* FOR EACH ord-prod */

    IF l-tem-op = FALSE THEN DO:
        CREATE tt-ped-item.
        BUFFER-COPY ped-item TO tt-ped-item.

        ASSIGN tt-ped-item.id               = es-ped-item-fat.id
               tt-ped-item.liberado         = es-ped-item-fat.liberado
               tt-ped-item.cod-estabel      = ped-venda.cod-estabel
               tt-ped-item.no-ab-reppri     = ped-venda.no-ab-reppri
               tt-ped-item.dt-emissao       = ped-venda.dt-emissao
               tt-ped-item.cod-canal-venda  = ped-venda.cod-canal-venda
               tt-ped-item.tp-pedido        = ped-venda.tp-pedido
               tt-ped-item.nr-embalagem-etq = es-ped-item-fat.nr-embalagem-etq
               tt-ped-item.qt-etiqueta      = es-ped-item-fat.qt-etiqueta.

        FIND FIRST es-segmento WHERE
                   es-segmento.nr-segmento = INT(ped-venda.tp-pedido) NO-LOCK NO-ERROR.
        IF AVAIL es-segmento THEN
            ASSIGN tt-ped-item.tp-unidade = es-segmento.unidade.

        ASSIGN tt-ped-item.nr-ord-prod = ""
               tt-ped-item.desc-item   = ITEM.desc-item
               tt-ped-item.qt-pedida   = 0.
    END.

END. /* FOR EACH ped-item */

{&open-query-br-ped-item}

RUN pi-finalizar IN h-acomp.
    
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
  {src/adm/template/snd-list.i "tt-ped-item"}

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

