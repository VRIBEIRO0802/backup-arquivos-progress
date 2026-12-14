DEF INPUT  PARAM pMetodo   AS CHAR      NO-UNDO.
DEF INPUT  PARAM pDados    AS LONGCHAR  NO-UNDO.
DEF OUTPUT PARAM lcRetorno AS LONGCHAR  NO-UNDO.

DEFINE VARIABLE chHttp AS COM-HANDLE NO-UNDO.
DEFINE VARIABLE cUrl   AS CHARACTER  NO-UNDO.

FIND FIRST es-sgg-param NO-LOCK NO-ERROR.

cUrl = es-sgg-param.url + "funcionario".

/* Cria objeto HTTP */
CREATE "MSXML2.ServerXMLHTTP.6.0" chHttp NO-ERROR.

IF NOT VALID-HANDLE(chHttp) THEN DO:
    lcRetorno = "Erro ao criar MSXML2.ServerXMLHTTP.6.0".
    RETURN.
END.

/* Abre conex∆o */
chHttp:Open(pMetodo, cUrl, FALSE).

/* Headers */
chHttp:SetRequestHeader("Authorization", es-sgg-param.token).
chHttp:SetRequestHeader("Cookie",        es-sgg-param.cookie).
chHttp:SetRequestHeader("Content-Type",  "application/json").
chHttp:SetRequestHeader("Accept",        "application/json").

chHttp:Send(STRING(pDados)).

/* Resposta */
lcRetorno = chHttp:ResponseText.

/* Opcional: verificar erro HTTP */
IF chHttp:Status < 200 OR chHttp:Status >= 300 THEN
    lcRetorno = "HTTP " + STRING(chHttp:Status) + " - " + lcRetorno.

/* Libera objeto */
RELEASE OBJECT chHttp NO-ERROR.
