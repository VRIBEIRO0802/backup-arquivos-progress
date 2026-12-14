/****************************************************************************
** Programa: ESFT9998 - RELACIONAMENTO CTe FLUIG
**    Autor: Roberto Baselio Lopes
**     Data: 17/01/2017
** 
***************************************************************************/

/* include de controle de vers’o */
{include/i-prgvrs.i ESFT9989 1.00}

{include/xls.i}
/* pr²processador para ativar ou n’o a sa­da para RTF */
&GLOBAL-DEFINE RTF NO

/* pr²processador para setar o tamanho da pÿgina */
&SCOPED-DEFINE pagesize 42   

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

    field item-ini          as CHAR
    field item-fim          as CHAR
    field dt-ini            as DATE
    field dt-fim            as date.


DEFINE TEMP-TABLE tt-raw-digita NO-UNDO
    FIELD raw-digita	   AS RAW.


/* recebimento de par³metros */
DEFINE INPUT PARAMETER raw-param AS RAW NO-UNDO.
DEFINE INPUT PARAMETER TABLE FOR tt-raw-digita.

CREATE tt-param.
RAW-TRANSFER raw-param TO tt-param.

/* include padr’o para variÿveis de relat½rio  */
{include/i-rpvar.i}

/* defini»’o de variÿveis  */
DEFINE VARIABLE h-acomp   AS HANDLE     NO-UNDO.
DEFINE VARIABLE v-num-reg-lidos AS INTEGER NO-UNDO.

/* include padr’o para output de relat½rios */
{include/i-rpout.i &STREAM="stream str-rp"}

/* include com a defini»’o da frame de cabe»alho e rodap² */
{include/i-rpcab.i &STREAM="str-rp"}


/* bloco principal do programa */
ASSIGN  
    c-programa 	    = "ESCP9986"
	c-versao	    = "2.00"
    c-revisao	    = ".00.000"
	c-empresa       = "Casp S/A Industria e Comercio"
	c-sistema	    = "EMS"
	c-titulo-relat  = "Itens e Ordens por periodo."
    tt-param.arquivo = Session:TEMP-DIR + c-programa + "_" + STRING(TIME) + ".xls".


/* para n’o visualizar cabe»alho/rodap² em sa­da RTF */
IF tt-param.l-habilitaRTF <> YES THEN DO:
    VIEW STREAM str-rp FRAME f-cabec.
    VIEW STREAM str-rp FRAME f-rodape.
END.

/* executando de forma persistente o utilitÿrio de acompanhamento */
run utp/ut-acomp.p persistent set h-acomp.
run pi-inicializar in h-acomp(input "Acompanhamento Relat¢rio").
assign v-num-reg-lidos = 0.

RUN gera-relatorio.

