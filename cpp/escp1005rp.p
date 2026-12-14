/****************************************************************************
**    Programa: ESCP1005 - Etiqueta Item Casp
**       Autor: Cleber Ferreira
**        Data: 01/2024
** Atualiza‡Æo: Vitor Ribeiro (08/07/26)
***************************************************************************/

/* include de controle de versao  */
{include/i-prgvrs.i ESCP1005RP 2.00.00.000}

/*Temp-Table com os parƒmetros passados*/
define temp-table tt-param no-undo
    field destino          as integer
    field arquivo          as char format "x(35)"
    field usuario          as char format "x(12)"
    field data-exec        as date
    field hora-exec        as integer
    field classifica       as integer
    field desc-classifica  as char format "x(40)"
    field modelo-rtf       as char format "x(35)"
    field l-habilitaRtf    as LOG
    FIELD c-nome-arquivo   AS CHARACTER
    FIELD c-deposito       AS CHARACTER FORMAT 'X(3)'
    FIELD i-qtd-etiqueta   AS INTEGER
    FIELD d-qtd-impressa   AS DECIMAL
    FIELD c-it-codigo      AS CHARACTER FORMAT 'X(16)'
    FIELD c-serie          AS CHARACTER FORMAT 'X(10)'
    FIELD c-lote           AS CHARACTER FORMAT 'X(10)'
    FIELD c-impressora     AS CHARACTER FORMAT 'X(10)'.

DEFINE TEMP-TABLE tt-raw-digita NO-UNDO
    FIELD raw-digita	   AS RAW.

/* recebimento de parametros */
DEFINE INPUT PARAMETER raw-param AS RAW NO-UNDO.
DEFINE INPUT PARAMETER TABLE FOR tt-raw-digita.

CREATE tt-param.
RAW-TRANSFER raw-param TO tt-param.

/* definicao de variaveis  */
DEFINE VARIABLE h-acomp   AS HANDLE     NO-UNDO.
DEFINE VARIABLE v-num-reg-lidos AS INTEGER NO-UNDO.

DEFINE VARIABLE cFile                   AS CHARACTER                 NO-UNDO.
DEFINE VARIABLE lc-etiqueta             AS LONGCHAR                  NO-UNDO.
DEFINE VARIABLE c-desc-item             AS CHARACTER                 NO-UNDO.
DEFINE VARIABLE c-arquivo               AS CHARACTER                 NO-UNDO.
DEFINE VARIABLE i-id-etiqueta           AS DECIMAL                   NO-UNDO.
DEFINE VARIABLE c-qtde                  AS CHAR                      NO-UNDO.


def var c-it-codigo  as character format "x(16)". 

function roundUp returns integer ( x as decimal ):

  if x = truncate( x, 0 ) then
    return integer( x ).
   else
    return integer( truncate( x, 0 ) + 1 ).

end.

/* executando de forma persistente o utilitario de acompanhamento */
run utp/ut-acomp.p persistent set h-acomp.
run pi-inicializar in h-acomp(input "Acompanhamento Relat¢rio").
assign v-num-reg-lidos = 0.

RUN gera-relatorio.

/* corpo do relatorio */
PROCEDURE gera-relatorio:

    FOR EACH ITEM WHERE ITEM.it-codigo = tt-param.c-it-codigo:

        ASSIGN v-num-reg-lidos = v-num-reg-lidos + 1.
        RUN pi-acompanhar IN h-acomp(INPUT STRING(v-num-reg-lidos)). 

        RUN esp/etiqueta-item.p (tt-param.c-it-codigo,
                                 tt-param.d-qtd-impressa,
                                 tt-param.i-qtd-etiqueta,
                                 tt-param.c-lote,
                                 tt-param.c-serie,
                                 tt-param.c-impressora,
                                 0).

        /*

        ASSIGN cFile = SEARCH("etiquetas\ITEM-CASP.prn").
 
        COPY-LOB FROM FILE cFile TO lc-etiqueta.

        i-id-etiqueta = RANDOM(1,99999).

        //c-qtde = REPLACE(TRIM(STRING(tt-param.d-qtd-impressa,">>>>>9.99")),",",".").
        //c-qtde = REPLACE(TRIM(STRING(tt-param.d-qtd-impressa)),",",".").

        tt-param.i-qtd-etiqueta = roundUp(tt-param.i-qtd-etiqueta / 2).

        lc-etiqueta = REPLACE(lc-etiqueta,"[COD-BARRA]"       ,"|" + STRING(i-id-etiqueta) + "|" + tt-param.c-it-codigo + "|" + STRING(tt-param.d-qtd-impressa) + "|").
        lc-etiqueta = REPLACE(lc-etiqueta,"[IT-CODIGO]"       ,tt-param.c-it-codigo).     
        lc-etiqueta = REPLACE(lc-etiqueta,"[QTDE]"            ,STRING(tt-param.d-qtd-impressa)).
        lc-etiqueta = REPLACE(lc-etiqueta,"[DESCRICAO]"       ,ITEM.descricao-1 + ITEM.descricao-2).
        lc-etiqueta = REPLACE(lc-etiqueta,"[U]"               ,ITEM.un).     
        lc-etiqueta = REPLACE(lc-etiqueta,"[DEP]"             ,item.deposito-pad).
        lc-etiqueta = REPLACE(lc-etiqueta,"[LOTE]"            ,tt-param.c-lote).     
        lc-etiqueta = REPLACE(lc-etiqueta,"[LOTE]"            ,tt-param.c-serie).     
        lc-etiqueta = REPLACE(lc-etiqueta,"[QT-ETIQ]"         ,STRING(tt-param.i-qtd-etiqueta)).     

        
         
        c-arquivo = SESSION:TEMP-DIRECTORY + "ITEM-CASP" + ".txt".
        
        OUTPUT TO VALUE(c-arquivo) NO-CONVERT.
            EXPORT lc-etiqueta.
        OUTPUT CLOSE.
        
        OS-COPY VALUE(c-arquivo) VALUE(TRIM(tt-param.c-impressora)).
        */

        /*
        PUT STREAM str-rp
            "K:\formats\item.lbl" SKIP
             tt-param.i-qtd-etiqueta  SKIP 
             tt-param.i-qtd-impressa  SKIP 
             tt-param.c-it-codigo     SKIP 
             item.descricao-1         SPACE(0)
             item.descricao-2         SKIP 
             item.un                  SKIP 
             item.cod-localiz         SKIP 
             item.deposito-pad        SKIP 
             tt-param.c-serie     SKIP 
             tt-param.c-lote      SKIP 
             item.tipo-con-est        .
        */

    END. /* For each */

END.

RUN pi-finalizar IN h-acomp.
RETURN "OK":U.

