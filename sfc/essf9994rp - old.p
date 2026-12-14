/* include de controle de versÆo */
USING Classes.ExcelHandler.*.

{include/i-prgvrs.i XXXXXXX 1.00.00.000}

/* pr‚processador para ativar ou nÆo a sa¡da para RTF */
&GLOBAL-DEFINE RTF YES

/* pr‚processador para setar o tamanho da p gina */
&SCOPED-DEFINE pagesize 42   

/* defini‡Æo das temp-tables para recebimento de parƒmetros */
DEFINE TEMP-TABLE tt-param no-undo
    field destino          as integer
    field arquivo          as char format "x(35)"
    field usuario          as char format "x(12)"
    field data-exec        as date
    field hora-exec        as integer
    field classifica       as integer
    field desc-classifica  as char format "x(40)"
    field modelo-rtf       as char format "x(35)"
    field l-habilitaRtf    as LOG
    FIELD dt-ini           AS DATE
    FIELD dt-fim           AS DATE
    FIELD ordem-ini        LIKE movto-ggf.nr-ord-produ 
    FIELD ordem-fim        LIKE movto-ggf.nr-ord-produ 
    .
DEFINE TEMP-TABLE tt-repo-excel
    FIELD Status-Registro AS CHARACTER LABEL "Status Registro" INITIAL "OK"
    FIELD Item AS CHARACTER LABEL "Item"
    FIELD Ordem AS INTEGER LABEL "Ordem"
    FIELD Reporte AS CHARACTER LABEL "Reporte"
    FIELD Data AS DATE LABEL "Data"
    FIELD Centro-Custo AS CHARACTER LABEL "Centro Custo"
    FIELD Horas AS DECIMAL LABEL "Horas"
    FIELD Operacao AS INTEGER LABEL "Operacao"
    FIELD Qt-reporte AS DECIMAL LABEL "Qt reporte"
    FIELD Qt-Boas AS DECIMAL LABEL "Qt. Boas"
    FIELD Qt-Ref AS DECIMAL LABEL "Qt. Ref"
    FIELD Tipo AS CHARACTER LABEL "Tipo"
    FIELD Nr-Reporte AS INTEGER LABEL "Nr. Reporte" 
    FIELD Grupo-Maquina AS CHARACTER LABEL "Grupo Maquina" 

    FIELD Descricao-pad AS CHARACTER LABEL "Descricao" 
    FIELD Tempo-pad AS DECIMAL LABEL "Tempo" 
    FIELD Un-Medida-pad AS CHARACTER LABEL "Un. Medida" 
    FIELD Horas-Setup-pad AS DECIMAL LABEL "Horas Setup" 
    FIELD Horas-pad AS DECIMAL LABEL "Horas" 
    FIELD Un-Ciclo-pad AS INT64 LABEL "Un. Ciclo" 
    FIELD Horas-Pecas AS DECIMAL LABEL "Horas Pecas"

    FIELD Descricao-ord AS CHARACTER LABEL "Descricao"            
    FIELD Tempo-Total-Maq-ord AS DECIMAL LABEL "Tempo Total Maq."           
    FIELD Un-Medida-ord AS CHARACTER LABEL "Un. Medida"              
    FIELD Horas-Setup-ord AS DECIMAL LABEL "Horas Setup"                
    FIELD Horas-ord AS DECIMAL LABEL "Horas"                
    FIELD Horas-PC-ord AS DECIMAL LABEL "Horas PC"
                                                        
    FIELD Tempo-SETUP-Padrao AS DECIMAL LABEL "Tempo SETUP Padrao"
    FIELD Tempo-SETUP-Ordem AS DECIMAL LABEL "Tempo SETUP Ordem"
    FIELD Tempo-OP-Padrao AS DECIMAL LABEL "Tempo OP Padrao"
    FIELD Tempo-OP-Ordem AS DECIMAL LABEL "Tempo OP Ordem"
    FIELD Tempo-SETUP-Reporte AS DECIMAL LABEL "Tempo SETUP Reporte"
    FIELD Tempo-do-Reporte AS DECIMAL LABEL "Tempo do Reporte"
    FIELD Variacao-SETUP AS DECIMAL LABEL "Variacao SETUP"
    FIELD Variacao AS DECIMAL LABEL "Variacao".

