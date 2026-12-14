/* =========================================================
   api_pedidos_sequenciados.p
   API REST do relatorio Pedidos Sequenciados
   Projeto: Logistica CASP | Progress OpenEdge 12.8
   ========================================================= */

{utp/ut-api.i}
{includes/texto.i}
{cep\ceapi001K.i}
{cdp\cd0666.i}
{method/dbotterr.i}

{utp/ut-api-action.i pi-listar               POST   /listar/               }
{utp/ut-api-action.i pi-origem-atendimento   POST   /origem-atendimento/   }
/* "Imprimir Faltas" (ESFT4006) DESATIVADO - time nao ficou satisfeito com o
   resultado (o ideal seria manter a geracao identica a ESFT4006 original,
   o que nao e' possivel no navegador). Rota comentada (nao apagada) caso
   a decisao seja revista - a PROCEDURE pi-relacao-faltas abaixo e toda a
   logica em cpp/api_pedidos_sequenciadosrp.p continuam existindo, so' nao
   ficam acessiveis via REST enquanto esta linha estiver comentada. */
/* {utp/ut-api-action.i pi-relacao-faltas       POST   /relacao-faltas/       } */

{utp/ut-api-notfound.i}

{include/api_pedidos_sequenciados.i}


PROCEDURE pi-listar:
    DEFINE INPUT  PARAMETER jsonInput  AS CLASS Progress.Json.ObjectModel.JsonObject NO-UNDO.
    DEFINE OUTPUT PARAMETER jsonOutput AS CLASS Progress.Json.ObjectModel.JsonObject NO-UNDO.

    DEFINE VARIABLE hApiIntermediaria AS HANDLE NO-UNDO.
    DEFINE VARIABLE jsonArrLinhas     AS CLASS Progress.Json.ObjectModel.JsonArray NO-UNDO.
    DEFINE VARIABLE jsonArrItens      AS CLASS Progress.Json.ObjectModel.JsonArray NO-UNDO.
    DEFINE VARIABLE jsonArrRetorno    AS CLASS Progress.Json.ObjectModel.JsonArray NO-UNDO.

    EMPTY TEMP-TABLE tt_linha.
    EMPTY TEMP-TABLE tt_item.
    EMPTY TEMP-TABLE tt_retorno.

    RUN cpp/api_pedidos_sequenciadosrp.p PERSISTENT SET hApiIntermediaria.
    RUN pi-listar IN hApiIntermediaria (OUTPUT TABLE tt_linha,
                                         OUTPUT TABLE tt_item,
                                         OUTPUT TABLE tt_retorno).

    jsonOutput = NEW Progress.Json.ObjectModel.JsonObject().

    jsonArrLinhas = NEW Progress.Json.ObjectModel.JsonArray().
    jsonArrLinhas:READ(TEMP-TABLE tt_linha:HANDLE).
    jsonOutput:Add("tt_linha", jsonArrLinhas).

    jsonArrItens = NEW Progress.Json.ObjectModel.JsonArray().
    jsonArrItens:READ(TEMP-TABLE tt_item:HANDLE).
    jsonOutput:Add("tt_item", jsonArrItens).

    jsonArrRetorno = NEW Progress.Json.ObjectModel.JsonArray().
    jsonArrRetorno:READ(TEMP-TABLE tt_retorno:HANDLE).
    jsonOutput:Add("tt_retorno", jsonArrRetorno).

    IF VALID-HANDLE(hApiIntermediaria) THEN
        DELETE OBJECT hApiIntermediaria.
END PROCEDURE.


/* Endpoint separado, chamado pelo front DEPOIS de /listar/ (em segundo
   plano, sem travar a listagem principal) - roda a busca de origem de
   atendimento/OP de cada item faltante do relatorio inteiro de uma vez
   so */
PROCEDURE pi-origem-atendimento:
    DEFINE INPUT  PARAMETER jsonInput  AS CLASS Progress.Json.ObjectModel.JsonObject NO-UNDO.
    DEFINE OUTPUT PARAMETER jsonOutput AS CLASS Progress.Json.ObjectModel.JsonObject NO-UNDO.

    DEFINE VARIABLE hApiIntermediaria AS HANDLE NO-UNDO.
    DEFINE VARIABLE jsonArrOrigem     AS CLASS Progress.Json.ObjectModel.JsonArray NO-UNDO.
    DEFINE VARIABLE jsonArrRetorno    AS CLASS Progress.Json.ObjectModel.JsonArray NO-UNDO.

    EMPTY TEMP-TABLE tt_origem_item.
    EMPTY TEMP-TABLE tt_retorno.

    RUN cpp/api_pedidos_sequenciadosrp.p PERSISTENT SET hApiIntermediaria.
    RUN pi-listar-origem-atendimento IN hApiIntermediaria (OUTPUT TABLE tt_origem_item,
                                                            OUTPUT TABLE tt_retorno).

    jsonOutput = NEW Progress.Json.ObjectModel.JsonObject().

    jsonArrOrigem = NEW Progress.Json.ObjectModel.JsonArray().
    jsonArrOrigem:READ(TEMP-TABLE tt_origem_item:HANDLE).
    jsonOutput:Add("tt_origem_item", jsonArrOrigem).

    jsonArrRetorno = NEW Progress.Json.ObjectModel.JsonArray().
    jsonArrRetorno:READ(TEMP-TABLE tt_retorno:HANDLE).
    jsonOutput:Add("tt_retorno", jsonArrRetorno).

    IF VALID-HANDLE(hApiIntermediaria) THEN
        DELETE OBJECT hApiIntermediaria.
