/*********************************************************************************
**
** Programa...: upc_folder.p
** Author.....: Desconhecido
** Descricao..: Criar uma Folder na tela.
** Data.......: 22/02/2002
**
*********************************************************************************/
/* Parameter Definitions ****************************************************/

define input parameter p-ind-event  as character.
define input parameter p-ind-object as character.
define input parameter p-wgh-object as handle.
define input parameter p-wgh-frame  as widget-handle.
define input parameter p-cod-table  as character.
define input parameter p-row-table  as rowid.

def var c-objeto as char no-undo.

/* Global Variable Definitions **********************************************/
define new global shared var h-folder         as handle no-undo.
define new global shared var h-viewer-cd1112       as handle no-undo.
define new global shared var adm-broker-hdl    as handle no-undo.
define new global shared var h-viewer as handle no-undo.

/* Variable Definitions *****************************************************/

define var c-folder       as character no-undo.
define var c-objects      as character no-undo.
define var i-objects      as integer   no-undo.
define var h-object       as handle    no-undo.
define var l-record       as logical   no-undo initial no.
define var l-group-assign as logical   no-undo initial no.

/*****************************************************************************************************/

assign c-objeto   = entry(num-entries(p-wgh-object:file-name, "~/"), p-wgh-object:file-name, "~/").

def new global shared var h-sel   as handle no-undo.

assign c-objeto = entry(num-entries(p-wgh-object:private-data, "~/"), p-wgh-object:private-data, "~/").

/*message "EVENTO"   p-ind-event skip                       
        "OBJETO"   p-ind-object skip                      
        "NOME OBJ" c-objeto skip                          
        "FRAME"    p-wgh-frame skip                       
        "TABELA"   p-cod-table skip                       
        "ROWID"    string(p-row-table) view-as alert-box. */ 


/*RUN pi-busca-widget (INPUT "h-viewer-cd1112",
                     INPUT CURRENT-WINDOW,
                     OUTPUT h-viewer-cd1112).   */

                     
IF VALID-HANDLE(h-viewer-cd1112) AND 
   p-cod-table = "item" AND
   p-ind-object = "viewer"  THEN DO:
    
    RUN set-table IN h-viewer-cd1112 (INPUT p-row-table).
                 
    if p-ind-event  = "display" then do:
       RUN local-display-fields IN h-viewer-cd1112.
       
    END.

    if p-ind-event  = "enable" then do:
       RUN local-enable-fields IN h-viewer-cd1112.
    END.

    if p-ind-event  = "disable" then do:
       RUN local-disable-fields IN h-viewer-cd1112.
    END.
    
    if p-ind-event  = "assign" then do:
       RUN local-assign-fields IN h-viewer-cd1112.
    END.      
    
END.
                   
                     
                     
                     
                     
                     
if p-ind-event  = "INITIALIZE" AND
   p-ind-object = "CONTAINER" then do:
   
   RUN get-link-handle IN adm-broker-hdl (INPUT p-wgh-object,
                                           INPUT "PAGE-SOURCE":U,
                                           OUTPUT c-folder).
                                           
    assign h-folder = widget-handle(c-folder) no-error.
    assign h-sel    = p-wgh-object.

    if valid-handle(h-folder) then do:

       //RUN set-attribute-list IN h-folder( INPUT "FOLDER-TAB-TYPE = 2").

       RUN create-folder-page  IN h-folder (INPUT 5, INPUT "Item X dep":U).
       RUN create-folder-label IN h-folder (INPUT 5, INPUT "Item X dep":U).
      
       RUN select-page IN p-wgh-object (INPUT 5).
      
       RUN init-object IN p-wgh-object (INPUT "upc/upc-cd1112b1.w":U, /* Nome do Objeto Viewer */
                                        INPUT  p-wgh-frame,
                                        INPUT 'Initial-Lock = NO-LOCK,
                                               Hide-on-Init = no,
                                               Disable-on-Init = no,
                                               Layout = ,
                                               Create-On-Add = ?,
                                               ProgAtributo = ,
                                               ProgIncMod = upc/upc-cd1112a.w,
                                               MessageNum = 0,
                                               MessageParam = ':U ,
                                        OUTPUT h-viewer-cd1112). 
                                        
        RUN get-link-handle IN adm-broker-hdl (p-wgh-object,
                                              'CONTAINER-TARGET':U,
                                               OUTPUT c-objects).                                        
                                        
        do i-objects = 1 to num-entries(c-objects):
            assign h-object = widget-handle(entry(i-objects, c-objects)).
            if index(h-object:private-data, 'invwr/v01in684.w') <> 0 then do:
                run add-link in adm-broker-hdl(h-object, "Record":u, h-viewer-cd1112).
                run add-link in adm-broker-hdl(h-object, "state":u, h-viewer-cd1112).
            end.
        end.
            
       RUN set-position IN h-viewer-cd1112 (7.8, 2.9).

       RUN dispatch    IN h-viewer-cd1112("initialize":U).
       RUN select-page IN p-wgh-object (INPUT 1).
    end.
    
    //h-viewer-cd1112:NAME = "h-viewer-cd1112".  
   
end.







PROCEDURE pi-busca-widget:
    DEF  INPUT    PARAM p-nome     AS CHAR.
    DEF INPUT  PARAM p-frame    AS WIDGET-HANDLE.
    DEF OUTPUT PARAM p-object   AS WIDGET-HANDLE.

    DEF VAR h-frame             AS WIDGET-HANDLE.
    DEF VAR wh-objeto           AS WIDGET-HANDLE.
    

     ASSIGN h-frame = p-frame:FIRST-CHILD.
     DO WHILE VALID-HANDLE(h-frame):
         IF h-frame:TYPE <> "field-group" THEN DO:
             //MESSAGE h-frame:NAME SKIP p-frame:NAME VIEW-AS ALERT-BOX INFO BUTTONS OK.
             IF h-frame:TYPE = "frame" THEN DO:
                 RUN pi-busca-widget(INPUT  p-nome,
                                     INPUT  h-frame,
                                     OUTPUT wh-objeto).
                 IF wh-objeto <> ? THEN DO:
                     ASSIGN p-object = wh-objeto.
                     LEAVE.
                 END.
            END.
            IF h-frame:NAME = p-nome THEN DO:
                ASSIGN p-object = h-frame.
                LEAVE.
            END.

            ASSIGN h-frame = h-frame:NEXT-SIBLING.
        END.
        ELSE ASSIGN h-frame = h-frame:FIRST-CHILD.
    END.
END PROCEDURE.












