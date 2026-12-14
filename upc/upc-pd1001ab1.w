&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r11 GUI ADM1
&ANALYZE-RESUME
/* Connected Databases
          mgcad            PROGRESS
          mgmov            PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS B-table-Win
/*:T *******************************************************************************
** Copyright TOTVS S.A. (2009)
** Todos os Direitos Reservados.
**
** Este fonte e de propriedade exclusiva da TOTVS, sua reproducao
** parcial ou total por qualquer meio, so podera ser feita mediante
** autorizacao expressa.
*******************************************************************************/
{include/i-prgvrs.i UPC-PD1001AB1 1.00.00.000}

/* Chamada a include do gerenciador de licen‡as. Necessario alterar os parametros */
/*                                                                                */
/* <programa>:  Informar qual o nome do programa.                                 */
/* <m¢dulo>:  Informar qual o m¢dulo a qual o programa pertence.                  */
/*                                                                                */
/* OBS: Para os smartobjects o parametro m¢dulo dever  ser MUT                    */

&IF "{&EMSFND_VERSION}" >= "1.00" &THEN
    {include/i-license-manager.i <programa> MUT}
&ENDIF

/*------------------------------------------------------------------------------
  Objeto.....: upc/upc-pd1001ab1.w - SmartBrowser da UPC do PD1001A
  Objetivo...: Pasta "OFs" - ordens de fabricacao (ord-prod) do pedido de venda
               corrente do PD1001A:
                 ord-prod.nome-abrev = ped-venda.nome-abrev
                 ord-prod.nr-pedido  = ped-venda.nr-pedcli
               Somente consulta: le o banco com NO-LOCK e mostra uma temp-table.
  Chamado por: upc/upc-pd1001a.p
------------------------------------------------------------------------------*/

/* Create an unnamed pool to store all the widgets created
     by this procedure. This is a good default which assures
     that this procedure's triggers and internal procedures
     will execute in this procedure's storage, and that proper
     cleanup will occur on deletion of the procedure. */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */

/* Ordens de fabricacao do pedido corrente (conteudo do browse) */
DEFINE TEMP-TABLE tt-ofs NO-UNDO
    FIELD nr-sequencia LIKE ord-prod.nr-sequencia
    FIELD nr-ord-produ LIKE ord-prod.nr-ord-produ
    FIELD it-codigo    LIKE ord-prod.it-codigo
    FIELD desc-item    LIKE item.desc-item
    FIELD desc-estado  AS CHARACTER FORMAT "x(20)"
    FIELD qt-ordem     LIKE ord-prod.qt-ordem
    FIELD qt-produzida LIKE ord-prod.qt-produzida
    FIELD un           LIKE ord-prod.un
    FIELD dt-inicio    LIKE ord-prod.dt-inicio
    FIELD dt-termino   LIKE ord-prod.dt-termino
    FIELD nr-linha     LIKE ord-prod.nr-linha
    FIELD cod-estabel  LIKE ord-prod.cod-estabel
    INDEX idx-ordem IS PRIMARY nr-sequencia nr-ord-produ.

/* YES = chegou outro pedido com a pasta oculta: a leitura fica para o local-view */
DEFINE VARIABLE l-carga-pendente AS LOGICAL NO-UNDO INITIAL NO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE SmartBrowser
&Scoped-define DB-AWARE no

&Scoped-define ADM-SUPPORTED-LINKS Record-Source,Record-Target,TableIO-Target

/* Name of designated FRAME-NAME and/or first browse and/or first query */
&Scoped-define FRAME-NAME F-Main
&Scoped-define BROWSE-NAME br_table

/* External Tables                                                      */
&Scoped-define EXTERNAL-TABLES ped-venda
&Scoped-define FIRST-EXTERNAL-TABLE ped-venda


/* Need to scope the external tables to this procedure                  */
DEFINE QUERY external_tables FOR ped-venda.
/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES tt-ofs

/* Define KEY-PHRASE in case it is used by any query. */
&Scoped-define KEY-PHRASE TRUE

/* Definitions for BROWSE br_table                                      */
&Scoped-define FIELDS-IN-QUERY-br_table tt-ofs.nr-sequencia tt-ofs.nr-ord-produ tt-ofs.it-codigo tt-ofs.desc-item tt-ofs.desc-estado tt-ofs.qt-ordem tt-ofs.qt-produzida tt-ofs.un tt-ofs.dt-inicio tt-ofs.dt-termino tt-ofs.nr-linha tt-ofs.cod-estabel
&Scoped-define ENABLED-FIELDS-IN-QUERY-br_table
&Scoped-define SELF-NAME br_table
&Scoped-define QUERY-STRING-br_table FOR EACH tt-ofs NO-LOCK ~{&SORTBY-PHRASE}
&Scoped-define OPEN-QUERY-br_table OPEN QUERY {&SELF-NAME} FOR EACH tt-ofs NO-LOCK ~{&SORTBY-PHRASE}.
&Scoped-define TABLES-IN-QUERY-br_table tt-ofs
&Scoped-define FIRST-TABLE-IN-QUERY-br_table tt-ofs