END PROCEDURE.


/* Relacao de Faltas (porte da ESFT4006) de UM pedido especifico -
   chamado sob demanda pelo botao "Imprimir Faltas" no modal de itens
   do pedido, nunca junto da listagem principal */
PROCEDURE pi-relacao-faltas:
    DEFINE INPUT  PARAMETER jsonInput  AS CLASS Progress.Json.ObjectModel.JsonObject NO-UNDO.
    DEFINE OUTPUT PARAMETER jsonOutput AS CLASS Progress.Json.ObjectModel.JsonObject NO-UNDO.

    DEFINE VARIABLE hApiIntermediaria AS HANDLE NO-UNDO.
    DEFINE VARIABLE jsonArrOp         AS CLASS Progress.Json.ObjectModel.JsonArray NO-UNDO.
    DEFINE VARIABLE jsonArrLinha      AS CLASS Progress.Json.ObjectModel.JsonArray NO-UNDO.
    DEFINE VARIABLE jsonArrRetorno2   AS CLASS Progress.Json.ObjectModel.JsonArray NO-UNDO.
    DEFINE VARIABLE jsonPayload       AS CLASS Progress.Json.ObjectModel.JsonObject NO-UNDO.
    DEFINE VARIABLE i-nr-pedido       AS INTEGER NO-UNDO.

    EMPTY TEMP-TABLE tt_falta_op.
    EMPTY TEMP-TABLE tt_falta_linha.
    EMPTY TEMP-TABLE tt_retorno.

    /* jsonInput e' o envelope inteiro da requisicao (headers, method,
       pathParams, queryParams, payload, ...) montado pelo ut-api.i -
       o corpo do POST enviado pelo front fica aninhado em "payload". */
    IF jsonInput:Has("payload") THEN
        jsonPayload = jsonInput:GetJsonObject("payload").

    IF VALID-OBJECT(jsonPayload) AND jsonPayload:Has("nr_pedido") THEN
        i-nr-pedido = jsonPayload:GetInteger("nr_pedido").

    IF i-nr-pedido = 0 THEN DO:
        jsonOutput = NEW Progress.Json.ObjectModel.JsonObject().
        jsonArrRetorno2 = NEW Progress.Json.ObjectModel.JsonArray().
        CREATE tt_retorno.
        ASSIGN tt_retorno.cod_erro  = -1
               tt_retorno.desc_erro = "Requisicao invalida: nr_pedido nao informado.".
        jsonArrRetorno2:READ(TEMP-TABLE tt_retorno:HANDLE).
        jsonOutput:Add("tt_retorno", jsonArrRetorno2).
        RETURN.
    END.

    RUN cpp/api_pedidos_sequenciadosrp.p PERSISTENT SET hApiIntermediaria.
    RUN pi-relacao-faltas IN hApiIntermediaria (INPUT  i-nr-pedido,
                                                 OUTPUT TABLE tt_falta_op,
                                                 OUTPUT TABLE tt_falta_linha,
                                                 OUTPUT TABLE tt_retorno).

    jsonOutput = NEW Progress.Json.ObjectModel.JsonObject().

    jsonArrOp = NEW Progress.Json.ObjectModel.JsonArray().
    jsonArrOp:READ(TEMP-TABLE tt_falta_op:HANDLE).
    jsonOutput:Add("tt_falta_op", jsonArrOp).

    jsonArrLinha = NEW Progress.Json.ObjectModel.JsonArray().
    jsonArrLinha:READ(TEMP-TABLE tt_falta_linha:HANDLE).
    jsonOutput:Add("tt_falta_linha", jsonArrLinha).

    jsonArrRetorno2 = NEW Progress.Json.ObjectModel.JsonArray().
    jsonArrRetorno2:READ(TEMP-TABLE tt_retorno:HANDLE).
    jsonOutput:Add("tt_retorno", jsonArrRetorno2).

    IF VALID-HANDLE(hApiIntermediaria) THEN
        DELETE OBJECT hApiIntermediaria.
END PROCEDURE.
