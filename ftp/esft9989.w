&ANALYZE-SUSPEND _VERSION-NUMBER AB_v10r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME C-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS C-Win 
/*------------------------------------------------------------------------

  File: 

  Description: 

  Input Parameters:
      <none>

  Output Parameters:
      <none>

  Author: 

  Created: 

------------------------------------------------------------------------*/
/*          This .W file was created with the Progress AppBuilder.      */
/*----------------------------------------------------------------------*/

/* Create an unnamed pool to store all the widgets created 
     by this procedure. This is a good default which assures
     that this procedure's triggers and internal procedures 
     will execute in this procedure's storage, and that proper
     cleanup will occur on deletion of the procedure. */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window
&Scoped-define DB-AWARE no

/* Name of designated FRAME-NAME and/or first browse and/or first query */
&Scoped-define FRAME-NAME DEFAULT-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS RECT-14 IMAGE-1 IMAGE-2 RECT-15 fi-dt-inicio ~
fi-dt-fim rs-tipo-rel btn-exec btn-cancel 
&Scoped-Define DISPLAYED-OBJECTS fi-dt-inicio fi-dt-fim rs-tipo-rel 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VARIABLE C-Win AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON btn-cancel 
     LABEL "Cancelar" 
     SIZE 10 BY 1.

DEFINE BUTTON btn-exec 
     LABEL "Executar" 
     SIZE 10 BY 1.

DEFINE VARIABLE fi-dt-fim AS DATE FORMAT "99/99/9999":U INITIAL 01/01/9999 
     VIEW-AS FILL-IN 
     SIZE 11.38 BY .8 NO-UNDO.

DEFINE VARIABLE fi-dt-inicio AS DATE FORMAT "99/99/9999":U INITIAL 01/01/1111 
     VIEW-AS FILL-IN 
     SIZE 11.13 BY .8 NO-UNDO.

DEFINE IMAGE IMAGE-1
     FILENAME "image\im-fir":U
     SIZE 3.13 BY .8.

DEFINE IMAGE IMAGE-2
     FILENAME "image\im-las":U
     SIZE 2.75 BY .8.

DEFINE VARIABLE rs-tipo-rel AS INTEGER INITIAL 1 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "BOX", 1,
"Separa‡Æo", 2,
"Carteira de Pedidos", 3
     SIZE 22.25 BY 3 NO-UNDO.

DEFINE RECTANGLE RECT-12
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 47.25 BY 10.4
     FGCOLOR 0 .

DEFINE RECTANGLE RECT-14
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 43 BY 2.4.

DEFINE RECTANGLE RECT-15
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 43 BY 5.

DEFINE RECTANGLE RECT-Embaixo
     EDGE-PIXELS 2 GRAPHIC-EDGE    
     SIZE 47.25 BY 1.43
     BGCOLOR 7 FGCOLOR 7 .


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME DEFAULT-FRAME
     fi-dt-inicio AT ROW 3.8 COL 8.13 COLON-ALIGNED NO-LABEL WIDGET-ID 44
     fi-dt-fim AT ROW 3.8 COL 28.5 COLON-ALIGNED NO-LABEL WIDGET-ID 46
     rs-tipo-rel AT ROW 7.5 COL 10.25 NO-LABEL WIDGET-ID 62
     btn-exec AT ROW 13.07 COL 3.5 WIDGET-ID 8
     btn-cancel AT ROW 13.07 COL 38.25 WIDGET-ID 10
     "   Defina o tipo:" VIEW-AS TEXT
          SIZE 19.38 BY .6 AT ROW 6.1 COL 6.13 WIDGET-ID 60
     "   Defina o per¡odo:" VIEW-AS TEXT
          SIZE 19.38 BY .6 AT ROW 2.53 COL 6.13 WIDGET-ID 22
     RECT-12 AT ROW 1.8 COL 2.25 WIDGET-ID 2
     RECT-Embaixo AT ROW 12.8 COL 2.25 WIDGET-ID 4
     RECT-14 AT ROW 2.83 COL 4.5 WIDGET-ID 6
     IMAGE-1 AT ROW 3.87 COL 22.13 WIDGET-ID 48
     IMAGE-2 AT ROW 3.87 COL 27.13 WIDGET-ID 50
     RECT-15 AT ROW 6.4 COL 4.5 WIDGET-ID 58
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COLUMN 1 ROW 1
         SIZE 49.75 BY 13.6 WIDGET-ID 100.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Window
   Allow: Basic,Browse,DB-Fields,Window,Query
   Other Settings: COMPILE
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW C-Win ASSIGN
         HIDDEN             = YES
         TITLE              = "<insert window title>"
         HEIGHT             = 13.63
         WIDTH              = 49.63
         MAX-HEIGHT         = 26.43
         MAX-WIDTH          = 192
         VIRTUAL-HEIGHT     = 26.43
         VIRTUAL-WIDTH      = 192
         RESIZE             = yes
         SCROLL-BARS        = no
         STATUS-AREA        = no
         BGCOLOR            = ?
         FGCOLOR            = ?
         KEEP-FRAME-Z-ORDER = yes
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW C-Win
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME DEFAULT-FRAME
   FRAME-NAME                                                           */
