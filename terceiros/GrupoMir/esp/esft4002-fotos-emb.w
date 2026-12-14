&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI ADM1
&ANALYZE-RESUME
/* Connected Databases 
          emsfnd           PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME D-Dialog
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS D-Dialog 
/*:T*******************************************************************************
** Copyright DATASUL S.A. (1997)
** Todos os Direitos Reservados.
**
** Este fonte e de propriedade exclusiva da DATASUL, sua reproducao
** parcial ou total por qualquer meio, so podera ser feita mediante
** autorizacao expressa.
*******************************************************************************/
{include/i-prgvrs.i esap001-docs 2.06.00.001}

/* Create an unnamed pool to store all the widgets created 
     by this procedure. This is a good default which assures
     that this procedure's triggers and internal procedures 
     will execute in this procedure's storage, and that proper
     cleanup will occur on deletion of the procedure. */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

DEFINE TEMP-TABLE tt-documento    
            FIELD abrir          AS CHARACTER FORMAT "x(1)"
            FIELD documento      AS CHARACTER FORMAT "x(190)". /*[ Nome real do arquivo ]*/
            
            
//{moupc/escd0125-docs.i}

/* Parameters Definitions ---                                           */
DEF INPUT PARAMETER p-nome-abrev    AS CHAR  NO-UNDO. 
DEF INPUT PARAMETER p-nr-pedcli     AS CHAR  NO-UNDO. 
DEF INPUT PARAMETER p-nr-seq-embarq AS CHAR  NO-UNDO. 

/* Local Variable Definitions ---                                       */
DEF VAR c-estab             AS CHAR                         NO-UNDO.
DEF VAR p-dir-geracao       AS CHAR                         NO-UNDO.
DEF VAR stat                AS INT                          NO-UNDO.
DEF VAR c-arquivo-upload    AS CHAR                         NO-UNDO.

DEFINE VARIABLE vUserRede AS CHARACTER NO-UNDO.

DEFINE VARIABLE r-temp AS ROWID NO-UNDO.


/* procedures */
/*
PROCEDURE WinExec EXTERNAL "kernel32.dll": 
    DEFINE INPUT PARAMETER prog_name AS CHARACTER. 
    DEFINE INPUT PARAMETER prog_style AS SHORT.     
END PROCEDURE.
*/
/*
PROCEDURE FindExecutableA EXTERNAL "shell32.dll":
  define input parameter lpFile as char.
  define input parameter lpDirectory as char.
  define input-output parameter lpResult as char.
  define return parameter hInstance as long.
END.
*/

FUNCTION login-windows RETURNS CHARACTER. 

    define variable cUserID as character no-undo. 
    define variable iResult as integer no-undo. 
    define variable iSize as integer no-undo. 

    assign cUserID = fill(' ', 256) 
             iSize = 255. 

    run GetUserNameA(output cUserID, input-output iSize, output iResult). 

    return cUserID. 
end function. 

ASSIGN vUserRede = login-windows().

procedure GetUserNameA external "advapi32.dll": 
    define output parameter cUserID as character no-undo. 
    define input-output parameter iBuffer as long no-undo. 
    define return parameter iResult as short no-undo. 
end procedure.

{utp\ut-glob.i}

