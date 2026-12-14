/****************************************************************************

***************************************************************************/

{includes\excel.i}
{includes\texto.i}

/* include de controle de versao */
{include/i-prgvrs.i escp9980RP 2.00.00.000}

/* pre-processador para ativar ou nao a saida para RTF */
&GLOBAL-DEFINE RTF NO

/* pr²processador para setar o tamanho da pÿgina */
&SCOPED-DEFINE pagesize 42   

/*Temp-Table com os parƒmetros passados*/
define temp-table tt-param no-undo
    field destino          as INTEGER
    field arquivo          as char format "x(35)"
    field usuario          as char format "x(12)"
    field data-exec        as DATE
    field hora-exec        as integer
    field classifica       as integer
    field desc-classifica  as char format "x(40)"
    field modelo-rtf       as char format "x(35)"
    field l-habilitaRtf    as LOG
    FIELD vias             AS INT
    FIELD ordem-ini        AS INT
    FIELD ordem-fim        AS INT
    
    field l-sep-por-dep as log.  

define temp-table tt-digita no-undo
    field ordem            as integer format ">>>>>>>9"    LABEL "Ordem"
    FIELD estado           AS CHARACTER FORMAT "X(20)" LABEL "Estado da ordem"
    FIELD it-codigo        AS CHAR  FORMAT "X(18)" LABEL "Item"
    FIELD desc-item        AS CHAR  FORMAT "X(50)" LABEL "descri‡Æo"
    index id ordem.

DEFINE TEMP-TABLE tt-raw-digita NO-UNDO
    FIELD raw-digita	   AS RAW.
    
DEFINE VARIABLE i AS INTEGER     NO-UNDO.    

/* recebimento de parametros */
DEFINE INPUT PARAMETER raw-param AS RAW NO-UNDO.
DEFINE INPUT PARAMETER TABLE FOR tt-raw-digita.

def temp-table tt-dep-unicos no-undo
    field cod-depos as char.

CREATE tt-param.
RAW-TRANSFER raw-param TO tt-param.

/* include padrao para variaveis de relatorio  */
{include/i-rpvar.i}

/* definicao de variaveis  */

DEFINE VARIABLE cont-oper AS INTEGER     NO-UNDO.
DEFINE VARIABLE aux-descricao AS CHARACTER   NO-UNDO.

DEFINE VARIABLE barcode     AS HANDLE       NO-UNDO.
DEFINE VARIABLE codebar     AS CHARACTER   NO-UNDO.
DEFINE VARIABLE aux-reporte AS CHARACTER   NO-UNDO.


DEF BUFFER bf-item FOR ITEM.

FOR EACH tt-raw-digita:
    CREATE tt-digita.
    RAW-TRANSFER tt-raw-digita.raw-digita TO tt-digita.
END.

DEF VAR h-acomp AS HANDLE NO-UNDO.
RUN utp/ut-acomp.p PERSISTENT SET h-acomp.
RUN pi-inicializar IN h-acomp (INPUT "Processando").
run pi-seta-titulo in h-acomp (INPUT "Gerando").
RUN pi-acompanhar  IN h-acomp (INPUT "Iniciando Excel").

DEF TEMP-TABLE tt-reservas LIKE reservas
    FIELD desc-item     AS CHAR
    FIELD faltam        AS DEC
    FIELD disponivel    AS DEC
    FIELD tipo          AS CHAR
    FIELD alocado       AS LOG.
    
DEF TEMP-TABLE tt-ferram
    FIELD ferramenta AS CHAR
    FIELD descricao  AS CHAR
    FIELD localiz    AS CHAR.
   

IF CAN-FIND (FIRST tt-digita) THEN DO:
    FOR EACH tt-digita:
        RUN geraOrdem (INPUT tt-digita.ordem).
    END.
END.
ELSE DO:
    FOR EACH ord-prod     
    WHERE ord-prod.nr-ord-produ >= tt-param.ordem-ini 
    AND ord-prod.nr-ord-produ <= tt-param.ordem-fim NO-LOCK:
        RUN geraOrdem (INPUT ord-prod.nr-ord-produ).
    END.
END.

IF VALID-HANDLE(h-acomp) THEN RUN pi-finalizar IN h-acomp.

                                                                          

PROCEDURE geraOrdem:
    DEF INPUT PARAM aux-ordem AS INT.
        
    if tt-param.l-sep-por-dep then do:
        run cpp/escp9980Imp.p(INPUT aux-ordem, INPUT tt-param.vias).
    end.    
    else do:
        run cpp/escp9980Imp.p(INPUT aux-ordem, INPUT tt-param.vias).
    end.    
END PROCEDURE.
    

RETURN "OK":U.
