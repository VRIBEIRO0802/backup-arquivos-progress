USING OpenEdge.Net.HTTP.ClientBuilder.
USING OpenEdge.Net.HTTP.IHttpClient.
USING OpenEdge.Net.HTTP.IHttpRequest.
USING OpenEdge.Net.HTTP.IHttpResponse.
USING OpenEdge.Net.HTTP.RequestBuilder.
USING Progress.Json.ObjectModel.JsonObject.
USING Progress.Json.ObjectModel.JsonArray.
USING Progress.Json.ObjectModel.ObjectModelParser.

{utp/ut-glob.i}

/* include de controle de vers?o */
{include/i-prgvrs.i essgg0001rp 2.06.00.000}

define temp-table tt-param no-undo
    field destino          AS integer
    field arquivo          as char format "x(35)"
    field usuario          as char format "x(12)"
    field data-exec        as date
    field hora-exec        as integer
    field classifica       as integer
    field desc-classifica  as char format "x(40)"
    field modelo-rtf       as char format "x(35)"
    field l-habilitaRtf    as LOG
    FIELD d-data-init      AS DATE
    FIELD d-data-fim       AS DATE.

define temp-table tt-digita no-undo
    field ordem            as integer   format ">>>>9"
    field exemplo          as character format "x(30)"
    index id ordem.

DEFINE TEMP-TABLE tt-raw-digita
    FIELD raw-digita AS RAW.


DEFINE BUFFER b-tt-digita FOR tt-digita.


/*definicao de parametros  */
DEFINE INPUT PARAMETER raw-param AS RAW NO-UNDO.
DEFINE INPUT PARAMETER TABLE FOR tt-raw-digita.  
    
    
CREATE tt-param.
RAW-TRANSFER raw-param TO tt-param.

FOR EACH tt-raw-digita:
    CREATE tt-digita.
    RAW-TRANSFER tt-raw-digita.raw-digita TO tt-digita.
END.


DEFINE VARIABLE oClient    AS IHttpClient   NO-UNDO.
DEFINE VARIABLE oReq       AS IHttpRequest  NO-UNDO.
DEFINE VARIABLE oResp      AS IHttpResponse NO-UNDO.
DEFINE VARIABLE oJson         AS JsonObject     NO-UNDO.
DEFINE VARIABLE oJsonArray    AS JsonArray      NO-UNDO.
/*DEFINE VARIABLE oResultado AS JsonArray     NO-UNDO.
DEFINE VARIABLE oEmpresa   AS JsonObject    NO-UNDO.
DEFINE VARIABLE i          AS INTEGER       NO-UNDO.*/

DEFINE VARIABLE h-acomp         AS HANDLE       NO-UNDO.
DEFINE VARIABLE lc-retorno AS LONGCHAR.
DEFINE VARIABLE oError     AS Progress.Lang.Error NO-UNDO.
DEFINE VARIABLE c-cod-retorno AS CHARACTER NO-UNDO.
DEFINE VARIABLE c-msg-retorno AS CHARACTER NO-UNDO.

/* variaveis do processamento das movimentacoes (essggapi003.p) */
DEFINE VARIABLE lc-retorno-proc   AS LONGCHAR          NO-UNDO.
DEFINE VARIABLE oParserProc       AS ObjectModelParser NO-UNDO.
DEFINE VARIABLE oJsonProc         AS JsonObject        NO-UNDO.
DEFINE VARIABLE oArrayProc        AS JsonArray         NO-UNDO.
DEFINE VARIABLE oItemProc         AS JsonObject        NO-UNDO.
DEFINE VARIABLE i-proc            AS INTEGER           NO-UNDO.
DEFINE VARIABLE c-status-proc     AS CHARACTER         NO-UNDO.
DEFINE VARIABLE c-msg-proc        AS CHARACTER         NO-UNDO.
DEFINE VARIABLE i-total-process   AS INTEGER           NO-UNDO.
DEFINE VARIABLE i-total-sucesso   AS INTEGER           NO-UNDO.
DEFINE VARIABLE i-total-erro      AS INTEGER           NO-UNDO.
DEFINE VARIABLE i-total-ignorado  AS INTEGER           NO-UNDO.

def new global shared var c-dir-spool-servid-exec as char no-undo.

