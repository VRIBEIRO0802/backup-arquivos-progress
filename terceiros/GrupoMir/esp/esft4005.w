&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI ADM1
&ANALYZE-RESUME
/* Connected Databases 
          mgcad            PROGRESS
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
{include/i-prgvrs.i esft4005 2.00.00.000}

/* Chamada a include do gerenciador de licencas. Necessario alterar os parametros */
/* */
/* <programa>:  Informar qual o nome do programa.                                 */
/* <modulo>:  Informar qual o modulo a qual o programa pertence.                  */

&IF "{&EMSFND_VERSION}" >= "1.00" &THEN
    {include/i-license-manager.i <programa> <modulo>}
&ENDIF

/* Create an unnamed pool to store all the widgets created 
     by this procedure. This is a good default which assures
     that this procedure's triggers and internal procedures 
     will execute in this procedure's storage, and that proper
     cleanup will occur on deletion of the procedure. */

CREATE WIDGET-POOL.

/* *************************** Definitions  ************************** */

{cdp/cdcfgdis.i}      /* Pre-processadores EMS 2.02 - Distribuicao */
{ftp/ftapi509.i}      /* Definicoes */
{utp/ut-glob.i}       /* Globais ---*/
{cdp/cd0667.i}        /* tt-erro ---*/
{cdp/cd0667.i -aux}   /* tt-erro-aux ---*/
{eqp/eq9999.i}        /* Variaveis utilizadas pelo include EQ9999.I1 */
{scbo/bosc008calc.i}  /* Definicao de temp-tables fretes */
{ftp/ft4015.i1}       /* Definicao da temp-table tt-documentos    */
{exp/ex4330.i}        /* Definicao da Temp-Table tt-ex4330-retorno */
{dibo/bodi317sd.i1}   /* Definicao Temp-tables: tt-itens-devol, ... */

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
    FIELD nr-ord-prod     AS INT
    FIELD desc-item       AS CHAR
    FIELD liberado        AS LOG
    FIELD separado        AS LOG
    FIELD cod-canal-venda AS INT
    FIELD tp-pedido       AS CHAR
    FIELD qt-separada     AS DEC
    FIELD vl-disp-fat     AS DEC
    FIELD vl-sald-ped     AS DEC
    FIELD vl-faturado     AS DEC.

DEFINE TEMP-TABLE tt-ped-item-embal LIKE es-ped-item-embal
    FIELD desc-embalagem AS CHAR.

DEFINE TEMP-TABLE tt-embarque LIKE es-embarque-fat
    FIELD sel             AS LOG
    FIELD c-situacao      AS CHAR
    FIELD vl-embarque     AS DEC
    FIELD cod-cliente     AS INT
    FIELD no-ab-reppri    AS CHAR
    FIELD desc-unidade    AS CHAR FORMAT "x(60)"
    FIELD resp-frete      AS CHAR FORMAT "x(20)"
    FIELD sit-faturam     AS CHAR
    FIELD AM              AS INT
    FIELD CX              AS INT
    FIELD EN              AS INT
    FIELD GR              AS INT
    FIELD PA              AS INT
    FIELD BO              AS INT
    FIELD nota-fiscal     AS CHAR
    FIELD observacoes     AS CHAR FORMAT "x(250)".

DEFINE VARIABLE h-acomp AS HANDLE NO-UNDO.

DEFINE VARIABLE i-aux             AS INTEGER NO-UNDO.
DEFINE VARIABLE da-aux            AS DATE    NO-UNDO.
DEFINE VARIABLE l-dia-util        AS LOGICAL NO-UNDO.
DEFINE VARIABLE da-entrega        AS DATE    NO-UNDO.
DEFINE VARIABLE c_lista_sit       AS CHAR    NO-UNDO.
DEFINE VARIABLE v_des_lin_transp  AS CHAR    NO-UNDO.
DEFINE VARIABLE c-status          AS CHAR    NO-UNDO.
DEFINE VARIABLE c-lista-depos     AS CHAR    NO-UNDO.

DEFINE VARIABLE d-cdd-embarq      LIKE embarque.cdd-embarq.
DEFINE VARIABLE c-cod-estabel     AS CHAR    NO-UNDO.
DEFINE VARIABLE c-serie           AS CHAR    NO-UNDO.
DEFINE VARIABLE da-dt-emis-nota   AS DATE    NO-UNDO.
DEFINE VARIABLE da-dt-base-dup    AS DATE    NO-UNDO.
DEFINE VARIABLE da-dt-prvenc      AS DATE    NO-UNDO.
DEFINE VARIABLE c-observa-nota    AS CHAR    NO-UNDO.

DEF VAR i-seq AS INT NO-UNDO.

def NEW global shared var gr-embarque as rowid no-undo.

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
&Scoped-define INTERNAL-TABLES tt-ped-item-embal tt-embarque it-pre-fat

/* Definitions for BROWSE br-embalagem                                  */
&Scoped-define FIELDS-IN-QUERY-br-embalagem tt-ped-item-embal.nome-abrev tt-ped-item-embal.nr-pedcli tt-ped-item-embal.cdd-embarq tt-ped-item-embal.nr-embalagem tt-ped-item-embal.sigla-emb tt-ped-item-embal.desc-embalagem tt-ped-item-embal.largura tt-ped-item-embal.altura tt-ped-item-embal.comprimento tt-ped-item-embal.peso-emb   
&Scoped-define ENABLED-FIELDS-IN-QUERY-br-embalagem   
&Scoped-define SELF-NAME br-embalagem
&Scoped-define QUERY-STRING-br-embalagem FOR EACH tt-ped-item-embal WHERE                                  tt-ped-item-embal.nome-abrev = tt-ped-item.nome-abrev AND                                  tt-ped-item-embal.nr-pedcli  = tt-ped-item.nr-pedcli
&Scoped-define OPEN-QUERY-br-embalagem OPEN QUERY {&SELF-NAME} FOR EACH tt-ped-item-embal WHERE                                  tt-ped-item-embal.nome-abrev = tt-ped-item.nome-abrev AND                                  tt-ped-item-embal.nr-pedcli  = tt-ped-item.nr-pedcli.
&Scoped-define TABLES-IN-QUERY-br-embalagem tt-ped-item-embal
&Scoped-define FIRST-TABLE-IN-QUERY-br-embalagem tt-ped-item-embal


/* Definitions for BROWSE br-embarque                                   */
&Scoped-define FIELDS-IN-QUERY-br-embarque tt-embarque.sel tt-embarque.cdd-embarq tt-embarque.nr-seq-embarq tt-embarque.cod-anexo tt-embarque.c-situacao tt-embarque.cod-cliente tt-embarque.nome-abrev tt-embarque.nr-pedcli tt-embarque.dt-embarque tt-embarque.no-ab-reppri tt-embarque.desc-unidade tt-embarque.usuario tt-embarque.nome-transp tt-embarque.placa tt-embarque.motorista tt-embarque.resp-frete tt-embarque.sit-faturam tt-embarque.AM tt-embarque.CX tt-embarque.EN tt-embarque.GR tt-embarque.PA tt-embarque.BO tt-embarque.peso-bru-tot tt-embarque.peso-liq-tot tt-embarque.volume tt-embarque.vl-embarque tt-embarque.nota-fiscal tt-embarque.observacoes   
&Scoped-define ENABLED-FIELDS-IN-QUERY-br-embarque tt-embarque.sel   
&Scoped-define ENABLED-TABLES-IN-QUERY-br-embarque tt-embarque
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-br-embarque tt-embarque
&Scoped-define SELF-NAME br-embarque
&Scoped-define QUERY-STRING-br-embarque FOR EACH tt-embarque
&Scoped-define OPEN-QUERY-br-embarque OPEN QUERY {&SELF-NAME} FOR EACH tt-embarque.
&Scoped-define TABLES-IN-QUERY-br-embarque tt-embarque
&Scoped-define FIRST-TABLE-IN-QUERY-br-embarque tt-embarque


