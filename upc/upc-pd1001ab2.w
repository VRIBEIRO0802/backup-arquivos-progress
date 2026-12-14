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
{include/i-prgvrs.i UPC-PD1001AB2 1.00.00.000}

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
  Objeto.....: upc/upc-pd1001ab2.w - SmartBrowser da UPC do PD1001A
  Objetivo...: Pasta "OCs" - ordens de compra do pedido de venda corrente do
               PD1001A, a partir das parcelas (prazo-compra) vinculadas a ele:
                 prazo-compra.nome-abrev   = ped-venda.nome-abrev
                 prazo-compra.pedido-clien = ped-venda.nr-pedcli
               com a ordem-compra da parcela e o fornecedor (emitente).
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

/* Parcelas das ordens de compra do pedido corrente (conteudo do browse) */
DEFINE TEMP-TABLE tt-ocs NO-UNDO
    FIELD nr-sequencia  LIKE prazo-compra.nr-sequencia
    FIELD numero-ordem  LIKE prazo-compra.numero-ordem
    FIELD parcela       LIKE prazo-compra.parcela
    FIELD it-codigo     LIKE prazo-compra.it-codigo
    FIELD desc-item     LIKE item.desc-item
    FIELD desc-situacao AS CHARACTER FORMAT "x(20)"
    FIELD num-pedido    LIKE ordem-compra.num-pedido
    FIELD nome-fornec   LIKE emitente.nome-abrev
    FIELD data-entrega  LIKE prazo-compra.data-entrega
    FIELD quantidade    LIKE prazo-compra.quantidade
    FIELD quant-receb   LIKE prazo-compra.quant-receb
    FIELD quant-saldo   LIKE prazo-compra.quant-saldo
    FIELD un            LIKE prazo-compra.un
    FIELD cod-estabel   LIKE ordem-compra.cod-estabel
    INDEX idx-ordem IS PRIMARY nr-sequencia numero-ordem parcela.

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
&Scoped-define INTERNAL-TABLES tt-ocs

/* Define KEY-PHRASE in case it is used by any query. */
&Scoped-define KEY-PHRASE TRUE

/* Definitions for BROWSE br_table                                      */
&Scoped-define FIELDS-IN-QUERY-br_table tt-ocs.nr-sequencia tt-ocs.numero-ordem tt-ocs.parcela tt-ocs.it-codigo tt-ocs.desc-item tt-ocs.desc-situacao tt-ocs.num-pedido tt-ocs.nome-fornec tt-ocs.data-entrega tt-ocs.quantidade tt-ocs.quant-receb tt-ocs.quant-saldo tt-ocs.un tt-ocs.cod-estabel
&Scoped-define ENABLED-FIELDS-IN-QUERY-br_table
&Scoped-define SELF-NAME br_table
&Scoped-define QUERY-STRING-br_table FOR EACH tt-ocs NO-LOCK ~{&SORTBY-PHRASE}
&Scoped-define OPEN-QUERY-br_table OPEN QUERY {&SELF-NAME} FOR EACH tt-ocs NO-LOCK ~{&SORTBY-PHRASE}.
&Scoped-define TABLES-IN-QUERY-br_table tt-ocs
&Scoped-define FIRST-TABLE-IN-QUERY-br_table tt-ocs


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
      tt-ocs SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE br_table
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS br_table B-table-Win _FREEFORM
  QUERY br_table NO-LOCK DISPLAY
      tt-ocs.nr-sequencia  COLUMN-LABEL "Seq"
      tt-ocs.numero-ordem  COLUMN-LABEL "Ordem"
      tt-ocs.parcela       COLUMN-LABEL "Parc"
      tt-ocs.it-codigo     COLUMN-LABEL "Item"           WIDTH 12
      tt-ocs.desc-item     COLUMN-LABEL "Descri‡Æo"      WIDTH 25 FORMAT "x(60)"
      tt-ocs.desc-situacao COLUMN-LABEL "Situa‡Æo"       WIDTH 13
      tt-ocs.num-pedido    COLUMN-LABEL "Ped Compra"
      tt-ocs.nome-fornec   COLUMN-LABEL "Fornecedor"     WIDTH 12
      tt-ocs.data-entrega  COLUMN-LABEL "Dt Entrega"
      tt-ocs.quantidade    COLUMN-LABEL "Qtde"
      tt-ocs.quant-receb   COLUMN-LABEL "Qtde Recebida"
      tt-ocs.quant-saldo   COLUMN-LABEL "Saldo"
      tt-ocs.un            COLUMN-LABEL "Un"
      tt-ocs.cod-estabel   COLUMN-LABEL "Est"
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
OPEN QUERY {&SELF-NAME} FOR EACH tt-ocs NO-LOCK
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
  Purpose:     Carrega na tt-ocs as ordens de compra do pedido corrente antes
               da abertura padrao (ADM) da query do browse.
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
  Purpose:     Le as parcelas de compra vinculadas ao pedido corrente (NO-LOCK),
               com a ordem de compra e o fornecedor, e grava na tt-ocs, que e
               o que o browse mostra.
  Parameters:  <none>
  Notes:       Somente leitura: nenhuma tabela do banco e alterada.
