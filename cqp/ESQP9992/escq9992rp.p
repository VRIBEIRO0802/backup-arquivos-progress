using classes.Excel.* from propath.
using classes.RunnerMessager.* from propath.

/* include de controle de versÆo */
{include/i-prgvrs.i eslg9992 1.00.00.000}

/* pr‚-processador para ativar ou nÆo a sa¡da para RTF */
&GLOBAL-DEFINE RTF YES

/* pr‚-processador para setar o tamanho da p gina */
&SCOPED-DEFINE pagesize 42   

/* defini‡Æo das temp-tables para recebimento de parƒmetros */
DEFINE TEMP-TABLE tt-param NO-UNDO
    FIELD destino          AS INTEGER
    FIELD arquivo          AS CHARACTER FORMAT "x(35)"
    FIELD usuario          AS CHARACTER FORMAT "x(12)"
    FIELD data-exec        AS DATE
    FIELD hora-exec        AS INTEGER
    field dt-ini           as date
    field dt-fim           as date
    FIELD classifica       AS INTEGER
    FIELD desc-classifica  AS CHARACTER FORMAT "x(40)"
    FIELD modelo-rtf       AS CHARACTER FORMAT "x(35)" /* arquivo modelo para RTF */
    FIELD l-habilitaRtf    AS LOG.

DEFINE TEMP-TABLE tt-raw-digita NO-UNDO
    FIELD raw-digita       AS RAW.

/* recebimento de parƒmetros */
DEFINE INPUT PARAMETER raw-param AS RAW NO-UNDO.
DEFINE INPUT PARAMETER TABLE FOR tt-raw-digita.

CREATE tt-param.

RAW-TRANSFER raw-param TO tt-param.

/* include padrÆo para vari veis de relat¢rio  */
{include/i-rpvar.i}

def temp-table tt-refugo 
    field it-codigo like ord-prod.it-codigo
    field desc-item like item.desc-item label "Descri‡Æo Item"
    field cod-motiv-refugo like rep-refugo-oper.cod-motiv-refugo
    field des-motiv-refugo like motiv-refugo.des-motiv-refugo
    field nr-ord-produ like rep-refugo-oper.nr-ord-produ
    field custo-item as decimal label "Custo Unit rio"
    field qtd-operac-refgda like rep-refugo-oper.qtd-operac-refgda
    field custo-total as decimal label "Custo Total"
    field dt-inicio as date label "Inicio da OP"
    field dt-termino as date label "Termino da OP"
    field dt-reporte as date label "Data do Refugo"
    field qt-ordem like ord-prod.qt-ordem
    field op-codigo like split-operac.op-codigo
    field cod-ctrab like split-operac.cod-ctrab
    field cod-area-produc like split-operac.cod-area-produc
    field tot-perda as decimal label "Total de perda"
    field porcentagem as decimal label "Porcentagem".

def buffer bf-refugo for tt-refugo.

def var aux as decimal no-undo.    

def var xl as Excel no-undo.
def var rm as RunnerMessager no-undo.

rm = new RunnerMessager("Inicializando").
rm:setTitle("Processando perdas por refugo...").

