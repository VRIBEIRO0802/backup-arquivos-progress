&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI ADM1
&ANALYZE-RESUME
/* Connected Databases 
*/
&Scoped-define WINDOW-NAME w-cadcom
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS w-cadcom 
/*:T*******************************************************************************
** Copyright TOTVS S.A. (2009)
** Todos os Direitos Reservados.
**
** Este fonte e de propriedade exclusiva da TOTVS, sua reproducao
** parcial ou total por qualquer meio, so podera ser feita mediante
** autorizacao expressa.
*******************************************************************************/
{include/i-prgvrs.i ESCP9975 9.99.99.999}

/* Chamada a include do gerenciador de licen‡as. Necessario alterar os parametros */
/*                                                                                */
/* <programa>:  Informar qual o nome do programa.                                 */
/* <m¢dulo>:  Informar qual o m¢dulo a qual o programa pertence.                  */

&IF "{&EMSFND_VERSION}" >= "1.00" &THEN
    {include/i-license-manager.i <programa> <m¢dulo>}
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

    {includes\excel.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE SmartWindow
&Scoped-define DB-AWARE no

&Scoped-define ADM-CONTAINER WINDOW

/* Name of designated FRAME-NAME and/or first browse and/or first query */
&Scoped-define FRAME-NAME f-cad

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS rt-button bt-layout bt-import 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD numero w-cadcom 
FUNCTION numero RETURNS INTEGER
  ( INPUT v-string AS CHAR )  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VARIABLE w-cadcom AS WIDGET-HANDLE NO-UNDO.

/* Menu Definitions                                                     */
DEFINE SUB-MENU mi-arquivo 
       MENU-ITEM mi-primeiro    LABEL "&Primeiro"      ACCELERATOR "CTRL-HOME"
       MENU-ITEM mi-anterior    LABEL "An&terior"      ACCELERATOR "CTRL-CURSOR-LEFT"
       MENU-ITEM mi-proximo     LABEL "Pr&¢ximo"       ACCELERATOR "CTRL-CURSOR-RIGHT"
       MENU-ITEM mi-ultimo      LABEL "&éltimo"        ACCELERATOR "CTRL-END"
       MENU-ITEM mi-va-para     LABEL "&V  para"       ACCELERATOR "CTRL-T"
       MENU-ITEM mi-pesquisa    LABEL "Pes&quisa"      ACCELERATOR "CTRL-F5"
       RULE
       MENU-ITEM mi-incluir     LABEL "&Incluir"       ACCELERATOR "CTRL-INS"
       MENU-ITEM mi-copiar      LABEL "C&opiar"        ACCELERATOR "CTRL-C"
       MENU-ITEM mi-alterar     LABEL "A&lterar"       ACCELERATOR "CTRL-A"
       MENU-ITEM mi-eliminar    LABEL "&Eliminar"      ACCELERATOR "CTRL-DEL"
       RULE
       MENU-ITEM mi-desfazer    LABEL "&Desfazer"      ACCELERATOR "CTRL-U"
       MENU-ITEM mi-cancelar    LABEL "&Cancelar"      ACCELERATOR "CTRL-F4"
       RULE
       MENU-ITEM mi-salvar      LABEL "Sal&var"        ACCELERATOR "CTRL-S"
       RULE
       MENU-ITEM mi-consultas   LABEL "Co&nsultas"     ACCELERATOR "CTRL-L"
       MENU-ITEM mi-imprimir    LABEL "&Relat¢rios"    ACCELERATOR "CTRL-P"
       RULE
       MENU-ITEM mi-sair        LABEL "&Sair"          ACCELERATOR "CTRL-X".

DEFINE SUB-MENU mi-ajuda 
       MENU-ITEM mi-conteudo    LABEL "&Conteudo"     
       MENU-ITEM mi-sobre       LABEL "&Sobre..."     .

DEFINE MENU m-cadastro MENUBAR
       SUB-MENU  mi-arquivo     LABEL "&Arquivo"      
       SUB-MENU  mi-ajuda       LABEL "A&juda"        .


/* Definitions of handles for SmartObjects                              */
DEFINE VARIABLE h_escp9975-b1 AS HANDLE NO-UNDO.
DEFINE VARIABLE h_escp9975-q1 AS HANDLE NO-UNDO.
DEFINE VARIABLE h_escp9975-v1-2 AS HANDLE NO-UNDO.
DEFINE VARIABLE h_folder AS HANDLE NO-UNDO.
DEFINE VARIABLE h_p-cadsim AS HANDLE NO-UNDO.
DEFINE VARIABLE h_p-exihel AS HANDLE NO-UNDO.
DEFINE VARIABLE h_p-navega AS HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON bt-import 
     IMAGE-UP FILE "image/2023/toolbar/im-exp.png":U
     LABEL "Button 1" 
     SIZE 4.5 BY 1 TOOLTIP "Importar".

DEFINE BUTTON bt-layout 
     IMAGE-UP FILE "image/2023/toolbar/im-com.png":U
     LABEL "LayOut" 
     SIZE 4.5 BY 1 TOOLTIP "Layout".

DEFINE RECTANGLE rt-button
     EDGE-PIXELS 2 GRAPHIC-EDGE    
     SIZE 88.63 BY 1.47
     BGCOLOR 7 .


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME f-cad
     bt-layout AT ROW 1.27 COL 56.5 WIDGET-ID 4
     bt-import AT ROW 1.27 COL 62 WIDGET-ID 2
     rt-button AT ROW 1.2 COL 1.63
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COLUMN 1 ROW 1
         SIZE 90 BY 16.67 WIDGET-ID 100.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: SmartWindow
   Allow: Basic,Browse,DB-Fields,Query,Smart,Window
   Design Page: 1
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW w-cadcom ASSIGN
         HIDDEN             = YES
         TITLE              = "Manuten‡Æo <Insira o complemento>"
         HEIGHT             = 16.67
         WIDTH              = 90
         MAX-HEIGHT         = 32.27
         MAX-WIDTH          = 240
         VIRTUAL-HEIGHT     = 32.27
         VIRTUAL-WIDTH      = 240
         RESIZE             = yes
         SCROLL-BARS        = no
         STATUS-AREA        = yes
         BGCOLOR            = ?
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.

ASSIGN {&WINDOW-NAME}:MENUBAR    = MENU m-cadastro:HANDLE.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _INCLUDED-LIB w-cadcom 
/* ************************* Included-Libraries *********************** */

{src/adm/method/containr.i}
{include/w-cadcom.i}
{utp/ut-glob.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME




/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW w-cadcom
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME f-cad
   FRAME-NAME L-To-R                                                    */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(w-cadcom)
THEN w-cadcom:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME w-cadcom
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL w-cadcom w-cadcom
ON END-ERROR OF w-cadcom /* Manuten‡Æo <Insira o complemento> */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
 RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL w-cadcom w-cadcom
ON WINDOW-CLOSE OF w-cadcom /* Manuten‡Æo <Insira o complemento> */
DO:
  /* This ADM code must be left here in order for the SmartWindow
     and its descendents to terminate properly on exit. */
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-import
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-import w-cadcom
ON CHOOSE OF bt-import IN FRAME f-cad /* Button 1 */
DO:

    RUN importar.
    
    
    
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-layout
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-layout w-cadcom
ON CHOOSE OF bt-layout IN FRAME f-cad /* LayOut */
DO:

    OS-DELETE VALUE(session:TEMP-DIR + "ESCP9975.xlsx").
    OS-COPY VALUE(SEARCH("modelo\ESCP9975.xlsx")) VALUE(session:TEMP-DIR + "ESCP9975.xlsx").
    OS-COMMAND  NO-WAIT VALUE(session:TEMP-DIR + "ESCP9975.xlsx").   
    
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME mi-alterar
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL mi-alterar w-cadcom
ON CHOOSE OF MENU-ITEM mi-alterar /* Alterar */
DO:
  RUN pi-alterar IN h_p-cadsim.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME mi-anterior
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL mi-anterior w-cadcom
ON CHOOSE OF MENU-ITEM mi-anterior /* Anterior */
DO:
  RUN pi-anterior IN h_p-navega.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME mi-arquivo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL mi-arquivo w-cadcom
ON MENU-DROP OF MENU mi-arquivo /* Arquivo */
DO:
  run pi-disable-menu.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME mi-cancelar
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL mi-cancelar w-cadcom
ON CHOOSE OF MENU-ITEM mi-cancelar /* Cancelar */
DO:
  RUN pi-cancelar IN h_p-cadsim.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME mi-consultas
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL mi-consultas w-cadcom
ON CHOOSE OF MENU-ITEM mi-consultas /* Consultas */
DO:
  RUN pi-consulta IN h_p-exihel.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME mi-conteudo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL mi-conteudo w-cadcom
ON CHOOSE OF MENU-ITEM mi-conteudo /* Conteudo */
OR HELP OF FRAME {&FRAME-NAME}
DO:
  RUN pi-ajuda IN h_p-exihel.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME mi-copiar
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL mi-copiar w-cadcom
ON CHOOSE OF MENU-ITEM mi-copiar /* Copiar */
DO:
  RUN pi-copiar IN h_p-cadsim.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME mi-desfazer
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL mi-desfazer w-cadcom
ON CHOOSE OF MENU-ITEM mi-desfazer /* Desfazer */
DO:
  RUN pi-desfazer IN h_p-cadsim.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME mi-eliminar
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL mi-eliminar w-cadcom
ON CHOOSE OF MENU-ITEM mi-eliminar /* Eliminar */
DO:
  RUN pi-eliminar IN h_p-cadsim.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME mi-imprimir
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL mi-imprimir w-cadcom
ON CHOOSE OF MENU-ITEM mi-imprimir /* Relat¢rios */
DO:
  RUN pi-imprimir IN h_p-exihel.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME mi-incluir
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL mi-incluir w-cadcom
ON CHOOSE OF MENU-ITEM mi-incluir /* Incluir */
DO:
  RUN pi-incluir IN h_p-cadsim.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME mi-pesquisa
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL mi-pesquisa w-cadcom
ON CHOOSE OF MENU-ITEM mi-pesquisa /* Pesquisa */
DO:
  RUN pi-pesquisa IN h_p-navega.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME mi-primeiro
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL mi-primeiro w-cadcom
ON CHOOSE OF MENU-ITEM mi-primeiro /* Primeiro */
DO:
  RUN pi-primeiro IN h_p-navega.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME mi-proximo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL mi-proximo w-cadcom
ON CHOOSE OF MENU-ITEM mi-proximo /* Pr¢ximo */
DO:
  RUN pi-proximo IN h_p-navega.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME mi-sair
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL mi-sair w-cadcom
ON CHOOSE OF MENU-ITEM mi-sair /* Sair */
DO:
  RUN pi-sair IN h_p-exihel.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME mi-salvar
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL mi-salvar w-cadcom
ON CHOOSE OF MENU-ITEM mi-salvar /* Salvar */
DO:
  RUN pi-salvar IN h_p-cadsim.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME mi-sobre
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL mi-sobre w-cadcom
ON CHOOSE OF MENU-ITEM mi-sobre /* Sobre... */
DO:
  {include/sobre.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME mi-ultimo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL mi-ultimo w-cadcom
ON CHOOSE OF MENU-ITEM mi-ultimo /* éltimo */
DO:
  RUN pi-ultimo IN h_p-navega.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME mi-va-para
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL mi-va-para w-cadcom
ON CHOOSE OF MENU-ITEM mi-va-para /* V  para */
DO:
  RUN pi-vapara IN h_p-navega.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK w-cadcom 


/* ***************************  Main Block  *************************** */

/* Include custom  Main Block code for SmartWindows. */
{src/adm/template/windowmn.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE adm-create-objects w-cadcom  _ADM-CREATE-OBJECTS
PROCEDURE adm-create-objects :
/*------------------------------------------------------------------------------
  Purpose:     Create handles for all SmartObjects used in this procedure.
               After SmartObjects are initialized, then SmartLinks are added.
  Parameters:  <none>
------------------------------------------------------------------------------*/
  DEFINE VARIABLE adm-current-page  AS INTEGER NO-UNDO.

  RUN get-attribute IN THIS-PROCEDURE ('Current-Page':U).
  ASSIGN adm-current-page = INTEGER(RETURN-VALUE).

  CASE adm-current-page: 

    WHEN 0 THEN DO:
       RUN init-object IN THIS-PROCEDURE (
             INPUT  'panel/p-navega.w':U ,
             INPUT  FRAME f-cad:HANDLE ,
             INPUT  'Edge-Pixels = 0,
                     SmartPanelType = NAV-ICON,
                     Right-to-Left = First-On-Left':U ,
             OUTPUT h_p-navega ).
       RUN set-position IN h_p-navega ( 1.33 , 2.13 ) NO-ERROR.
       /* Size in UIB:  ( 1.27 , 24.00 ) */

       RUN init-object IN THIS-PROCEDURE (
             INPUT  'panel/p-cadsim.w':U ,
             INPUT  FRAME f-cad:HANDLE ,
             INPUT  'Edge-Pixels = 0,
                     SmartPanelType = Update,
                     AddFunction = One-Record':U ,
             OUTPUT h_p-cadsim ).
       RUN set-position IN h_p-cadsim ( 1.33 , 27.25 ) NO-ERROR.
       /* Size in UIB:  ( 1.27 , 28.00 ) */

       RUN init-object IN THIS-PROCEDURE (
             INPUT  'panel/p-exihel.w':U ,
             INPUT  FRAME f-cad:HANDLE ,
             INPUT  'Edge-Pixels = 0,
                     SmartPanelType = NAV-ICON,
                     Right-to-Left = First-On-Left':U ,
             OUTPUT h_p-exihel ).
       RUN set-position IN h_p-exihel ( 1.33 , 73.63 ) NO-ERROR.
       /* Size in UIB:  ( 1.27 , 16.00 ) */

       RUN init-object IN THIS-PROCEDURE (
             INPUT  'cpp/escp9975-v1.w':U ,
             INPUT  FRAME f-cad:HANDLE ,
             INPUT  'Layout = ':U ,
             OUTPUT h_escp9975-v1-2 ).
       RUN set-position IN h_escp9975-v1-2 ( 2.87 , 2.00 ) NO-ERROR.
       /* Size in UIB:  ( 2.93 , 88.63 ) */

       RUN init-object IN THIS-PROCEDURE (
             INPUT  'adm/objects/folder.w':U ,
             INPUT  FRAME f-cad:HANDLE ,
             INPUT  'FOLDER-LABELS = ':U + 'Ordens' + ',
                     FOLDER-TAB-TYPE = 1':U ,
             OUTPUT h_folder ).
       RUN set-position IN h_folder ( 6.33 , 2.13 ) NO-ERROR.
       RUN set-size IN h_folder ( 11.33 , 88.00 ) NO-ERROR.

       RUN init-object IN THIS-PROCEDURE (
             INPUT  'cpp/escp9975-q1.w':U ,
             INPUT  FRAME f-cad:HANDLE ,
             INPUT  'ProgPesquisa = cpp/escp9975-zoom.w,
                     ProgVaPara = cpp/escp9975-vap.w,
                     ProgIncMod = ,
                     Implantar = no':U ,
             OUTPUT h_escp9975-q1 ).
       RUN set-position IN h_escp9975-q1 ( 1.27 , 70.50 ) NO-ERROR.
       /* Size in UIB:  ( 1.30 , 6.75 ) */

       /* Links to SmartPanel h_p-exihel. */
       RUN add-link IN adm-broker-hdl ( h_p-cadsim , 'State':U , h_p-exihel ).

       /* Links to SmartViewer h_escp9975-v1-2. */
       RUN add-link IN adm-broker-hdl ( h_escp9975-q1 , 'Record':U , h_escp9975-v1-2 ).
       RUN add-link IN adm-broker-hdl ( h_p-cadsim , 'TableIO':U , h_escp9975-v1-2 ).
       RUN add-link IN adm-broker-hdl ( h_escp9975-v1-2 , 'State':U , THIS-PROCEDURE ).

       /* Links to SmartFolder h_folder. */
       RUN add-link IN adm-broker-hdl ( h_folder , 'Page':U , THIS-PROCEDURE ).

       /* Links to SmartQuery h_escp9975-q1. */
       RUN add-link IN adm-broker-hdl ( h_p-navega , 'Navigation':U , h_escp9975-q1 ).
       RUN add-link IN adm-broker-hdl ( h_p-navega , 'State':U , h_escp9975-q1 ).

       /* Adjust the tab order of the smart objects. */
       RUN adjust-tab-order IN adm-broker-hdl ( h_p-navega ,
             bt-import:HANDLE IN FRAME f-cad , 'AFTER':U ).
       RUN adjust-tab-order IN adm-broker-hdl ( h_p-cadsim ,
             h_p-navega , 'AFTER':U ).
       RUN adjust-tab-order IN adm-broker-hdl ( h_p-exihel ,
             h_p-cadsim , 'AFTER':U ).
       RUN adjust-tab-order IN adm-broker-hdl ( h_escp9975-v1-2 ,
             h_p-exihel , 'AFTER':U ).
       RUN adjust-tab-order IN adm-broker-hdl ( h_folder ,
             h_escp9975-v1-2 , 'AFTER':U ).
    END. /* Page 0 */
    WHEN 1 THEN DO:
       RUN init-object IN THIS-PROCEDURE (
             INPUT  'cpp/escp9975-b1.w':U ,
             INPUT  FRAME f-cad:HANDLE ,
             INPUT  'Initial-Lock = NO-LOCK,
                     Hide-on-Init = no,
                     Disable-on-Init = no,
                     Layout = ,
                     Create-On-Add = ?,
                     ProgAtributo = ,
                     ProgIncMod = cpp\escp9975a.w,
                     MessageNum = 0,
                     MessageParam = ':U ,
             OUTPUT h_escp9975-b1 ).
       RUN set-position IN h_escp9975-b1 ( 7.40 , 3.00 ) NO-ERROR.
       /* Size in UIB:  ( 10.07 , 86.00 ) */

       /* Links to BrowserCadastro2 h_escp9975-b1. */
       RUN add-link IN adm-broker-hdl ( h_escp9975-q1 , 'Record':U , h_escp9975-b1 ).
       RUN add-link IN adm-broker-hdl ( h_escp9975-v1-2 , 'State':U , h_escp9975-b1 ).

       /* Adjust the tab order of the smart objects. */
       RUN adjust-tab-order IN adm-broker-hdl ( h_escp9975-b1 ,
             h_folder , 'AFTER':U ).
    END. /* Page 1 */

  END CASE.
  /* Select a Startup page. */
  IF adm-current-page eq 0 
  THEN RUN select-page IN THIS-PROCEDURE ( 1 ).

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE adm-row-available w-cadcom  _ADM-ROW-AVAILABLE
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI w-cadcom  _DEFAULT-DISABLE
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
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(w-cadcom)
  THEN DELETE WIDGET w-cadcom.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI w-cadcom  _DEFAULT-ENABLE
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
  ENABLE rt-button bt-layout bt-import 
      WITH FRAME f-cad IN WINDOW w-cadcom.
  {&OPEN-BROWSERS-IN-QUERY-f-cad}
  VIEW w-cadcom.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE importar w-cadcom 
PROCEDURE importar :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    DEFINE VARIABLE h-boin533 AS HANDLE      NO-UNDO.
    DEF VAR h-acomp AS HANDLE NO-UNDO.
    RUN utp/ut-acomp.p PERSISTENT SET h-acomp.
    
    DEFINE VARIABLE aux-ordem AS int       NO-UNDO.
    DEFINE VARIABLE aux-oper  AS INT       NO-UNDO.
    DEFINE VARIABLE aux-ctrab  AS CHAR       NO-UNDO.
    DEFINE VARIABLE aux-ctrab-oper  AS CHAR       NO-UNDO.
   
    DEFINE VARIABLE aux-agrupador AS INTEGER     NO-UNDO.
    DEFINE VARIABLE procname AS CHARACTER   NO-UNDO.
    
    DEFINE VARIABLE controle AS CHARACTER   NO-UNDO.

    DEFINE VARIABLE OKpressed AS LOGICAL   NO-UNDO INITIAL TRUE.
    DEFINE VARIABLE dQntReserva AS DECIMAL NO-UNDO INITIAL 0.

    SYSTEM-DIALOG GET-FILE procname
        TITLE   "Selecione o arquivo ..."
        FILTERS "Excel 365 (*.xlsx)"   "*.xlsx",
                "Excel (*.xls)"   "*.xls"
        MUST-EXIST
        USE-FILENAME
        UPDATE OKpressed.
        
    IF OKpressed = TRUE THEN DO:
    
        RUN pi-inicializar IN h-acomp (INPUT "Processando").
        run pi-seta-titulo in h-acomp (INPUT "Importando ordens").
        RUN pi-acompanhar  IN h-acomp (INPUT "Iniciando Excel").
        
        ini-excel(procname).
        ASSIGN aux-agrupador = 0.
            
        for each es-ordens-agrupador by es-ordens-agrupador.nr-agrupado desc: 
            ASSIGN aux-agrupador = es-ordens-agrupador.nr-agrupador  + 1.
            leave.
        end.
        
        REPEAT:
            assign
                lin = lin + 1
                aux-ordem       = INT(aba:cells(lin, 01):TEXT)
                aux-oper        = numero(aba:cells(lin, 02):TEXT)
                aux-oper        = IF aux-oper < 10 THEN aux-oper * 10 ELSE aux-oper
                controle        = aba:cells(lin, 02):TEXT
                aux-ctrab       = IF aux-ctrab = "" THEN aba:cells(lin, 03):TEXT else aux-ctrab
                aux-ctrab-oper  = aba:cells(lin, 03):TEXT 
                no-error.
                
            IF controle = "" OR controle = ? THEN LEAVE.
            ASSIGN
                aba:cells(lin, 02):VALUE = aux-oper
                aba:cells(lin, 04):VALUE = "NOK".
            
            RUN pi-acompanhar  IN h-acomp (INPUT string(lin)).     
            
            FIND FIRST ctrab WHERE ctrab.cod-ctrab = aux-ctrab NO-LOCK NO-ERROR.
            IF NOT AVAIL ctrab THEN DO:
                ASSIGN
                    aba:cells(lin, 02):VALUE = aux-oper
                    aba:cells(lin, 05):VALUE = "NOK"
                    aba:cells(lin, 05):VALUE = "Centro de trabalho nÆo informado ou incorreto".
                LEAVE.
            END.
            
            for first oper-ord where oper-ord.nr-ord-produ =  aux-ordem and
                                     oper-ord.op-codigo     = aux-oper no-lock:
                FIND FIRST split-operac OF oper-ord WHERE split-operac.cod-ctrab = aux-ctrab NO-LOCK NO-ERROR.
                IF NOT AVAIL split-operac THEN DO:
                    ASSIGN
                        aba:cells(lin, 02):VALUE = aux-oper
                        aba:cells(lin, 04):VALUE = "NOK"
                        aba:cells(lin, 05):VALUE = "Centro de trabalho incorreto para a opera‡Æo".
                    NEXT.
                END.
                
                FIND FIRST es-ordens-agrupador WHERE es-ordens-agrupador.nr-agrupador = aux-agrupador NO-LOCK NO-ERROR.
                
                IF NOT AVAIL es-ordens-agrupador THEN DO:
                    create es-ordens-agrupador.
                    assign
                        es-ordens-agrupador.nr-agrupador = aux-agrupador
                        es-ordens-agrupador.descricao    = "Agrupador " + STRING(TODAY, "99/99/9999")
                        es-ordens-agrupador.estado       = 1
                        es-ordens-agrupador.cod-ctrab    =  aux-ctrab
                        aba:cells(lin, 03):value         = "Agrupador".    
                END.                  
                
                FIND FIRST  es-ordens-rateio WHERE es-ordens-rateio.nr-ord-produ = oper-ord.nr-ord-produ AND
                                                   es-ordens-rateio.op-codigo    = oper-ord.op-codigo    AND
                                                   es-ordens-rateio.it-codigo    = oper-ord.it-codigo    AND
                                                   es-ordens-rateio.nr-agrupador <> aux-agrupador NO-LOCK NO-ERROR.
                IF AVAIL es-ordens-rateio THEN DO:
                    ASSIGN
                        aba:cells(lin, 02):VALUE = aux-oper
                        aba:cells(lin, 04):VALUE = "NOK"
                        aba:cells(lin, 05):VALUE = "Ordem e opera‡Æo ja incluidas no agrupador " + string(es-ordens-rateio.nr-agrupador).
                    NEXT.
                END.                  
                                     
                create es-ordens-rateio.
                assign
                    es-ordens-rateio.nr-ord-produ = oper-ord.nr-ord-produ
                    es-ordens-rateio.op-codigo    = oper-ord.op-codigo
                    es-ordens-rateio.it-codigo    = oper-ord.it-codigo
                    es-ordens-rateio.nr-agrupador = aux-agrupador
                    aba:cells(lin, 04):VALUE = aux-agrupador.
                    
                RUN inbo/boin533.p PERSISTENT SET h-boin533.
                RUN LiberarOrdemSFC IN h-boin533 (oper-ord.nr-ord-produ).

                /*Buscando o ord-prod para a aloca‡Æo*/
                FIND FIRST ord-prod WHERE ord-prod.nr-ord-produ = oper-ord.nr-ord-produ NO-LOCK NO-ERROR.
                
                /*Se encontrar o ord-prod faz a aloca‡Æo*/
                IF AVAIL ord-prod THEN DO:

                  /*Verifica as reservas dentro da ordem de produ‡Æo*/
                  FOR EACH reservas of ord-prod NO-LOCK:

                    /*Calcula a quantidade necessaria para reserva*/
                    ASSIGN
                      dQntReserva = reservas.quant-orig - reservas.quant-aloc.

                    /*Se a quantidade necess ria foi maior que 0 entÆo precisa alocar*/
                    IF dQntReserva > 0 THEN DO:

                        /*Verifica o saldo de estoque at‚ encontrar o estoque que tenha saldo disponivel para alocar na ordem*/
                        FOR EACH saldo-estoq WHERE saldo-estoq.cod-estabel = ord-prod.cod-estabel AND saldo-estoq.it-codigo = reservas.it-codigo NO-LOCK:

                          IF saldo-estoq.cod-depos = "CQ" THEN NEXT.
                          
                          IF saldo-estoq.cod-localiz = "RESERVA_ORDEM" OR saldo-estoq.cod-localiz = "SEPARACAO_PRP" THEN NEXT.
                          
                          IF dQntReserva <= (saldo-estoq.qtidade-atu - saldo-estoq.qt-alocada - saldo-estoq.qt-aloc-prod - saldo-estoq.qt-aloc-ped) THEN DO: 

                            RUN esp/esce1003.p ("aloca",                    /*desaloca/aloca*/
                                                  ord-prod.nr-ord-produ,      /*ordProd*/
                                                  ord-prod.it-codigo,         /*item pai*/
                                                  reservas.it-codigo,      /*item*/
                                                  "",                         /*referencia*/
                                                  saldo-estoq.cod-depos,                      /*deposito*/
                                                  saldo-estoq.cod-localiz,            /*localiza?’o*/
                                                  "",                         /*lote*/
                                                  dQntReserva).        /*quantidade*/
                            LEAVE.
                          END.
                      END.
                    END.

                    /*Zera a variavel, pois a reserva foi alocada para nÆo interferir na proxima reserva*/
                    ASSIGN
                      dQntReserva = 0.

                  END.
                  
                  /*Faz um novo loop para verificar se foram alocados*/
                  FOR EACH reservas of ord-prod NO-LOCK:
                    ASSIGN
                      dQntReserva = reservas.quant-orig - reservas.quant-aloc.

                    /* Estrutura original mantida para evitar o erro de sintaxe no ELSE */
                    IF dQntReserva > 0 THEN DO:
                      ASSIGN aba:cells(lin, 06):VALUE = "Saldo Indisponivel". 
                    END.
                    ELSE DO:
                      ASSIGN aba:cells(lin, 06):VALUE = "ALOCADO".
                    END.

                    ASSIGN
                      dQntReserva = 0.

                  END.

                END.

                DELETE PROCEDURE h-boin533.       
            END.
        END.

        aba:COLUMNS:EntireColumn:AutoFit.
        aba:ROWS:EntireRow:AutoFit.
        aba:ROWS:EntireRow:VerticalAlignment = -4108.
        fim-excel(TRUE).

        IF VALID-HANDLE(h-acomp) THEN RUN pi-finalizar IN h-acomp.
    
    END.
    ELSE procname = "".

    
    run adm-open-query-cases in h_escp9975-q1.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE importar-nest w-cadcom 
PROCEDURE importar-nest :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DEF VAR h-acomp AS HANDLE NO-UNDO.
    RUN utp/ut-acomp.p PERSISTENT SET h-acomp.
    
    DEFINE VARIABLE aux-quant AS int       NO-UNDO.
    DEFINE VARIABLE aux-ordem AS int       NO-UNDO.
    DEFINE VARIABLE aux-oper  AS int       NO-UNDO.
    DEFINE VARIABLE cont      AS INTEGER   no-undo init 0.

    DEFINE VARIABLE aux-agrupador AS INTEGER     NO-UNDO.
    DEFINE VARIABLE aux-descricao AS CHARACTER   NO-UNDO.
    DEFINE VARIABLE procname AS CHARACTER   NO-UNDO.

    DEFINE VARIABLE OKpressed AS LOGICAL   NO-UNDO INITIAL TRUE.
    SYSTEM-DIALOG GET-FILE procname
        TITLE   "Selecione o arquivo ..."
        FILTERS "Excel 365 (*.xlsx)"   "*.xlsx",
                "Excel (*.xls)"   "*.xls"
        MUST-EXIST
        USE-FILENAME
        UPDATE OKpressed.
        
    IF OKpressed = TRUE THEN DO:
    
        RUN pi-inicializar IN h-acomp (INPUT "Processando").
        run pi-seta-titulo in h-acomp (INPUT "Importando ordens").
        RUN pi-acompanhar  IN h-acomp (INPUT "Iniciando Excel").
        
        ini-excel(procname).
        assign
            lin = 8
            cont = 0
            aux-agrupador = 0.

        REPEAT:
            assign
                lin = lin + 1
                aux-quant       = INT(aba:cells(lin, 01):TEXT)
                aux-descricao   = aba:cells(lin, 07):TEXT
                aux-ordem       = INT(aba:cells(lin, 05):TEXT)
                aux-oper        = INT(aba:cells(lin, 06):TEXT)
                no-error.
                
             RUN pi-acompanhar  IN h-acomp (INPUT string(lin)).        
                
            if aux-quant = 0 and aux-ordem = 0 then do:
                cont = cont + 1.
            end.
            else cont = 0.
            
            if cont > 2 then leave.
            
            if aux-quant <> 0 and aux-ordem = 0 then do:
                for each es-ordens-agrupador by es-ordens-agrupador.nr-agrupado desc: 
                    assign
                        aux-agrupador = es-ordens-agrupador.nr-agrupador  + 1.
                    leave.
                end.
                
                
                create es-ordens-agrupador.
                assign
                    es-ordens-agrupador.nr-agrupador = aux-agrupador
                    es-ordens-agrupador.descricao    = aux-descricao
                    es-ordens-agrupador.estado       = 1
                    aba:cells(lin, 04):value = "Agrupador"
                    aba:cells(lin, 05):value = aux-agrupador.
            end.
            if aux-quant = 0 and aux-ordem <> 0 then do:
            
                for first oper-ord where oper-ord.nr-ord-produ =  aux-ordem and
                                        oper-ord.op-codigo    = aux-oper no-lock:
                    create es-ordens-rateio.
                    assign
                        es-ordens-rateio.nr-ord-produ = oper-ord.nr-ord-produ
                        es-ordens-rateio.op-codigo    = oper-ord.op-codigo
                        es-ordens-rateio.it-codigo    = oper-ord.it-codigo
                        es-ordens-rateio.nr-agrupador = aux-agrupador.
                end.
            end.        
        end.

        aba:COLUMNS:EntireColumn:AutoFit.
        aba:ROWS:EntireRow:AutoFit.
        aba:ROWS:EntireRow:VerticalAlignment = -4108.
        fim-excel(TRUE).

        IF VALID-HANDLE(h-acomp) THEN RUN pi-finalizar IN h-acomp.
    
    END.
    ELSE procname = "".

    
    run adm-open-query-cases in h_escp9975-q1.



END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE local-destroy w-cadcom 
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE local-exit w-cadcom 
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE local-initialize w-cadcom 
PROCEDURE local-initialize :
/*------------------------------------------------------------------------------
  Purpose:     Override standard ADM method
  Notes:       
------------------------------------------------------------------------------*/

  /* Code placed here will execute PRIOR to standard behavior. */
  {include/win-size.i}

  run pi-before-initialize.

  {utp/ut9000.i "ESCP9975" "9.99.99.999"}

  /* Dispatch standard ADM method.                             */
  RUN dispatch IN THIS-PROCEDURE ( INPUT 'initialize':U ) .

  /* Code placed here will execute AFTER standard behavior.    */
  
  run pi-before-initialize.
  {include/i-inifld.i}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE send-records w-cadcom  _ADM-SEND-RECORDS
PROCEDURE send-records :
/*------------------------------------------------------------------------------
  Purpose:     Send record ROWID's for all tables used by
               this file.
  Parameters:  see template/snd-head.i
------------------------------------------------------------------------------*/

  /* SEND-RECORDS does nothing because there are no External
     Tables specified for this SmartWindow, and there are no
     tables specified in any contained Browse, Query, or Frame. */

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE state-changed w-cadcom 
PROCEDURE state-changed :
/*:T -----------------------------------------------------------
  Purpose:     Manuseia trocas de estado dos SmartObjects
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
  DEFINE INPUT PARAMETER p-issuer-hdl AS HANDLE NO-UNDO.
  DEFINE INPUT PARAMETER p-state AS CHARACTER NO-UNDO.
  
       
  
  
  
  IF p-state = "habilita-modificacao" THEN DO:
      run enable-modifica in h_p-cadsim (TRUE).
      run enable-Elimina in h_p-cadsim (TRUE).     
  END.
   IF p-state = "desabilita-modificacao" THEN DO:
      run enable-modifica in h_p-cadsim (false).
      run enable-Elimina in h_p-cadsim (false).     

  END.
  
  
  
  run pi-trata-state (p-issuer-hdl, p-state).
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION numero w-cadcom 
FUNCTION numero RETURNS INTEGER
  ( INPUT v-string AS CHAR ) :
/*------------------------------------------------------------------------------
  Purpose:  
    Notes:  
------------------------------------------------------------------------------*/

DEFINE VARIABLE v-int AS INT       NO-UNDO.
    

do v-int = 32 to 255:
    IF v-int >= 48 AND v-int <= 57 THEN NEXT.
    assign v-string = replace(v-string,chr(v-int),"").
end.



  RETURN IF v-string = "" THEN 0 ELSE INT(v-string).

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