/* corpo do relat½rio */
PROCEDURE gera-relatorio:
    DEFINE VARIABLE acum AS INTEGER     NO-UNDO.
    ASSIGN
        xlsArquivoNum  = 1
        PlanilhaNum    = 1
        lin            = 1.

    createSheetWithProperties(xlsArquivoNum,PlanilhaNum,"ItensMovimentados","LANDSCAPE=TRUE|FITTOPAGE=1").
    
    createMerge(xlsArquivoNum,PlanilhaNum, "A1:L1").
    createCell(xlsArquivoNum,PlanilhaNum,lin,1,c-titulo-relat,"TEXT=TRUE|BOLD=TRUE").
    lin = lin + 1.
    createMerge(xlsArquivoNum,PlanilhaNum, "A2:L2").
    createCell(xlsArquivoNum,PlanilhaNum,lin,1,"Do item: " + tt-param.item-ini + " ao " + tt-param.item-fim,"TEXT=TRUE|BOLD=TRUE").
    lin = lin + 1.
    createMerge(xlsArquivoNum,PlanilhaNum, "A3:L3").
    createCell(xlsArquivoNum,PlanilhaNum,lin,1,"De:  " + String(tt-param.dt-ini, "99/99/9999") + " … " + String(tt-param.dt-fim, "99/99/9999"),"TEXT=TRUE|BOLD=TRUE").
    lin = lin + 1.
    
    createCell(xlsArquivoNum,PlanilhaNum,lin,1,"Item" ,"TEXT=TRUE|BOLD=TRUE|BGCOLOR=GRAY").
    createCell(xlsArquivoNum,PlanilhaNum,lin,2,"Descri‡Æo","TEXT=TRUE|BOLD=TRUE|BGCOLOR=GRAY").
    createCell(xlsArquivoNum,PlanilhaNum,lin,3,"Un","TEXT=TRUE|BOLD=TRUE|BGCOLOR=GRAY").
    createCell(xlsArquivoNum,PlanilhaNum,lin,4,"Descri‡Æo UN","TEXT=TRUE|BOLD=TRUE|BGCOLOR=GRAY").
    createCell(xlsArquivoNum,PlanilhaNum,lin,5,"GE C¢digo", "TEXT=TRUE|BOLD=TRUE|BGCOLOR=GRAY").
    createCell(xlsArquivoNum,PlanilhaNum,lin,6,"GE Descri‡Æo" ,"TEXT=TRUE|BOLD=TRUE|BGCOLOR=GRAY").
    createCell(xlsArquivoNum,PlanilhaNum,lin,7,"Fam. C¢d.","TEXT=TRUE|BOLD=TRUE|BGCOLOR=GRAY").
    createCell(xlsArquivoNum,PlanilhaNum,lin,8,"Fam. Descri‡Æo","TEXT=TRUE|BOLD=TRUE|BGCOLOR=GRAY").
    createCell(xlsArquivoNum,PlanilhaNum,lin,9, "Class. Fiscal" ,"TEXT=TRUE|BOLD=TRUE|BGCOLOR=GRAY").
    createCell(xlsArquivoNum,PlanilhaNum,lin,10,"Desc. Class. Fiscal","TEXT=TRUE|BOLD=TRUE|BGCOLOR=GRAY").
    createCell(xlsArquivoNum,PlanilhaNum,lin,11,"Opera‡äes" ,"TEXT=TRUE|BOLD=TRUE|BGCOLOR=GRAY").
    createCell(xlsArquivoNum,PlanilhaNum,lin,12,"Ult. Movto","TEXT=TRUE|BOLD=TRUE|BGCOLOR=GRAY").
    lin = lin + 1.
   
    
    FOR EACH movto-estoq WHERE movto-estoq.dt-trans >= tt-param.dt-ini AND 
                               movto-estoq.dt-trans <= tt-param.dt-fim AND
                               movto-estoq.it-codigo >= tt-param.item-ini AND
                               movto-estoq.it-codigo <= tt-param.item-fim
              NO-LOCK BREAK BY movto-estoq.it-codigo BY movto-estoq.dt-trans:

       

        RUN pi-acompanhar IN h-acomp(INPUT "Lendo movtos do item " + movto-estoq.it-codigo ).

        IF LAST-OF (movto-estoq.it-codigo) THEN DO:
            FIND FIRST ITEM         OF movto-estoq NO-LOCK NO-ERROR.
            FIND FIRST classif-fisc OF ITEM NO-LOCK NO-ERROR.
            FIND FIRST grup-estoque OF ITEM NO-LOCK NO-ERROR.
            FIND FIRST tab-unidade  OF ITEM NO-LOCK NO-ERROR.
            FIND FIRST familia      OF ITEM NO-LOCK NO-ERROR.
    
            ASSIGN acum = 0.
            FOR EACH operacao OF ITEM NO-LOCK:
                acum = acum + 1.
            END.

            createCell(xlsArquivoNum,PlanilhaNum,lin,1,item.it-codigo ,"TEXT=TRUE").
            createCell(xlsArquivoNum,PlanilhaNum,lin,2,item.desc-item,"TEXT=TRUE").
            createCell(xlsArquivoNum,PlanilhaNum,lin,3,ITEM.un,"TEXT=TRUE").
            createCell(xlsArquivoNum,PlanilhaNum,lin,4,IF AVAIL tab-unidade THEN tab-unidade.descricao ELSE ""   ,"TEXT=TRUE").
            createCell(xlsArquivoNum,PlanilhaNum,lin,5,String(item.ge-codigo), "TEXT=TRUE").
            createCell(xlsArquivoNum,PlanilhaNum,lin,6,IF AVAIL grup-estoque THEN grup-estoque.descricao ELSE "" ,"TEXT=TRUE").
            createCell(xlsArquivoNum,PlanilhaNum,lin,7,ITEM.fm-codigo ,"TEXT=TRUE").
            createCell(xlsArquivoNum,PlanilhaNum,lin,8,IF AVAIL familia THEN familia.descricao ELSE "" ,"TEXT=TRUE").
            createCell(xlsArquivoNum,PlanilhaNum,lin,9,item.class-fiscal ,"TEXT=TRUE").
            createCell(xlsArquivoNum,PlanilhaNum,lin,10,IF AVAIL classif-fisc THEN classif-fisc.descricao ELSE "" ,"TEXT=TRUE").
            createCell(xlsArquivoNum,PlanilhaNum,lin,11,String(acum) ,"TEXT=TRUE").
            createCell(xlsArquivoNum,PlanilhaNum,lin,12,String(movto-estoq.dt-trans, "99/99/9999")  ,"TEXT=TRUE").
            lin = lin + 1.

        END.
    END.

    ASSIGN
        PlanilhaNum    = 2
        lin            = 1.

    createSheetWithProperties(xlsArquivoNum,PlanilhaNum,"Ordens","LANDSCAPE=TRUE|FITTOPAGE=1").
    
    createMerge(xlsArquivoNum,PlanilhaNum, "A1:h1").
    createCell(xlsArquivoNum,PlanilhaNum,lin,1,c-titulo-relat,"TEXT=TRUE|BOLD=TRUE").
    lin = lin + 1.
    createMerge(xlsArquivoNum,PlanilhaNum, "A2:h2").
    createCell(xlsArquivoNum,PlanilhaNum,lin,1,"Do item: " + tt-param.item-ini + " ao " + tt-param.item-fim,"TEXT=TRUE|BOLD=TRUE").
    lin = lin + 1.
    createMerge(xlsArquivoNum,PlanilhaNum, "A3:h3").
    createCell(xlsArquivoNum,PlanilhaNum,lin,1,"De:  " + String(tt-param.dt-ini, "99/99/9999") + " … " + String(tt-param.dt-fim, "99/99/9999"),"TEXT=TRUE|BOLD=TRUE").
    lin = lin + 1.
    
    createCell(xlsArquivoNum,PlanilhaNum,lin,1,"Nr. Ordem", "TEXT=TRUE|BOLD=TRUE|BGCOLOR=GRAY").
    createCell(xlsArquivoNum,PlanilhaNum,lin,2,"Dt. In¡cio" ,"TEXT=TRUE|BOLD=TRUE|BGCOLOR=GRAY").
    createCell(xlsArquivoNum,PlanilhaNum,lin,3,"Dt. T‚rmiino","TEXT=TRUE|BOLD=TRUE|BGCOLOR=GRAY").
    createCell(xlsArquivoNum,PlanilhaNum,lin,4,"Item" ,"TEXT=TRUE|BOLD=TRUE|BGCOLOR=GRAY").
    createCell(xlsArquivoNum,PlanilhaNum,lin,5,"Descri‡Æo","TEXT=TRUE|BOLD=TRUE|BGCOLOR=GRAY").
    createCell(xlsArquivoNum,PlanilhaNum,lin,6,"Linha","TEXT=TRUE|BOLD=TRUE|BGCOLOR=GRAY").
    createCell(xlsArquivoNum,PlanilhaNum,lin,7,"Descri‡Æo UN","TEXT=TRUE|BOLD=TRUE|BGCOLOR=GRAY").
    createCell(xlsArquivoNum,PlanilhaNum,lin,8,"Opera‡äes","TEXT=TRUE|BOLD=TRUE|BGCOLOR=GRAY").
    lin = lin + 1.
    
            
    FOR EACH ord-prod WHERE ord-prod.dt-inicio >= tt-param.dt-ini AND 
                            ord-prod.dt-inicio <= tt-param.dt-fim AND 
                            ord-prod.it-codigo >= tt-param.item-ini AND
                            ord-prod.it-codigo <= tt-param.item-fim NO-LOCK:
       
        RUN pi-acompanhar IN h-acomp(INPUT "Lendo ordens do item " + item.it-codigo ).
        
        FIND ITEM OF ord-prod NO-LOCK NO-ERROR.
        FIND lin-prod OF ITEM NO-LOCK NO-ERROR.
    
        ASSIGN acum = 0.
        FOR EACH oper-ord OF ITEM NO-LOCK:
            acum = acum + 1.
        END.

        createCell(xlsArquivoNum,PlanilhaNum,lin,1,String(ord-prod.nr-ord-produ), "TEXT=TRUE").
        createCell(xlsArquivoNum,PlanilhaNum,lin,2,String(ord-prod.dt-inicio, "99/99/9999"),"TEXT=TRUE").
        createCell(xlsArquivoNum,PlanilhaNum,lin,3,String(ord-prod.dt-termino, "99/99/9999"),"TEXT=TRUE").
        createCell(xlsArquivoNum,PlanilhaNum,lin,4,item.it-codigo ,"TEXT=TRUE").
        createCell(xlsArquivoNum,PlanilhaNum,lin,5,item.desc-item,"TEXT=TRUE").
        createCell(xlsArquivoNum,PlanilhaNum,lin,6,String(lin-prod.nr-linha),"TEXT=TRUE").
        createCell(xlsArquivoNum,PlanilhaNum,lin,7,lin-prod.descricao,"TEXT=TRUE").
        createCell(xlsArquivoNum,PlanilhaNum,lin,8,String(acum) ,"TEXT=TRUE").
        lin = lin + 1.
    END.              
    
    
    RUN pi-acompanhar IN h-acomp(INPUT "Gerando Arquivo " + tt-param.arquivo ).
    run outputxml(input  tt-param.arquivo,
                  input xlsArquivoNum,
                  output l-ok,
                  output mensagemErro).

      /*fechamento do output do relat½rio*/
    {include/i-rpclo.i &STREAM="stream str-rp"}
    
    IF l-ok THEN
        Dos Silent Start Value(tt-param.arquivo).
    ELSE
        message "Erro" 
            SKIP
            string(l-ok,"successfully/with errors") 
            skip 
            mensagemErro
       view-as alert-box information.

   RUN pi-finalizar IN h-acomp.
    
END.

RETURN "OK":U.