/* Definitions for BROWSE br-narrativa-item                             */
&Scoped-define FIELDS-IN-QUERY-br-narrativa-item it-pre-fat.it-codigo it-pre-fat.narrativa   
&Scoped-define ENABLED-FIELDS-IN-QUERY-br-narrativa-item it-pre-fat.narrativa   
&Scoped-define ENABLED-TABLES-IN-QUERY-br-narrativa-item it-pre-fat
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-br-narrativa-item it-pre-fat
&Scoped-define SELF-NAME br-narrativa-item
&Scoped-define QUERY-STRING-br-narrativa-item FOR EACH it-pre-fat WHERE                                  it-pre-fat.cdd-embarq = tt-embarque.cdd-embarq
&Scoped-define OPEN-QUERY-br-narrativa-item OPEN QUERY {&SELF-NAME} FOR EACH it-pre-fat WHERE                                  it-pre-fat.cdd-embarq = tt-embarque.cdd-embarq.
&Scoped-define TABLES-IN-QUERY-br-narrativa-item it-pre-fat
&Scoped-define FIRST-TABLE-IN-QUERY-br-narrativa-item it-pre-fat


/* Definitions for FRAME F-Main                                         */
&Scoped-define OPEN-BROWSERS-IN-QUERY-F-Main ~
    ~{&OPEN-QUERY-br-embalagem}~
    ~{&OPEN-QUERY-br-embarque}

/* Definitions for FRAME f-narrativa-item                               */
&Scoped-define OPEN-BROWSERS-IN-QUERY-f-narrativa-item ~
    ~{&OPEN-QUERY-br-narrativa-item}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS IMAGE-7 IMAGE-8 IMAGE-33 IMAGE-34 bt-ft4001 ~
IMAGE-37 IMAGE-38 fi-dt-embarq-ini fi-dt-embarq-fim fi-nr-pedcli-ini ~
bt-narrativa-item fi-nr-pedcli-fim fi-cdd-embarq-ini fi-cdd-embarq-fim ~
bt-atualizar tg-efetivados br-embarque bt-ok bt-marcar bt-observa-nota ~
bt-fotos bt-calculo 
&Scoped-Define DISPLAYED-OBJECTS fi-dt-embarq-ini fi-dt-embarq-fim ~
fi-nr-pedcli-ini fi-nr-pedcli-fim fi-cdd-embarq-ini fi-cdd-embarq-fim ~
tg-efetivados 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VARIABLE w-window AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON bt-atualizar 
     IMAGE-UP FILE "image/toolbar/im-relo.bmp":U
     IMAGE-INSENSITIVE FILE "image/toolbar/ii-relo.bmp":U
     LABEL "Atualizar" 
     SIZE 5 BY 1.3 TOOLTIP "Atualizar".

DEFINE BUTTON bt-calculo AUTO-GO  NO-FOCUS
     LABEL "Gerar NF" 
     SIZE 15 BY 1.

DEFINE BUTTON bt-embalagem AUTO-GO 
     LABEL "Embalagem" 
     SIZE 15 BY 1.

DEFINE BUTTON bt-embarques AUTO-GO 
     LABEL "Embarques" 
     SIZE 15 BY 1.

DEFINE BUTTON bt-fotos AUTO-GO 
     LABEL "Fotos Embarque" 
     SIZE 15 BY 1.

DEFINE BUTTON bt-ft4001 AUTO-GO  NO-FOCUS
     LABEL "FT4001" 
     SIZE 15 BY 1.

DEFINE BUTTON bt-marcar AUTO-GO 
     LABEL "Marcar/Desmarcar" 
     SIZE 15 BY 1.

DEFINE BUTTON bt-narrativa-item AUTO-GO  NO-FOCUS
     LABEL "Narrativa Item" 
     SIZE 15 BY 1.

DEFINE BUTTON bt-observa-nota AUTO-GO  NO-FOCUS
     LABEL "Observaá∆o NF" 
     SIZE 15 BY 1.

DEFINE BUTTON bt-ok AUTO-GO 
     LABEL "Sair" 
     SIZE 12 BY 1.

DEFINE VARIABLE fi-cdd-embarq-fim AS DECIMAL FORMAT ">>>>>>>>>>>>>>>>>9":U INITIAL 999999999999999999 
     VIEW-AS FILL-IN 
     SIZE 12 BY .87 NO-UNDO.

DEFINE VARIABLE fi-cdd-embarq-ini AS DECIMAL FORMAT ">>>>>>>>>>>>>>>>>9":U INITIAL 0 
     LABEL "Embarque" 
     VIEW-AS FILL-IN 
     SIZE 12 BY .87 NO-UNDO.

DEFINE VARIABLE fi-dt-embarq-fim AS DATE FORMAT "99/99/9999":U INITIAL 12/31/9999 
     VIEW-AS FILL-IN 
     SIZE 11 BY .87 NO-UNDO.

DEFINE VARIABLE fi-dt-embarq-ini AS DATE FORMAT "99/99/9999":U INITIAL 01/01/001 
     LABEL "Data Embarque" 
     VIEW-AS FILL-IN 
     SIZE 11 BY .87 NO-UNDO.

DEFINE VARIABLE fi-nr-pedcli-fim AS CHARACTER FORMAT "X(12)":U INITIAL "ZZZZZZZZZZZZ" 
     VIEW-AS FILL-IN 
     SIZE 12 BY .87 NO-UNDO.

DEFINE VARIABLE fi-nr-pedcli-ini AS CHARACTER FORMAT "X(12)":U 
     LABEL "Pedido" 
     VIEW-AS FILL-IN 
     SIZE 12 BY .87 NO-UNDO.

DEFINE IMAGE IMAGE-33
     FILENAME "image\im-fir":U
     SIZE 3 BY .87.

DEFINE IMAGE IMAGE-34
     FILENAME "image\im-las":U
     SIZE 3 BY .87.

DEFINE IMAGE IMAGE-37
     FILENAME "image\im-fir":U
     SIZE 3 BY .87.

DEFINE IMAGE IMAGE-38
     FILENAME "image\im-las":U
     SIZE 3 BY .87.

DEFINE IMAGE IMAGE-7
     FILENAME "image\im-fir":U
     SIZE 3 BY .87.

DEFINE IMAGE IMAGE-8
     FILENAME "image\im-las":U
     SIZE 3 BY .87.

DEFINE VARIABLE tg-efetivados AS LOGICAL INITIAL no 
     LABEL "Efetivados" 
     VIEW-AS TOGGLE-BOX
     SIZE 11.63 BY .83 NO-UNDO.

DEFINE BUTTON bt-apagar-narra AUTO-GO 
     LABEL "Apagar Todas" 
     SIZE 12 BY 1.

DEFINE BUTTON bt-ok-narrativa 
     LABEL "OK" 
     SIZE 12 BY 1.13.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 155 BY 21.93.