DEFINE TEMP-TABLE tt-raw-digita NO-UNDO
    FIELD raw-digita	   AS RAW.

/* recebimento de parƒmetros */
DEFINE INPUT PARAMETER raw-param AS RAW NO-UNDO.
DEFINE INPUT PARAMETER TABLE FOR tt-raw-digita.

CREATE tt-param.
RAW-TRANSFER raw-param TO tt-param.

/* include padrÆo para vari veis de relat¢rio  */
{include/i-rpvar.i}

DEFINE VARIABLE horas-ggf AS DEC NO-UNDO.
DEFINE VARIABLE horas-mod AS DEC NO-UNDO.
DEFINE VARIABLE tempo-op-pad AS DEC NO-UNDO.
DEFINE VARIABLE tempo-op-ord AS DEC NO-UNDO.
DEFINE VARIABLE tempo-set-pad AS DEC NO-UNDO.
DEFINE VARIABLE tempo-set-ord AS DEC NO-UNDO.
DEFINE VARIABLE aux-ini AS DATETIME NO-UNDO.
DEFINE VARIABLE aux-fim AS DATETIME NO-UNDO.
DEFINE VARIABLE aux-interval AS INT64 NO-UNDO.
DEFINE VARIABLE horas-rep AS DECIMAL NO-UNDO.
DEFINE VARIABLE setup-horas-rep AS DECIMAL NO-UNDO.
DEFINE VARIABLE aux-quant AS DECIMAL NO-UNDO.
DEFINE VARIABLE qt-boas AS DECIMAL NO-UNDO.
DEFINE VARIABLE qt-refugo AS DECIMAL NO-UNDO.

DEF VAR h-acomp AS HANDLE NO-UNDO.
RUN utp/ut-acomp.p PERSISTENT SET h-acomp.
RUN pi-inicializar IN h-acomp (INPUT "Processando").
RUN pi-seta-titulo IN h-acomp (INPUT "Gerando Tempos de Reporte").