{esp\opendoc.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE SmartDialog
&Scoped-define DB-AWARE no

&Scoped-define ADM-CONTAINER DIALOG-BOX

/* Name of designated FRAME-NAME and/or first browse and/or first query */
&Scoped-define FRAME-NAME D-Dialog
&Scoped-define BROWSE-NAME br-documento

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES tt-documento cta-emitente

/* Definitions for BROWSE br-documento                                  */
&Scoped-define FIELDS-IN-QUERY-br-documento tt-documento.abrir tt-documento.documento   
&Scoped-define ENABLED-FIELDS-IN-QUERY-br-documento   
&Scoped-define SELF-NAME br-documento
&Scoped-define QUERY-STRING-br-documento FOR EACH tt-documento WHERE                                  tt-documento.documento   BEGINS fi-arquivo-busca
&Scoped-define OPEN-QUERY-br-documento OPEN QUERY {&SELF-NAME} FOR EACH tt-documento WHERE                                  tt-documento.documento   BEGINS fi-arquivo-busca.
&Scoped-define TABLES-IN-QUERY-br-documento tt-documento
&Scoped-define FIRST-TABLE-IN-QUERY-br-documento tt-documento


/* Definitions for DIALOG-BOX D-Dialog                                  */
&Scoped-define OPEN-BROWSERS-IN-QUERY-D-Dialog ~
    ~{&OPEN-QUERY-br-documento}
&Scoped-define QUERY-STRING-D-Dialog FOR EACH cta-emitente SHARE-LOCK
&Scoped-define OPEN-QUERY-D-Dialog OPEN QUERY D-Dialog FOR EACH cta-emitente SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-D-Dialog cta-emitente
&Scoped-define FIRST-TABLE-IN-QUERY-D-Dialog cta-emitente


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS rt-buttom rt-buttom-2 br-documento bt-upload ~
bt-excluir fi-arquivo-busca bt-buscar bt-ok tb-todos 
&Scoped-Define DISPLAYED-OBJECTS fi-diretorio fi-arquivo-busca tb-todos 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON bt-buscar 
     IMAGE-UP FILE "image/gr-ent.bmp":U
     LABEL "" 
     SIZE 4 BY .96 TOOLTIP "Buscar".

DEFINE BUTTON bt-excluir 
     LABEL "Excluir" 
     SIZE 10.86 BY 1 TOOLTIP "Excluir Arquivo".

DEFINE BUTTON bt-ok 
     LABEL "&Visualizar" 
     SIZE 10.86 BY 1.

DEFINE BUTTON bt-upload 
     LABEL "Adicionar" 
     SIZE 10.86 BY 1 TOOLTIP "Adicionar Arquivo".

DEFINE VARIABLE fi-arquivo-busca AS CHARACTER FORMAT "X(6)":U 
     VIEW-AS FILL-IN 
     SIZE 25 BY .88 TOOLTIP "Nome do arquivo para Busca" NO-UNDO.

DEFINE VARIABLE fi-diretorio AS CHARACTER FORMAT "X(80)":U 
     LABEL "Diretorio" 
     VIEW-AS FILL-IN 
     SIZE 68 BY .88 NO-UNDO.

DEFINE RECTANGLE rt-buttom
     EDGE-PIXELS 2 GRAPHIC-EDGE    
     SIZE 83 BY 1.42
     BGCOLOR 7 .

DEFINE RECTANGLE rt-buttom-2
     EDGE-PIXELS 2 GRAPHIC-EDGE    
     SIZE 83 BY 1.42
     BGCOLOR 7 .

DEFINE VARIABLE tb-todos AS LOGICAL INITIAL no 
     LABEL "Todos" 
     VIEW-AS TOGGLE-BOX
     SIZE 9 BY .83
     BGCOLOR 7  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY br-documento FOR 
      tt-documento SCROLLING.

DEFINE QUERY D-Dialog FOR 
      cta-emitente SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE br-documento
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS br-documento D-Dialog _FREEFORM
  QUERY br-documento DISPLAY
      tt-documento.abrir                 COLUMN-LABEL "  " 
      tt-documento.documento             COLUMN-LABEL "Documento(s)"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 81.43 BY 7.25
         FONT 0 ROW-HEIGHT-CHARS .58 FIT-LAST-COLUMN.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME D-Dialog
     fi-diretorio AT ROW 1.25 COL 5.15 WIDGET-ID 2
     br-documento AT ROW 2.5 COL 1.57 WIDGET-ID 200
     bt-upload AT ROW 10.75 COL 1.29 WIDGET-ID 280
     bt-excluir AT ROW 10.75 COL 12 WIDGET-ID 6
     fi-arquivo-busca AT ROW 10.75 COL 31 NO-LABEL WIDGET-ID 282
     bt-buscar AT ROW 10.75 COL 56.43 WIDGET-ID 276
     bt-ok AT ROW 10.75 COL 72 WIDGET-ID 278
     tb-todos AT ROW 10.83 COL 62.29 WIDGET-ID 284
     rt-buttom AT ROW 10.5 COL 1
     rt-buttom-2 AT ROW 1 COL 1 WIDGET-ID 286
     SPACE(0.42) SKIP(9.70)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Gerenciador Arquivos" WIDGET-ID 100.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: SmartDialog
   Allow: Basic,Browse,DB-Fields,Query,Smart
   Other Settings: COMPILE
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _INCLUDED-LIB D-Dialog 
/* ************************* Included-Libraries *********************** */

{src/adm/method/containr.i}
{include/d-dialog.i}
{utp/ut-glob.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME




/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX D-Dialog
   FRAME-NAME L-To-R                                                    */
/* BROWSE-TAB br-documento fi-diretorio D-Dialog */
ASSIGN 
       FRAME D-Dialog:SCROLLABLE       = FALSE
       FRAME D-Dialog:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN fi-arquivo-busca IN FRAME D-Dialog
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN fi-diretorio IN FRAME D-Dialog
   NO-ENABLE ALIGN-L                                                    */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE br-documento
/* Query rebuild information for BROWSE br-documento
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH tt-documento WHERE
                                 tt-documento.documento   BEGINS fi-arquivo-busca
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE br-documento */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX D-Dialog
/* Query rebuild information for DIALOG-BOX D-Dialog
     _TblList          = "emsfnd.cta-emitente"
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX D-Dialog */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME D-Dialog
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL D-Dialog D-Dialog
ON WINDOW-CLOSE OF FRAME D-Dialog /* Gerenciador Arquivos */
DO:  
  /* Add Trigger to equate WINDOW-CLOSE to END-ERROR. */
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME br-documento
&Scoped-define SELF-NAME br-documento
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL br-documento D-Dialog
ON MOUSE-SELECT-CLICK OF br-documento IN FRAME D-Dialog
DO:
    r-temp  = IF AVAIL tt-documento THEN ROWID(tt-documento) ELSE ?. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL br-documento D-Dialog
ON MOUSE-SELECT-DBLCLICK OF br-documento IN FRAME D-Dialog
DO:
    IF AVAIL tt-documento THEN 
       IF tt-documento.abrir = "X" THEN ASSIGN tt-documento.abrir = "" .
       ELSE                             ASSIGN tt-documento.abrir = "X".
    
    
    {&OPEN-QUERY-{&BROWSE-NAME}}

    IF AVAIL tt-documento THEN
    REPOSITION br-documento TO ROWID r-temp.

    RUN pi-label-bt-ok.



END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-buscar
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-buscar D-Dialog
ON CHOOSE OF bt-buscar IN FRAME D-Dialog
DO:
    ASSIGN INPUT FRAME {&FRAME-NAME} fi-arquivo-busca.

    {&OPEN-QUERY-br-documento}

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-excluir
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-excluir D-Dialog
ON CHOOSE OF bt-excluir IN FRAME D-Dialog /* Excluir */
DO:

    run utp/ut-msgs.p (input "show":U,
                       input 27100,
                       input "Exclus∆o Foto~~Confirma exclus∆o Foto Selecionada ?").
    IF RETURN-VALUE <> "YES" THEN
        RETURN "NOK".

    RUN pi-apagar-documento.


    SESSION:SET-WAIT-STATE("general":U).
    RUN pi-buscar-documento.
    SESSION:SET-WAIT-STATE("":U).

    bt-ok:SENSITIVE IN FRAME {&FRAME-NAME} = NO.


   {&OPEN-QUERY-br-documento}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-ok
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-ok D-Dialog
ON CHOOSE OF bt-ok IN FRAME D-Dialog /* Visualizar */
DO:
    RUN pi-abrir-documento.

    APPLY "CLOSE" TO THIS-PROCEDURE.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-upload
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-upload D-Dialog
ON CHOOSE OF bt-upload IN FRAME D-Dialog /* Adicionar */
DO:
    RUN pi-upload-documento.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME fi-arquivo-busca
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fi-arquivo-busca D-Dialog
ON RETURN OF fi-arquivo-busca IN FRAME D-Dialog
DO:
    APPLY "CHOOSE" TO bt-buscar IN FRAME {&FRAME-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME fi-diretorio
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fi-diretorio D-Dialog
ON RETURN OF fi-diretorio IN FRAME D-Dialog /* Diretorio */
DO:
    APPLY "CHOOSE" TO bt-buscar IN FRAME {&FRAME-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME tb-todos
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL tb-todos D-Dialog
ON VALUE-CHANGED OF tb-todos IN FRAME D-Dialog /* Todos */
DO:
  IF SELF:CHECKED THEN
     DO:
        FOR EACH tt-documento:
            ASSIGN tt-documento.abrir = "X".
        END.
     END.
  ELSE    
     DO:
        FOR EACH tt-documento:
            ASSIGN tt-documento.abrir = "".
        END.
     END.

  RUN pi-label-bt-ok.

   {&OPEN-QUERY-br-documento}

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK D-Dialog 


/* ***************************  Main Block  *************************** */


{src/adm/template/dialogmn.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE adm-create-objects D-Dialog  _ADM-CREATE-OBJECTS
PROCEDURE adm-create-objects :
/*------------------------------------------------------------------------------
  Purpose:     Create handles for all SmartObjects used in this procedure.
               After SmartObjects are initialized, then SmartLinks are added.
  Parameters:  <none>
------------------------------------------------------------------------------*/

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE adm-row-available D-Dialog  _ADM-ROW-AVAILABLE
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI D-Dialog  _DEFAULT-DISABLE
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
  HIDE FRAME D-Dialog.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI D-Dialog  _DEFAULT-ENABLE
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
  DISPLAY fi-diretorio fi-arquivo-busca tb-todos 
      WITH FRAME D-Dialog.
  ENABLE rt-buttom rt-buttom-2 br-documento bt-upload bt-excluir 
         fi-arquivo-busca bt-buscar bt-ok tb-todos 
      WITH FRAME D-Dialog.
  VIEW FRAME D-Dialog.
  {&OPEN-BROWSERS-IN-QUERY-D-Dialog}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE local-destroy D-Dialog 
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE local-initialize D-Dialog 
PROCEDURE local-initialize :
/*------------------------------------------------------------------------------
  Purpose:     Override standard ADM method
  Notes:       
------------------------------------------------------------------------------*/

  /* Code placed here will execute PRIOR to standard behavior. */

  {utp/ut9000.i "esft4002-fotos" "2.06.00.001"}

  /* Dispatch standard ADM method.                             */
  RUN dispatch IN THIS-PROCEDURE ( INPUT 'initialize':U ) .

  /*--
  ** Procedure...:  InitializeLayout
  --*/
  
    /*ASSIGN usrRede = login-windows().*/
    /*
    FIND FIRST param-global NO-LOCK NO-ERROR.
    FIND first mgcad.empresa WHERE 
               empresa.ep-codigo = param-global.empresa-prin NO-LOCK NO-ERROR.
    */
    //ASSIGN c-diretorio = c-diretorio + ENTRY(INT(empresa.ep-codigo),cListaPasta) + "\".
    
    //FRAME  default-frame:FONT = 10.
    //BROWSE br-documento :FONT = 10.

    {esp/esft4002-emb.i}

    stat = OS-ERROR.
    IF stat NE 0 THEN
        MESSAGE "Directory not created. System Error #" stat.

    fi-diretorio:SCREEN-VALUE IN FRAME {&FRAME-NAME} = p-dir-geracao.

    SESSION:SET-WAIT-STATE("general":U).
    RUN pi-buscar-documento.
    SESSION:SET-WAIT-STATE("":U).

    bt-ok:SENSITIVE IN FRAME {&FRAME-NAME} = NO.

   {&OPEN-QUERY-br-documento}
   
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-abrir-documento D-Dialog 
PROCEDURE pi-abrir-documento :
/*--
  **  Procedure...: pi-abrir-documento
  --*/
  
DEFINE VARIABLE c-doc-aux    AS CHARACTER                     NO-UNDO.  
  
FOR EACH tt-documento WHERE 
         tt-documento.abrir <> "":

    ASSIGN c-doc-aux   = p-dir-geracao + tt-documento.documento.

    IF SEARCH(c-doc-aux) = ? THEN DO:
        MESSAGE "Documento n∆o encontrado - " + c-doc-aux
                VIEW-AS ALERT-BOX ERROR.
    END.
    ELSE
        OS-COMMAND NO-WAIT VALUE('"' + c-doc-aux + '"').
        //RUN OpenDocument(c-doc-aux).

END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-apagar-documento D-Dialog 
PROCEDURE pi-apagar-documento :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEFINE VARIABLE c-doc-aux    AS CHARACTER                     NO-UNDO.  

FOR EACH tt-documento WHERE 
         tt-documento.abrir <> "":

    ASSIGN c-doc-aux   = p-dir-geracao + tt-documento.documento.
    IF SEARCH(c-doc-aux) = ? THEN DO:
        MESSAGE "Documento n∆o encontrado - " + c-doc-aux
                VIEW-AS ALERT-BOX ERROR.
    END.
    ELSE
        OS-DELETE VALUE(c-doc-aux) NO-ERROR.
END.


END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-buscar-documento D-Dialog 
PROCEDURE pi-buscar-documento :
/*--
  **  Procedure...: pi-buscar-documento
  --*/
  
  DEFINE VARIABLE c-tipo        AS CHARACTER                                      NO-UNDO.
  DEFINE VARIABLE c-aux         AS CHARACTER FORMAT "x(190)"                      NO-UNDO.
  DEFINE VARIABLE i-pos         AS INTEGER                                        NO-UNDO.
  DEFINE VARIABLE c-comando     AS CHARACTER                                      NO-UNDO.
  DEFINE VARIABLE arquivo       AS CHARACTER                                      NO-UNDO.
  DEFINE VARIABLE ctime         AS CHARACTER                                      NO-UNDO.

  EMPTY TEMP-TABLE tt-documento.

  INPUT FROM OS-DIR(p-dir-geracao) NO-ATTR-LIST.

  REPEAT :

      IMPORT arquivo.

      IF arquivo BEGINS '.' THEN
          NEXT.

      CREATE tt-documento.
      ASSIGN tt-documento.documento = arquivo.
  
  END.

  /* OS-DELETE VALUE(cSaida). */


  
  /***** OUTRA MANEIRA
  c-comando   = "dir /b " + c-diretorio + "*.*".
  INPUT THROUGH VALUE(c-comando) NO-CONSOLE. 
        REPEAT : 
           IMPORT UNFORMATTED c-aux NO-ERROR. 
        
           IF NOT c-aux BEGINS STRING(p-cod-emitente) THEN NEXT.
          
            CREATE tt-documento.
            ASSIGN tt-documento.documento    = c-aux
                   tt-documento.cod-emitente = INT( SUBSTRING( c-aux,1,6 ) )
                   tt-documento.arquivo      = SUBSTRING(tt-documento.documento,7,LENGTH(tt-documento.documento) - 3) NO-ERROR.
                     
               
        END.
  INPUT CLOSE.
  ****/
  
  {&OPEN-QUERY-br-documento}

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-label-bt-ok D-Dialog 
PROCEDURE pi-label-bt-ok :
/*------------------------------------------------------------------------------*
 *                                                                              *
 *------------------------------------------------------------------------------*/

IF NOT CAN-FIND( FIRST tt-documento WHERE 
                       tt-documento.abrir <> "" ) THEN
    bt-ok:SENSITIVE IN FRAME {&FRAME-NAME} = NO.
ELSE
    bt-ok:SENSITIVE IN FRAME {&FRAME-NAME} = YES.
 

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-selecionar-documento D-Dialog 
PROCEDURE pi-selecionar-documento :
/*
 * Procedure: pi-selecionar-documento
 */
 
    DEFINE VARIABLE procname AS CHARACTER NO-UNDO.
    DEFINE VARIABLE OKpressed AS LOGICAL INITIAL TRUE.

    SYSTEM-DIALOG GET-FILE procname
        TITLE      "Selecione o arquivo..."
        FILTERS    "Selecao de Arquivos (*.*)" "*.*",
                   "Todos os Arquivos (*.*)"     "*.*"

        USE-FILENAME
        UPDATE OKpressed.
    
    IF procname <> ""  THEN
       DO:
           ASSIGN c-arquivo-upload = procname.
       END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-upload-documento D-Dialog 
PROCEDURE pi-upload-documento :
/*--
  **  Procedure...: pi-updload-documento
  --*/

  DEFINE VARIABLE c_nameArchiveUpload AS CHARACTER NO-UNDO.
  DEFINE VARIABLE c_sourceFileName    AS CHARACTER NO-UNDO.
  DEFINE VARIABLE c_copyFileName      AS CHARACTER NO-UNDO.
  
  RUN pi-selecionar-documento.
  
  IF c-arquivo-upload = "" THEN 
     RETURN NO-APPLY.

  c-arquivo-upload    = REPLACE(c-arquivo-upload,"/","\").
  c_nameArchiveUpload = SUBSTRING(c-arquivo-upload,R-INDEX(c-arquivo-upload,"\") + 1,LENGTH(c-arquivo-upload)).

  c_sourceFileName    = c-arquivo-upload.
  c_copyFileName      = p-dir-geracao + c_nameArchiveUpload.

  FIND FIRST tt-documento WHERE 
             tt-documento.documento = c_nameArchiveUpload NO-LOCK NO-ERROR.

  IF AVAIL tt-documento THEN DO:

      MESSAGE "J† existe um arquivo com esse nome!" SKIP 
              "Deseja substiu°-lo ?"                VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO UPDATE l-substituir AS LOGICAL.

      IF NOT l-substituir THEN RETURN NO-APPLY.
      ELSE  DO:  
          OS-COPY VALUE ( p-dir-geracao + tt-documento.documento ) VALUE ( p-dir-geracao + "Backup\" + tt-documento.documento ).
      END.

  END.

  OS-COPY VALUE(c_sourceFileName) VALUE(c_copyFileName).
  
  MESSAGE "Arquivo " IF l-substituir THEN "substitu°do" 
                     ELSE                 "adicionado" " com sucesso!" VIEW-AS ALERT-BOX INFO BUTTONS OK.

  /*** OpenQuery ***/
  RUN  pi-buscar-documento.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE send-records D-Dialog  _ADM-SEND-RECORDS
PROCEDURE send-records :
/*------------------------------------------------------------------------------
  Purpose:     Send record ROWID's for all tables used by
               this file.
  Parameters:  see template/snd-head.i
------------------------------------------------------------------------------*/

  /* Define variables needed by this internal procedure.               */
  {src/adm/template/snd-head.i}

  /* For each requested table, put it's ROWID in the output list.      */
  {src/adm/template/snd-list.i "cta-emitente"}
  {src/adm/template/snd-list.i "tt-documento"}

  /* Deal with any unexpected table requests before closing.           */
  {src/adm/template/snd-end.i}

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE state-changed D-Dialog 
PROCEDURE state-changed :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
  DEFINE INPUT PARAMETER p-issuer-hdl AS HANDLE NO-UNDO.
  DEFINE INPUT PARAMETER p-state AS CHARACTER NO-UNDO.
  
  run pi-trata-state (p-issuer-hdl, p-state).
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