DEFINE BUTTON bt-cancela-observa-nf 
     LABEL "Cancela" 
     SIZE 12 BY 1.13.

DEFINE BUTTON bt-ok-observa-nf 
     LABEL "OK" 
     SIZE 12 BY 1.13.

DEFINE VARIABLE ed-observa-nota AS CHARACTER 
     VIEW-AS EDITOR NO-WORD-WRAP SCROLLBAR-HORIZONTAL SCROLLBAR-VERTICAL
     SIZE 77 BY 4.5 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY br-embalagem FOR 
      tt-ped-item-embal SCROLLING.

DEFINE QUERY br-embarque FOR 
      tt-embarque SCROLLING.

DEFINE QUERY br-narrativa-item FOR 
      it-pre-fat SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE br-embalagem
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS br-embalagem w-window _FREEFORM
  QUERY br-embalagem NO-LOCK DISPLAY
      tt-ped-item-embal.nome-abrev     COLUMN-LABEL "Cliente"     WIDTH 20
      tt-ped-item-embal.nr-pedcli      COLUMN-LABEL "Pedido"      WIDTH 20
      tt-ped-item-embal.cdd-embarq     COLUMN-LABEL "Embarque"    WIDTH 20
      tt-ped-item-embal.nr-embalagem   COLUMN-LABEL "Nr Embal"    WIDTH 10
      tt-ped-item-embal.sigla-emb      COLUMN-LABEL "Embalagem"   WIDTH 20 FORMAT "x(10)"
      tt-ped-item-embal.desc-embalagem COLUMN-LABEL "Descriá∆o"   WIDTH 10
      tt-ped-item-embal.largura        COLUMN-LABEL "Largura"     WIDTH 8
      tt-ped-item-embal.altura         COLUMN-LABEL "Altura"      WIDTH 8
      tt-ped-item-embal.comprimento    COLUMN-LABEL "Comprimento" WIDTH 8
      tt-ped-item-embal.peso-emb       COLUMN-LABEL "Peso"        WIDTH 8
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS MULTIPLE SIZE 186 BY 27.5
         FONT 4 ROW-HEIGHT-CHARS .88.

DEFINE BROWSE br-embarque
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS br-embarque w-window _FREEFORM
  QUERY br-embarque NO-LOCK DISPLAY
      tt-embarque.sel             COLUMN-LABEL "Sel" WIDTH 5 VIEW-AS TOGGLE-BOX
      tt-embarque.cdd-embarq      COLUMN-LABEL "Embarque" WIDTH 15
      tt-embarque.nr-seq-embarq   COLUMN-LABEL "Seq!Emb" WIDTH 5
      tt-embarque.cod-anexo       COLUMN-LABEL "Anexo" WIDTH 5
      tt-embarque.c-situacao      COLUMN-LABEL "Situacao" FORMAT "x(30)" WIDTH 25
      tt-embarque.cod-cliente     COLUMN-LABEL "Cod Cliente" WIDTH 12
      tt-embarque.nome-abrev      COLUMN-LABEL "Cliente" WIDTH 12
      tt-embarque.nr-pedcli       COLUMN-LABEL "Pedido" WIDTH 12   
      tt-embarque.dt-embarque     COLUMN-LABEL "Data!Embarque" WIDTH 10
      tt-embarque.no-ab-reppri    COLUMN-LABEL "Representante" WIDTH 15
      tt-embarque.desc-unidade    COLUMN-LABEL "Unidade" WIDTH 15
      tt-embarque.usuario         COLUMN-LABEL "Usuario" WIDTH 12
      tt-embarque.nome-transp     COLUMN-LABEL "Transp" WIDTH 15
      tt-embarque.placa           COLUMN-LABEL "Placa" WIDTH 12
      tt-embarque.motorista       COLUMN-LABEL "Motorista" WIDTH 20
      tt-embarque.resp-frete      COLUMN-LABEL "Frete" WIDTH 10
      tt-embarque.sit-faturam     COLUMN-LABEL "Faturamento" WIDTH 12
      tt-embarque.AM              COLUMN-LABEL "AM" WIDTH 5
      tt-embarque.CX              COLUMN-LABEL "CX" WIDTH 5
      tt-embarque.EN              COLUMN-LABEL "EN" WIDTH 5
      tt-embarque.GR              COLUMN-LABEL "GR" WIDTH 5
      tt-embarque.PA              COLUMN-LABEL "PA" WIDTH 5
      tt-embarque.BO              COLUMN-LABEL "BO" WIDTH 5
      tt-embarque.peso-bru-tot    COLUMN-LABEL "Peso Bruto" WIDTH 12
      tt-embarque.peso-liq-tot    COLUMN-LABEL "Peso Liq Total" WIDTH 12
      tt-embarque.volume          COLUMN-LABEL "Volume" WIDTH 10
      tt-embarque.vl-embarque     COLUMN-LABEL "Valor!Embarque" WIDTH 15 format "->>>,>>>,>>>,>>9.99"
      tt-embarque.nota-fiscal     COLUMN-LABEL "Nota Fiscal" WIDTH 15
      tt-embarque.observacoes     COLUMN-LABEL "Observacoes" WIDTH 80
        ENABLE
          tt-embarque.sel
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS MULTIPLE SIZE 186 BY 27.5
         FONT 4 ROW-HEIGHT-CHARS .79.

DEFINE BROWSE br-narrativa-item
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS br-narrativa-item w-window _FREEFORM
  QUERY br-narrativa-item DISPLAY
      it-pre-fat.it-codigo
 it-pre-fat.narrativa
     ENABLE 
     it-pre-fat.narrativa
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 153 BY 20
         FONT 4 ROW-HEIGHT-CHARS .79 FIT-LAST-COLUMN.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME F-Main
     bt-ft4001 AT ROW 34.5 COL 47 WIDGET-ID 472
     fi-dt-embarq-ini AT ROW 1.17 COL 1.38 WIDGET-ID 440
     fi-dt-embarq-fim AT ROW 1.17 COL 30.25 NO-LABEL WIDGET-ID 438
     fi-nr-pedcli-ini AT ROW 2.2 COL 6.25 WIDGET-ID 444
     bt-narrativa-item AT ROW 34.5 COL 32 WIDGET-ID 468
     fi-nr-pedcli-fim AT ROW 2.2 COL 30.25 NO-LABEL WIDGET-ID 442
     fi-cdd-embarq-ini AT ROW 3.27 COL 4.25 WIDGET-ID 448
     fi-cdd-embarq-fim AT ROW 3.27 COL 30.25 NO-LABEL WIDGET-ID 446
     bt-atualizar AT ROW 3.27 COL 43 WIDGET-ID 436
     tg-efetivados AT ROW 4.27 COL 12 WIDGET-ID 474
     bt-embarques AT ROW 5 COL 2 WIDGET-ID 466
     bt-embalagem AT ROW 5 COL 17 WIDGET-ID 428
     br-embarque AT ROW 6.27 COL 2 WIDGET-ID 400
     br-embalagem AT ROW 6.27 COL 2 WIDGET-ID 300
     bt-ok AT ROW 34.27 COL 176 WIDGET-ID 406
     bt-marcar AT ROW 34.5 COL 2 WIDGET-ID 416
     bt-observa-nota AT ROW 34.5 COL 17 WIDGET-ID 470
     bt-fotos AT ROW 34.5 COL 77 WIDGET-ID 430
     bt-calculo AT ROW 34.5 COL 62 WIDGET-ID 412
     IMAGE-7 AT ROW 1.17 COL 24.13 WIDGET-ID 460
     IMAGE-8 AT ROW 1.17 COL 27.25 WIDGET-ID 462
     IMAGE-33 AT ROW 3.27 COL 24.13 WIDGET-ID 456
     IMAGE-34 AT ROW 3.27 COL 27.25 WIDGET-ID 458
     IMAGE-37 AT ROW 2.2 COL 24.13 WIDGET-ID 450
     IMAGE-38 AT ROW 2.2 COL 27.25 WIDGET-ID 452
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COLUMN 1 ROW 1
         SIZE 188.14 BY 35.25
         FONT 4 WIDGET-ID 100.