FOR 
    EACH rep-oper NO-LOCK
        WHERE (
            rep-oper.nr-ord-produ  >= tt-param.ordem-ini    AND
            rep-oper.nr-ord-produ  <= tt-param.ordem-fim    AND
            rep-oper.op-seq        = rep-oper.op-seq        AND
            rep-oper.dt-trans      >= tt-param.dt-ini       AND 
            rep-oper.dt-trans      <= tt-param.dt-fim
        )  USE-INDEX nr-ord-prod,

    FIRST ord-prod NO-LOCK
        WHERE (ord-prod.nr-ord-produ = rep-oper.nr-ord-produ)
        USE-INDEX codigo,

    EACH rep-prod NO-LOCK
        WHERE (rep-prod.nr-reporte = rep-oper.nr-reporte)
        USE-INDEX codigo
    :
    
    RUN pi-acompanhar  IN h-acomp (INPUT STRING(rep-prod.data) + " - " + rep-prod.it-codigo).
    
    ASSIGN
        qt-boas   =  rep-prod.qt-reporte - rep-prod.qt-refugo - rep-prod.qt-estorno                 
        qt-refugo = rep-prod.qt-refugo.

    CREATE tt-repo-excel.
    ASSIGN 
        tt-repo-excel.Item = rep-prod.it-codigo
        tt-repo-excel.Ordem = ord-prod.nr-ord-produ
        tt-repo-excel.Reporte = {ininc/i12in172.i 4 rep-prod.rep-prod}
        tt-repo-excel.Data = rep-prod.data
        tt-repo-excel.Horas = 0
        tt-repo-excel.Operacao = rep-oper.op-codigo 
        tt-repo-excel.Qt-reporte = qt-boas +  qt-refugo
        tt-repo-excel.Qt-Boas = qt-boas  
        tt-repo-excel.Qt-Ref = qt-refugo
        tt-repo-excel.Tipo = {ininc/i01in221.i 04 rep-oper.tipo-trans}
        tt-repo-excel.Nr-Reporte = rep-prod.nr-reporte.

        
    FOR EACH movto-ggf NO-LOCK
        WHERE (
            movto-ggf.nr-ord-produ = rep-oper.nr-ord-produ AND
            movto-ggf.dt-trans     = rep-oper.dt-trans     AND
            movto-ggf.cc-codigo    = movto-ggf.cc-codigo   
        ) USE-INDEX ordem:

        IF rep-prod.nr-reporte <> movto-ggf.nr-reporte THEN NEXT.

        FIND FIRST ccusto-estab
            WHERE (ccusto-estab.cc-codigo = movto-ggf.cc-codigo)
            NO-LOCK NO-ERROR.
        
        ASSIGN 
            tt-repo-excel.Centro-Custo = movto-ggf.cc-codigo
            tt-repo-excel.Horas = movto-ggf.horas.
    END.
    
    FOR FIRST operacao NO-LOCK
        WHERE (
            operacao.it-codigo = rep-oper.it-codigo   AND
            operacao.op-codigo = rep-oper.op-codigo   AND
            operacao.data-inicio  <= rep-prod.data    AND
            operacao.data-termino >= rep-prod.data
        ):
                            
        FIND FIRST grup-maquina OF operacao NO-LOCK NO-ERROR. 

        FIND FIRST gm-estab OF grup-maquina 
            WHERE (gm-estab.cod-estabel = rep-prod.cod-estabel)
            NO-LOCK NO-ERROR.

        FIND FIRST ccusto-estab 
            WHERE (ccusto-estab.cc-codigo =  gm-estab.cc-codigo)
            NO-LOCK NO-ERROR.                    


        IF AVAILABLE ccusto-estab THEN DO:
            ASSIGN
                horas-ggf = IF ccusto-estab.tempo-ggf = 1
                    THEN (operacao.tempo-homem / operacao.numero-homem )
                    ELSE operacao.tempo-maquin    

                horas-ggf = horas-ggf /  EXP(60, operacao.un-med-tempo - 1)
                tempo-set-pad = operacao.tempo-prepar / EXP(60, operacao.un-med-tempo - 1)

                tt-repo-excel.Grupo-Maquina = operacao.gm-codigo
                tt-repo-excel.Descricao-pad = operacao.descricao    
                
                tt-repo-excel.Tempo-pad = IF ccusto-estab.tempo-ggf = 1
                    THEN (operacao.tempo-homem / operacao.numero-homem )
                    ELSE operacao.tempo-maquin

                tt-repo-excel.Un-Medida-pad = {ininc/i02in261.i 4 operacao.un-med-tempo}
                tt-repo-excel.Horas-Setup-pad = tempo-set-pad
                tt-repo-excel.Horas-pad = horas-ggf
                tt-repo-excel.Un-Ciclo-pad = operacao.nr-unidades
                horas-ggf = horas-ggf / operacao.nr-unidades
                tt-repo-excel.Horas-Pecas = horas-ggf
                tempo-op-pad =  horas-ggf.
        END.
    END.

    IF NOT AVAILABLE ccusto-estab THEN DO:
        ASSIGN
            tt-repo-excel.Status-Registro = "ERRO: CENTRO DE CUSTO NÇO CADASTRADO".
    END.
    FOR FIRST oper-ord OF rep-oper NO-LOCK:
        IF AVAILABLE ccusto-estab THEN DO:
            ASSIGN
                horas-ggf = IF ccusto-estab.tempo-ggf = 1
                    THEN (oper-ord.tempo-homem / oper-ord.numero-homem )
                    ELSE oper-ord.tempo-maquin    
                horas-ggf = horas-ggf /  EXP(60, oper-ord.un-med-tempo - 1)
                tempo-set-ord = oper-ord.tempo-prepar / EXP(60, oper-ord.un-med-tempo - 1)

                tt-repo-excel.Descricao-ord = oper-ord.descricao    
                tt-repo-excel.Tempo-Total-Maq-ord = IF ccusto-estab.tempo-ggf = 1
                    THEN (oper-ord.tempo-homem / oper-ord.numero-homem )
                    ELSE oper-ord.tempo-maquin

                tt-repo-excel.Un-Medida-ord = {ininc/i02in261.i 4 oper-ord.un-med-tempo}
                tt-repo-excel.Horas-Setup-ord = tempo-set-ord
                tt-repo-excel.Horas-ord = horas-ggf
                horas-ggf = horas-ggf / oper-ord.nr-unidades
                tt-repo-excel.Horas-PC-ord = horas-ggf
                tempo-op-ord =  horas-ggf.
        END.
    END.
    
    ASSIGN 
        aux-quant = 0
        horas-rep = 0
        setup-horas-rep = 0.

    FOR EACH rep-oper-ctrab NO-LOCK
        WHERE (
            rep-oper-ctrab.nr-reporte = rep-prod.nr-reporte 
        ),
        EACH split-operac NO-LOCK 
        WHERE (
            split-operac.nr-ord-produ     = rep-oper-ctrab.nr-ord-produ     AND
            split-operac.num-operac-sfc   = rep-oper-ctrab.num-operac-sfc   AND
            split-operac.num-split-operac = rep-oper-ctrab.num-split-operac AND
            split-operac.ind-estado-split = 5
        ):
        ASSIGN
            horas-rep  = horas-rep  +  split-operac.tempo-real-operac
            setup-horas-rep = setup-horas-rep + split-operac.tempo-real-prepar
            aux-quant = aux-quant + split-operac.qtd-operac-reptda.
    END.
        
    IF AVAILABLE ccusto-estab THEN DO:
        ASSIGN
            tt-repo-excel.Tempo-SETUP-Padrao = tempo-set-pad
            tt-repo-excel.Tempo-SETUP-Ordem = tempo-set-ord
            tt-repo-excel.Tempo-OP-Padrao = tempo-op-pad * (qt-boas +  qt-refugo)
            tt-repo-excel.Tempo-OP-Ordem = tempo-op-ord * (qt-boas +  qt-refugo)
            tt-repo-excel.Tempo-SETUP-Reporte = setup-horas-rep 
            tt-repo-excel.Tempo-do-Reporte = horas-rep 
            tt-repo-excel.Variacao-SETUP = IF setup-horas-rep > 0
                THEN setup-horas-rep / tempo-set-ord - 1
                ELSE ?
            tt-repo-excel.Variacao = horas-rep /  (tempo-op-ord * (qt-boas +  qt-refugo)) - 1.
    END.