/* Definitions for FRAME F-Main                                         */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS br_table

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _XFTR "Foreign Keys" B-table-Win _INLINE
/* Actions: ? adm/support/keyedit.w ? ? ? */
/* STRUCTURED-DATA
<KEY-OBJECT>
&BROWSE-NAME
</KEY-OBJECT>
<FOREIGN-KEYS>
</FOREIGN-KEYS>
<EXECUTING-CODE>
**************************
* Set attributes related to FOREIGN KEYS
*/
RUN set-attribute-list (
    'Keys-Accepted = "",
     Keys-Supplied = ""':U).
/**************************
</EXECUTING-CODE> */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _XFTR "Advanced Query Options" B-table-Win _INLINE
/* Actions: ? adm/support/advqedit.w ? ? ? */
/* STRUCTURED-DATA
<KEY-OBJECT>
&BROWSE-NAME
</KEY-OBJECT>
<SORTBY-OPTIONS>
</SORTBY-OPTIONS>
<SORTBY-RUN-CODE>
************************
* Set attributes related to SORTBY-OPTIONS */
RUN set-attribute-list (
    'SortBy-Options = ""':U).
/************************
</SORTBY-RUN-CODE>
<FILTER-ATTRIBUTES>
</FILTER-ATTRIBUTES> */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */


/* Definitions of the field level widgets                               */
/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY br_table FOR
      tt-ofs SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE br_table
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS br_table B-table-Win _FREEFORM
  QUERY br_table NO-LOCK DISPLAY
      tt-ofs.nr-sequencia  COLUMN-LABEL "Seq"
      tt-ofs.nr-ord-produ  COLUMN-LABEL "Ordem"
      tt-ofs.it-codigo     COLUMN-LABEL "Item"           WIDTH 12
      tt-ofs.desc-item     COLUMN-LABEL "Descri‡Æo"      WIDTH 25 FORMAT "x(60)"
      tt-ofs.desc-estado   COLUMN-LABEL "Estado"         WIDTH 12
      tt-ofs.qt-ordem      COLUMN-LABEL "Qtde Ordem"
      tt-ofs.qt-produzida  COLUMN-LABEL "Qtde Produzida"
      tt-ofs.un            COLUMN-LABEL "Un"
      tt-ofs.dt-inicio     COLUMN-LABEL "Dt In¡cio"
      tt-ofs.dt-termino    COLUMN-LABEL "Dt T‚rmino"
      tt-ofs.nr-linha      COLUMN-LABEL "Linha"
      tt-ofs.cod-estabel   COLUMN-LABEL "Est"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ASSIGN NO-ROW-MARKERS SEPARATORS SIZE 84.5 BY 7.5.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME F-Main
     br_table AT ROW 1 COL 1
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY
         SIDE-LABELS NO-UNDERLINE THREE-D
         AT COL 1 ROW 1 SCROLLABLE
         BGCOLOR 8 FGCOLOR 0  WIDGET-ID 100.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: SmartBrowser
   External Tables: mgmov.ped-venda
   Allow: Basic,Browse
   Frames: 1
   Add Fields to: EXTERNAL-TABLES
   Other Settings: PERSISTENT-ONLY COMPILE
 */

/* This procedure should always be RUN PERSISTENT.  Report the error,  */
/* then cleanup and return.                                            */
IF NOT THIS-PROCEDURE:PERSISTENT THEN DO:
  MESSAGE "{&FILE-NAME} should only be RUN PERSISTENT.":U
          VIEW-AS ALERT-BOX ERROR BUTTONS OK.
  RETURN.
END.

&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
/* DESIGN Window definition (used by the UIB)
  CREATE WINDOW B-table-Win ASSIGN
         HEIGHT             = 7.73
         WIDTH              = 84.63.
/* END WINDOW DEFINITION */
                                                                        */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _INCLUDED-LIB B-table-Win
/* ************************* Included-Libraries *********************** */

{src/adm/method/browser.i}
{include/c-browse.i}
{utp/ut-glob.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME




/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW B-table-Win
  NOT-VISIBLE,,RUN-PERSISTENT                                           */
/* SETTINGS FOR FRAME F-Main
   NOT-VISIBLE FRAME-NAME Size-to-Fit                                   */
/* BROWSE-TAB br_table 1 F-Main */
ASSIGN
       FRAME F-Main:SCROLLABLE       = FALSE
       FRAME F-Main:HIDDEN           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE br_table
/* Query rebuild information for BROWSE br_table
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH tt-ofs NO-LOCK
    ~{&SORTBY-PHRASE}.
     _END_FREEFORM
     _Options          = "NO-LOCK KEY-PHRASE SORTBY-PHRASE"
     _Query            is NOT OPENED
*/  /* BROWSE br_table */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME F-Main
/* Query rebuild information for FRAME F-Main
     _Options          = "NO-LOCK"
     _Query            is NOT OPENED
*/  /* FRAME F-Main */
&ANALYZE-RESUME





/* ************************  Control Triggers  ************************ */

&Scoped-define BROWSE-NAME br_table
&Scoped-define SELF-NAME br_table
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL br_table B-table-Win
ON ROW-ENTRY OF br_table IN FRAME F-Main
DO:
  /* This code displays initial values for newly added or copied rows. */
  {src/adm/template/brsentry.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL br_table B-table-Win
ON ROW-LEAVE OF br_table IN FRAME F-Main
DO:
    /* Do not disable this code or no updates will take place except
     by pressing the Save button on an Update SmartPanel. */
   {src/adm/template/brsleave.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL br_table B-table-Win
ON VALUE-CHANGED OF br_table IN FRAME F-Main
DO:
  /* This ADM trigger code must be preserved in order to notify other
     objects when the browser's current row changes. */
  {src/adm/template/brschnge.i}

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK B-table-Win


/* ***************************  Main Block  *************************** */

&IF DEFINED(UIB_IS_RUNNING) <> 0 &THEN
RUN dispatch IN THIS-PROCEDURE ('initialize':U).
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE adm-row-available B-table-Win  _ADM-ROW-AVAILABLE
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

  /* Create a list of all the tables that we need to get.            */
  {src/adm/template/row-list.i "ped-venda"}

  /* Get the record ROWID's from the RECORD-SOURCE.                  */
  {src/adm/template/row-get.i}

  /* FIND each record specified by the RECORD-SOURCE.                */
  {src/adm/template/row-find.i "ped-venda"}

  /* Process the newly available records (i.e. display fields,
     open queries, and/or pass records on to any RECORD-TARGETS).    */
  {src/adm/template/row-end.i}

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI B-table-Win  _DEFAULT-DISABLE
PROCEDURE disable_UI :
/*------------------------------------------------------------------------------
  Purpose:     DISABLE the User Interface
  Parameters:  <none>
  Notes:       Here we clean-up the user-interface by deleting
               dynamic widgets we have created and/or hide
               frames.  This procedure is usually called when
               we are ready to "clean-up" after running.
------------------------------------------------------------------------------*/
  /* Hide all frames. */
  HIDE FRAME F-Main.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE local-open-query B-table-Win
PROCEDURE local-open-query :
/*------------------------------------------------------------------------------
  Purpose:     Carrega na tt-ofs as ordens de fabricacao do pedido corrente
               antes da abertura padrao (ADM) da query do browse.
  Parameters:  <none>
  Notes:       Com a pasta oculta a leitura fica pendente ate o usuario abrir
               a pasta (local-view): assim a navegacao entre pedidos no
               PD1001A nao fica mais lenta por causa da UPC.
------------------------------------------------------------------------------*/

  /* Code placed here will execute PRIOR to standard behavior. */
  IF FRAME {&FRAME-NAME}:HIDDEN THEN DO:
      RUN pi-limpa-ordens.
      ASSIGN l-carga-pendente = YES.
      RETURN.
  END.

  ASSIGN l-carga-pendente = NO.
  RUN pi-carrega-ordens.

  /* Dispatch standard ADM method.                             */
  RUN dispatch IN THIS-PROCEDURE ( INPUT 'open-query':U ) .

  /* Code placed here will execute AFTER standard behavior.    */

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE local-view B-table-Win
PROCEDURE local-view :
/*------------------------------------------------------------------------------
  Purpose:     Ao selecionar a pasta, carrega o pedido que chegou enquanto
               ela estava oculta.
  Parameters:  <none>
  Notes:
------------------------------------------------------------------------------*/

  /* Code placed here will execute PRIOR to standard behavior. */

  /* Dispatch standard ADM method.                             */
  RUN dispatch IN THIS-PROCEDURE ( INPUT 'view':U ) .

  /* Code placed here will execute AFTER standard behavior.    */
  IF l-carga-pendente THEN
      RUN dispatch IN THIS-PROCEDURE ( INPUT 'open-query':U ) .

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-carrega-ordens B-table-Win
PROCEDURE pi-carrega-ordens :
/*------------------------------------------------------------------------------
  Purpose:     Le as ordens de fabricacao do pedido corrente (NO-LOCK) e
               grava na tt-ofs, que e o que o browse mostra.
  Parameters:  <none>
  Notes:       Somente leitura: nenhuma tabela do banco e alterada.
------------------------------------------------------------------------------*/
  DEFINE BUFFER bf-ofs FOR tt-ofs.
  DEFINE BUFFER b-item FOR item.

  RUN pi-limpa-ordens.

  IF NOT AVAILABLE ped-venda THEN RETURN.

  SESSION:SET-WAIT-STATE("GENERAL":U).

  blk-carga:
  DO ON ERROR UNDO blk-carga, LEAVE blk-carga
     ON STOP  UNDO blk-carga, LEAVE blk-carga:

      FOR EACH ord-prod NO-LOCK
         WHERE ord-prod.nome-abrev = ped-venda.nome-abrev
           AND ord-prod.nr-pedido  = ped-venda.nr-pedcli:

          FIND FIRST b-item NO-LOCK
               WHERE b-item.it-codigo = ord-prod.it-codigo NO-ERROR.

          CREATE bf-ofs.
          ASSIGN bf-ofs.nr-sequencia = ord-prod.nr-sequencia
                 bf-ofs.nr-ord-produ = ord-prod.nr-ord-produ
                 bf-ofs.it-codigo    = ord-prod.it-codigo
                 bf-ofs.desc-item    = IF AVAILABLE b-item THEN b-item.desc-item ELSE "":U
                 bf-ofs.desc-estado  = {ininc/i01in271.i 04 ord-prod.estado}
                 bf-ofs.qt-ordem     = ord-prod.qt-ordem
                 bf-ofs.qt-produzida = ord-prod.qt-produzida
                 bf-ofs.un           = ord-prod.un
                 bf-ofs.dt-inicio    = ord-prod.dt-inicio
                 bf-ofs.dt-termino   = ord-prod.dt-termino
                 bf-ofs.nr-linha     = ord-prod.nr-linha
                 bf-ofs.cod-estabel  = ord-prod.cod-estabel.
      END.
  END.

  SESSION:SET-WAIT-STATE("":U).

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-limpa-ordens B-table-Win
PROCEDURE pi-limpa-ordens :
/*------------------------------------------------------------------------------
  Purpose:     Fecha o browse e esvazia a tt-ofs.
  Parameters:  <none>
  Notes:
------------------------------------------------------------------------------*/

  IF QUERY {&BROWSE-NAME}:IS-OPEN THEN
      CLOSE QUERY {&BROWSE-NAME}.

  RELEASE tt-ofs NO-ERROR.
  EMPTY TEMP-TABLE tt-ofs.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE send-records B-table-Win  _ADM-SEND-RECORDS
PROCEDURE send-records :
/*------------------------------------------------------------------------------
  Purpose:     Send record ROWID's for all tables used by
               this file.
  Parameters:  see template/snd-head.i
------------------------------------------------------------------------------*/

  /* Define variables needed by this internal procedure.               */
  {src/adm/template/snd-head.i}

  /* For each requested table, put it's ROWID in the output list.      */
  {src/adm/template/snd-list.i "ped-venda"}
  {src/adm/template/snd-list.i "tt-ofs"}

  /* Deal with any unexpected table requests before closing.           */
  {src/adm/template/snd-end.i}

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE set-table B-table-Win
PROCEDURE set-table :
/*------------------------------------------------------------------------------
  Purpose:     Recebe da UPC o rowid do pedido e reabre o browse.
  Parameters:  p-row-table - rowid da ped-venda
  Notes:       So e usado pela UPC quando o browse nao ficou ligado por link
               RECORD (contingencia); com o link a ADM faz isso sozinha.
------------------------------------------------------------------------------*/
  DEFINE INPUT PARAMETER p-row-table AS ROWID NO-UNDO.

  FIND ped-venda WHERE ROWID(ped-venda) = p-row-table NO-LOCK NO-ERROR.

  RUN dispatch IN THIS-PROCEDURE ( INPUT 'open-query':U ) .

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE state-changed B-table-Win
PROCEDURE state-changed :
/* -----------------------------------------------------------
  Purpose:
  Parameters:  <none>
  Notes:
-------------------------------------------------------------*/
  DEFINE INPUT PARAMETER p-issuer-hdl AS HANDLE    NO-UNDO.
  DEFINE INPUT PARAMETER p-state      AS CHARACTER NO-UNDO.

  CASE p-state:
      /* Object instance CASEs can go here to replace standard behavior
         or add new cases. */
      {src/adm/template/bstates.i}
  END CASE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

