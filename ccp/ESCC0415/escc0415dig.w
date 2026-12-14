&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI ADM1
&ANALYZE-RESUME
/* Connected Databases 
          rtb              PROGRESS
*/
&Scoped-define WINDOW-NAME w-window
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS w-window 
/********************************************************************************
** Copyright DATASUL S.A. (1997)
** Todos os Direitos Reservados.
**
** Este fonte e de propriedade exclusiva da DATASUL, sua reproducao
** parcial ou total por qualquer meio, so podera ser feita mediante
** autorizacao expressa.
*******************************************************************************/
{include/i-prgvrs.i CC0415DIG 2.00.00.004}  /*** 010004 ***/

&IF "{&EMSFND_VERSION}" >= "1.00"
&THEN
{include/i-license-manager.i CC0415DIG MCC}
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

define temp-table tt-dg-aux no-undo
    field conteudo      AS CHAR FORMAT "X(12)"
    field descricao     AS CHAR FORMAT "X(40)"
    field indicador     AS CHAR FORMAT "X(15)".

/* Defini‡Æo tt-param, tt-digita e tt-raw-digita */
{ccp/escc0415.i}

def input-output parameter table for tt-digita.
def input        parameter pc-indicador as char format "x(15)" no-undo.
/*
"Fornecedor":U
"Comprador":U
"Deposito":U
*/

def buffer b-tt-dg-aux for tt-dg-aux.

def var l-passou           as log     init no  no-undo.
def var l-zoom             as log     init yes no-undo.
def var l-habilita         as log     init no  no-undo.

def var c-arq-digita       as char    no-undo.
def var l-ok               as logical no-undo.
def var r-tt-dg-aux        as rowid   no-undo. 
def var c-estabel          as char format "x(5)" no-undo.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE JanelaDetalhe
&Scoped-define DB-AWARE no

&Scoped-define ADM-CONTAINER WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME F-Main
&Scoped-define BROWSE-NAME br-dig-browser

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES tt-dg-aux

/* Definitions for BROWSE br-dig-browser                                */
&Scoped-define FIELDS-IN-QUERY-br-dig-browser tt-dg-aux.conteudo tt-dg-aux.descricao   
&Scoped-define ENABLED-FIELDS-IN-QUERY-br-dig-browser tt-dg-aux.conteudo   
&Scoped-define ENABLED-TABLES-IN-QUERY-br-dig-browser tt-dg-aux
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-br-dig-browser tt-dg-aux
&Scoped-define SELF-NAME br-dig-browser
&Scoped-define OPEN-QUERY-br-dig-browser OPEN QUERY br-dig-browser FOR EACH tt-dg-aux where tt-dg-aux.indicador = pc-indicador.
&Scoped-define TABLES-IN-QUERY-br-dig-browser tt-dg-aux
&Scoped-define FIRST-TABLE-IN-QUERY-br-dig-browser tt-dg-aux


/* Definitions for FRAME F-Main                                         */
&Scoped-define OPEN-BROWSERS-IN-QUERY-F-Main ~
    ~{&OPEN-QUERY-br-dig-browser}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS br-dig-browser bt-inserir bt-retirar ~
bt-salvar bt-recuperar bt-ok bt-ajuda RECT-1 RECT-14 
&Scoped-Define DISPLAYED-OBJECTS c-inf-codigo 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR w-window AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON bt-ajuda 
     LABEL "Ajuda" 
     SIZE 10 BY 1.

DEFINE BUTTON bt-can AUTO-END-KEY 
     IMAGE-UP FILE "image~\im-can":U
     IMAGE-INSENSITIVE FILE "image~\ii-can":U
     LABEL "Ca&n" 
     SIZE 4 BY 1.25
     FONT 4.

DEFINE BUTTON bt-inserir 
     LABEL "Inserir" 
     SIZE 14 BY 1.

DEFINE BUTTON bt-ok AUTO-GO 
     LABEL "OK" 
     SIZE 10 BY 1.

DEFINE BUTTON bt-recuperar 
     LABEL "Recuperar" 
     SIZE 14 BY 1.

DEFINE BUTTON bt-retirar 
     LABEL "Retirar" 
     SIZE 14 BY 1.