DEFINE FRAME f-narrativa-item
     br-narrativa-item AT ROW 1.77 COL 3 WIDGET-ID 700
     bt-apagar-narra AT ROW 22 COL 3 WIDGET-ID 426
     bt-ok-narrativa AT ROW 24 COL 2 WIDGET-ID 428
     RECT-3 AT ROW 1.33 COL 2.13 WIDGET-ID 420
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COLUMN 8 ROW 7.25
         SIZE 158 BY 25.5
         FONT 4
         TITLE "Narrativa Item" WIDGET-ID 600.

DEFINE FRAME f-observa-nota
     ed-observa-nota AT ROW 1.37 COL 2.25 NO-LABEL WIDGET-ID 2
     bt-ok-observa-nf AT ROW 6 COL 2 WIDGET-ID 420
     bt-cancela-observa-nf AT ROW 6 COL 14.38 WIDGET-ID 422
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COLUMN 50 ROW 12.75
         SIZE 80 BY 7.25
         FONT 4
         TITLE "Observaá∆o Nota Fiscal" WIDGET-ID 500.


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
         HEIGHT             = 22.77
         WIDTH              = 189.13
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
ASSIGN FRAME f-narrativa-item:FRAME = FRAME F-Main:HANDLE
       FRAME f-observa-nota:FRAME = FRAME F-Main:HANDLE.

/* SETTINGS FOR FRAME F-Main
   FRAME-NAME                                                           */
/* BROWSE-TAB br-embarque bt-embalagem F-Main */
/* BROWSE-TAB br-embalagem br-embarque F-Main */
/* SETTINGS FOR BROWSE br-embalagem IN FRAME F-Main
   NO-ENABLE                                                            */
ASSIGN 
       br-embalagem:HIDDEN  IN FRAME F-Main                = TRUE.

/* SETTINGS FOR BUTTON bt-embalagem IN FRAME F-Main
   NO-ENABLE                                                            */
ASSIGN 
       bt-embalagem:HIDDEN IN FRAME F-Main           = TRUE.

/* SETTINGS FOR BUTTON bt-embarques IN FRAME F-Main
   NO-ENABLE                                                            */
ASSIGN 
       bt-embarques:HIDDEN IN FRAME F-Main           = TRUE.

/* SETTINGS FOR FILL-IN fi-cdd-embarq-fim IN FRAME F-Main
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN fi-cdd-embarq-ini IN FRAME F-Main
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN fi-dt-embarq-fim IN FRAME F-Main
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN fi-dt-embarq-ini IN FRAME F-Main
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN fi-nr-pedcli-fim IN FRAME F-Main
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN fi-nr-pedcli-ini IN FRAME F-Main
   ALIGN-L                                                              */
/* SETTINGS FOR FRAME f-narrativa-item
   NOT-VISIBLE                                                          */
/* BROWSE-TAB br-narrativa-item RECT-3 f-narrativa-item */
ASSIGN 
       FRAME f-narrativa-item:HIDDEN           = TRUE.

/* SETTINGS FOR FRAME f-observa-nota
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME f-observa-nota:HIDDEN           = TRUE.

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(w-window)
THEN w-window:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE br-embalagem
/* Query rebuild information for BROWSE br-embalagem
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH tt-ped-item-embal WHERE
                                 tt-ped-item-embal.nome-abrev = tt-ped-item.nome-abrev AND
                                 tt-ped-item-embal.nr-pedcli  = tt-ped-item.nr-pedcli.
     _END_FREEFORM
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _Where[1]         = "mgesp.es-rep-prod.estado = 1"
     _Query            is OPENED
*/  /* BROWSE br-embalagem */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE br-embarque
/* Query rebuild information for BROWSE br-embarque
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH tt-embarque.
     _END_FREEFORM
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _Where[1]         = "mgesp.es-rep-prod.estado = 1"
     _Query            is OPENED
*/  /* BROWSE br-embarque */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE br-narrativa-item
/* Query rebuild information for BROWSE br-narrativa-item
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH it-pre-fat WHERE
                                 it-pre-fat.cdd-embarq = tt-embarque.cdd-embarq.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE br-narrativa-item */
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
    br-embalagem:HEIGHT-PIXELS IN FRAME f-main = CURRENT-WINDOW:HEIGHT-PIXELS - 180.
    br-embarque :WIDTH-PIXELS  IN FRAME f-main = CURRENT-WINDOW:WIDTH-PIXELS  - 30.
    br-embarque :HEIGHT-PIXELS IN FRAME f-main = CURRENT-WINDOW:HEIGHT-PIXELS - 180.

    bt-observa-nota  :ROW IN FRAME f-main = CURRENT-WINDOW:HEIGHT - 0.50.
    bt-narrativa-item:ROW IN FRAME f-main = CURRENT-WINDOW:HEIGHT - 0.50.
    bt-marcar        :ROW IN FRAME f-main = CURRENT-WINDOW:HEIGHT - 0.50.
    bt-calculo       :ROW IN FRAME f-main = CURRENT-WINDOW:HEIGHT - 0.50.
    bt-ft4001        :ROW IN FRAME f-main = CURRENT-WINDOW:HEIGHT - 0.50.
    bt-fotos         :ROW IN FRAME f-main = CURRENT-WINDOW:HEIGHT - 0.50.
    bt-ok            :ROW IN FRAME f-main = CURRENT-WINDOW:HEIGHT - 0.50.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME br-embarque
&Scoped-define SELF-NAME br-embarque
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL br-embarque w-window
ON ENTRY OF br-embarque IN FRAME F-Main
DO:
  
END.
On 'VALUE-CHANGED':U Of tt-embarque.sel In Browse {&browse-name}
DO:

    ASSIGN tt-embarque.sel = INPUT BROWSE {&browse-name} tt-embarque.sel.
    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME br-narrativa-item
&Scoped-define FRAME-NAME f-narrativa-item
&Scoped-define SELF-NAME br-narrativa-item
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL br-narrativa-item w-window
ON ENTRY OF br-narrativa-item IN FRAME f-narrativa-item
DO:
  
END.

On 'leave':U Of it-pre-fat.narrativa In Browse {&browse-name}
DO:
    FIND CURRENT it-pre-fat EXCLUSIVE-LOCK.

    ASSIGN it-pre-fat.narrativa = INPUT BROWSE {&browse-name} it-pre-fat.narrativa.

    FIND CURRENT it-pre-fat NO-LOCK.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-apagar-narra
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-apagar-narra w-window
ON CHOOSE OF bt-apagar-narra IN FRAME f-narrativa-item /* Apagar Todas */
DO:

    FOR EACH it-pre-fat WHERE
             it-pre-fat.cdd-embarq = tt-embarque.cdd-embarq EXCLUSIVE-LOCK:

        ASSIGN it-pre-fat.narrativa = "".

    END.

    {&open-query-br-narrativa-item}

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME F-Main
&Scoped-define SELF-NAME bt-atualizar
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-atualizar w-window
ON CHOOSE OF bt-atualizar IN FRAME F-Main /* Atualizar */
DO:
    RUN pi-atualizar-embarq.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-calculo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-calculo w-window