/* include padr?o para vari?veis de relat?rio */
{include/i-rpvar.i}


FUNCTION FormataData RETURNS CHARACTER
    (pData AS DATE):

    RETURN STRING(YEAR(pData), "9999") + "-"
         + STRING(MONTH(pData), "99") + "-"
         + STRING(DAY(pData), "99").

END FUNCTION.

ASSIGN tt-param.arquivo     = "C:/temp/sgg/essgg0001.txt"
       tt-param.data-exec   = TODAY
       tt-param.hora-exec   = TIME
       tt-param.d-data-init = TODAY - 1
       tt-param.d-data-fim  = TODAY.

OS-CREATE-DIR VALUE("C:/temp").
OS-CREATE-DIR VALUE("C:/temp/sgg").


FIND FIRST es-sgg-param NO-LOCK NO-ERROR.
 

DO ON ERROR UNDO, THROW:

    oReq = RequestBuilder:Get(es-sgg-param.url + 'movimentacaoEstoqueEPIs/?empresa=139&data_aPartirDe=' + FormataData(tt-param.d-data-init) +
                                                  '&data_ate=' + FormataData(tt-param.d-data-fim))
                :AddHeader("Authorization", es-sgg-param.token)
                :AddHeader("Cookie",        es-sgg-param.cookie)
                :AddHeader("Content-Type",  "application/json")
                :AcceptJson()
                :Request.

    oClient = ClientBuilder:Build():Client.

    oResp   = oClient:Execute(oReq).

    IF oResp:StatusCode = 200 THEN
    DO:
        IF TYPE-OF(oResp:Entity, JsonObject) THEN
        DO:
            oJson = CAST(oResp:Entity, JsonObject).

            IF oJson:Has("statusCode") AND oJson:GetCharacter("statusCode") = "D000" THEN
            DO:
                lc-retorno = oJson:GetJsonText().

                ASSIGN c-cod-retorno = "D000"
                       c-msg-retorno = IF oJson:Has("statusMsg") THEN oJson:GetCharacter("statusMsg")
                                                                  ELSE "Processado com sucesso.".
            END.
            ELSE
                ASSIGN c-cod-retorno = IF oJson:Has("statusCode") THEN oJson:GetCharacter("statusCode") ELSE "N/D"
                       c-msg-retorno = IF oJson:Has("statusMsg")  THEN oJson:GetCharacter("statusMsg")  ELSE oJson:GetJsonText().
        END.
        ELSE
            ASSIGN c-cod-retorno = "ERRO"
                   c-msg-retorno = "Resposta n" + CHR(227) + "o veio como JsonObject. Tipo retornado: " + oResp:Entity:GetClass():TypeName.
    END.
    ELSE
    DO:
        IF TYPE-OF(oResp:Entity, JsonObject) THEN
        DO:
            oJson = CAST(oResp:Entity, JsonObject).
            ASSIGN c-cod-retorno = IF oJson:Has("statusCode") THEN oJson:GetCharacter("statusCode") ELSE STRING(oResp:StatusCode)
                   c-msg-retorno = IF oJson:Has("statusMsg")  THEN oJson:GetCharacter("statusMsg")  ELSE oJson:GetJsonText().
        END.
        ELSE IF TYPE-OF(oResp:Entity, JsonArray) THEN
        DO:
            oJsonArray = CAST(oResp:Entity, JsonArray).
            ASSIGN c-cod-retorno = STRING(oResp:StatusCode)
                   c-msg-retorno = oJsonArray:GetJsonText().
        END.
        ELSE
            ASSIGN c-cod-retorno = STRING(oResp:StatusCode)
                   c-msg-retorno = "(sem corpo JSON)".
    END.

    CATCH oError AS Progress.Lang.Error:
        ASSIGN c-cod-retorno = "ERRO"
               c-msg-retorno = oError:GetMessage(1).
    END CATCH.

END.

/* quando o SGG devolveu movimentacoes (lc-retorno preenchido), processa
   cada uma delas via essggapi003.p e trata o retorno pra escrever no
   arquivo junto com o resumo da busca. */