DEFINE BUTTON bt-salvar 
     LABEL "Salvar" 
     SIZE 14 BY 1.

DEFINE BUTTON bt-sav 
     IMAGE-UP FILE "image~\im-sav":U
     IMAGE-INSENSITIVE FILE "image~\ii-sav":U
     LABEL "&Sav" 
     SIZE 4 BY 1.25
     FONT 4.

DEFINE VARIABLE c-inf-codigo AS CHARACTER FORMAT "X(12)" 
     VIEW-AS FILL-IN 
     SIZE 15.72 BY .88 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 77.86 BY 1.38
     BGCOLOR 7 .

DEFINE RECTANGLE RECT-14
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 19.14 BY 7.96.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY br-dig-browser FOR 
      tt-dg-aux SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE br-dig-browser
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS br-dig-browser w-window _FREEFORM
  QUERY br-dig-browser DISPLAY
      tt-dg-aux.conteudo label "Codigo         "
      tt-dg-aux.descricao label "Descri‡Æo"
ENABLE
tt-dg-aux.conteudo
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 56.14 BY 8
         BGCOLOR 15 .


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME F-Main
     br-dig-browser AT ROW 1.25 COL 3
     c-inf-codigo AT ROW 3.42 COL 60.43 COLON-ALIGNED NO-LABEL
     bt-can AT ROW 5.46 COL 68.57 HELP
          "Cancela altera‡äes"
     bt-sav AT ROW 5.46 COL 72.72 HELP
          "Confirma altera‡äes"
     bt-inserir AT ROW 9.25 COL 3
     bt-retirar AT ROW 9.25 COL 17
     bt-salvar AT ROW 9.25 COL 31
     bt-recuperar AT ROW 9.25 COL 45
     bt-ok AT ROW 10.71 COL 3
     bt-ajuda AT ROW 10.71 COL 69
     RECT-1 AT ROW 10.5 COL 2
     RECT-14 AT ROW 1.25 COL 60.29
     "C¢digo:" VIEW-AS TEXT
          SIZE 10.43 BY .67 AT ROW 2.71 COL 62.14
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 80 BY 11.08.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: JanelaDetalhe
   Allow: Basic,Browse,DB-Fields,Smart,Window,Query
   Container Links: 
   Add Fields to: Neither
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW w-window ASSIGN
         HIDDEN             = YES
         TITLE              = "<insert Custom SmartWindow title>"
         HEIGHT             = 11.08
         WIDTH              = 80.14
         MAX-HEIGHT         = 21.13
         MAX-WIDTH          = 114.29
         VIRTUAL-HEIGHT     = 21.13
         VIRTUAL-WIDTH      = 114.29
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
                                                                        */
/* BROWSE-TAB br-dig-browser 1 F-Main */
/* SETTINGS FOR BUTTON bt-can IN FRAME F-Main
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON bt-sav IN FRAME F-Main
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN c-inf-codigo IN FRAME F-Main
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(w-window)
THEN w-window:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE br-dig-browser
/* Query rebuild information for BROWSE br-dig-browser
     _START_FREEFORM
OPEN QUERY br-dig-browser FOR EACH tt-dg-aux where tt-dg-aux.indicador = pc-indicador.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE br-dig-browser */
&ANALYZE-RESUME