ON CHOOSE OF bt-calculo IN FRAME F-Main /* Gerar NF */
DO:

    FOR EACH tt-embarque WHERE
             tt-embarque.sel NO-LOCK,
        FIRST embarque WHERE
              embarque.cdd-embarq = tt-embarque.cdd-embarq NO-LOCK:

        RUN pi-calculo-embarq.
        
    END.
    
    RUN pi-atualizar-embarq.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-observa-nota
&Scoped-define SELF-NAME bt-cancela-observa-nf
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-cancela-observa-nf w-window
ON CHOOSE OF bt-cancela-observa-nf IN FRAME f-observa-nota /* Cancela */
DO:

    FRAME f-observa-nota:VISIBLE     = NO. 
    FRAME f-observa-nota:SENSITIVE   = NO. 
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME F-Main
&Scoped-define SELF-NAME bt-embalagem
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-embalagem w-window
ON CHOOSE OF bt-embalagem IN FRAME F-Main /* Embalagem */
DO:

    ASSIGN BROWSE br-embalagem:SENSITIVE = YES
           BROWSE br-embalagem:VISIBLE   = YES
           BROWSE br-embarque :SENSITIVE = NO
           BROWSE br-embarque :VISIBLE   = NO
           bt-calculo:SENSITIVE          = NO
           bt-fotos  :SENSITIVE          = YES
           bt-fotos  :VISIBLE            = YES
           bt-embalagem:SENSITIVE        = NO
           bt-embarques:SENSITIVE        = YES
           .

    {&open-query-br-embalagem}
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-embarques
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-embarques w-window
ON CHOOSE OF bt-embarques IN FRAME F-Main /* Embarques */
DO:

    ASSIGN BROWSE br-embalagem:SENSITIVE = NO
           BROWSE br-embalagem:VISIBLE   = NO
           BROWSE br-embarque :SENSITIVE = YES
           BROWSE br-embarque :VISIBLE   = YES
           bt-calculo:SENSITIVE          = YES
           bt-fotos  :SENSITIVE          = NO
           bt-embalagem:SENSITIVE        = YES
           bt-embarques:SENSITIVE        = NO
           .


END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-fotos
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-fotos w-window
ON CHOOSE OF bt-fotos IN FRAME F-Main /* Fotos Embarque */
DO:
    /* Codigo original limpo e blindado contra espacos em branco! */
    RUN esp\esft4002-fotos-emb.w (INPUT TRIM(tt-embarque.nome-abrev),
                                  INPUT tt-embarque.nr-pedcli,
                                  INPUT TRIM(STRING(tt-embarque.nr-seq-embarq))).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-ft4001
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-ft4001 w-window
ON CHOOSE OF bt-ft4001 IN FRAME F-Main /* FT4001 */
DO:

    DEF VAR h_ft4001 AS HANDLE NO-UNDO.

    IF AVAIL tt-embarque THEN DO:

    
        FOR FIRST embarque WHERE
                  embarque.cdd-embarq = tt-embarque.cdd-embarq NO-LOCK:

            ASSIGN gr-embarque = ROWID(embarque).

            w-window:sensitive = no. 

            run ftp\ft4001.w persistent set h_ft4001.
        
            run dispatch in h_ft4001 ("initialize").
        
            wait-for close of h_ft4001.
        
            w-window:sensitive = yes. 
            
            FOR FIRST nota-fiscal WHERE
                      nota-fiscal.cdd-embarq = tt-embarque.cdd-embarq EXCLUSIVE-LOCK:
                      
                    ASSIGN nota-fiscal.peso-bru-tot = tt-embarque.peso-bru-tot
                           nota-fiscal.peso-liq-tot = tt-embarque.peso-liq-tot.            
                      
            END.
            
            RELEASE nota-fiscal. 
            
            RUN pi-atualizar-embarq.

        END.

    END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-marcar
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-marcar w-window
ON CHOOSE OF bt-marcar IN FRAME F-Main /* Marcar/Desmarcar */
DO:

    FOR EACH tt-embarque:

        ASSIGN tt-embarque.sel = YES.

    END.

    br-embarque:REFRESH().
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-narrativa-item
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-narrativa-item w-window
ON CHOOSE OF bt-narrativa-item IN FRAME F-Main /* Narrativa Item */
DO:

    IF AVAIL tt-embarque THEN DO:

        {&open-query-br-narrativa-item}

        FRAME f-narrativa-item:MOVE-TO-TOP().
        FRAME f-narrativa-item:VISIBLE     = YES. 
        FRAME f-narrativa-item:SENSITIVE   = YES. 
        APPLY 'entry' TO br-narrativa-item IN FRAME f-narrativa-item.

    END.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-observa-nota
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-observa-nota w-window
ON CHOOSE OF bt-observa-nota IN FRAME F-Main /* Observaá∆o NF */
DO:

    IF AVAIL tt-embarque THEN DO:
    
        ASSIGN ed-observa-nota:SCREEN-VALUE IN FRAME f-observa-nota = "".
    
        ASSIGN ed-observa-nota:SCREEN-VALUE IN FRAME f-observa-nota = tt-embarque.observ-nota.

        FRAME f-observa-nota:MOVE-TO-TOP().
        FRAME f-observa-nota:VISIBLE     = YES. 
        FRAME f-observa-nota:SENSITIVE   = YES. 
        APPLY 'entry' TO ed-observa-nota IN FRAME f-observa-nota.

    END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-narrativa-item
&Scoped-define SELF-NAME bt-ok-narrativa
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-ok-narrativa w-window
ON CHOOSE OF bt-ok-narrativa IN FRAME f-narrativa-item /* OK */
DO:

    FRAME f-narrativa-item:VISIBLE   = NO. 
    FRAME f-narrativa-item:SENSITIVE = NO.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-observa-nota
&Scoped-define SELF-NAME bt-ok-observa-nf
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-ok-observa-nf w-window
ON CHOOSE OF bt-ok-observa-nf IN FRAME f-observa-nota /* OK */
DO:
    
    FOR FIRST es-embarque WHERE 
              es-embarque.cdd-embarq = tt-embarque.cdd-embarq EXCLUSIVE-LOCK:

        ASSIGN es-embarque-fat.observ-nota = INPUT FRAME f-observa-nota ed-observa-nota
               tt-embarque.observ-nota     = INPUT FRAME f-observa-nota ed-observa-nota.

    END.

    FRAME f-observa-nota:VISIBLE   = NO. 
    FRAME f-observa-nota:SENSITIVE = NO.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME F-Main