IF lc-retorno <> "" AND lc-retorno <> ? THEN DO ON ERROR UNDO, THROW:

    RUN sgg/essggapi003.p (INPUT lc-retorno, OUTPUT lc-retorno-proc) NO-ERROR.

    IF ERROR-STATUS:ERROR OR lc-retorno-proc = "" OR lc-retorno-proc = ? THEN DO:
        ASSIGN c-status-proc = "ERRO"
               c-msg-proc    = "Falha ao executar essggapi003.p" +
                                (IF ERROR-STATUS:ERROR THEN ": " + ERROR-STATUS:GET-MESSAGE(1) ELSE "").
    END.
    ELSE DO:
        oParserProc = NEW ObjectModelParser().
        oJsonProc   = CAST(oParserProc:Parse(lc-retorno-proc), JsonObject) NO-ERROR.

        IF NOT VALID-OBJECT(oJsonProc) THEN
            ASSIGN c-status-proc = "ERRO"
                   c-msg-proc    = "Retorno de essggapi003.p nao e um JSON valido".
        ELSE DO:
            ASSIGN c-status-proc    = IF oJsonProc:Has("statusCode")       THEN oJsonProc:GetCharacter("statusCode")   ELSE "N/D"
                   c-msg-proc       = IF oJsonProc:Has("statusMsg")        THEN oJsonProc:GetCharacter("statusMsg")    ELSE ""
                   i-total-process  = IF oJsonProc:Has("totalProcessados") THEN oJsonProc:GetInteger("totalProcessados") ELSE 0
                   i-total-sucesso  = IF oJsonProc:Has("totalSucesso")     THEN oJsonProc:GetInteger("totalSucesso")     ELSE 0
                   i-total-erro     = IF oJsonProc:Has("totalErro")        THEN oJsonProc:GetInteger("totalErro")        ELSE 0
                   i-total-ignorado = IF oJsonProc:Has("totalIgnorado")    THEN oJsonProc:GetInteger("totalIgnorado")    ELSE 0.

            IF oJsonProc:Has("resultado") THEN
                oArrayProc = oJsonProc:GetJsonArray("resultado") NO-ERROR.
        END.
    END.

    CATCH oError AS Progress.Lang.Error:
        ASSIGN c-status-proc = "ERRO"
               c-msg-proc    = "Falha ao tratar retorno de essggapi003.p: " + oError:GetMessage(1).
    END CATCH.

END.

OUTPUT TO value(tt-param.arquivo) NO-CONVERT.

    PUT UNFORMATTED "Data de execucao: " STRING(tt-param.data-exec, "99/99/9999")
        SKIP
                    "Hora de execucao: " STRING(tt-param.hora-exec, "HH:MM:SS")
        SKIP(1).

    PUT UNFORMATTED "Codigo" AT 01
                    "Mensagem" AT 10
        SKIP.

    PUT UNFORMATTED c-cod-retorno AT 01
                    c-msg-retorno AT 10
        SKIP.

    IF VALID-OBJECT(oArrayProc) OR c-status-proc <> "" THEN DO:

        PUT UNFORMATTED SKIP(1)
                        "Processamento das movimentacoes de EPI (essggapi003.p)" SKIP
                        "Status: " c-status-proc "  -  " c-msg-proc SKIP.

        IF VALID-OBJECT(oArrayProc) THEN DO:
            PUT UNFORMATTED "Total processados: " i-total-process
                            "   Sucesso: "         i-total-sucesso
                            "   Erro: "             i-total-erro
                            "   Ignorado: "         i-total-ignorado
                SKIP(1).

            PUT UNFORMATTED "Id"          AT 01
                            "Id Movto"    AT 12
                            "Status"      AT 30
                            "Mensagem"    AT 40
                SKIP.

            DO i-proc = 1 TO oArrayProc:LENGTH:
                oItemProc = oArrayProc:GetJsonObject(i-proc).
                PUT UNFORMATTED (IF oItemProc:Has("id")              THEN oItemProc:GetCharacter("id")              ELSE "") AT 01
                                (IF oItemProc:Has("id_movimentacao") THEN oItemProc:GetCharacter("id_movimentacao") ELSE "") AT 12
                                (IF oItemProc:Has("status")          THEN oItemProc:GetCharacter("status")          ELSE "") AT 30
                                (IF oItemProc:Has("mensagem")        THEN oItemProc:GetCharacter("mensagem")        ELSE "") AT 40
                    SKIP.
            END.
        END.
    END.

OUTPUT CLOSE.