/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME w-window
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL w-window w-window
ON END-ERROR OF w-window /* <insert Custom SmartWindow title> */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL w-window w-window
ON WINDOW-CLOSE OF w-window /* <insert Custom SmartWindow title> */
DO:
  /* This ADM code must be left here in order for the SmartWindow
     and its descendents to terminate properly on exit. */
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME br-dig-browser
&Scoped-define SELF-NAME br-dig-browser
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL br-dig-browser w-window
ON DEL OF br-dig-browser IN FRAME F-Main
DO:
   apply 'choose' to bt-retirar in frame {&frame-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL br-dig-browser w-window
ON END-ERROR OF br-dig-browser IN FRAME F-Main
ANYWHERE 
DO: 
    if  br-dig-browser:new-row in frame {&frame-name} then do:
        if  avail tt-dg-aux then
            delete tt-dg-aux.
        if  br-dig-browser:delete-current-row() in frame {&frame-name} then. 
    end.                                                               
    else do:
        get current br-dig-browser.
    end.
    return no-apply.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL br-dig-browser w-window
ON ENTER OF br-dig-browser IN FRAME F-Main
ANYWHERE
DO:
    apply 'tab' to self.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL br-dig-browser w-window
ON INS OF br-dig-browser IN FRAME F-Main
DO:
   apply 'choose' to bt-inserir in frame {&frame-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL br-dig-browser w-window
ON OFF-END OF br-dig-browser IN FRAME F-Main
DO:
   apply 'entry' to bt-inserir in frame {&frame-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL br-dig-browser w-window
ON ROW-ENTRY OF br-dig-browser IN FRAME F-Main
DO:
   if br-dig-browser:new-row in frame {&frame-name} then 
      l-passou = no.
   else
      l-passou = yes.   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL br-dig-browser w-window
ON ROW-LEAVE OF br-dig-browser IN FRAME F-Main
DO:
/**************
   if /*num-results('br-dig-browser') = 1 or */ br-dig-browser:new-row in frame {&frame-name} then do transaction on 
      error undo, return no-apply:

      create tt-dg-aux.
      assign input browse br-dig-browser tt-dg-aux.conteudo
                                      tt-dg-aux.descricao
                                      tt-dg-aux.indicador    = pc-indicador.
   end.

   if l-zoom = yes then 
      assign l-passou = no.
   else   
      assign l-passou = yes.
   assign l-zoom = no.

   if  br-dig-browser:new-row then br-dig-browser:create-result-list-entry() in frame {&frame-name}.   


    if pc-indicador = "Fornecedor":U then do:
       find emitente where 
            string(emitente.cod-emitente) = tt-dg-aux.conteudo:screen-value in browse br-dig-browser
            no-lock no-error.
       if  avail emitente then do:
           assign tt-dg-aux.conteudo:screen-value in browse br-dig-browser   = string(emitente.cod-emitente)
                  tt-dg-aux.descricao:screen-value in browse br-dig-browser  = emitente.nome-abrev
                  tt-dg-aux.conteudo                                         = string(emitente.cod-emitente)
                  tt-dg-aux.descricao                                        = emitente.nome-abrev
                  tt-dg-aux.indicador                                        = pc-indicador.
       end.
    end.
    if pc-indicador = "Comprador":U then do:
       find comprador where 
            comprador.cod-comprado = tt-dg-aux.conteudo:screen-value in browse br-dig-browser
            no-lock no-error.
       if  avail comprador then do:
           assign tt-dg-aux.conteudo:screen-value in browse br-dig-browser   = comprador.cod-comprado
                  tt-dg-aux.descricao:screen-value in browse br-dig-browser  = comprador.nome
                  tt-dg-aux.conteudo                                         = comprador.cod-comprado
                  tt-dg-aux.descricao                                        = comprador.nome
                  tt-dg-aux.indicador                                        = pc-indicador.
       end.
    end.
    if pc-indicador = "Deposito":U then do:
       find deposito where 
            deposito.cod-depos = tt-dg-aux.conteudo:screen-value in browse br-dig-browser
            no-lock no-error.
       if  avail deposito then do:
           assign tt-dg-aux.conteudo:screen-value in browse br-dig-browser   = deposito.cod-depos
                  tt-dg-aux.descricao:screen-value in browse br-dig-browser  = deposito.nome
                  tt-dg-aux.conteudo                                         = deposito.cod-depos
                  tt-dg-aux.descricao                                        = deposito.nome
                  tt-dg-aux.indicador                                        = pc-indicador.
       end.
    end.


    assign tt-dg-aux.conteudo:read-only in browse br-dig-browser = yes.
**************/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-ajuda
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-ajuda w-window
ON CHOOSE OF bt-ajuda IN FRAME F-Main /* Ajuda */
OR HELP OF FRAME {&FRAME-NAME}
DO:
  {include/ajuda.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-can
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-can w-window
ON CHOOSE OF bt-can IN FRAME F-Main /* Can */
DO:
  disable c-inf-codigo
          bt-sav
          bt-can
          with frame {&frame-name}.
  find current tt-dg-aux no-lock no-error. 
  if avail tt-dg-aux then do:
     disp tt-dg-aux.conteudo @ c-inf-codigo
          with frame {&frame-name}.
     enable bt-inserir
            bt-retirar
            with frame {&frame-name}.      
  end.
  else do:
      disp " " @ c-inf-codigo
           with frame {&frame-name}.
      enable bt-inserir
             with frame {&frame-name}.
  end.
  assign l-passou = no.

  enable br-dig-browser with frame {&FRAME-NAME}.

  return no-apply.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-inserir
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-inserir w-window
ON CHOOSE OF bt-inserir IN FRAME F-Main /* Inserir */
DO:
  disable br-dig-browser
          bt-inserir    
          bt-retirar with frame {&frame-name}.
  assign c-inf-codigo:screen-value in frame {&FRAME-NAME} = " "
         l-passou = yes.
  if pc-indicador = "Fornecedor":U then 
     assign c-inf-codigo:screen-value in frame {&FRAME-NAME} = "0".

  enable c-inf-codigo 
         bt-salvar
         bt-sav
         bt-can
         with frame {&FRAME-NAME}.

  apply "entry" to c-inf-codigo in frame {&FRAME-NAME}.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-ok
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-ok w-window
ON CHOOSE OF bt-ok IN FRAME F-Main /* OK */
DO:

for each tt-digita:
    delete tt-digita.
end.

for each tt-dg-aux:
    create tt-digita.
    assign tt-digita.indicador = tt-dg-aux.indicador
           tt-digita.conteudo  = tt-dg-aux.conteudo
           tt-digita.descricao = tt-dg-aux.descricao.
end.

    apply "close" to this-procedure.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-recuperar
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-recuperar w-window
ON CHOOSE OF bt-recuperar IN FRAME F-Main /* Recuperar */
DO:
  /* {include/i-rprcd.i} */
  run pi-recuperar.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-retirar
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-retirar w-window
ON CHOOSE OF bt-retirar IN FRAME F-Main /* Retirar */
DO:
  find current tt-dg-aux exclusive-lock no-error.

  if  avail tt-dg-aux then do:
      run utp/ut-msgs.p (input "show":U, input 3051, input " ").
      if return-value = "yes" then do:
         delete tt-dg-aux.
      /* open query br-dig-browser for each tt-dg-aux WHERE tt-dg-aux.l-ge = yes. */
         OPEN QUERY br-dig-browser FOR EACH tt-dg-aux where tt-dg-aux.indicador = pc-indicador.
         find current tt-dg-aux no-lock no-error.
         if avail tt-dg-aux /*and bt-alterar:sensitive in frame {&frame-name}*/ then do:
             disp tt-dg-aux.conteudo @ c-inf-codigo
                  with frame {&frame-name}.
         end.
         else do:
             disp " " @ c-inf-codigo
                  with frame {&frame-name}.
         end.
     end.
  end.      
  else
       disp " " @ c-inf-codigo
            with frame {&frame-name}.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-salvar
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-salvar w-window
ON CHOOSE OF bt-salvar IN FRAME F-Main /* Salvar */
DO:
   run pi-salvar.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-sav
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-sav w-window
ON CHOOSE OF bt-sav IN FRAME F-Main /* Sav */
DO:
    run pi-inserir.
    assign l-passou = no.  
    enable br-dig-browser with frame {&FRAME-NAME}.       

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME c-inf-codigo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL c-inf-codigo w-window
ON F5 OF c-inf-codigo IN FRAME F-Main
DO:

    if pc-indicador = "Fornecedor":U then do:
       run pi-zoom-forne.
    end.
    if pc-indicador = "Comprador":U then do:
       run pi-zoom-compr.
    end.
    if pc-indicador = "Deposito":U then do:
       run pi-zoom-depos.
    end.

    assign l-zoom = yes. 
    return no-apply.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL c-inf-codigo w-window
ON LEAVE OF c-inf-codigo IN FRAME F-Main
DO:
    assign c-inf-codigo:format in frame {&frame-name} = "x(12)". 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL c-inf-codigo w-window
ON MOUSE-SELECT-DBLCLICK OF c-inf-codigo IN FRAME F-Main
DO:
  apply "f5" to self.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK w-window 


/* ***************************  Main Block  *************************** */

if c-inf-codigo:load-mouse-pointer("image/lupa.cur") in frame {&FRAME-NAME} then.

assign tt-dg-aux.conteudo:read-only in browse br-dig-browser = yes.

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
  DISPLAY c-inf-codigo 
      WITH FRAME F-Main IN WINDOW w-window.
  ENABLE br-dig-browser bt-inserir bt-retirar bt-salvar bt-recuperar bt-ok 
         bt-ajuda RECT-1 RECT-14 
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
  {include/win-size.i}

{utp/ut9000.i "CC0415DIG" "2.00.00.004"}

  for each tt-dg-aux:
      delete tt-dg-aux.
  end.

  for each tt-digita:
      create tt-dg-aux.
      assign tt-dg-aux.indicador = tt-digita.indicador
             tt-dg-aux.conteudo  = tt-digita.conteudo
             tt-dg-aux.descricao = tt-digita.descricao.
  end.

  if pc-indicador = "Fornecedor":U then do:
     assign c-inf-codigo:format in frame {&frame-name} = "999999999".
  end.
  if pc-indicador = "Comprador":U then do:
     assign c-inf-codigo:format in frame {&frame-name} = "x(12)".
  end.
  if pc-indicador = "Deposito":U then do:
     assign c-inf-codigo:format in frame {&frame-name} = "x(3)".
  end.

  /* Dispatch standard ADM method.                             */
  RUN dispatch IN THIS-PROCEDURE ( INPUT 'initialize':U ) .

  /* Code placed here will execute AFTER standard behavior.    */

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-inserir w-window 
PROCEDURE pi-inserir :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    define var r-tt-dg-aux as rowid no-undo.

    assign c-inf-codigo = ?.

    if avail tt-dg-aux then 
       assign r-tt-dg-aux = rowid(tt-dg-aux).

    if c-inf-codigo:sensitive in frame {&frame-name} and 
       can-find(first b-tt-dg-aux 
                      where b-tt-dg-aux.conteudo  = input frame {&frame-name} c-inf-codigo
                      and   b-tt-dg-aux.indicador = pc-indicador) then do:

        if pc-indicador = "Fornecedor":U then do:
        {utp/ut-table.i mgadm emitente 1}
        end.
        if pc-indicador = "Comprador":U then do:
        {utp/ut-table.i mgind comprador 1}
        end.
        if pc-indicador = "Deposito":U then do:
        {utp/ut-table.i mgind deposito 1}
        end.

        run utp/ut-msgs.p (input "show":U, input 1, input return-value).
        apply "entry" to c-inf-codigo in frame {&frame-name}.
        return 'ADM-ERROR':U.
    end.

    def var l-avail-table as log  no-undo.
    def var c-desc-table  as char no-undo.
    assign l-avail-table = yes.

    if pc-indicador = "Fornecedor":U then do:
       find emitente where
            string(emitente.cod-emitente) = input frame {&frame-name} c-inf-codigo
            no-lock no-error.
       if not avail emitente then assign l-avail-table = no.
       {utp/ut-table.i mgadm emitente 1}
       assign c-desc-table = return-value.
    end.
    if pc-indicador = "Comprador":U then do:
       find comprador where
            comprador.cod-comprado = input frame {&frame-name} c-inf-codigo
            no-lock no-error.
       if not avail comprador then assign l-avail-table = no.
       {utp/ut-table.i mgind comprador 1}
       assign c-desc-table = return-value.
    end.
    if pc-indicador = "Deposito":U then do:
       find deposito where
            deposito.cod-depos = input frame {&frame-name} c-inf-codigo
            no-lock no-error.
       if not avail deposito then assign l-avail-table = no.
       {utp/ut-table.i mgind deposito 1}
       assign c-desc-table = return-value.
    end.

    if not l-avail-table then do:
        run utp/ut-msgs.p (input "show":U, input 56, input c-desc-table).
        enable bt-inserir 
               bt-retirar
               with frame {&frame-name}.            
        apply "entry" to c-inf-codigo in frame {&frame-name}.
        return 'ADM-ERROR':U.
    end.      

    disable c-inf-codigo
            bt-sav
            bt-can
            with frame {&frame-name}.

    create tt-dg-aux.
    assign tt-dg-aux.conteudo  = input frame {&FRAME-NAME} c-inf-codigo
           tt-dg-aux.indicador = pc-indicador.


    if pc-indicador = "Fornecedor":U and avail emitente then
       assign tt-dg-aux.descricao = emitente.nome-emit.
    if pc-indicador = "Comprador":U and avail comprador then
       assign tt-dg-aux.descricao = comprador.nome.
    if pc-indicador = "Deposito":U and avail deposito then
       assign tt-dg-aux.descricao = deposito.nome.

   if c-inf-codigo:sensitive in frame {&frame-name} and 
      can-find(first b-tt-dg-aux where
                     b-tt-dg-aux.conteudo = input frame {&frame-name} c-inf-codigo) then do:

      find first b-tt-dg-aux where string(b-tt-dg-aux.conteudo) = 
           c-inf-codigo:screen-value in frame {&FRAME-NAME} no-error.
      if not avail b-tt-dg-aux then do:
          run utp/ut-msgs.p (input "show",
                             input 108,
                             input "").
          return no-apply.
      end.
   end.

   OPEN QUERY br-dig-browser FOR EACH tt-dg-aux where tt-dg-aux.indicador = pc-indicador.

   find first tt-dg-aux where tt-dg-aux.indicador = pc-indicador no-lock no-error.
   if avail tt-dg-aux then
      disp tt-dg-aux.conteudo @ c-inf-codigo
           with frame {&frame-name}.

   enable bt-inserir 
          bt-retirar  when avail tt-dg-aux
          with frame {&frame-name}.

   disable bt-sav
           bt-can with frame {&frame-name}.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-recuperar w-window 
PROCEDURE pi-recuperar :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
SYSTEM-DIALOG GET-FILE c-arq-digita
   FILTERS "*.dig" "*.dig",
           "*.*" "*.*"
   DEFAULT-EXTENSION "*.dig"
   MUST-EXIST
   USE-FILENAME
   UPDATE l-ok.

if l-ok then do:
    for each tt-dg-aux:
        delete tt-dg-aux.
    end.
    input from value(c-arq-digita) no-echo.
    repeat:             
        create tt-dg-aux.
        import tt-dg-aux.
    end.    
    input close. 

    delete tt-dg-aux.

    open query br-dig-browser for each tt-dg-aux.

    if num-results("br-dig-browser") > 0 then 
        assign bt-retirar:SENSITIVE in frame {&frame-name} = yes
               bt-salvar:SENSITIVE in frame {&frame-name}  = yes.
    else
        assign bt-retirar:SENSITIVE in frame {&frame-name} = no
               bt-salvar:SENSITIVE in frame {&frame-name}  = no.
end.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-salvar w-window 
PROCEDURE pi-salvar :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
define var r-tt-dg-aux as rowid no-undo.

SYSTEM-DIALOG GET-FILE c-arq-digita
   FILTERS "*.dig" "*.dig",
           "*.*" "*.*"
   ASK-OVERWRITE 
   DEFAULT-EXTENSION "*.dig"
   SAVE-AS             
   CREATE-TEST-FILE
   USE-FILENAME
   UPDATE l-ok.

if avail tt-dg-aux then assign r-tt-dg-aux = rowid(tt-dg-aux).

if l-ok then do:
    output to value(c-arq-digita).
    for each tt-dg-aux:
        export tt-dg-aux.
    end.
    output close. 

    reposition br-dig-browser to rowid(r-tt-dg-aux) no-error.
end.


END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-zoom-compr w-window 
PROCEDURE pi-zoom-compr :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

       {include/zoomvar.i &prog-zoom=inzoom/z01in055.w
                          &campo=c-inf-codigo
                          &campozoom=cod-comprado
                          &frame={&frame-name}}.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-zoom-depos w-window 
PROCEDURE pi-zoom-depos :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

       {include/zoomvar.i &prog-zoom=inzoom/z01in084.w
                          &campo=c-inf-codigo
                          &campozoom=cod-depos
                          &frame={&frame-name}}.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-zoom-forne w-window 
PROCEDURE pi-zoom-forne :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

       {include/zoomvar.i &prog-zoom=adzoom/z01ad098.w
                          &campo=c-inf-codigo
                          &campozoom=cod-emitente
                          &frame={&frame-name}}.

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
  {src/adm/template/snd-list.i "tt-dg-aux"}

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