&Scoped-define SELF-NAME fi-cdd-embarq-ini
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fi-cdd-embarq-ini w-window
ON LEAVE OF fi-cdd-embarq-ini IN FRAME F-Main /* Embarque */
DO:
    
    /*IF DAY(INPUT FRAME f-main fi-dt-entrega-ini) = 01 THEN
        ASSIGN fi-dt-entrega-fim:SCREEN-VALUE IN FRAME f-main = STRING(fn-last-day-current-month(INPUT FRAME f-cad fi-dt-entrega-ini),'99/99/9999').*/

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME fi-dt-embarq-ini
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fi-dt-embarq-ini w-window
ON LEAVE OF fi-dt-embarq-ini IN FRAME F-Main /* Data Embarque */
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
  DISPLAY fi-dt-embarq-ini fi-dt-embarq-fim fi-nr-pedcli-ini fi-nr-pedcli-fim 
          fi-cdd-embarq-ini fi-cdd-embarq-fim tg-efetivados 
      WITH FRAME F-Main IN WINDOW w-window.
  ENABLE IMAGE-7 IMAGE-8 IMAGE-33 IMAGE-34 bt-ft4001 IMAGE-37 IMAGE-38 
         fi-dt-embarq-ini fi-dt-embarq-fim fi-nr-pedcli-ini bt-narrativa-item 
         fi-nr-pedcli-fim fi-cdd-embarq-ini fi-cdd-embarq-fim bt-atualizar 
         tg-efetivados br-embarque bt-ok bt-marcar bt-observa-nota bt-fotos 
         bt-calculo 
      WITH FRAME F-Main IN WINDOW w-window.
  {&OPEN-BROWSERS-IN-QUERY-F-Main}
  ENABLE RECT-3 br-narrativa-item bt-apagar-narra bt-ok-narrativa 
      WITH FRAME f-narrativa-item IN WINDOW w-window.
  {&OPEN-BROWSERS-IN-QUERY-f-narrativa-item}
  DISPLAY ed-observa-nota 
      WITH FRAME f-observa-nota IN WINDOW w-window.
  ENABLE ed-observa-nota bt-ok-observa-nf bt-cancela-observa-nf 
      WITH FRAME f-observa-nota IN WINDOW w-window.
  {&OPEN-BROWSERS-IN-QUERY-f-observa-nota}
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

  {utp/ut9000.i "esft4005" "2.00.00.000"}

  /* Dispatch standard ADM method.                             */
  RUN dispatch IN THIS-PROCEDURE ( INPUT 'initialize':U ) .

  FRAME f-narrativa-item:BGCOLOR = FRAME f-main:BGCOLOR.
  FRAME f-narrativa-item:FONT    = FRAME f-main:FONT.
  FRAME f-observa-nota:BGCOLOR   = FRAME f-main:BGCOLOR.
  FRAME f-observa-nota:FONT      = FRAME f-main:FONT.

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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-atualizar-embarq w-window 
PROCEDURE pi-atualizar-embarq :
EMPTY TEMP-TABLE tt-embarque.
DEFINE VARIABLE v-espec    AS CHAR    NO-UNDO.
DEFINE VARIABLE l-tem-nota AS LOGICAL NO-UNDO.
DEFINE VARIABLE v-obs-aux  AS CHAR    NO-UNDO.
DEFINE VARIABLE v-seq-fake AS INTEGER NO-UNDO INITIAL 9000. /* NOSSA VARIAVEL SALVA-VIDAS */