END.
                                  
{include/excel-report-generator.i}
DEFINE VARIABLE xl AS Excel.
DEFINE VARIABLE aba AS COM-HANDLE.
DEFINE VARIABLE xlApp AS COM-HANDLE.
RUN pi-acompanhar IN h-acomp("gerando relat¢rio excel").

RUN gerar-relatorio-excel-temp-dir (
    INPUT TEMP-TABLE tt-repo-excel:DEFAULT-BUFFER-HANDLE,
    INPUT "relatorio-tempos-producao.xlsx",
    INPUT NO,
    INPUT NO,
    OUTPUT xl
).

RUN pi-acompanhar IN h-acomp("formatando c‚lulas").

ASSIGN
    aba = xl:GetCurrentSheet()
    xlApp = xl:GetApp()
    
    aba:Columns(01):NumberFormat = "@"
    aba:Columns(02):NumberFormat = "@"
    aba:Columns(03):NumberFormat = "0"
    aba:Columns(04):NumberFormat = "@"
    aba:Columns(05):NumberFormat = "dd/mm/aaaa"
    aba:Columns(06):NumberFormat = "@"
    aba:Columns(07):NumberFormat = "#.##0,000000"
    aba:Columns(08):NumberFormat = "@"
    aba:Columns(09):NumberFormat = "#.##0,0000"
    aba:Columns(10):NumberFormat = "#.##0,0000"
    aba:Columns(11):NumberFormat = "#.##0,0000"
    aba:Columns(12):NumberFormat = "@"
    aba:Columns(13):NumberFormat = "0"
    aba:Columns(14):NumberFormat = "@"
                 
    aba:Columns(15):NumberFormat = "@"
    aba:Columns(16):NumberFormat = "#.##0,000000"
    aba:Columns(17):NumberFormat = "#.##0,000000"
    aba:Columns(18):NumberFormat = "#.##0,000000"
    aba:Columns(19):NumberFormat = "#.##0,000000"
    aba:Columns(20):NumberFormat = "0"
    aba:Columns(21):NumberFormat = "#.##0,000000"

    aba:Columns(22):NumberFormat = "@"
    aba:Columns(23):NumberFormat = "#.##0,000000"
    aba:Columns(24):NumberFormat = "@"
    aba:Columns(25):NumberFormat = "#.##0,000000"
    aba:Columns(26):NumberFormat = "#.##0,000000"
    aba:Columns(27):NumberFormat = "#.##0,000000"
    
    aba:Columns(28):NumberFormat = "#.##0,000000"
    aba:Columns(29):NumberFormat = "#.##0,000000"
    aba:Columns(30):NumberFormat = "#.##0,000000"
    aba:Columns(31):NumberFormat = "#.##0,000000"
    aba:Columns(32):NumberFormat = "#.##0,000000"
    aba:Columns(33):NumberFormat = "#.##0,000000"
    aba:Columns(34):NumberFormat = "#.##0,00%"
    aba:Columns(35):NumberFormat = "#.##0,00%".