for each rep-refugo-oper no-lock where 
    rep-refugo-oper.dat-reporte >= tt-param.dt-ini and
    rep-refugo-oper.dat-reporte <= tt-param.dt-fim,
    
    first ord-prod of rep-refugo-oper no-lock:
    
    rm:setMessage(substitute("Lendo ordem: &1", rep-refugo-oper.nr-ord-produ)).

    find first rep-oper-ctrab where 
        rep-oper-ctrab.nr-ord-produ = rep-refugo-oper.nr-ord-produ and
        rep-oper-ctrab.num-seq-rep = rep-refugo-oper.num-seq-rep no-lock no-error.

    if avail rep-oper-ctrab then
        find first split-operac where 
            split-operac.nr-ord-produ = rep-oper-ctrab.nr-ord-produ and
            split-operac.num-split-operac = rep-oper-ctrab.num-split-operac no-lock no-error.

    /* Busca a descri‡Æo do item */
    find first item where item.it-codigo = ord-prod.it-codigo no-lock no-error.

    find first tt-refugo where
        tt-refugo.it-codigo = ord-prod.it-codigo and
        tt-refugo.cod-motiv-refugo = rep-refugo-oper.cod-motiv-refugo and
        tt-refugo.nr-ord-produ = rep-refugo-oper.nr-ord-produ and
        tt-refugo.op-codigo = (if avail split-operac then split-operac.op-codigo else 0) and
        tt-refugo.cod-ctrab = (if avail split-operac then split-operac.cod-ctrab else "") and
        tt-refugo.cod-area-produc = (if avail split-operac then split-operac.cod-area-produc else "") no-lock no-error.
        
    find first motiv-refugo where motiv-refugo.cod-motiv-refugo = rep-refugo-oper.cod-motiv-refugo no-lock no-error.

    if not avail tt-refugo then do:
        create tt-refugo.
        assign
            tt-refugo.it-codigo = ord-prod.it-codigo
            tt-refugo.desc-item = (if avail item then item.desc-item else "")
            tt-refugo.cod-motiv-refugo = rep-refugo-oper.cod-motiv-refugo
            tt-refugo.des-motiv-refugo = (if avail motiv-refugo then motiv-refugo.des-motiv-refugo else "")
            tt-refugo.nr-ord-produ = rep-refugo-oper.nr-ord-produ
            tt-refugo.op-codigo = (if avail split-operac then split-operac.op-codigo else 0)
            tt-refugo.cod-ctrab = upper(if avail split-operac then split-operac.cod-ctrab else "")
            tt-refugo.cod-area-produc = upper(if avail split-operac then split-operac.cod-area-produc else "")
            tt-refugo.dt-inicio = ord-prod.dt-inicio
            tt-refugo.dt-termino = ord-prod.dt-termino
            tt-refugo.dt-reporte = rep-refugo-oper.dat-reporte
            tt-refugo.qt-ordem = ord-prod.qt-ordem.

        for each pr-it-per no-lock where
            pr-it-per.it-codigo = ord-prod.it-codigo and
            pr-it-per.cod-estabel = ord-prod.cod-estabel
            by pr-it-per.periodo desc:
            tt-refugo.custo-item = pr-it-per.val-unit-mat-m[1] + pr-it-per.val-unit-mob-m[1] + pr-it-per.val-unit-ggf-m[1].
            leave.
        end.
    end.
    assign
        tt-refugo.qtd-operac-refgda = tt-refugo.qtd-operac-refgda + rep-refugo-oper.qtd-operac-refgda
        tt-refugo.custo-total = tt-refugo.custo-item * tt-refugo.qtd-operac-refgda.
end.

for each bf-refugo no-lock break by bf-refugo.nr-ord-produ:
    rm:setMessage(substitute("Processando ordem: &1", bf-refugo.nr-ord-produ)).
    if first-of(bf-refugo.nr-ord-produ) then do:
        aux = 0.
        for each motiv-refugo where motiv-refugo.log-ativo and log-material no-lock by motiv-refugo.cod-motiv-refugo:
            for each tt-refugo no-lock where
                tt-refugo.nr-ord-produ = bf-refugo.nr-ord-produ and
                tt-refugo.cod-motiv-refugo = motiv-refugo.cod-motiv-refugo:
                aux = aux + tt-refugo.qtd-operac-refgda.
            end.
        end.
        assign
            bf-refugo.tot-perda = aux
            bf-refugo.porcentagem = (aux / bf-refugo.qt-ordem) * 100.
    end.
end.

rm:setMessage("Gerando arquivo Excel...").

xl = new ExcelReportGenerator():parseBuffer(
    buffer tt-refugo:handle,
    session:temp-dir + "relatorio_perdas_refugo.xlsx"
    ).

xl:turnVisible().
delete object xl.
delete object rm.

RETURN "OK":U.