/* --- BUSCAMOS DIRETO DA RAIZ DA LOGISTICA (EMBARQUE E PRE-FATUR) --- */
FOR EACH embarque WHERE 
         embarque.cdd-embarq  >= INPUT FRAME f-main fi-cdd-embarq-ini AND
         embarque.cdd-embarq  <= INPUT FRAME f-main fi-cdd-embarq-fim AND 
         embarque.dt-embarque >= INPUT FRAME f-main fi-dt-embarq-ini  AND
         embarque.dt-embarque <= INPUT FRAME f-main fi-dt-embarq-fim  NO-LOCK,
    EACH pre-fatur WHERE 
         pre-fatur.cdd-embarq = embarque.cdd-embarq AND
         pre-fatur.nr-pedcli >= INPUT FRAME f-main fi-nr-pedcli-ini AND
         pre-fatur.nr-pedcli <= INPUT FRAME f-main fi-nr-pedcli-fim NO-LOCK:
         
    /* 1. BUSCA O PEDIDO DE VENDA PARA CHECAR STATUS DE PARCIALIDADE E ANTI-ZUMBI */
    FIND FIRST ped-venda WHERE ped-venda.nome-abrev = pre-fatur.nome-abrev 
                           AND ped-venda.nr-pedcli  = pre-fatur.nr-pedcli NO-LOCK NO-ERROR.
                           
    IF NOT AVAILABLE ped-venda THEN NEXT.

    /* 2. REGRA ANTI-ZUMBI (CANCELADOS) */
    IF INPUT FRAME f-main tg-efetivados = FALSE AND ped-venda.cod-sit-ped = 4 THEN NEXT.

    l-tem-nota = CAN-FIND(FIRST nota-fiscal WHERE nota-fiscal.cdd-embarq = embarque.cdd-embarq).

    /* Se o pedido ja esta como Atendido Total (3), forca a barra para entender que tem nota */
    IF l-tem-nota = FALSE AND ped-venda.cod-sit-ped = 3 THEN 
        l-tem-nota = TRUE.

    IF INPUT FRAME f-main tg-efetivados = TRUE  AND l-tem-nota = FALSE THEN NEXT.
    IF INPUT FRAME f-main tg-efetivados = FALSE AND l-tem-nota = TRUE  THEN NEXT.
    
    CREATE tt-embarque.
    
    FIND FIRST es-embarque-fat WHERE es-embarque-fat.cdd-embarq = embarque.cdd-embarq 
                                 AND es-embarque-fat.nome-abrev = pre-fatur.nome-abrev
                                 AND es-embarque-fat.nr-pedcli  = pre-fatur.nr-pedcli NO-LOCK NO-ERROR.
                                 
    IF AVAILABLE es-embarque-fat THEN DO:
        /* PEDIDOS FATURADOS: Mantem a sequencia REAL intocada */
        BUFFER-COPY es-embarque-fat TO tt-embarque.
    END.
    ELSE DO:
        /* PEDIDOS PENDENTES: Gera a sequencia unica para nao travar a tela (Erro 132) */
        ASSIGN v-seq-fake = v-seq-fake + 1. 
        
        ASSIGN 
            tt-embarque.cdd-embarq    = embarque.cdd-embarq
            tt-embarque.nr-seq-embarq = v-seq-fake
            tt-embarque.dt-embarque   = embarque.dt-embarque
            tt-embarque.nome-transp   = embarque.nome-transp
            tt-embarque.placa         = embarque.placa
            tt-embarque.motorista     = embarque.motorista
            tt-embarque.nr-pedcli     = pre-fatur.nr-pedcli
            tt-embarque.nome-abrev    = pre-fatur.nome-abrev
            tt-embarque.peso-bru-tot  = 0
            tt-embarque.peso-liq-tot  = 0
            tt-embarque.volume        = 0.
    END.
    
    ASSIGN 
        tt-embarque.sit-faturam = "TOTAL"
        tt-embarque.AM = 0
        tt-embarque.CX = 0
        tt-embarque.EN = 0
        tt-embarque.GR = 0
        tt-embarque.PA = 0
        tt-embarque.BO = 0
        tt-embarque.nota-fiscal = ""
        tt-embarque.observacoes = ""
        tt-embarque.usuario     = embarque.identific
        tt-embarque.no-ab-reppri = ped-venda.no-ab-reppri.

    IF l-tem-nota THEN DO:
        FOR FIRST nota-fiscal WHERE nota-fiscal.cdd-embarq = embarque.cdd-embarq NO-LOCK:
            ASSIGN tt-embarque.nota-fiscal = nota-fiscal.nr-nota-fis.
        END.
    END.

    /* Montagem das observacoes */
    v-obs-aux = "".
    IF ped-venda.cod-des-merc = 1 THEN DO:
        v-obs-aux = "COMERCIALIZACAO/INDUSTRIALIZACAO".
    END.
    ELSE IF ped-venda.cod-des-merc = 2 THEN DO:
        v-obs-aux = "CONSUMO PROPRIO/ATIVO".
        IF ped-venda.cond-espec <> "" THEN DO:
            v-obs-aux = v-obs-aux + " - " + REPLACE(REPLACE(ped-venda.cond-espec, CHR(13), " "), CHR(10), " ").
        END.
    END.
    tt-embarque.observacoes = TRIM(v-obs-aux).

    IF ped-venda.modalidade = 1 THEN tt-embarque.resp-frete = "CASP".
    ELSE tt-embarque.resp-frete = "CLIENTE".

    IF LOOKUP(STRING(ped-venda.tp-pedido), "11,12,14,15,18,30,31,32,33,34,36,50,51,52,54,60,61,62,63,65,70,71,72,73,75,82,83,84,86,90,91,92,94") > 0 THEN
        tt-embarque.desc-unidade = "PROTEINA ANIMAL".
    ELSE IF LOOKUP(STRING(ped-venda.tp-pedido), "13,35,53,64,74,85,93") > 0 THEN
        tt-embarque.desc-unidade = "ARMAZENAGEM".
    ELSE IF LOOKUP(STRING(ped-venda.tp-pedido), "01,02,03,04,05,42,43,44,45,46") > 0 THEN
        tt-embarque.desc-unidade = "PECAS DE REPOSICAO".
    ELSE IF LOOKUP(STRING(ped-venda.tp-pedido), "87,88") > 0 THEN
        tt-embarque.desc-unidade = "BONIFICACAO".
    ELSE IF LOOKUP(STRING(ped-venda.tp-pedido), "20,21,22,23,24") > 0 THEN
        tt-embarque.desc-unidade = "POS-VENDA".
    ELSE IF LOOKUP(STRING(ped-venda.tp-pedido), "25,26,27,28,29") > 0 THEN
        tt-embarque.desc-unidade = "ENGENHARIA".
    ELSE IF STRING(ped-venda.tp-pedido) = "49" THEN tt-embarque.desc-unidade = "ATIVO".
    ELSE IF STRING(ped-venda.tp-pedido) = "55" THEN tt-embarque.desc-unidade = "TRANFERENCIAS DE BENS DO ATIVO IMOBILIZADO".
    ELSE IF STRING(ped-venda.tp-pedido) = "56" THEN tt-embarque.desc-unidade = "TRANSFERENCIAS DE ESTOQUES P/ FILIAL - MT".
    ELSE IF STRING(ped-venda.tp-pedido) = "57" THEN tt-embarque.desc-unidade = "TRANSFERENCIAS DE ESTOQUES P/ FILIAL - PR".
    ELSE IF STRING(ped-venda.tp-pedido) = "58" THEN tt-embarque.desc-unidade = "TRANSFERENCIAS DE ESTOQUES P/ FILIAL - GO".
    ELSE IF STRING(ped-venda.tp-pedido) = "59" THEN tt-embarque.desc-unidade = "TRANSFERENCIAS DE ESTOQUES P/ FILIAL AMPARO (8)".
    ELSE tt-embarque.desc-unidade = "OUTROS".

    FOR FIRST emitente WHERE emitente.nome-abrev = pre-fatur.nome-abrev NO-LOCK:
        ASSIGN tt-embarque.cod-cliente = emitente.cod-emitente.
    END.
    
    ASSIGN tt-embarque.vl-embarque = 0.
    
    FOR EACH it-pre-fat OF pre-fatur NO-LOCK,
        FIRST ped-item OF it-pre-fat NO-LOCK:
        ASSIGN tt-embarque.vl-embarque = tt-embarque.vl-embarque + ((ped-item.vl-tot-it / ped-item.qt-pedida) * it-pre-fat.qt-alocada).
        IF it-pre-fat.qt-alocada < ped-item.qt-pedida THEN
            ASSIGN tt-embarque.sit-faturam = "PARCIAL".
    END.
    
    FOR EACH es-ped-item-embal WHERE es-ped-item-embal.nome-abrev = pre-fatur.nome-abrev
                                 AND es-ped-item-embal.nr-pedcli  = pre-fatur.nr-pedcli 
                                 AND (es-ped-item-embal.cdd-embarq = embarque.cdd-embarq OR es-ped-item-embal.cdd-embarq = 0) NO-LOCK:                                          
        IF NOT AVAILABLE es-embarque-fat THEN DO:
            ASSIGN
                tt-embarque.peso-liq-tot = tt-embarque.peso-liq-tot + es-ped-item-embal.peso-liq 
                tt-embarque.peso-bru-tot = tt-embarque.peso-bru-tot + es-ped-item-embal.peso-bru 
                tt-embarque.volume       = tt-embarque.volume  + ((es-ped-item-embal.comprimento / 1000) * (es-ped-item-embal.largura / 1000) * (es-ped-item-embal.altura / 1000)).
        END.
        
        v-espec = CAPS(TRIM(es-ped-item-embal.espec-emb)).
        
        IF v-espec = "AM" THEN tt-embarque.AM = tt-embarque.AM + 1.
        ELSE IF LOOKUP(v-espec, "CX,CM,CP") > 0 THEN tt-embarque.CX = tt-embarque.CX + 1. 
        ELSE IF v-espec = "EN" THEN tt-embarque.EN = tt-embarque.EN + 1.
        ELSE IF v-espec = "GR" THEN tt-embarque.GR = tt-embarque.GR + 1.
        ELSE IF v-espec = "PA" THEN tt-embarque.PA = tt-embarque.PA + 1.
        ELSE IF v-espec = "BO" THEN tt-embarque.BO = tt-embarque.BO + 1. 
    END.
    
    /* --- SEMAFORO SUPREMO: FATURADO, PARCIALIDADE E LOGISTICA --- */
    IF l-tem-nota = TRUE THEN DO:
        ASSIGN tt-embarque.c-situacao = "Faturado".
    END.
    ELSE IF pre-fatur.cod-sit-pre = 1 THEN DO:
        IF ped-venda.cod-sit-ped = 2 THEN
            ASSIGN tt-embarque.c-situacao = "Alocado Parcial".
        ELSE
            ASSIGN tt-embarque.c-situacao = "Alocado".
    END.
    ELSE IF pre-fatur.cod-sit-pre = 2 THEN
        ASSIGN tt-embarque.c-situacao = "Calculado".
    ELSE IF pre-fatur.cod-sit-pre = 3 THEN
        ASSIGN tt-embarque.c-situacao = "LIBERADO P/ FATURAMENTO".

END.

