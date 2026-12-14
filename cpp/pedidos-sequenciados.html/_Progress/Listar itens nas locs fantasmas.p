/*------------------------------------------------------------------------------
  Programa : relatorio_alocados_100_csv.p
  Autor    : Vitor Ribeiro
  Objetivo : Gerar CSV com itens nas localizacoes 100, COMP/MINCU, COMP/FUNIL
             do Deposito ALM, indicando se estao alocados ou nao.
------------------------------------------------------------------------------*/

DEFINE TEMP-TABLE tt-relatorio NO-UNDO
    FIELD cod-localiz AS CHARACTER
    FIELD cod-depos   AS CHARACTER
    FIELD it-codigo   AS CHARACTER
    FIELD desc-item   AS CHARACTER
    FIELD alocado     AS CHARACTER
    FIELD qt-alocada  AS DECIMAL DECIMALS 4.

DEFINE VARIABLE c-depos     AS CHARACTER NO-UNDO INITIAL "ALM".
DEFINE VARIABLE de-qt-aloc  AS DECIMAL   NO-UNDO.
DEFINE VARIABLE c-dir-saida AS CHARACTER NO-UNDO.
DEFINE VARIABLE c-stamp     AS CHARACTER NO-UNDO.
DEFINE VARIABLE c-arq-csv   AS CHARACTER NO-UNDO.
DEFINE VARIABLE i-cont      AS INTEGER   NO-UNDO INITIAL 0.

DEFINE STREAM s-csv.

ASSIGN c-dir-saida = "C:\Temp\"
       c-stamp     = STRING(YEAR(TODAY),"9999") + STRING(MONTH(TODAY),"99") + STRING(DAY(TODAY),"99") + "_" + REPLACE(STRING(TIME,"HH:MM:SS"),":","")
       c-arq-csv   = c-dir-saida + "Relatorio_Loc_100_MINCU_FUNIL_" + c-stamp + ".csv".

OS-COMMAND SILENT (mkdir "C:\Temp" 2> nul).

FOR EACH saldo-estoq NO-LOCK
   WHERE saldo-estoq.cod-depos   = c-depos
     AND saldo-estoq.qtidade-atu > 0
     AND (saldo-estoq.cod-localiz = "100" 
       OR saldo-estoq.cod-localiz BEGINS "COMP/MINCU" 
       OR saldo-estoq.cod-localiz BEGINS "COMP/FUNIL"):

    FIND FIRST item NO-LOCK WHERE item.it-codigo = saldo-estoq.it-codigo NO-ERROR.

    ASSIGN de-qt-aloc = saldo-estoq.qt-alocada + saldo-estoq.qt-aloc-ped + saldo-estoq.qt-aloc-prod.

    CREATE tt-relatorio.
    ASSIGN tt-relatorio.cod-localiz = saldo-estoq.cod-localiz
           tt-relatorio.cod-depos   = saldo-estoq.cod-depos
           tt-relatorio.it-codigo   = saldo-estoq.it-codigo
           tt-relatorio.desc-item   = (IF AVAILABLE item THEN item.desc-item ELSE "Item sem cadastro")
           tt-relatorio.qt-alocada  = de-qt-aloc
           tt-relatorio.alocado     = (IF de-qt-aloc > 0 THEN "SIM" ELSE "NAO").
           
    i-cont = i-cont + 1.
END.

IF i-cont > 0 THEN DO:
    OUTPUT STREAM s-csv TO VALUE(c-arq-csv).
    PUT STREAM s-csv UNFORMATTED "Localizacao Atual;Deposito;Codigo do Item;Descricao do Item;Alocado;Quantidade Alocada" SKIP.
    
    FOR EACH tt-relatorio NO-LOCK BY tt-relatorio.cod-localiz BY tt-relatorio.it-codigo:
        PUT STREAM s-csv UNFORMATTED
            tt-relatorio.cod-localiz ";" 
            tt-relatorio.cod-depos ";" 
            tt-relatorio.it-codigo ";" 
            REPLACE(tt-relatorio.desc-item, ";", ",") ";" 
            tt-relatorio.alocado ";" 
            tt-relatorio.qt-alocada SKIP.
    END.
    OUTPUT STREAM s-csv CLOSE.
    
    MESSAGE "Relatorio gerado com sucesso!" SKIP(1)
            "Total de itens encontrados: " i-cont SKIP(1)
            "Arquivo salvo em:" SKIP c-arq-csv
        VIEW-AS ALERT-BOX INFORMATION.

    OS-COMMAND NO-WAIT VALUE("start ~"~" ~"" + c-arq-csv + "~"").
END.
ELSE DO:
    MESSAGE "Nenhum saldo encontrado nas localizacoes 100, COMP/MINCU e COMP/FUNIL para o deposito ALM."
        VIEW-AS ALERT-BOX WARNING.
END.