------------------------------------------------------------------------------*/
  DEFINE BUFFER bf-ocs  FOR tt-ocs.
  DEFINE BUFFER b-ordem FOR ordem-compra.
  DEFINE BUFFER b-emit  FOR emitente.
  DEFINE BUFFER b-item  FOR item.

  RUN pi-limpa-ordens.

  IF NOT AVAILABLE ped-venda THEN RETURN.

  SESSION:SET-WAIT-STATE("GENERAL":U).

  blk-carga:
  DO ON ERROR UNDO blk-carga, LEAVE blk-carga
     ON STOP  UNDO blk-carga, LEAVE blk-carga:

      FOR EACH prazo-compra NO-LOCK
         WHERE prazo-compra.nome-abrev   = ped-venda.nome-abrev
           AND prazo-compra.pedido-clien = ped-venda.nr-pedcli:

          FIND FIRST b-ordem NO-LOCK
               WHERE b-ordem.numero-ordem = prazo-compra.numero-ordem NO-ERROR.

          RELEASE b-emit NO-ERROR.
          IF AVAILABLE b-ordem THEN
              FIND FIRST b-emit NO-LOCK
                   WHERE b-emit.cod-emitente = b-ordem.cod-emitente NO-ERROR.

          FIND FIRST b-item NO-LOCK
               WHERE b-item.it-codigo = prazo-compra.it-codigo NO-ERROR.

          CREATE bf-ocs.
          ASSIGN bf-ocs.nr-sequencia  = prazo-compra.nr-sequencia
                 bf-ocs.numero-ordem  = prazo-compra.numero-ordem
                 bf-ocs.parcela       = prazo-compra.parcela
                 bf-ocs.it-codigo     = prazo-compra.it-codigo
                 bf-ocs.desc-item     = IF AVAILABLE b-item THEN b-item.desc-item ELSE "":U
                 bf-ocs.desc-situacao = {ininc/i02in274.i 04 prazo-compra.situacao}
                 bf-ocs.num-pedido    = IF AVAILABLE b-ordem THEN b-ordem.num-pedido ELSE 0
                 bf-ocs.nome-fornec   = IF AVAILABLE b-emit THEN b-emit.nome-abrev ELSE "":U
                 bf-ocs.data-entrega  = prazo-compra.data-entrega
                 bf-ocs.quantidade    = prazo-compra.quantidade
                 bf-ocs.quant-receb   = prazo-compra.quant-receb
                 bf-ocs.quant-saldo   = prazo-compra.quant-saldo
                 bf-ocs.un            = prazo-compra.un
                 bf-ocs.cod-estabel   = IF AVAILABLE b-ordem THEN b-ordem.cod-estabel ELSE "":U.
      END.
  END.

  SESSION:SET-WAIT-STATE("":U).

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-limpa-ordens B-table-Win
PROCEDURE pi-limpa-ordens :
/*------------------------------------------------------------------------------
  Purpose:     Fecha o browse e esvazia a tt-ocs.
  Parameters:  <none>
  Notes:
------------------------------------------------------------------------------*/

  IF QUERY {&BROWSE-NAME}:IS-OPEN THEN
      CLOSE QUERY {&BROWSE-NAME}.

  RELEASE tt-ocs NO-ERROR.
  EMPTY TEMP-TABLE tt-ocs.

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
  {src/adm/template/snd-list.i "tt-ocs"}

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

