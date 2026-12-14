/********************************************************************************
** Copyright DATASUL S.A. (1997)
** Todos os Direitos Reservados.
**
** Este fonte e de propriedade exclusiva da DATASUL, sua reproducao
** parcial ou total por qualquer meio, so podera ser feita mediante
** autorizacao expressa.
*******************************************************************************/

{include/i-prgvrs.i etiq-abg-5 2.00.01.002}
{include/i-freeac.i}  /*include retira acentuacao*/

/*****************************************************************************
**
**       PROGRAMA: etiq-abg-5
**
**       DATA....: 
**
**       OBJETIVO: IMPRESSÇO ETIQUETA AGRUPADORA
**
**       VERSAO..: 
**
******************************************************************************/
DEFINE INPUT PARAM p-nr-pedcli          AS CHARACTER                 NO-UNDO.
DEFINE INPUT PARAM p-volume             AS INT                       NO-UNDO.
DEFINE INPUT PARAM p-cliente            AS CHARACTER                 NO-UNDO.
DEFINE INPUT PARAM p-desc-item          AS CHARACTER                 NO-UNDO.
DEFINE INPUT PARAM p-it-codigo          AS CHARACTER                 NO-UNDO.
DEFINE INPUT PARAM p-nr-ord-prod        AS CHARACTER                 NO-UNDO.
DEFINE INPUT PARAM p-impressora         AS CHARACTER                 NO-UNDO.
                                                                   
DEFINE VARIABLE cFile                   AS CHARACTER                 NO-UNDO.
DEFINE VARIABLE lc-etiqueta             AS LONGCHAR                  NO-UNDO.
DEFINE VARIABLE c-desc-item             AS CHARACTER                 NO-UNDO.
DEFINE VARIABLE c-arquivo               AS CHARACTER                 NO-UNDO.
DEFINE VARIABLE i-id-etiqueta           AS DECIMAL                   NO-UNDO.
                                                                   
ASSIGN cFile = SEARCH("etiquetas\VOL-CASP.prn").
 
COPY-LOB FROM FILE cFile TO lc-etiqueta.
 
lc-etiqueta = REPLACE(lc-etiqueta,"[CODIGO-BARRA]"       ,"|" + STRING(p-volume,"99999") + "|" + p-nr-pedcli + "|" + p-it-codigo + "|" + p-nr-ord-prod + "|").
lc-etiqueta = REPLACE(lc-etiqueta,"[PEDIDO]"             ,p-nr-pedcli).     
lc-etiqueta = REPLACE(lc-etiqueta,"[VOL]"                ,STRING(p-volume,"99999")).
lc-etiqueta = REPLACE(lc-etiqueta,"[CLIENTE]"            ,p-cliente).     
lc-etiqueta = REPLACE(lc-etiqueta,"[DESCRICAO]"          ,IF p-nr-ord-prod = "0" THEN "ITENS DIVERSOS" ELSE p-desc-item).     
lc-etiqueta = REPLACE(lc-etiqueta,"[IT-CODIGO]"          ,IF p-nr-ord-prod = "0" THEN "0" ELSE p-it-codigo).
lc-etiqueta = REPLACE(lc-etiqueta,"[ORD-PROD]"           ,p-nr-ord-prod).     
 
c-arquivo = SESSION:TEMP-DIRECTORY + "VOL-CASP" + ".txt".

OUTPUT TO VALUE(c-arquivo) NO-CONVERT.
    EXPORT lc-etiqueta.
OUTPUT CLOSE.

OS-COPY VALUE(c-arquivo) VALUE(TRIM(p-impressora)).

RETURN 'OK'.