aba:Rows(1):EntireRow:Insert.

ASSIGN
    aba:Cells(1, 1):Value = "Dados do reporte" 
    aba:Cells(1, 15):Value = "Opera‡Æo PadrÆo do item  - EN0507" 
    aba:Cells(1, 22):Value = "Opera‡Æo Na Ordem - CP0301" 
    aba:Cells(1, 28):Value = "Comparativo (Horas)"
    
    aba:Cells(1, 1):Font:Bold = TRUE
    aba:Cells(1, 15):Font:Bold = TRUE
    aba:Cells(1, 22):Font:Bold = TRUE
    aba:Cells(1, 28):Font:Bold = TRUE
    
    aba:Cells(1, 1):Interior:Color = 15332082
    aba:Cells(1, 15):Interior:Color = 16765341
    aba:Cells(1, 22):Interior:Color = 13434839
    aba:Cells(1, 28):Interior:Color = 10679295.

aba:Columns(28):EntireColumn:Insert.
aba:Columns(22):EntireColumn:Insert.
aba:Columns(15):EntireColumn:Insert.

ASSIGN
    aba:Range("A1:N1"):MergeCells = YES
    aba:Range("P1:V1"):MergeCells = YES
    aba:Range("X1:AC1"):MergeCells = YES
    aba:Range("AE1:AL1"):MergeCells = YES
    
    xlApp:ActiveWindow:SplitRow = 2 
    xlApp:ActiveWindow:SplitColumn = 0
    xlApp:ActiveWindow:FreezePanes = TRUE.

ASSIGN aba:Name = "Tempos".

aba:Columns:EntireColumn:AutoFit.
aba:Rows:EntireRow:AutoFit.
aba:Parent:Save.

ASSIGN
    aba:ROWS:EntireRow:VerticalAlignment = -4108
    xlApp:Visible = TRUE.

RELEASE OBJECT aba NO-ERROR.
RELEASE OBJECT xlApp NO-ERROR.
DELETE OBJECT xl NO-ERROR.

IF VALID-HANDLE(h-acomp) THEN RUN pi-finalizar IN h-acomp.

RETURN "OK":U.