/* SETTINGS FOR RECTANGLE RECT-12 IN FRAME DEFAULT-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-Embaixo IN FRAME DEFAULT-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(C-Win)
THEN C-Win:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME C-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL C-Win C-Win
ON END-ERROR OF C-Win /* <insert window title> */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL C-Win C-Win
ON WINDOW-CLOSE OF C-Win /* <insert window title> */
DO:
  /* This event will close the window and terminate the procedure.  */
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME btn-cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL btn-cancel C-Win
ON CHOOSE OF btn-cancel IN FRAME DEFAULT-FRAME /* Cancelar */
DO:
    /* Envia o comando para fechar a janela atual */
    APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME btn-exec
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL btn-exec C-Win
ON CHOOSE OF btn-exec IN FRAME DEFAULT-FRAME /* Executar */
DO:
    DEFINE VARIABLE c-caminho-arquivo AS CHARACTER NO-UNDO.

    ASSIGN fi-dt-inicio
           fi-dt-fim
           rs-tipo-rel.

    /* Validacao 1: Verifica se as datas foram preenchidas */
    IF fi-dt-inicio = ? OR fi-dt-fim = ? THEN DO:
        MESSAGE "Por favor, preencha a data de inicio e a data de fim para gerar o relatorio."
            VIEW-AS ALERT-BOX WARNING TITLE "Atencao".
        RETURN NO-APPLY.
    END.

    /* Validacao 2: Verifica se a ordem das datas esta correta */
    IF fi-dt-inicio > fi-dt-fim THEN DO:
        MESSAGE "A data de inicio nao pode ser maior que a data de fim."
            VIEW-AS ALERT-BOX WARNING TITLE "Atencao".
        RETURN NO-APPLY.
    END.

    /* Define um caminho base com extensao XLSX */
    c-caminho-arquivo = OS-GETENV("TEMP") + "\Acomp_Temp.xlsx".

    SESSION:SET-WAIT-STATE("GENERAL").

    /* Chama o programa .p passando os parametros da tela */
    RUN ftp/esft9989rp.r (
        INPUT fi-dt-inicio,
        INPUT fi-dt-fim,
        INPUT c-caminho-arquivo,
        INPUT rs-tipo-rel
    ).

    SESSION:SET-WAIT-STATE("").

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK C-Win 


/* ***************************  Main Block  *************************** */

/* Set CURRENT-WINDOW: this will parent dialog-boxes and frames.        */
ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}.
       
{utp/ut-glob.i}
{src/adm/method/containr.i}
{utp/ut9000.i "esft9989" "12.01.04.000"}

/* The CLOSE event can be used from inside or outside the procedure to  */
/* terminate it.                                                        */
ON CLOSE OF THIS-PROCEDURE 
   RUN disable_UI.

/* Best default for GUI applications is...                              */
PAUSE 0 BEFORE-HIDE.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
  RUN enable_UI.
  IF NOT THIS-PROCEDURE:PERSISTENT THEN
    WAIT-FOR CLOSE OF THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI C-Win  _DEFAULT-DISABLE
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
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(C-Win)
  THEN DELETE WIDGET C-Win.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI C-Win  _DEFAULT-ENABLE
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
  DISPLAY fi-dt-inicio fi-dt-fim rs-tipo-rel 
      WITH FRAME DEFAULT-FRAME IN WINDOW C-Win.
  ENABLE RECT-14 IMAGE-1 IMAGE-2 RECT-15 fi-dt-inicio fi-dt-fim rs-tipo-rel 
         btn-exec btn-cancel 
      WITH FRAME DEFAULT-FRAME IN WINDOW C-Win.
  {&OPEN-BROWSERS-IN-QUERY-DEFAULT-FRAME}
  VIEW C-Win.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