{&open-query-br-embarque}

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-calculo-embarq w-window 
PROCEDURE pi-calculo-embarq :
EMPTY TEMP-TABLE tt-res-cli.
    
    /* Informaá‰es do embarque para c†lculo */
    assign d-cdd-embarq    = tt-embarque.cdd-embarq    /* Nr do Embarque a ser calculado     */
           c-cod-estabel   = tt-embarque.cod-estabel   /* Estabelecimento do embarque        */
           c-serie         = "11"                      /* SÇrie das notas                    */
           da-dt-emis-nota = today                     /* Data de emiss∆o da nota            */
           da-dt-base-dup  = today                     /* Data base para gerar duplicatas    */
           da-dt-prvenc    = ?.                        /* Data de vencto da primeira parcela */
    
    /* Inicializaá∆o das BOS para C†lculo */
    run dibo/bodi162-2.p persistent set h-bodi162.
    run dibo/bodi317in.p persistent set h-bodi317in.
    run inicializaBOS in h-bodi317in(output h-bodi317pr,
                                     output h-bodi317sd,     
                                     output h-bodi317im1bra,
                                     output h-bodi317va).

    /* In°cio da transaá∆o */
    repeat trans:
        /* Gera os resumos do embarque para tt-res-cli */
        for each res-cli 
            where res-cli.cdd-embarq = d-cdd-embarq no-lock:
            create tt-res-cli.
            buffer-copy res-cli to tt-res-cli
            assign tt-res-cli.log-2 = yes. /* Indica que ser† calculado */
        end.
    
        /* Limpar a tabela de erros em todas as BOS */
        run emptyRowErrors        in h-bodi317in.
        
        /* Efetua validaªÑes no embarque a ser calculado */
        run validaNrEmbarque      in h-bodi317va(input  d-cdd-embarq,
                                                 output l-proc-ok-aux).
        
        /* Busca poss°veis erros que ocorreram nas validaªÑes */
        run devolveErrosbodi317va in h-bodi317va(output c-ultimo-metodo-exec,
                                                 output table RowErrors).
        
        /* Pesquisa algum erro ou advertºncia que tenha ocorrido */
        find first RowErrors no-lock no-error.
        
        /* Caso tenha achado algum erro ou advertºncia, mostra em tela */
        if  avail RowErrors then
            for each RowErrors:
                /* <Mostra os Erros/Advertºncias encontradas */
                RUN utp/ut-msgs.p (INPUT "show", 
                          INPUT errornumber, 
                          INPUT errordescription).
                //RETURN NO-APPLY.
            end.
        
        /* Caso ocorreu problema nas validaªÑes, nío continua o processo */
        if  not l-proc-ok-aux then
            undo, RETURN "NOK".
        
        /* Caso contr†rio, sete o embarque em uso */
        run setPreFaturInUse in h-bodi162(input d-cdd-embarq).
        
        /* Valida informaªÑes do embarque */
        run emptyRowErrors            in h-bodi317in.
        run validaCabecalhoDoEmbarque in h-bodi317va(input  d-cdd-embarq,
                                                     input  c-cod-estabel,
                                                     input  c-serie,
                                                     input  da-dt-emis-nota,
                                                     input  da-dt-base-dup,
                                                     input  da-dt-prvenc,
                                                     output l-proc-ok-aux).
    
        /* Busca poss°veis erros que ocorreram nas validaªÑes */
        run devolveErrosbodi317va in h-bodi317va(output c-ultimo-metodo-exec,
                                                 output table RowErrors).

        /* Pesquisa algum erro ou advertºncia que tenha ocorrido */
        find first RowErrors no-lock no-error.
        
        /* Caso tenha achado algum erro ou advertºncia, mostra em tela */
        if  avail RowErrors then
            for each RowErrors:
                /* <Mostra os Erros/Advertºncias encontradas */
                RUN utp/ut-msgs.p (INPUT "show", 
                      INPUT errornumber, 
                      INPUT errordescription).
                //RETURN NO-APPLY.
            end.
        
        /* Caso ocorreu problema nas validaªÑes, nío continua o processo */
        if  not l-proc-ok-aux then
            undo, RETURN "NOK".

        /* Efetua o c†lculo do embarque */
        run ftp/ft4001a.p (input  yes,
                           input  c-serie,
                           input  da-dt-emis-nota,
                           input  da-dt-base-dup,
                           input  da-dt-prvenc,
                           input  table tt-res-cli,
                           input  ?,
                           output table RowErrors,
                           output table tt-notas-geradas,
                           output l-proc-ok-aux).
        /* Pesquisa algum erro ou advertºncia que tenha ocorrido */
        find first RowErrors no-lock no-error.
        
        /* Caso tenha achado algum erro ou advertºncia, mostra em tela */
        if  avail RowErrors then
            for each RowErrors:
                /* <Mostra os Erros/Advertºncias encontradas */

                RUN utp/ut-msgs.p (INPUT "show", 
                                      INPUT errornumber, 
                                      INPUT errordescription).
                //RETURN NO-APPLY.

            end.
        
        /* Caso ocorreu problema nas validaªÑes, nío continua o processo */
        if  not l-proc-ok-aux then
            undo, RETURN "NOK".
    
        /* Sai do bloco */
        leave.
    end.

    /* Libera o pre-fatur e elimina registros auxiliares */
    run setPreFaturFree                    in h-bodi162  (input  d-cdd-embarq).
    run eliminaRegistrosWorkTableXEmbarque in h-bodi317sd(input  d-cdd-embarq,
                                                          input  0,
                                                          input  9999999,
                                                          output l-proc-ok-aux).
    
    /* Finalizaá∆o das BOS utilizada no c†lculo */
    run finalizaBOS in h-bodi317in.
    delete procedure h-bodi162.
    
    /* Mostrar as notas geradas */
    for first tt-notas-geradas no-lock:
        find last b-tt-notas-geradas no-error.
        for first nota-fiscal 
            where rowid(nota-fiscal) = tt-notas-geradas.rw-nota-fiscal exclusive-lock:

            ASSIGN nota-fiscal.observ-nota  = tt-embarque.observ-nota
                   nota-fiscal.peso-bru-tot = tt-res-cli.peso-bru-tot
                   nota-fiscal.peso-liq-tot = tt-res-cli.peso-liq-tot.

        end.
        bell.

        if  tt-notas-geradas.nr-nota = b-tt-notas-geradas.nr-nota then
            run utp/ut-msgs.p(input "show",
                              input 15263,
                              input string(tt-notas-geradas.nr-nota) + "~~" +
                                    string(nota-fiscal.cod-estabel)  + "~~" +
                                    string(nota-fiscal.serie)).
        else
            run utp/ut-msgs.p(input "show",
                              input 15264,
                              input string(tt-notas-geradas.nr-nota)   + "~~" +
                                    string(b-tt-notas-geradas.nr-nota) + "~~" +
                                    string(nota-fiscal.cod-estabel)    + "~~" +
                                    string(nota-fiscal.serie)).
    end.

    run dibo/bodi317ef.p persistent set h-bodi317ef.
    run enviaTtNotasGeradas in h-bodi317ef(input  table tt-notas-geradas,
                                           output l-proc-ok-aux).        

    IF  VALID-HANDLE(h-bodi317ef) THEN DO:
      FOR EACH tt-notas-geradas NO-LOCK :
        RUN pi-setaNota IN h-bodi317ef (INPUT tt-notas-geradas.rw-nota-fiscal).
        RUN pi-nfe      IN h-bodi317ef.
      END.
    END.

    RELEASE nota-fiscal.
    
    /* Fim do programa que calcula um embarque */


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

RUN pi-atualizar-embarq.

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
  {src/adm/template/snd-list.i "tt-embarque"}
  {src/adm/template/snd-list.i "tt-ped-item-embal"}
  {src/adm/template/snd-list.i "it-pre-fat"}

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

