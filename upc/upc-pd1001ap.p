/*******************************************************************************
**
** Programa...: upc/upc-pd1001ap.p
** Objetivo...: Monitor da pasta Itens da UPC do PD1001A (SmartObject sem tela).
**              O PD1001A abre com 10 pastas e so depois do evento INITIALIZE
**              da UPC remove Impost, Vendor, Origem e Pg Exp, voltando para a
**              pasta Itens. Este objeto fica na pasta 1 (Itens) e, sempre que
**              ela e selecionada, chama a UPC com o evento UPC-AJUSTA-PASTAS
**              para trazer as pastas OFs/OCs para logo depois da ultima aba
**              visivel. Guarda tambem os rotulos que o folder tinha no
**              INITIALIZE (para saber quais abas o programa removeu depois).
**              Nao le nem grava nada no banco.
** Chamado por: upc/upc-pd1001a.p (init-object na pasta 1)
** Data.......: 06/10/2026
**
*******************************************************************************/

&Scoped-define PROCEDURE-TYPE SmartUPC
&Scoped-define ADM-SUPPORTED-LINKS Page-Target

CREATE WIDGET-POOL.

/* rotulos do folder (FOLDER-LABELS) no evento INITIALIZE da UPC */
DEFINE VARIABLE c-abas-iniciais AS CHARACTER NO-UNDO.

IF NOT THIS-PROCEDURE:PERSISTENT THEN DO:
    MESSAGE "{&FILE-NAME} deve ser executado PERSISTENT.":U
            VIEW-AS ALERT-BOX ERROR BUTTONS OK.
    RETURN.
END.

{src/adm/method/smart.i}

/* Internal Procedures ******************************************************/

PROCEDURE local-view:
/*------------------------------------------------------------------------------
  Pasta Itens selecionada: pede para a UPC conferir a posicao das pastas.
------------------------------------------------------------------------------*/
    RUN dispatch IN THIS-PROCEDURE (INPUT "view":U).
    RUN pi-avisa-upc.
END PROCEDURE.

PROCEDURE pi-avisa-upc:
/*------------------------------------------------------------------------------
  Chama a UPC com o evento UPC-AJUSTA-PASTAS e o container (PD1001A).
------------------------------------------------------------------------------*/
    DEFINE VARIABLE c-container AS CHARACTER NO-UNDO.
    DEFINE VARIABLE h-container AS HANDLE    NO-UNDO.

    RUN get-link-handle IN adm-broker-hdl (INPUT  THIS-PROCEDURE,
                                           INPUT  "CONTAINER-SOURCE":U,
                                           OUTPUT c-container).
    IF c-container = "" THEN RETURN.

    ASSIGN h-container = WIDGET-HANDLE(ENTRY(1, c-container)) NO-ERROR.
    IF NOT VALID-HANDLE(h-container) THEN RETURN.

    RUN upc/upc-pd1001a.p (INPUT "UPC-AJUSTA-PASTAS":U,
                           INPUT "CONTAINER":U,
                           INPUT h-container,
                           INPUT ?,
                           INPUT "":U,
                           INPUT ?).
END PROCEDURE.

PROCEDURE pi-grava-abas-iniciais:
    DEFINE INPUT PARAMETER p-abas AS CHARACTER NO-UNDO.
    ASSIGN c-abas-iniciais = p-abas.
END PROCEDURE.

PROCEDURE pi-le-abas-iniciais:
    DEFINE OUTPUT PARAMETER p-abas AS CHARACTER NO-UNDO.
    ASSIGN p-abas = c-abas-iniciais.
END PROCEDURE.

PROCEDURE disable_UI:
    IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

PROCEDURE state-changed:
    DEFINE INPUT PARAMETER p-issuer-hdl AS HANDLE    NO-UNDO.
    DEFINE INPUT PARAMETER p-state      AS CHARACTER NO-UNDO.
END PROCEDURE.
