/* =========================================================
   api_saldo_reposicao.p - API REST do Relat¢rio de Saldo/Reposiá∆o
   Projeto: Log°stica CASP | Progress OpenEdge 12.8
   Substitui o relat¢rio escp9955 (extraá∆o para Excel) por uma
   tela de consulta em tempo real.
   ========================================================= */

{utp/ut-api.i}
{includes/texto.i}
{cep\ceapi001K.i}
{cdp\cd0666.i}
{method/dbotterr.i}

/* ROTA ÈNICA - listagem com filtro opcional no payload */
{utp/ut-api-action.i pi-listarSaldoReposicao   POST   /listarSaldoReposicao/   }

{utp/ut-api-notfound.i}

/* Inclus∆o com as definiá‰es estruturais das tabelas */
{include/api_saldo_reposicao.i}


/* ---------------------------------------------------------
   Procedimento: pi-listarSaldoReposicao
   Recebe (opcional) { "payload": { "it_codigo": "", "desc_item": "", "cod_localiz": "" } }
   Se n∆o vier payload, ou vier vazio, retorna a lista completa (dep. PRP).
   --------------------------------------------------------- */
PROCEDURE pi-listarSaldoReposicao:
    DEFINE INPUT  PARAMETER jsonInput  AS CLASS Progress.Json.ObjectModel.JsonObject NO-UNDO.
    DEFINE OUTPUT PARAMETER jsonOutput AS CLASS Progress.Json.ObjectModel.JsonObject NO-UNDO.

    DEFINE VARIABLE hApiIntermediaria AS HANDLE NO-UNDO.
    DEFINE VARIABLE h-request         AS HANDLE NO-UNDO.
    DEFINE VARIABLE jsonArrSaldos     AS CLASS Progress.Json.ObjectModel.JsonArray NO-UNDO.
    DEFINE VARIABLE jsonArrRetorno    AS CLASS Progress.Json.ObjectModel.JsonArray NO-UNDO.

    EMPTY TEMP-TABLE tt_filtro.
    EMPTY TEMP-TABLE tt_saldo_reposicao.
    EMPTY TEMP-TABLE tt_retorno.

    /* Là o filtro enviado pelo front, se houver */
    IF VALID-OBJECT(jsonInput) AND jsonInput:Has("payload") THEN DO:
        ASSIGN h-request = TEMP-TABLE tt_filtro:HANDLE.
        h-request:READ-JSON("longchar", jsonInput:GetJsonText("payload"), "EMPTY") NO-ERROR.
    END.

    /* Garante 1 registro de filtro (mesmo que vazio) para a RP sempre ter o que ler */
    IF NOT CAN-FIND(FIRST tt_filtro) THEN CREATE tt_filtro.

    RUN cpp/api_saldo_reposicaoRP.p PERSISTENT SET hApiIntermediaria.
    RUN pi-listarSaldoReposicao IN hApiIntermediaria (INPUT  TABLE tt_filtro,
                                                       OUTPUT TABLE tt_saldo_reposicao,
                                                       OUTPUT TABLE tt_retorno).

    jsonOutput = NEW Progress.Json.ObjectModel.JsonObject().

    jsonArrSaldos = NEW Progress.Json.ObjectModel.JsonArray().
    jsonArrSaldos:READ(TEMP-TABLE tt_saldo_reposicao:HANDLE).
    jsonOutput:Add("tt_saldo_reposicao", jsonArrSaldos).

    jsonArrRetorno = NEW Progress.Json.ObjectModel.JsonArray().
    jsonArrRetorno:READ(TEMP-TABLE tt_retorno:HANDLE).
    jsonOutput:Add("tt_retorno", jsonArrRetorno).

    /* Destr¢i o objeto persistente da mem¢ria */
    IF VALID-HANDLE(hApiIntermediaria) THEN
        DELETE OBJECT hApiIntermediaria.
END PROCEDURE.
