USING OpenEdge.Net.HTTP.ClientBuilder.
USING OpenEdge.Net.HTTP.IHttpClient.
USING OpenEdge.Net.HTTP.IHttpRequest.
USING OpenEdge.Net.HTTP.IHttpResponse.
USING OpenEdge.Net.HTTP.RequestBuilder.
USING Progress.Json.ObjectModel.JsonObject.
USING Progress.Json.ObjectModel.JsonArray.

DEF INPUT PARAM p-acao    AS CHAR.
DEF INPUT PARAM p-busca   AS CHAR.
DEF OUTPUT PARAM p-codigo AS CHAR.

DEFINE VARIABLE oClient    AS IHttpClient   NO-UNDO.
DEFINE VARIABLE oReq       AS IHttpRequest  NO-UNDO.
DEFINE VARIABLE oResp      AS IHttpResponse NO-UNDO.
DEFINE VARIABLE oJson      AS JsonObject    NO-UNDO.
DEFINE VARIABLE oResultado AS JsonArray     NO-UNDO.
DEFINE VARIABLE oEmpresa   AS JsonObject    NO-UNDO.
DEFINE VARIABLE i          AS INTEGER       NO-UNDO.


FUNCTION LimparCNPJ RETURNS CHARACTER
    (INPUT pcCNPJ AS CHARACTER):

    DEFINE VARIABLE cLimpo AS CHARACTER NO-UNDO.
    DEFINE VARIABLE i      AS INTEGER   NO-UNDO.
    DEFINE VARIABLE cChar  AS CHARACTER NO-UNDO.

    DO i = 1 TO LENGTH(pcCNPJ):
        cChar = SUBSTRING(pcCNPJ, i, 1).
        IF cChar >= "0" AND cChar <= "9" THEN
            cLimpo = cLimpo + cChar.
    END.

    RETURN cLimpo.

END FUNCTION.

FIND FIRST es-sgg-param NO-LOCK NO-ERROR.

oReq = RequestBuilder:Get(es-sgg-param.url + p-acao)
            :AddHeader("Authorization", es-sgg-param.token)
            :AddHeader("Cookie",        es-sgg-param.cookie)
            :AddHeader("Content-Type",  "application/json")
            :AcceptJson()
            :Request.

oClient = ClientBuilder:Build():Client.
oResp   = oClient:Execute(oReq).

IF oResp:StatusCode = 200 THEN DO:

    /* Lˆ o objeto raiz */
    oJson = CAST(oResp:Entity, JsonObject).

    /* Verifica se a API retornou sucesso */
    IF oJson:GetCharacter("statusCode") = "D000" THEN DO:

        /* Pega o array "resultado" */
        oResultado = oJson:GetJsonArray("resultado").

        /* Percorre cada empresa */
        DO i = 1 TO oResultado:Length:

            oEmpresa = oResultado:GetJsonObject(i).

            IF p-acao = 'empresa' AND 
               LimparCNPJ(p-busca) = LimparCNPJ(oEmpresa:GetCharacter("CNPJ")) THEN
            DO:
                ASSIGN p-codigo = oEmpresa:GetCharacter("id_empresa").    
            END.
            IF p-acao BEGINS 'setor' AND 
               p-busca = oEmpresa:GetCharacter("codigo_rh") THEN
            DO:
                ASSIGN p-codigo = oEmpresa:GetCharacter("id_setor").    
            END.
            IF p-acao BEGINS 'cargo' AND 
               p-busca = oEmpresa:GetCharacter("codigo_rh") THEN
            DO:
                ASSIGN p-codigo = oEmpresa:GetCharacter("id_cargo").    
            END.
            IF p-acao BEGINS 'centro_de_custos' AND 
               p-busca = oEmpresa:GetCharacter("codigo_rh") THEN
            DO:
                ASSIGN p-codigo = oEmpresa:GetCharacter("id_centro_de_custos").    
            END.
            IF p-acao BEGINS 'funcionario' THEN
            DO:
                IF p-acao MATCHES '*cpf*' THEN
                    ASSIGN p-codigo = oEmpresa:GetCharacter("id_funcionario").    
                IF p-acao MATCHES '*codigo*' THEN
                    ASSIGN p-codigo = oEmpresa:GetCharacter("matricula_rh").    
            END.
        END.

    END.
   /* ELSE
        MESSAGE "Erro API: " + oJson:GetCharacter("statusMsg")
        VIEW-AS ALERT-BOX ERROR.  */

END.
/*ELSE
    MESSAGE "Erro HTTP: " + STRING(oResp:StatusCode) + " - " + oResp:StatusReason
    VIEW-AS ALERT-BOX ERROR.     */
    
    

    
    
