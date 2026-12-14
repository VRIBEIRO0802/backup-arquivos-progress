/*******************************************************************************
 * Empresa   : 
 * Cliente   : CASP
 * Programa  : esft4006rp.p
 * Versao    : 1.00.000
 * Author    : Cleber Ferreira
 ******************************************************************************/

define temp-table tt-param no-undo
    field destino          as integer
    field arquivo          as char format "x(35)"
    field usuario          as char format "x(12)"
    field data-exec        as date
    field hora-exec        as integer
    field classifica       as integer
    field desc-classifica  as char format "x(40)"
    FIELD nr-pedcli-ini    LIKE ped-venda.nr-pedcli
    FIELD nr-pedcli-fim    LIKE ped-venda.nr-pedcli
    FIELD nome-abrev-ini   LIKE ped-venda.nome-abrev
    FIELD nome-abrev-fim   LIKE ped-venda.nome-abrev
    FIELD nr-ord-prod-ini  LIKE ord-prod.nr-ord-prod
    FIELD nr-ord-prod-fim  LIKE ord-prod.nr-ord-prod
    FIELD cdd-embarq-ini   LIKE embarque.cdd-embarq
    FIELD cdd-embarq-fim   LIKE embarque.cdd-embarq
    FIELD i-relatorio      AS INT
    FIELD so-volumes       AS LOG
    FIELD idioma           AS CHAR.

def temp-table tt-raw-digita
   field raw-digita      as raw.

{utp/ut-glob.i}

def input parameter table for tt-param.
def input parameter table for tt-raw-digita.

DEFINE VARIABLE h-acomp             AS HANDLE                       NO-UNDO.
DEFINE VARIABLE l-gera-excel        AS LOGICAL                      NO-UNDO INITIAL NO.
DEFINE VARIABLE de-outros-impostos  LIKE it-doc-fisc.vl-tot-item    NO-UNDO.
DEFINE VARIABLE c-cod-estab-ser-ent AS CHARACTER                    NO-UNDO.
DEFINE VARIABLE c-tipo-canal-venda  AS CHARACTER                    NO-UNDO.
DEFINE VARIABLE c-csv               AS CHARACTER                    NO-UNDO.
DEFINE VARIABLE c-cabecalho         AS CHARACTER                    NO-UNDO.
DEFINE VARIABLE c-arquivo           AS CHARACTER                    NO-UNDO.
DEFINE VARIABLE c-mes-inicial       AS CHARACTER                    NO-UNDO.
DEFINE VARIABLE i-cont              AS INTEGER INITIAL 12           NO-UNDO.
DEFINE VARIABLE i-mes               AS INTEGER                      NO-UNDO.
DEFINE VARIABLE i-ano               AS INTEGER                      NO-UNDO.
DEFINE VARIABLE i-mes-ant           AS INTEGER                      NO-UNDO.
DEFINE VARIABLE i-ano-ant           AS INTEGER                      NO-UNDO.
DEFINE VARIABLE c-mes               AS CHAR INITIAL 'Jan,Fev,Mar,Abr,Mai,Jun,Jul,Ago,Set,Out,Nov,Dez'.
DEFINE VARIABLE dt-usada            AS DATE                         NO-UNDO.
DEFINE VARIABLE l-segue             AS LOG                          NO-UNDO.
DEFINE VARIABLE c-impressao-DT_TRANS_IPL AS CHARACTER               NO-UNDO.
DEFINE VARIABLE c-impressao-DT_TRANS_SOB AS CHARACTER               NO-UNDO.

DEFINE VARIABLE barcode     AS HANDLE       NO-UNDO.
DEFINE VARIABLE codebar     AS CHARACTER    NO-UNDO.

DEFINE VARIABLE c-observacao        AS CHARACTER                    NO-UNDO.

DEFINE VARIABLE d-peso-liq          AS DEC                          NO-UNDO.
DEFINE VARIABLE d-peso-bru          AS DEC                          NO-UNDO.
DEFINE VARIABLE d-total-peso-bru    AS DEC                          NO-UNDO.
DEFINE VARIABLE i-sit-min           AS INTEGER                      NO-UNDO.
DEFINE VARIABLE i-sit-max           AS INTEGER                      NO-UNDO.

DEFINE VARIABLE i-plan              AS INT                          NO-UNDO.

DEFINE VARIABLE dt-docto-ini        AS DATE                         NO-UNDO.
DEFINE VARIABLE dt-docto-fim        AS DATE                         NO-UNDO.
DEFINE VARIABLE dt-mes-ini          AS DATE                         NO-UNDO.
DEFINE VARIABLE dt-mes-fim          AS DATE                         NO-UNDO.

DEFINE VARIABLE v-qt-pendente   AS DECIMAL   NO-UNDO.
DEFINE VARIABLE v-qt-imprimir   AS DECIMAL   NO-UNDO.
DEFINE VARIABLE v-saldo-loc     AS DECIMAL   NO-UNDO.
DEFINE VARIABLE v-print-loc     AS CHARACTER NO-UNDO.
DEFINE VARIABLE v-print-qt      AS DECIMAL   NO-UNDO.
DEFINE VARIABLE v-print-disp    AS DECIMAL   NO-UNDO.
DEFINE VARIABLE v-print-obs     AS CHARACTER NO-UNDO.
DEFINE VARIABLE v-seq           AS INTEGER   NO-UNDO.
DEFINE VARIABLE v-last-seq      AS INTEGER   NO-UNDO.
DEFINE VARIABLE l-agrupou       AS LOG       NO-UNDO.
DEFINE VARIABLE i-passagem      AS INTEGER   NO-UNDO.

DEFINE TEMP-TABLE tt-dist NO-UNDO
    FIELD i-seq             AS INTEGER
    FIELD c-local           AS CHARACTER
    FIELD qt-disponivel     AS DECIMAL
    FIELD c-observacao-dist AS CHARACTER.

DEFINE VARIABLE chexcelappl     AS office.iface.excel.ExcelWrapper NO-UNDO.
DEFINE VARIABLE chWorkbook      AS office.iface.excel.Workbook     NO-UNDO.
DEFINE VARIABLE chWorksheet     AS office.iface.excel.WorkSheet    NO-UNDO.
DEFINE VARIABLE cell            AS office.iface.excel.WorkSheet    NO-UNDO.

DEF VAR i-AM AS INT NO-UNDO.
DEF VAR i-CX AS INT NO-UNDO.
DEF VAR i-CM AS INT NO-UNDO.
DEF VAR i-CP AS INT NO-UNDO.
DEF VAR i-EN AS INT NO-UNDO.
DEF VAR i-GR AS INT NO-UNDO.
DEF VAR i-PA AS INT NO-UNDO.
DEF VAR i-BO AS INT NO-UNDO.
DEF VAR i-OU AS INT NO-UNDO.

DEF VAR T-AM AS INT NO-UNDO.
DEF VAR T-CX AS INT NO-UNDO.
DEF VAR T-CM AS INT NO-UNDO.
DEF VAR T-CP AS INT NO-UNDO.
DEF VAR T-EN AS INT NO-UNDO.
DEF VAR T-GR AS INT NO-UNDO.
DEF VAR T-PA AS INT NO-UNDO.
DEF VAR T-BO AS INT NO-UNDO.
DEF VAR T-OU AS INT NO-UNDO.

DEFINE VARIABLE T-cubagem  AS DECIMAL     NO-UNDO.
DEFINE VARIABLE T-peso-bru AS DECIMAL     NO-UNDO.
DEFINE VARIABLE T-peso-liq AS DECIMAL     NO-UNDO.

DEFINE VARIABLE aux-saldo AS DECIMAL     NO-UNDO.

DEF VAR d-cubagem  AS DEC NO-UNDO.
DEFINE VARIABLE l-achei AS LOGICAL     NO-UNDO.

DEFINE VARIABLE c-coluna AS CHARACTER EXTENT 20 NO-UNDO.
ASSIGN c-coluna[1]  = "A"
       c-coluna[2]  = "G"
       c-coluna[3]  = "M"
       c-coluna[4]  = "S"  
       c-coluna[5]  = "Y"
       c-coluna[6]  = "AE"
       c-coluna[11] = "D"
       c-coluna[12] = "J"
       c-coluna[13] = "P"
       c-coluna[14] = "V"  
       c-coluna[15] = "AB"
       c-coluna[16] = "AH".

DEF VAR i-linha        AS INT.
DEF VAR i-col          AS INT.
DEF VAR i-milhar       AS INT.
                       
DEF VAR i-cont-vol     AS INT.
DEF VAR i              AS INT.
DEF VAR i-linha-ini    AS INT.
DEF VAR i-linha-add    AS INT.
DEF VAR i-nr-embalagem AS INT.
DEF VAR i-altura       AS INT.
DEF VAR i-situacao     AS INT.

&SCOPED-DEFINE IMPRIME-LINHA ~
    cell:range("U" + string(i-linha) + ":" + "AI" + string(i-linha)):numberFormat = "@". ~
    ASSIGN chexcelappl:Range("A"  + string(i-linha)):VALUE  = tt-item-falta.it-codigo ~
           chexcelappl:Range("F"  + string(i-linha)):VALUE  = tt-item-falta.desc-item ~
           chexcelappl:Range("U"  + string(i-linha)):VALUE  = TRIM(STRING(MAX(0, v-print-qt),"->>>,>>>,>>>,>>9.99")) ~
           chexcelappl:Range("X"  + string(i-linha)):VALUE  = tt-item-falta.un ~
           chexcelappl:Range("AF" + string(i-linha)):VALUE  = TRIM(STRING(MAX(0, tt-item-falta.peso),"->>>,>>>,>>>,>>9.99")) ~
           chexcelappl:Range("AI" + string(i-linha)):VALUE  = TRIM(STRING(MAX(0, tt-item-falta.perc-falta),"->>>,>>>,>>>,>>9.99")) ~
           chexcelappl:Range("AK" + string(i-linha)):VALUE  = IF MAX(0, tt-item-falta.saldo-estoq) >= MAX(0, tt-item-falta.quant-saldo) THEN "Sim" ELSE "Nao" ~
           chexcelappl:Range("AL" + string(i-linha)):VALUE  = TRIM(STRING(MAX(0, tt-item-falta.saldo-estoq), "->>>,>>>,>>>,>>9.99")) ~
           chexcelappl:Range("AM" + string(i-linha)):VALUE  = v-print-loc ~
           chexcelappl:Range("AN" + string(i-linha)):VALUE  = v-print-obs. ~
    ASSIGN chexcelappl:Range("A"  + string(i-linha) + ":E"  + string(i-linha)):MergeCells  = true ~
           chexcelappl:Range("F"  + string(i-linha) + ":T"  + string(i-linha)):MergeCells  = true ~
           chexcelappl:Range("U"  + string(i-linha) + ":W"  + string(i-linha)):MergeCells  = true ~
           chexcelappl:Range("X"  + string(i-linha) + ":Y"  + string(i-linha)):MergeCells  = true ~
           chexcelappl:Range("Z"  + string(i-linha) + ":AA" + string(i-linha)):MergeCells  = true ~
           chexcelappl:Range("AB" + string(i-linha) + ":AC" + string(i-linha)):MergeCells  = true ~
           chexcelappl:Range("AD" + string(i-linha) + ":AE" + string(i-linha)):MergeCells  = true ~
           chexcelappl:Range("AF" + string(i-linha) + ":AH" + string(i-linha)):MergeCells  = true ~
           chexcelappl:Range("AI" + string(i-linha) + ":AJ" + string(i-linha)):MergeCells  = true ~
           chexcelappl:Range("AN" + string(i-linha) + ":AO" + string(i-linha)):MergeCells  = true. ~
    ASSIGN chexcelappl:range("A13:AO" + string(i-linha)):Borders(1) :LineStyle        = 1 ~
           chexcelappl:range("A13:AO" + string(i-linha)):Borders(1) :Weight           = 2 ~
           chexcelappl:range("A13:AO" + string(i-linha)):Borders(2) :LineStyle        = 1 ~
           chexcelappl:range("A13:AO" + string(i-linha)):Borders(2) :Weight           = 2 ~
           chexcelappl:range("A13:AO" + string(i-linha)):Borders(7) :LineStyle        = 1 ~
           chexcelappl:range("A13:AO" + string(i-linha)):Borders(7) :Weight           = 2 ~
           chexcelappl:range("A13:AO" + string(i-linha)):Borders(8) :LineStyle        = 1 ~
           chexcelappl:range("A13:AO" + string(i-linha)):Borders(8) :Weight           = 2 ~
           chexcelappl:range("A13:AO" + string(i-linha)):Borders(9) :LineStyle        = 1 ~
           chexcelappl:range("A13:AO" + string(i-linha)):Borders(9) :Weight           = 2 ~
           chexcelappl:range("A13:AO" + string(i-linha)):Borders(10):LineStyle        = 1 ~
           chexcelappl:range("A13:AO" + string(i-linha)):Borders(10):Weight           = 2. ~
    ASSIGN i-linha = i-linha + 1.

DEF TEMP-TABLE tt-item-falta
    field nome-abrev    like ped-item.nome-abrev
    field nr-pedcli     like ped-item.nr-pedcli
    field nr-sequencia  like ped-item.nr-sequencia
    field nr-pedido     like ped-venda.nr-pedido
    field it-codigo     like ped-item.it-codigo
    field nr-embalagem  like es-ped-item-separ.nr-embalagem
    FIELD desc-item     AS CHAR
    FIELD qt-separada   AS DEC
    FIELD quant-orig    AS DEC
    FIELD quant-saldo   AS DEC
    FIELD perc-falta    AS DEC
    FIELD peso          AS DEC
    FIELD no-ab-reppri  LIKE ped-venda.no-ab-reppri
    FIELD nome-emit     AS CHAR
    FIELD c-situacao    AS CHAR
    FIELD cod-local     AS CHAR
    FIELD qt-ordem      LIKE ord-prod.qt-ordem
    FIELD item-pai      AS CHAR
    FIELD desc-item-pai AS CHAR
    FIELD un            LIKE ITEM.un
    field nr-ord-prod   like ord-prod.nr-ord-prod
    field dt-entrega    as date
    field cod-estab     AS CHAR
    FIELD saldo-estoq   LIKE saldo-estoq.qtidade-atu
    FIELD log-prp       AS LOGICAL.
    
DEF TEMP-TABLE tt-item-embalado 
    field nome-abrev    like ped-item.nome-abrev
    field nr-pedcli     like ped-item.nr-pedcli
    field nr-sequencia  like ped-item.nr-sequencia 
    field it-codigo     like ped-item.it-codigo
    FIELD dt-entrega    LIKE ped-item.dt-entrega
    FIELD nr-ord-prod   LIKE ord-prod.nr-ord-prod
    FIELD desc-item     AS CHAR
    FIELD qt-separada   AS DEC
    FIELD quant-orig    AS DEC
    FIELD quant-saldo   AS DEC
    FIELD perc-falta    AS DEC
    FIELD peso          AS DEC
    FIELD no-ab-reppri  LIKE ped-venda.no-ab-reppri
    FIELD nome-emit     AS CHAR
    FIELD c-situacao    AS CHAR
    FIELD qt-ordem      LIKE ord-prod.qt-ordem
    FIELD item-pai      AS CHAR
    FIELD desc-item-pai AS CHAR
    FIELD cod-anexo     AS INT
    FIELD un            LIKE ITEM.un
    FIELD nr-embalagem  LIKE es-ped-item-embal.nr-embalagem
    FIELD c-volumes     AS CHAR
    FIELD situacao      LIKE es-ped-item-embal.situacao
    FIELD dimensao      AS CHAR
    FIELD cubagem       AS DEC
    FIELD espec-emb     LIKE es-ped-item-embal.espec-emb
    FIELD peso-liq      LIKE es-ped-item-embal.peso-liq
    FIELD peso-bru      LIKE es-ped-item-embal.peso-bru
    FIELD qtd-volumes   AS INT
    FIELD cdd-embarq    LIKE es-ped-item-embal.cdd-embarq
    FIELD nr-seq-embarq LIKE es-ped-item-embal.nr-seq-embarq
    FIELD motorista     LIKE embarque.motorista     
    FIELD placa         LIKE embarque.placa
    FIELD transporte    LIKE embarque.nome-transp
    FIELD dt-embarque   AS DATE.

DEF TEMP-TABLE tt-totais 
    FIELD nome-abrev    LIKE ped-item.nome-abrev
    FIELD nr-pedcli     LIKE ped-item.nr-pedcli
    FIELD nr-sequencia  LIKE ped-item.nr-sequencia
    FIELD nr-ord-prod   LIKE ped-item.nr-ord-prod
    FIELD nr-seq-embarq LIKE es-ped-item-embal.nr-seq-embarq
    FIELD nr-embalagem  AS CHAR
    FIELD situacao      LIKE es-ped-item-embal.situacao
    FIELD AM       AS INT
    FIELD CM       AS INT
    FIELD CP       AS INT
    FIELD CX       AS INT
    FIELD EN       AS INT
    FIELD GR       AS INT
    FIELD PA       AS INT
    FIELD BO       AS INT
    FIELD OU       AS INT
    FIELD peso-liq AS DEC
    FIELD peso-bru AS DEC
    FIELD cubagem  AS DEC.

DEF TEMP-TABLE tt-volume LIKE es-ped-item-embal
    FIELD qt-separada AS DEC
    FIELD cubagem  AS DEC.

DEF TEMP-TABLE tt-item-embalado-agrup
    FIELD it-codigo     AS CHAR
    FIELD nr-embalagem  AS INT
    FIELD c-volumes-a   AS CHAR
    FIELD c-volumes-ini AS CHAR
    FIELD c-volumes-fim AS CHAR
    FIELD c-volumes     AS CHAR
    FIELD ult-embalagem AS INT
    FIELD nr-ord-prod   like es-reservas-fat.nr-ord-prod        
    FIELD item-pai      like es-reservas-fat.item-pai           
    FIELD nr-seq-embarq like es-ped-item-embal.nr-seq-embarq
    FIELD situacao      LIKE es-ped-item-embal.situacao
    FIELD cubagem       AS DEC
    FIELD peso-liq      LIKE es-ped-item-embal.peso-liq
    FIELD peso-bru      LIKE es-ped-item-embal.peso-bru
    FIELD qtd-volumes   AS INT
    FIELD qt-separada   AS DEC
    FIELD espec-emb     LIKE es-ped-item-embal.espec-emb
    FIELD dimensao      AS CHAR.

&IF DEFINED(OFFICE_WRAPPERS) &THEN &UNDEFINE OFFICE_WRAPPERS &ENDIF
{office/office.i Excel chexcelappl}
IF NOT chexcelappl <> ? THEN DO:
    RUN utp/ut-msgs.p (INPUT "show",
                       INPUT 17006,
                       INPUT "Excel.":U +
                       "~~" +
                       "Microsoft Excel 2007 nÆo est  instalado":U).
    RETURN "NOK".
END.

DEF BUFFER B-ITEM              FOR ITEM.
DEF BUFFER b-tt-totais         FOR tt-totais.
DEF BUFFER B2-ITEM             FOR ITEM.
DEF BUFFER b-ord-prod          FOR ord-prod.
DEF BUFFER b-es-ped-item-separ FOR es-ped-item-separ.
DEF BUFFER b-es-reservas-fat   FOR es-reservas-fat.

function roundUp returns integer ( x as decimal ):

  if x = truncate( x, 0 ) then
    return integer( x ).
   else
    return integer( truncate( x, 0 ) + 1 ).

end.

function fn-code128b returns character ( p-texto as character ):

    define variable c-padroes as character no-undo.
    define variable c-simbolo as character no-undo.
    define variable c-retorno as character no-undo.
    define variable i-pos     as integer   no-undo.
    define variable i-valor   as integer   no-undo.
    define variable i-soma    as integer   no-undo.
    define variable i-par     as integer   no-undo.

    assign c-padroes = "212222,222122,222221,121223,121322,131222,122213,122312,132212,221213,"
                     + "221312,231212,112232,122132,122231,113222,123122,123221,223211,221132,"
                     + "221231,213212,223112,312131,311222,321122,321221,312212,322112,322211,"
                     + "212123,212321,232121,111323,131123,131321,112313,132113,132311,211313,"
                     + "231113,231311,112133,112331,132131,113123,113321,133121,313121,211331,"
                     + "231131,213113,213311,213131,311123,311321,331121,312113,312311,332111,"
                     + "314111,221411,431111,111224,111422,121124,121421,141122,141221,112214,"
                     + "112412,122114,122411,142112,142211,241211,221114,413111,241112,134111,"
                     + "111242,121142,121241,114212,124112,124211,411212,421112,421211,212141,"
                     + "214121,412121,111143,111341,131141,114113,114311,411113,411311,113141,"
                     + "114131,311141,411131"
           c-retorno = "B"
           i-soma    = 104.

    do i-pos = 1 to length(p-texto) + 1:

        if i-pos <= length(p-texto) then do:
            assign i-valor = asc(substring(p-texto, i-pos, 1)) - 32.
            if i-valor < 0 or i-valor > 94 then
                return "".
            assign i-soma = i-soma + i-valor * i-pos.
        end.
        else
            assign i-valor = i-soma modulo 103.

        assign c-simbolo = entry(i-valor + 1, c-padroes).

        do i-par = 1 to 5 by 2:
            assign c-retorno = c-retorno + chr(48 + (integer(substring(c-simbolo, i-par + 1, 1)) - 1) * 4
                                                  + (integer(substring(c-simbolo, i-par, 1)) - 1)).
        end.

    end.

    return c-retorno + "@".

end.

DEFINE STREAM str-rp.

FIND FIRST tt-param NO-LOCK NO-ERROR.

run utp/ut-acomp.p persistent set h-acomp.

run pi-inicializar in h-acomp(input "Acompanhamento Relat¢rio").

/* ==================================== RELATORIO DE FALTAS ============================================ */

IF i-relatorio = 1 THEN DO:

    FOR EACH ped-venda WHERE 
             ped-venda.log-cotacao = NO AND
             ped-venda.nome-abrev >= tt-param.nome-abrev-ini AND
             ped-venda.nome-abrev <= tt-param.nome-abrev-fim AND
             ped-venda.nr-pedcli  >= tt-param.nr-pedcli-ini  AND
             ped-venda.nr-pedcli  <= tt-param.nr-pedcli-fim  NO-LOCK,
        FIRST emitente WHERE
              emitente.nome-abrev = ped-venda.nome-abrev NO-LOCK:

        FOR EACH ped-item OF ped-venda NO-LOCK,
            FIRST es-ped-item-fat OF ped-item NO-LOCK,
            FIRST ITEM WHERE 
                  ITEM.it-codigo = ped-item.it-codigo NO-LOCK:

            RUN pi-acompanhar IN h-acomp (INPUT "Processando Dados: " + ped-item.it-codigo).

            IF NOT CAN-FIND (FIRST ord-prod WHERE
                                   ord-prod.nome-abrev   = ped-item.nome-abrev    AND
                                   ord-prod.nr-pedido    = ped-item.nr-pedcli     AND
                                   ord-prod.nr-sequencia = ped-item.nr-sequencia  AND 
                                       (ord-prod.nr-linha = 33 OR 
                                        ord-prod.nr-linha = 34 OR 
                                        ord-prod.nr-linha = 24 OR 
                                        ord-prod.nr-linha = 23 OR 
                                        ord-prod.nr-linha = 6 )
                                  ) THEN DO:

                FIND FIRST tt-item-falta WHERE
                           tt-item-falta.nome-abrev   = ped-item.nome-abrev    AND   
                           tt-item-falta.nr-pedcli    = ped-item.nr-pedcli     AND   
                           tt-item-falta.nr-sequencia = ped-item.nr-sequencia  AND   
                           tt-item-falta.nr-ord-prod  = 0                      AND   
                           tt-item-falta.it-codigo    = ped-item.it-codigo     NO-ERROR.
                IF NOT AVAIL tt-item-falta THEN DO:

                    CREATE tt-item-falta.
                    ASSIGN tt-item-falta.nome-abrev   = ped-item.nome-abrev  
                           tt-item-falta.nr-pedcli    = ped-item.nr-pedcli   
                           tt-item-falta.nr-pedido    = ped-venda.nr-pedido
                           tt-item-falta.nr-sequencia = ped-item.nr-sequencia
                           tt-item-falta.nr-ord-prod  = 0
                           tt-item-falta.it-codigo    = ped-item.it-codigo
                           tt-item-falta.cod-estab    = ped-venda.cod-estab
                           tt-item-falta.log-prp = (LOOKUP(TRIM(STRING(ped-venda.tp-pedido)), "1,2,3,4,5,01,02,03,04,05,20,21,22,23,24,25,26,28,29,42,43,44,45,46,77,87,88") > 0).                                                                                                                                                                                                                                           
                                  
                END.

                ASSIGN tt-item-falta.no-ab-reppri = ped-venda.no-ab-reppri
                       tt-item-falta.dt-entrega   = ped-item.dt-entrega
                       tt-item-falta.nome-emit    = STRING(emitente.cod-emitente) + " - " + emitente.nome-emit
                       tt-item-falta.desc-item    = ITEM.desc-item
                       tt-item-falta.un           = ITEM.un
                       tt-item-falta.quant-orig   = tt-item-falta.quant-orig + ped-item.qt-pedida.

                FOR EACH es-ped-item-separ WHERE 
                         es-ped-item-separ.nome-abrev   = ped-item.nome-abrev   AND
                         es-ped-item-separ.nr-pedcli    = ped-item.nr-pedcli    AND
                         es-ped-item-separ.nr-sequencia = ped-item.nr-sequencia AND
                         es-ped-item-separ.it-codigo    = ped-item.it-codigo    NO-LOCK:
        
                    ASSIGN tt-item-falta.qt-separada = tt-item-falta.qt-separada + es-ped-item-separ.qt-separada.
        
                END.

                ASSIGN tt-item-falta.quant-saldo = tt-item-falta.quant-orig - tt-item-falta.qt-separada
                       tt-item-falta.perc-falta  = tt-item-falta.quant-saldo / tt-item-falta.quant-orig
                       tt-item-falta.peso        = item.peso-bruto * tt-item-falta.quant-saldo. 

            END.
            ELSE DO: 
            
                FOR EACH ord-prod WHERE
                         ord-prod.nome-abrev   = ped-item.nome-abrev        AND
                         ord-prod.nr-pedido    = ped-item.nr-pedcli         AND
                         ord-prod.nr-sequencia = ped-item.nr-sequencia      AND 
                         ord-prod.nr-ord-prod  >= tt-param.nr-ord-prod-ini AND 
                         ord-prod.nr-ord-prod  <= tt-param.nr-ord-prod-fim AND 
                            (ord-prod.nr-linha = 33 OR 
                                ord-prod.nr-linha = 34 OR 
                                ord-prod.nr-linha = 24 OR 
                                ord-prod.nr-linha = 23 OR 
                                ord-prod.nr-linha = 6 )
                         NO-LOCK,
                    FIRST b2-item WHERE 
                          b2-item.it-codigo = ord-prod.it-codigo NO-LOCK,
                    EACH reservas OF ord-prod NO-LOCK,
                    FIRST B-ITEM WHERE 
                          B-ITEM.it-codigo = reservas.it-codigo NO-LOCK:
                          
                    RUN pi-acompanhar IN h-acomp (INPUT "Processando Dados: " + reservas.it-codigo).

                    FIND FIRST tt-item-falta WHERE
                               tt-item-falta.nome-abrev   = ped-item.nome-abrev   AND   
                               tt-item-falta.nr-pedcli    = ped-item.nr-pedcli    AND   
                               tt-item-falta.nr-sequencia = ped-item.nr-sequencia AND   
                               tt-item-falta.nr-ord-prod  = ord-prod.nr-ord-prod  AND   
                               tt-item-falta.it-codigo    = reservas.it-codigo    NO-ERROR.
                    IF NOT AVAIL tt-item-falta THEN DO:
    
                        CREATE tt-item-falta.
                        ASSIGN tt-item-falta.nome-abrev   = ped-item.nome-abrev  
                               tt-item-falta.nr-pedcli    = ped-item.nr-pedcli   
                               tt-item-falta.nr-pedido    = ped-venda.nr-pedido
                               tt-item-falta.nr-sequencia = ped-item.nr-sequencia
                               tt-item-falta.nr-ord-prod  = ord-prod.nr-ord-prod
                               tt-item-falta.it-codigo    = reservas.it-codigo
                               tt-item-falta.cod-estab    = ped-venda.cod-estab
                               tt-item-falta.log-prp = (LOOKUP(TRIM(STRING(ped-venda.tp-pedido)), "1,2,3,4,5,01,02,03,04,05,20,21,22,23,24,25,26,28,29,42,43,44,45,46,77,87,88") > 0). 
                    END.

                    ASSIGN tt-item-falta.no-ab-reppri  = ped-venda.no-ab-reppri
                           tt-item-falta.dt-entrega    = ped-item.dt-entrega
                           tt-item-falta.nome-emit     = STRING(emitente.cod-emitente) + " - " + emitente.nome-emit
                           tt-item-falta.desc-item     = b-item.desc-item
                           tt-item-falta.un            = b-item.un
                           tt-item-falta.quant-orig    = tt-item-falta.quant-orig + reservas.quant-orig
                           tt-item-falta.qt-separada   = tt-item-falta.qt-separada + reservas.quant-atend
                           tt-item-falta.qt-ordem      = ord-prod.qt-ordem
                           tt-item-falta.c-situacao    = {ininc/i01in271.i 04 ord-prod.estado}
                           tt-item-falta.item-pai      = ord-prod.it-codigo
                           tt-item-falta.desc-item-pai = b2-item.desc-item.

                    ASSIGN tt-item-falta.quant-saldo = tt-item-falta.quant-orig - tt-item-falta.qt-separada
                           tt-item-falta.perc-falta  = tt-item-falta.quant-saldo / tt-item-falta.quant-orig
                           tt-item-falta.peso        = b-item.peso-bruto * tt-item-falta.quant-saldo.
    
                END.

            END.

        END.

    END.

    chexcelappl:VISIBLE   = FALSE.
    
    ASSIGN FILE-INFO:FILE-NAME  = "esp/escpft4006-faltas.xls"
           c-arquivo            = session:temp-directory + "esft4006-" + STRING(DAY(TODAY)) + "-" + STRING(MONTH(TODAY)) + "-" + string(year(today)) + "-" + STRING(TIME) + ".xls".
           
    OS-COPY VALUE (FILE-INFO:FULL-PATHNAME) VALUE (c-arquivo).

    ASSIGN chWorkbook = chexcelappl:Workbooks:ADD(c-arquivo).

    /***** Escreve na planilha 1 */
    ASSIGN chWorkSheet = chexcelappl:Sheets:Item(1)
           cell        = chworkbook:activesheet.
           
    ASSIGN  chexcelappl:Calculation          = -4135
            chexcelappl:ScreenUpdating       = FALSE.
                
    FOR EACH tt-item-falta WHERE 
             tt-item-falta.quant-saldo > 0 NO-LOCK
        BREAK BY tt-item-falta.nr-ord-prod
              BY tt-item-falta.it-codigo:

        RUN pi-acompanhar IN h-acomp (INPUT "Gerando Excel: " + tt-item-falta.it-codigo).

        IF FIRST-OF(tt-item-falta.nr-ord-prod) THEN DO:

            chexcelappl:Sheets:ITEM("Modelo"):Activate().
            chexcelappl:Sheets:ITEM("Modelo"):Select().
            chexcelappl:Sheets:ITEM("Modelo"):COPY(chexcelappl:Sheets:ITEM(chexcelappl:Sheets:COUNT)).

            IF LC(cOffice) = 'libreoffice' THEN DO:
                chexcelappl:Sheets:ITEM(chexcelappl:Sheets:COUNT):Select().
                chWorkSheet = chexcelappl:Sheets:ITEM(chexcelappl:Sheets:COUNT).
            END.
            ELSE DO:
                chexcelappl:Sheets:ITEM(chexcelappl:Sheets:COUNT - 1):Select().
                chWorkSheet = chexcelappl:Sheets:ITEM(chexcelappl:Sheets:COUNT - 1).
            END.
            chWorkSheet:NAME = "OP " + STRING(tt-item-falta.nr-ord-prod).
                
            IF NOT valid-handle(barcode) THEN RUN bcp\bcapi016.p PERSISTENT SET  barcode.
                RUN generateCode128B IN barcode (INPUT STRING(tt-item-falta.nr-ord-prod) ,
                                                OUTPUT codebar). 

                IF tt-item-falta.nr-ord-prod = 0 THEN
                    RUN generateCode128B IN barcode (INPUT STRING(tt-item-falta.nr-pedido),
                                                OUTPUT codebar).
                
                IF valid-handle(barcode) THEN DELETE PROCEDURE barcode.

                ASSIGN chexcelappl:Range("E7") :value = tt-item-falta.nr-pedcli + " - " + string(tt-item-falta.nr-pedido)    
                chexcelappl:Range("Q7") :value = tt-item-falta.no-ab-reppri 
                chexcelappl:Range("AH7"):value = STRING(tt-item-falta.dt-entrega,"99/99/9999")    
                chexcelappl:Range("E8") :value = tt-item-falta.nome-emit     
                chexcelappl:Range("E9") :value = STRING(tt-item-falta.nr-ord-prod)   
                chexcelappl:Range("AL2"):value = codebar   
                chexcelappl:Range("O9") :value = tt-item-falta.c-situacao    
                chexcelappl:Range("AH9"):value = STRING(tt-item-falta.qt-ordem)      
                chexcelappl:Range("E10"):value = tt-item-falta.item-pai      
                chexcelappl:Range("S10"):value = tt-item-falta.desc-item-pai.
                chexcelappl:Range("AL12"):VALUE = "Qt.".

            ASSIGN i-linha = 13. 
        END.

        ASSIGN c-observacao = "".
        FOR EACH b-ord-prod WHERE b-ord-prod.nome-abrev = tt-item-falta.nome-abrev AND b-ord-prod.nr-pedido = tt-item-falta.nr-pedcli AND b-ord-prod.nr-sequencia = tt-item-falta.nr-sequencia AND b-ord-prod.it-codigo = tt-item-falta.it-codigo NO-LOCK:
            ASSIGN c-observacao = "OP" + STRING(b-ord-prod.nr-ord-prod).
            FOR FIRST split-operac WHERE split-operac.nr-ord-prod = b-ord-prod.nr-ord-prod AND split-operac.ind-estado-split < 5 NO-LOCK, FIRST oper-ord OF split-operac NO-LOCK:
                ASSIGN c-observacao = c-observacao + "-" + oper-ord.descricao.
            END.                
        END.
        FOR EACH prazo-compra WHERE prazo-compra.nome-abrev = tt-item-falta.nome-abrev AND prazo-compra.pedido-clien = tt-item-falta.nr-pedcli AND prazo-compra.nr-sequencia = tt-item-falta.nr-sequencia AND prazo-compra.it-codigo = tt-item-falta.it-codigo NO-LOCK, first ordem-compra of prazo-compra no-lock, first emitente where emitente.cod-emitente = ordem-compra.cod-emitente no-lock:
            ASSIGN c-observacao = "OC" + STRING(prazo-compra.numero-ordem) + "-" + emitente.nome-abrev.
        END. 

        EMPTY TEMP-TABLE tt-dist.
        ASSIGN v-seq = 0.

        /* 1ø: Aloca‡äes Pr‚vias na OP */
        FOR EACH aloca-reserva WHERE aloca-reserva.nr-ord-prod = tt-item-falta.nr-ord-prod
                                 AND aloca-reserva.it-codigo   = tt-item-falta.it-codigo NO-LOCK:
            IF aloca-reserva.quant-aloc > 0 THEN DO:
                ASSIGN v-seq = v-seq + 1.
                CREATE tt-dist.
                ASSIGN tt-dist.i-seq             = v-seq
                       tt-dist.c-local           = aloca-reserva.cod-local
                       tt-dist.qt-disponivel     = aloca-reserva.quant-aloc
                       tt-dist.c-observacao-dist = "Saldo Alocado" + (IF c-observacao <> "" THEN " | " + c-observacao ELSE "").
            END.
        END.

        DO i-passagem = 1 TO 2:
            /* Pula a primeira passagem (prioridade) se nÆo for um pedido PRP */
            IF i-passagem = 1 AND tt-item-falta.log-prp = FALSE THEN NEXT.

            /* 2ø: Locais F¡sicos Nomeados */
            FOR EACH saldo-estoq WHERE saldo-estoq.it-codigo = tt-item-falta.it-codigo 
                                   AND saldo-estoq.cod-estab = tt-item-falta.cod-estab
                                   AND saldo-estoq.cod-localiz <> "RESERVA_ORDEM"
                                   AND saldo-estoq.cod-localiz <> "SEPARACAO_PRP"
                                   AND saldo-estoq.cod-localiz <> "" 
                                   AND ((i-passagem = 1 AND saldo-estoq.cod-depos = "PRP") OR (i-passagem = 2 AND saldo-estoq.cod-depos <> "PRP"))
                                   NO-LOCK BY saldo-estoq.qtidade-atu DESC:
                v-saldo-loc = (saldo-estoq.qtidade-atu - saldo-estoq.qt-alocada - saldo-estoq.qt-aloc-prod - saldo-estoq.qt-aloc-ped).
                IF v-saldo-loc > 0 THEN DO:
                    IF NOT CAN-FIND(FIRST tt-dist WHERE tt-dist.c-local = saldo-estoq.cod-localiz) THEN DO:
                        ASSIGN v-seq = v-seq + 1.
                        CREATE tt-dist.
                        ASSIGN tt-dist.i-seq             = v-seq
                               tt-dist.c-local           = saldo-estoq.cod-localiz
                               tt-dist.qt-disponivel     = v-saldo-loc
                               tt-dist.c-observacao-dist = c-observacao.
                    END.
                END.
            END.

            /* 3ø: Locais em Branco */
            FOR EACH saldo-estoq WHERE saldo-estoq.it-codigo = tt-item-falta.it-codigo 
                                   AND saldo-estoq.cod-estab = tt-item-falta.cod-estab
                                   AND saldo-estoq.cod-localiz = "" 
                                   AND ((i-passagem = 1 AND saldo-estoq.cod-depos = "PRP") OR (i-passagem = 2 AND saldo-estoq.cod-depos <> "PRP"))
                                   NO-LOCK BY saldo-estoq.qtidade-atu DESC:
                v-saldo-loc = (saldo-estoq.qtidade-atu - saldo-estoq.qt-alocada - saldo-estoq.qt-aloc-prod - saldo-estoq.qt-aloc-ped).
                IF v-saldo-loc > 0 THEN DO:
                    IF NOT CAN-FIND(FIRST tt-dist WHERE tt-dist.c-local = saldo-estoq.cod-localiz) THEN DO:
                        ASSIGN v-seq = v-seq + 1.
                        CREATE tt-dist.
                        ASSIGN tt-dist.i-seq             = v-seq
                               tt-dist.c-local           = saldo-estoq.cod-localiz
                               tt-dist.qt-disponivel     = v-saldo-loc
                               tt-dist.c-observacao-dist = c-observacao.
                    END.
                END.
            END.

            /* 4ø: Locais no Sistema */
            FOR EACH saldo-estoq WHERE saldo-estoq.it-codigo = tt-item-falta.it-codigo 
                                   AND saldo-estoq.cod-estab = tt-item-falta.cod-estab
                                   AND (saldo-estoq.cod-localiz = "RESERVA_ORDEM" OR saldo-estoq.cod-localiz = "SEPARACAO_PRP") 
                                   AND ((i-passagem = 1 AND saldo-estoq.cod-depos = "PRP") OR (i-passagem = 2 AND saldo-estoq.cod-depos <> "PRP"))
                                   NO-LOCK BY saldo-estoq.qtidade-atu DESC:
                v-saldo-loc = (saldo-estoq.qtidade-atu - saldo-estoq.qt-alocada - saldo-estoq.qt-aloc-prod - saldo-estoq.qt-aloc-ped).
                IF v-saldo-loc > 0 THEN DO:
                    IF NOT CAN-FIND(FIRST tt-dist WHERE tt-dist.c-local = saldo-estoq.cod-localiz) THEN DO:
                        ASSIGN v-seq = v-seq + 1.
                        CREATE tt-dist.
                        ASSIGN tt-dist.i-seq             = v-seq
                               tt-dist.c-local           = saldo-estoq.cod-localiz
                               tt-dist.qt-disponivel     = v-saldo-loc
                               tt-dist.c-observacao-dist = c-observacao.
                    END.
                END.
            END.
        END. 

        /* Consolidar Saldo Total do Item */
        ASSIGN tt-item-falta.saldo-estoq = 0.
        FOR EACH saldo-estoq WHERE saldo-estoq.it-codigo = tt-item-falta.it-codigo AND saldo-estoq.cod-estab = tt-item-falta.cod-estab NO-LOCK,
            FIRST deposito OF saldo-estoq NO-LOCK:
            
            IF deposito.alocado = YES OR (tt-item-falta.log-prp = YES AND saldo-estoq.cod-depos = "PRP") THEN DO:
                tt-item-falta.saldo-estoq = tt-item-falta.saldo-estoq + MAX(0, (saldo-estoq.qtidade-atu - saldo-estoq.qt-alocada - saldo-estoq.qt-aloc-prod - saldo-estoq.qt-aloc-ped)).
            END.
        END. 
        
        FOR EACH aloca-reserva WHERE aloca-reserva.nr-ord-prod = tt-item-falta.nr-ord-prod AND aloca-reserva.it-codigo = tt-item-falta.it-codigo NO-LOCK:
            tt-item-falta.saldo-estoq = tt-item-falta.saldo-estoq + aloca-reserva.quant-aloc.
        END.
        
        FOR EACH ped-saldo WHERE ped-saldo.nome-abrev = tt-item-falta.nome-abrev AND ped-saldo.nr-pedcli = tt-item-falta.nr-pedcli AND ped-saldo.nr-seq-item = tt-item-falta.nr-sequencia AND ped-saldo.it-codigo = tt-item-falta.it-codigo NO-LOCK:
            tt-item-falta.saldo-estoq = tt-item-falta.saldo-estoq + ped-saldo.qt-aloc-ped.
        END.

        ASSIGN v-qt-pendente = MAX(0, tt-item-falta.quant-saldo).
        
        FIND LAST tt-dist NO-ERROR.
        ASSIGN v-last-seq = IF AVAIL tt-dist THEN tt-dist.i-seq ELSE 0.

        /* Cen rio A: Nenhuma localiza‡Æo com saldo */
        IF v-last-seq = 0 THEN DO:
            ASSIGN v-print-loc  = ""
                   v-print-qt   = v-qt-pendente
                   v-print-disp = 0
                   v-print-obs  = c-observacao.
            {&IMPRIME-LINHA}
        END.
        /* Cen rio B: Exatamente 1 localiza‡Æo */
        ELSE IF v-last-seq = 1 THEN DO:
            FIND FIRST tt-dist.
            ASSIGN v-print-loc  = tt-dist.c-local
                   v-print-qt   = v-qt-pendente
                   v-print-disp = tt-dist.qt-disponivel
                   v-print-obs  = tt-dist.c-observacao-dist.
            {&IMPRIME-LINHA}
        END.
        /* Cen rio C: M£ltiplas localiza‡äes */
        ELSE DO:
            FOR EACH tt-dist BY tt-dist.i-seq:
                IF v-qt-pendente <= 0 THEN LEAVE.
                
                IF tt-dist.i-seq = v-last-seq THEN DO:
                    ASSIGN v-print-loc  = tt-dist.c-local
                           v-print-qt   = v-qt-pendente
                           v-print-disp = tt-dist.qt-disponivel
                           v-print-obs  = tt-dist.c-observacao-dist.
                    {&IMPRIME-LINHA}
                    ASSIGN v-qt-pendente = 0.
                END.
                ELSE DO:
                    ASSIGN v-qt-imprimir = MINIMUM(v-qt-pendente, tt-dist.qt-disponivel).
                    IF v-qt-imprimir > 0 THEN DO:
                        ASSIGN v-print-loc  = tt-dist.c-local
                               v-print-qt   = v-qt-imprimir
                               v-print-disp = tt-dist.qt-disponivel
                               v-print-obs  = tt-dist.c-observacao-dist.
                        {&IMPRIME-LINHA}
                        ASSIGN v-qt-pendente = v-qt-pendente - v-qt-imprimir.
                    END.
                END.
            END.
        END.

        IF tt-param.destino = 1               AND
           LAST-OF(tt-item-falta.nr-ord-prod) THEN DO:            
           chexcelappl:Range("A1"):Select().
           chexcelappl:ActiveSheet:PrintOut() NO-ERROR.
           
        END.   

    END.
    
    chexcelappl:Range("A1"):Select().
    
    chexcelappl:DisplayAlerts = FALSE.
    
    /* S¢ deleta a aba Modelo se a i-linha for maior que 0 (ou seja, se gerou abas novas) */
    IF i-linha > 0 THEN DO:
        chexcelappl:Sheets:ITEM("Modelo"):DELETE() NO-ERROR.
    END.
    
    chexcelappl:DisplayAlerts = TRUE.
    
    ASSIGN  chexcelappl:Calculation          = -4105
            chexcelappl:ScreenUpdating       = TRUE.
    
    IF tt-param.destino <> 1 THEN DO:        
                
        IF SEARCH(c-arquivo) <> ? THEN        
            OS-DELETE VALUE (c-arquivo).    
    
        chexcelappl:VISIBLE = TRUE.
        
    END.
    ELSE
        chExcelAppl:QUIT().

    IF chExcelappl <> ? THEN DELETE OBJECT chExcelappl NO-ERROR.
    IF chWorkbook <> ? THEN DELETE OBJECT chWorkbook NO-ERROR.
    IF chWorksheet <> ? THEN DELETE OBJECT chWorksheet NO-ERROR.

END.

IF i-relatorio = 2 OR 
   i-relatorio = 3 THEN DO:
   
      
   FOR EACH ped-venda WHERE 
             ped-venda.log-cotacao = NO AND
             ped-venda.nome-abrev >= tt-param.nome-abrev-ini AND
             ped-venda.nome-abrev <= tt-param.nome-abrev-fim AND
             ped-venda.nr-pedcli  >= tt-param.nr-pedcli-ini  AND
             ped-venda.nr-pedcli  <= tt-param.nr-pedcli-fim  NO-LOCK,
        FIRST emitente WHERE
              emitente.nome-abrev = ped-venda.nome-abrev NO-LOCK:
              
         
        FOR EACH ped-item OF ped-venda NO-LOCK,
            FIRST es-ped-item-fat OF ped-item NO-LOCK,
            FIRST ITEM WHERE 
                  ITEM.it-codigo = ped-item.it-codigo NO-LOCK
                  BREAK BY ped-item.nr-sequencia:
                  
            RUN pi-acompanhar IN h-acomp (INPUT "Processando Dados: " + ped-item.it-codigo).
                        
             
            IF NOT CAN-FIND (FIRST ord-prod WHERE
                                   ord-prod.nome-abrev   = ped-item.nome-abrev    AND
                                   ord-prod.nr-pedido    = ped-item.nr-pedcli     AND
                                   ord-prod.nr-sequencia = ped-item.nr-sequencia AND 
                                        (ord-prod.nr-linha = 23 OR
                                         ord-prod.nr-linha = 24 OR
                                         ord-prod.nr-linha = 33 OR
                                         ord-prod.nr-linha = 34 OR 
                                         ord-prod.nr-linha = 6 )
                                   ) THEN DO:
                                   
                FOR EACH es-ped-item-separ WHERE 
                         es-ped-item-separ.nome-abrev   = ped-item.nome-abrev   AND
                         es-ped-item-separ.nr-pedcli    = ped-item.nr-pedcli    AND
                         es-ped-item-separ.nr-sequencia = ped-item.nr-sequencia AND
                         es-ped-item-separ.it-codigo    = ped-item.it-codigo    NO-LOCK,
                    FIRST es-ped-item-embal WHERE
                          es-ped-item-embal.nome-abrev   = es-ped-item-separ.nome-abrev   AND
                          es-ped-item-embal.nr-pedcli    = es-ped-item-separ.nr-pedcli    AND
                          es-ped-item-embal.nr-embalagem = es-ped-item-separ.nr-embalagem NO-LOCK
                          BREAK BY es-ped-item-separ.nr-sequencia
                                BY es-ped-item-separ.nr-embalagem:
                                
                                
                    IF CAN-FIND (FIRST b-es-ped-item-separ WHERE
                                       b-es-ped-item-separ.nome-abrev    = es-ped-item-separ.nome-abrev    AND
                                       b-es-ped-item-separ.nr-pedcli     = es-ped-item-separ.nr-pedcli     AND
                                       b-es-ped-item-separ.it-codigo     = es-ped-item-separ.it-codigo     AND
                                       b-es-ped-item-separ.nr-embalagem <> es-ped-item-separ.nr-embalagem) THEN DO:
                                       
                        ASSIGN i-situacao = es-ped-item-embal.situacao.

                        FOR FIRST es-pre-embarque-vol WHERE
                                  es-pre-embarque-vol.nome-abrev    = es-ped-item-embal.nome-abrev      AND
                                  es-pre-embarque-vol.nr-pedcli     = es-ped-item-embal.nr-pedcli       AND
                                  es-pre-embarque-vol.nr-embalagem  = es-ped-item-embal.nr-embalagem    NO-LOCK:
                                  
                            ASSIGN i-situacao = 3.
                                  
                        END.

                        FIND FIRST tt-item-embalado-agrup WHERE
                                   tt-item-embalado-agrup.it-codigo     = es-ped-item-separ.it-codigo     AND
                                   tt-item-embalado-agrup.nr-seq-embarq = es-ped-item-embal.nr-seq-embarq AND 
                                   tt-item-embalado-agrup.situacao      = i-situacao                      AND 
                                   tt-item-embalado-agrup.espec-emb     = es-ped-item-embal.espec-emb     AND
                                   tt-item-embalado-agrup.qt-separada   = es-ped-item-separ.qt-separada   AND
                                   tt-item-embalado-agrup.dimensao      = STRING(es-ped-item-embal.comprimento) + " x " + STRING(es-ped-item-embal.largura) + " x " + STRING(es-ped-item-embal.altura)
                                   NO-ERROR.

                        IF NOT AVAIL tt-item-embalado-agrup THEN DO:
                        
                            CREATE tt-item-embalado-agrup.
                            ASSIGN tt-item-embalado-agrup.it-codigo     = es-ped-item-separ.it-codigo
                                   tt-item-embalado-agrup.nr-seq-embarq = es-ped-item-embal.nr-seq-embarq
                                   tt-item-embalado-agrup.situacao      = i-situacao
                                   tt-item-embalado-agrup.espec-emb     = es-ped-item-embal.espec-emb
                                   tt-item-embalado-agrup.qt-separada   = es-ped-item-separ.qt-separada
                                   tt-item-embalado-agrup.dimensao      = STRING(es-ped-item-embal.comprimento) + " x " + STRING(es-ped-item-embal.largura) + " x " + STRING(es-ped-item-embal.altura)
                                   tt-item-embalado-agrup.nr-embalagem  = es-ped-item-separ.nr-embalagem.

                        END.
                        
                        ASSIGN i-nr-embalagem = tt-item-embalado-agrup.nr-embalagem.                       
                       
                        
                        IF NOT tt-item-embalado-agrup.c-volumes MATCHES "*" + STRING(es-ped-item-separ.nr-embalagem) + "*"  THEN DO:
                        
                            IF tt-item-embalado-agrup.c-volumes-ini = "" THEN
                                tt-item-embalado-agrup.c-volumes-ini = STRING(es-ped-item-separ.nr-embalagem).
    
                            IF es-ped-item-separ.nr-embalagem - 1 = tt-item-embalado-agrup.ult-embalagem THEN 
                                tt-item-embalado-agrup.c-volumes-fim = " a " + STRING(es-ped-item-separ.nr-embalagem).
                            
                            IF es-ped-item-separ.nr-embalagem - 1          <> tt-item-embalado-agrup.ult-embalagem AND 
                               tt-item-embalado-agrup.ult-embalagem <> 0                                     THEN
                                ASSIGN tt-item-embalado-agrup.c-volumes-ini = tt-item-embalado-agrup.c-volumes-ini + tt-item-embalado-agrup.c-volumes-fim + ", " + STRING(es-ped-item-separ.nr-embalagem)
                                       tt-item-embalado-agrup.c-volumes-fim = "".
    
                            ASSIGN tt-item-embalado-agrup.c-volumes     = tt-item-embalado-agrup.c-volumes-ini + tt-item-embalado-agrup.c-volumes-fim
                                   tt-item-embalado-agrup.ult-embalagem = es-ped-item-separ.nr-embalagem.

                            ASSIGN tt-item-embalado-agrup.qtd-volumes = tt-item-embalado-agrup.qtd-volumes + 1
                                   tt-item-embalado-agrup.cubagem     = tt-item-embalado-agrup.cubagem + ((es-ped-item-embal.comprimento / 1000) * (es-ped-item-embal.largura / 1000) * (es-ped-item-embal.altura / 1000))
                                   tt-item-embalado-agrup.peso-liq    = tt-item-embalado-agrup.peso-liq + es-ped-item-embal.peso-liq
                                   tt-item-embalado-agrup.peso-bru    = tt-item-embalado-agrup.peso-bru + es-ped-item-embal.peso-bru.

                        END.

                    END.
                    ELSE
                        ASSIGN i-nr-embalagem = es-ped-item-separ.nr-embalagem.

                    FIND FIRST tt-item-embalado WHERE
                               tt-item-embalado.nome-abrev   = ped-item.nome-abrev      AND   
                               tt-item-embalado.nr-pedcli    = ped-item.nr-pedcli       AND   
                               tt-item-embalado.nr-sequencia = ped-item.nr-sequencia    AND   
                               tt-item-embalado.it-codigo    = ped-item.it-codigo       AND   
                               tt-item-embalado.nr-embalagem = i-nr-embalagem           NO-ERROR.
                    IF NOT AVAIL tt-item-embalado THEN DO:
    
                        CREATE tt-item-embalado.
                        ASSIGN tt-item-embalado.nome-abrev   = ped-item.nome-abrev  
                               tt-item-embalado.nr-pedcli    = ped-item.nr-pedcli   
                               tt-item-embalado.nr-sequencia = ped-item.nr-sequencia
                               tt-item-embalado.it-codigo    = ped-item.it-codigo
                               tt-item-embalado.nr-embalagem = i-nr-embalagem.

                    END.

                    ASSIGN tt-item-embalado.cdd-embarq    = es-ped-item-embal.cdd-embarq
                           tt-item-embalado.nr-seq-embarq = es-ped-item-embal.nr-seq-embarq
                           tt-item-embalado.no-ab-reppri  = ped-venda.no-ab-reppri
                           tt-item-embalado.dt-entrega    = ped-item.dt-entrega
                           tt-item-embalado.nome-emit     = STRING(emitente.cod-emitente) + " - " + emitente.nome-emit
                           tt-item-embalado.desc-item     = ITEM.desc-item
                           tt-item-embalado.un            = ITEM.un
                           tt-item-embalado.quant-orig    = tt-item-embalado.quant-orig + ped-item.qt-pedida
                           tt-item-embalado.situacao      = es-ped-item-embal.situacao
                           tt-item-embalado.qt-separada   = tt-item-embalado.qt-separada + es-ped-item-separ.qt-separada
                           tt-item-embalado.dimensao      = STRING(es-ped-item-embal.comprimento) + " x " + STRING(es-ped-item-embal.largura) + " x " + STRING(es-ped-item-embal.altura)
                           tt-item-embalado.espec-emb     = es-ped-item-embal.espec-emb.
                           
                      
                           

                    IF AVAIL tt-item-embalado-agrup THEN 
                        ASSIGN tt-item-embalado.c-volumes   = tt-item-embalado-agrup.c-volumes
                               tt-item-embalado.qtd-volumes = tt-item-embalado-agrup.qtd-volumes
                               tt-item-embalado.cubagem     = tt-item-embalado-agrup.cubagem
                               tt-item-embalado.peso-liq    = tt-item-embalado-agrup.peso-liq
                               tt-item-embalado.peso-bru    = tt-item-embalado-agrup.peso-bru.
                    ELSE
                        ASSIGN tt-item-embalado.c-volumes   = STRING(tt-item-embalado.nr-embalagem)
                               tt-item-embalado.qtd-volumes = 1
                               tt-item-embalado.cubagem     = (es-ped-item-embal.comprimento / 1000) * (es-ped-item-embal.largura / 1000) * (es-ped-item-embal.altura / 1000)
                               tt-item-embalado.peso-liq    = es-ped-item-embal.peso-liq
                               tt-item-embalado.peso-bru    = es-ped-item-embal.peso-bru.
                           
                    IF tt-param.idioma <> "Portugues" THEN DO:      
                           
                        FIND FIRST exportacao-traduc-item WHERE 
                                   exportacao-traduc-item.it-codigo  = ped-item.it-codigo AND 
                                   exportacao-traduc-item.cod-idioma = tt-param.idioma    NO-LOCK NO-ERROR.
                        IF AVAIL exportacao-traduc-item THEN
                            ASSIGN tt-item-embalado.desc-item = exportacao-traduc-item.tr-desc-item.       
                            
                        FIND FIRST exportacao-trad-tab-unidade WHERE 
                                   exportacao-trad-tab-unidade.un         = ITEM.un         AND 
                                   exportacao-trad-tab-unidade.cod-idioma = tt-param.idioma NO-LOCK NO-ERROR.   
                        IF AVAIL exportacao-trad-tab-unidade THEN 
                            ASSIGN tt-item-embalado.un = exportacao-trad-tab-unidade.tr-un.    
                            
                    END.        
                            
                    FOR FIRST es-pre-embarque-vol WHERE
                              es-pre-embarque-vol.nome-abrev    = es-ped-item-embal.nome-abrev   AND
                              es-pre-embarque-vol.nr-pedcli     = es-ped-item-embal.nr-pedcli    AND
                              es-pre-embarque-vol.nr-embalagem  = es-ped-item-embal.nr-embalagem NO-LOCK:
                              
                        ASSIGN tt-item-embalado.situacao = 3.
                               
                    END.
                    
                    FOR FIRST es-embarque-fat WHERE
                              es-embarque-fat.cdd-embarq = es-ped-item-embal.cdd-embarq NO-LOCK:
                              
                        ASSIGN tt-item-embalado.cod-anexo = es-embarque-fat.cod-anexo.

                    END.
                    
                    FOR FIRST embarque WHERE
                              embarque.cdd-embarq = es-ped-item-embal.cdd-embarq NO-LOCK:
                              
                        ASSIGN tt-item-embalado.motorista  = embarque.motorista     
                               tt-item-embalado.placa      = embarque.placa
                               tt-item-embalado.transporte = embarque.nome-transp
                               tt-item-embalado.dt-embarq  = embarque.dt-embarque.
                               
                    END.

                    FIND FIRST tt-volume WHERE
                               tt-volume.nome-abrev    = es-ped-item-embal.nome-abrev    AND
                               tt-volume.nr-pedcli     = es-ped-item-embal.nr-pedcli     AND
                               tt-volume.nr-sequencia  = es-ped-item-embal.nr-sequencia  AND
                               tt-volume.nr-seq-embarq = es-ped-item-embal.nr-seq-embarq AND
                               tt-volume.nr-embalagem  = es-ped-item-embal.nr-embalagem  and
                               tt-volume.cdd-embarq    = es-ped-item-embal.cdd-embarq NO-ERROR.
                    IF NOT AVAIL tt-volume THEN DO:
                    
                        CREATE tt-volume.
                        ASSIGN tt-volume.nome-abrev    = es-ped-item-embal.nome-abrev
                               tt-volume.nr-pedcli     = es-ped-item-embal.nr-pedcli
                               tt-volume.nr-sequencia  = es-ped-item-embal.nr-sequencia
                               tt-volume.nr-seq-embarq = es-ped-item-embal.nr-seq-embarq                               
                               tt-volume.nr-embalagem  = es-ped-item-embal.nr-embalagem
                               tt-volume.cdd-embarq    = es-ped-item-embal.cdd-embarq.
                               
                        ASSIGN tt-volume.cubagem  = (es-ped-item-embal.comprimento / 1000) * (es-ped-item-embal.largura / 1000) * (es-ped-item-embal.altura / 1000)
                               tt-volume.peso-liq = es-ped-item-embal.peso-liq                                             
                               tt-volume.peso-bru = es-ped-item-embal.peso-bru.
                               
                        FOR EACH b-es-ped-item-separ WHERE
                                 b-es-ped-item-separ.nome-abrev   = es-ped-item-embal.nome-abrev   AND 
                                 b-es-ped-item-separ.nr-pedcli    = es-ped-item-embal.nr-pedcli    AND
                                 b-es-ped-item-separ.nr-embalagem = es-ped-item-embal.nr-embalagem NO-LOCK:
                            
                            ASSIGN tt-volume.qt-separada = tt-volume.qt-separada + b-es-ped-item-separ.qt-separada.
                       
                        END.       
         
                    END.
                    
                   ASSIGN tt-volume.espec-emb = es-ped-item-embal.espec-emb
                          tt-volume.situacao  = tt-item-embalado.situacao.

                   IF LAST-OF (es-ped-item-separ.nr-embalagem) THEN DO:

                       FIND FIRST tt-totais WHERE
                                  tt-totais.nome-abrev    = ped-item.nome-abrev             AND
                                  tt-totais.nr-pedcli     = ped-item.nr-pedcli              AND
                                  tt-totais.nr-sequencia  = 0                               AND
                                  tt-totais.nr-ord-prod   = 0                               AND
                                  tt-totais.nr-seq-embarq = es-ped-item-embal.nr-seq-embarq AND
                                  tt-totais.situacao      = tt-item-embalado.situacao       NO-ERROR.
                       IF NOT AVAIL tt-totais THEN DO:
                       
                           CREATE tt-totais.
                           ASSIGN tt-totais.nome-abrev    = ped-item.nome-abrev
                                  tt-totais.nr-pedcli     = ped-item.nr-pedcli
                                  tt-totais.nr-sequencia  = 0
                                  tt-totais.nr-ord-prod   = 0
                                  tt-totais.nr-seq-embarq = es-ped-item-embal.nr-seq-embarq
                                  tt-totais.situacao      = tt-item-embalado.situacao.
                                  
                       END.
                       
                       CASE es-ped-item-embal.espec-emb:
                       
                           WHEN "AM" THEN
                               ASSIGN tt-totais.AM = tt-totais.AM + 1.
                           WHEN "CM" THEN
                               ASSIGN tt-totais.CM = tt-totais.CM + 1.
                           WHEN "CP" THEN
                               ASSIGN tt-totais.CP = tt-totais.CP + 1.
                           WHEN "CX" THEN
                               ASSIGN tt-totais.CX = tt-totais.CX + 1.
                           WHEN "EN" THEN
                               ASSIGN tt-totais.EN = tt-totais.EN + 1.
                           WHEN "GR" THEN
                               ASSIGN tt-totais.GR = tt-totais.GR + 1.
                           WHEN "PA" THEN
                               ASSIGN tt-totais.PA = tt-totais.PA + 1.
                           WHEN "BO" THEN
                               ASSIGN tt-totais.PA = tt-totais.BO + 1.
                           WHEN "OU" THEN
                               ASSIGN tt-totais.AM = tt-totais.OU + 1.
    
                       END CASE.
    
                       ASSIGN tt-totais.cubagem  = tt-totais.cubagem + tt-item-embalado.cubagem
                              tt-totais.peso-liq = tt-totais.peso-liq + tt-item-embalado.peso-liq
                              tt-totais.peso-bru = tt-totais.peso-bru + tt-item-embalado.peso-bru.
                               
                    END.           

                    RELEASE tt-item-embalado-agrup.
    
                END.

            END.
            ELSE DO:
            
                FOR EACH ord-prod WHERE
                         ord-prod.nome-abrev   =  ped-item.nome-abrev        AND
                         ord-prod.nr-pedido    =  ped-item.nr-pedcli         AND
                         ord-prod.nr-sequencia =  ped-item.nr-sequencia      AND
                         ord-prod.nr-ord-prod  >= tt-param.nr-ord-prod-ini AND 
                         ord-prod.nr-ord-prod  <= tt-param.nr-ord-prod-fim AND 
                            (ord-prod.nr-linha = 23 OR
                             ord-prod.nr-linha = 24 OR
                             ord-prod.nr-linha = 33 OR
                             ord-prod.nr-linha = 34 OR 
                             ord-prod.nr-linha = 6 )
                         NO-LOCK,
                    FIRST b2-item WHERE
                          b2-item.it-codigo = ord-prod.it-codigo NO-LOCK,
                    EACH es-reservas-fat WHERE 
                         es-reservas-fat.nr-ord-prod = ord-prod.nr-ord-prod NO-LOCK,
                    FIRST reservas WHERE 
                          reservas.nr-ord-prod = es-reservas-fat.nr-ord-prod AND
                          reservas.it-codigo   = es-reservas-fat.it-codigo   AND
                          reservas.item-pai    = es-reservas-fat.item-pai    NO-LOCK,
                    FIRST es-ped-item-embal WHERE
                          es-ped-item-embal.nome-abrev   = es-reservas-fat.nome-abrev   AND
                          es-ped-item-embal.nr-pedcli    = es-reservas-fat.nr-pedcli    AND
                          es-ped-item-embal.nr-embalagem = es-reservas-fat.nr-embalagem EXCLUSIVE-LOCK,
                    FIRST B-ITEM WHERE 
                          B-ITEM.it-codigo = es-reservas-fat.it-codigo NO-LOCK
                          BREAK BY es-reservas-fat.nr-embalagem:
                          
                                      
                    RUN pi-acompanhar IN h-acomp (INPUT "Processando Dados: " + reservas.it-codigo).
                    
                    
                    /*AGRUPAR*/
                    IF CAN-FIND (FIRST b-es-reservas-fat WHERE
                                       b-es-reservas-fat.nr-ord-prod   = es-reservas-fat.nr-ord-prod   AND 
                                       b-es-reservas-fat.it-codigo     = es-reservas-fat.it-codigo     AND
                                       b-es-reservas-fat.nr-embalagem <> es-reservas-fat.nr-embalagem) THEN DO:

                        ASSIGN i-situacao = es-ped-item-embal.situacao.
                        
                        FOR FIRST es-pre-embarque-vol WHERE
                                  es-pre-embarque-vol.nome-abrev    = es-ped-item-embal.nome-abrev      AND
                                  es-pre-embarque-vol.nr-pedcli     = es-ped-item-embal.nr-pedcli       AND
                                  es-pre-embarque-vol.nr-embalagem  = es-ped-item-embal.nr-embalagem    NO-LOCK:
                                  
                                 
                            ASSIGN i-situacao = 3.
                                  
                        END.                        
                        
                        FIND FIRST tt-item-embalado-agrup WHERE
                                   tt-item-embalado-agrup.nr-ord-prod   = es-reservas-fat.nr-ord-prod         AND
                                   tt-item-embalado-agrup.it-codigo     = es-reservas-fat.it-codigo           AND
                                   tt-item-embalado-agrup.nr-seq-embarq = es-ped-item-embal.nr-seq-embarq AND 
                                   tt-item-embalado-agrup.situacao      = i-situacao                      AND 
                                   tt-item-embalado-agrup.espec-emb     = es-ped-item-embal.espec-emb     AND
                                   //tt-item-embalado-agrup.qt-separada   = es-reservas-fat.qt-separada   AND
                                   tt-item-embalado-agrup.dimensao      = STRING(es-ped-item-embal.comprimento) + " x " + STRING(es-ped-item-embal.largura) + " x " + STRING(es-ped-item-embal.altura)
                                   NO-ERROR.

                        IF NOT AVAIL tt-item-embalado-agrup THEN DO:
                            CREATE tt-item-embalado-agrup.
                            ASSIGN tt-item-embalado-agrup.nr-ord-prod   = es-reservas-fat.nr-ord-prod
                                   tt-item-embalado-agrup.it-codigo     = es-reservas-fat.it-codigo
                                   tt-item-embalado-agrup.nr-seq-embarq = es-ped-item-embal.nr-seq-embarq
                                   tt-item-embalado-agrup.nr-embalagem  = es-reservas-fat.nr-embalagem
                                   tt-item-embalado-agrup.situacao      = i-situacao
                                   tt-item-embalado-agrup.espec-emb     = es-ped-item-embal.espec-emb
                                   //tt-item-embalado-agrup.qt-separada   = es-reservas-fat.qt-separada
                                   tt-item-embalado-agrup.dimensao      = STRING(es-ped-item-embal.comprimento) + " x " + STRING(es-ped-item-embal.largura) + " x " + STRING(es-ped-item-embal.altura).

                        END.
                        
                        ASSIGN i-nr-embalagem = tt-item-embalado-agrup.nr-embalagem.
                        
                        IF NOT tt-item-embalado-agrup.c-volumes MATCHES "*" + STRING(es-reservas-fat.nr-embalagem) + "*"  THEN DO:
                        
                            IF tt-item-embalado-agrup.c-volumes-ini = "" THEN
                                tt-item-embalado-agrup.c-volumes-ini = STRING(es-reservas-fat.nr-embalagem).
    
                            IF es-reservas-fat.nr-embalagem - 1 = tt-item-embalado-agrup.ult-embalagem THEN 
                                tt-item-embalado-agrup.c-volumes-fim = " a " + STRING(es-reservas-fat.nr-embalagem).
                            
                            IF es-reservas-fat.nr-embalagem - 1          <> tt-item-embalado-agrup.ult-embalagem AND 
                               tt-item-embalado-agrup.ult-embalagem <> 0                                     THEN
                                ASSIGN tt-item-embalado-agrup.c-volumes-ini = tt-item-embalado-agrup.c-volumes-ini + tt-item-embalado-agrup.c-volumes-fim + ", " + STRING(es-reservas-fat.nr-embalagem)
                                       tt-item-embalado-agrup.c-volumes-fim = "".

                            ASSIGN tt-item-embalado-agrup.c-volumes     = tt-item-embalado-agrup.c-volumes-ini + tt-item-embalado-agrup.c-volumes-fim
                                   tt-item-embalado-agrup.ult-embalagem = es-reservas-fat.nr-embalagem.

                            ASSIGN tt-item-embalado-agrup.qtd-volumes = tt-item-embalado-agrup.qtd-volumes + 1
                                   tt-item-embalado-agrup.cubagem     = tt-item-embalado-agrup.cubagem + ((es-ped-item-embal.comprimento / 1000) * (es-ped-item-embal.largura / 1000) * (es-ped-item-embal.altura / 1000))
                                   tt-item-embalado-agrup.peso-liq    = tt-item-embalado-agrup.peso-liq + es-ped-item-embal.peso-liq
                                   tt-item-embalado-agrup.peso-bru    = tt-item-embalado-agrup.peso-bru + es-ped-item-embal.peso-bru.

                        END. 
                    END.
                    ELSE
                        ASSIGN i-nr-embalagem = es-reservas-fat.nr-embalagem.

                      
                        
                    FIND FIRST tt-item-embalado WHERE
                               tt-item-embalado.nome-abrev   = ped-item.nome-abrev      AND   
                               tt-item-embalado.nr-pedcli    = ped-item.nr-pedcli       AND   
                               tt-item-embalado.nr-sequencia = ped-item.nr-sequencia    AND   
                               tt-item-embalado.nr-ord-prod  = ord-prod.nr-ord-prod     AND   
                               tt-item-embalado.it-codigo    = reservas.it-codigo       AND   
                               tt-item-embalado.nr-embalagem = i-nr-embalagem           NO-ERROR.
                    IF NOT AVAIL tt-item-embalado THEN DO:
                    
                   
                        CREATE tt-item-embalado.
                        ASSIGN tt-item-embalado.nome-abrev   = ped-item.nome-abrev  
                               tt-item-embalado.nr-pedcli    = ped-item.nr-pedcli   
                               tt-item-embalado.nr-sequencia = ped-item.nr-sequencia
                               tt-item-embalado.nr-ord-prod  = ord-prod.nr-ord-prod
                               tt-item-embalado.it-codigo    = reservas.it-codigo
                               tt-item-embalado.nr-embalagem = i-nr-embalagem.

                    END.

                    ASSIGN tt-item-embalado.cdd-embarq    = es-ped-item-embal.cdd-embarq
                           tt-item-embalado.nr-seq-embarq = es-ped-item-embal.nr-seq-embarq                  
                           tt-item-embalado.no-ab-reppri  = ped-venda.no-ab-reppri
                           tt-item-embalado.dt-entrega    = ped-item.dt-entrega
                           tt-item-embalado.nome-emit     = STRING(emitente.cod-emitente) + " - " + emitente.nome-emit
                           tt-item-embalado.desc-item     = b-item.desc-item
                           tt-item-embalado.un            = b-item.un
                           tt-item-embalado.quant-orig    = tt-item-embalado.quant-orig  + reservas.quant-orig
                           tt-item-embalado.qt-separada   = tt-item-embalado.qt-separada + es-reservas-fat.qt-separada
                           tt-item-embalado.qt-ordem      = ord-prod.qt-ordem
                           tt-item-embalado.c-situacao    = {ininc/i01in271.i 04 ord-prod.estado}
                           tt-item-embalado.item-pai      = ord-prod.it-codigo
                           tt-item-embalado.desc-item-pai = b2-item.desc-item
                           tt-item-embalado.situacao      = es-ped-item-embal.situacao
                           tt-item-embalado.dimensao      = STRING(es-ped-item-embal.comprimento) + " x " + STRING(es-ped-item-embal.largura) + " x " + STRING(es-ped-item-embal.altura)
                           tt-item-embalado.espec-emb     = es-ped-item-embal.espec-emb.
                           
                           


                    IF AVAIL tt-item-embalado-agrup THEN 
                        ASSIGN tt-item-embalado.c-volumes   = tt-item-embalado-agrup.c-volumes
                               tt-item-embalado.qtd-volumes = tt-item-embalado-agrup.qtd-volumes
                               tt-item-embalado.cubagem     = tt-item-embalado-agrup.cubagem
                               tt-item-embalado.peso-liq    = tt-item-embalado-agrup.peso-liq
                               tt-item-embalado.peso-bru    = tt-item-embalado-agrup.peso-bru.
                    ELSE
                        ASSIGN tt-item-embalado.c-volumes   = STRING(tt-item-embalado.nr-embalagem)
                               tt-item-embalado.qtd-volumes = 1
                               tt-item-embalado.cubagem     = (es-ped-item-embal.comprimento / 1000) * (es-ped-item-embal.largura / 1000) * (es-ped-item-embal.altura / 1000)
                               tt-item-embalado.peso-liq    = es-ped-item-embal.peso-liq
                               tt-item-embalado.peso-bru    = es-ped-item-embal.peso-bru.

                    IF tt-param.idioma <> "Portugues" THEN DO:      
                           
                        FIND FIRST exportacao-traduc-item WHERE 
                                   exportacao-traduc-item.it-codigo  = reservas.it-codigo AND 
                                   exportacao-traduc-item.cod-idioma = tt-param.idioma    NO-LOCK NO-ERROR.
                        IF AVAIL exportacao-traduc-item THEN
                            ASSIGN tt-item-embalado.desc-item = exportacao-traduc-item.tr-desc-item.       
                            
                        FIND FIRST exportacao-trad-tab-unidade WHERE 
                                   exportacao-trad-tab-unidade.un         = B-ITEM.un         AND 
                                   exportacao-trad-tab-unidade.cod-idioma = tt-param.idioma NO-LOCK NO-ERROR.   
                        IF AVAIL exportacao-trad-tab-unidade THEN 
                            ASSIGN tt-item-embalado.un = exportacao-trad-tab-unidade.tr-un.    
                            
                    END.       
                            
                    FOR FIRST es-pre-embarque-vol WHERE
                              es-pre-embarque-vol.nome-abrev    = es-ped-item-embal.nome-abrev      AND
                              es-pre-embarque-vol.nr-pedcli     = es-ped-item-embal.nr-pedcli       AND
                              es-pre-embarque-vol.nr-embalagem  = es-ped-item-embal.nr-embalagem  NO-LOCK:                                    
                        ASSIGN tt-item-embalado.situacao = 3.
                               
                    END.
                    
                    FOR FIRST es-embarque-fat WHERE
                              es-embarque-fat.cdd-embarq = es-ped-item-embal.cdd-embarq NO-LOCK:
                              
                        ASSIGN tt-item-embalado.cod-anexo = es-embarque-fat.cod-anexo.

                    END.

                    FIND FIRST tt-volume WHERE
                               tt-volume.nome-abrev    = es-ped-item-embal.nome-abrev    AND
                               tt-volume.nr-pedcli     = es-ped-item-embal.nr-pedcli     AND
                               tt-volume.nr-sequencia  = es-ped-item-embal.nr-sequencia  AND
                               tt-volume.nr-ord-prod   = es-ped-item-embal.nr-ord-prod   AND
                               tt-volume.nr-seq-embarq = es-ped-item-embal.nr-seq-embarq AND
                               tt-volume.nr-embalagem  = es-ped-item-embal.nr-embalagem  and
                               tt-volume.cdd-embarq    = es-ped-item-embal.cdd-embarq NO-ERROR.
                    IF NOT AVAIL tt-volume THEN DO:
        
                        CREATE tt-volume.
                        ASSIGN tt-volume.nome-abrev    = es-ped-item-embal.nome-abrev
                               tt-volume.nr-pedcli     = es-ped-item-embal.nr-pedcli
                               tt-volume.nr-sequencia  = es-ped-item-embal.nr-sequencia
                               tt-volume.nr-ord-prod   = es-ped-item-embal.nr-ord-prod
                               tt-volume.nr-seq-embarq = es-ped-item-embal.nr-seq-embarq                               
                               tt-volume.nr-embalagem  = es-ped-item-embal.nr-embalagem
                               tt-volume.cdd-embarq    = es-ped-item-embal.cdd-embarq.
                               
                        ASSIGN tt-volume.cubagem  = (es-ped-item-embal.comprimento / 1000) * (es-ped-item-embal.largura / 1000) * (es-ped-item-embal.altura / 1000)
                               tt-volume.peso-liq = es-ped-item-embal.peso-liq                                             
                               tt-volume.peso-bru = es-ped-item-embal.peso-bru.
                               
                        FOR EACH b-es-ped-item-separ WHERE
                                 b-es-ped-item-separ.nome-abrev   = es-ped-item-embal.nome-abrev   AND 
                                 b-es-ped-item-separ.nr-pedcli    = es-ped-item-embal.nr-pedcli    AND
                                 b-es-ped-item-separ.nr-embalagem = es-ped-item-embal.nr-embalagem NO-LOCK:
                            
                            ASSIGN tt-volume.qt-separada = tt-volume.qt-separada + b-es-ped-item-separ.qt-separada.
                       
                        END.       
         
                    END.
        
                    ASSIGN tt-volume.espec-emb = es-ped-item-embal.espec-emb                            
                           tt-volume.situacao  = tt-item-embalado.situacao.

                    IF LAST-OF (es-reservas-fat.nr-embalagem) THEN DO:
                    
                        FIND FIRST tt-totais WHERE
                                   tt-totais.nome-abrev    = ped-item.nome-abrev             AND
                                   tt-totais.nr-pedcli     = ped-item.nr-pedcli              AND
                                   tt-totais.nr-sequencia  = ped-item.nr-sequencia           AND
                                   tt-totais.nr-ord-prod   = ord-prod.nr-ord-prod            AND
                                   tt-totais.nr-seq-embarq = es-ped-item-embal.nr-seq-embarq AND
                                   tt-totais.situacao      = tt-item-embalado.situacao       NO-ERROR.
                        IF NOT AVAIL tt-totais THEN DO:
                        
                            CREATE tt-totais.
                            ASSIGN tt-totais.nome-abrev    = ped-item.nome-abrev
                                   tt-totais.nr-pedcli     = ped-item.nr-pedcli
                                   tt-totais.nr-sequencia  = ped-item.nr-sequencia
                                   tt-totais.nr-ord-prod   = ord-prod.nr-ord-prod
                                   tt-totais.nr-seq-embarq = es-ped-item-embal.nr-seq-embarq
                                   tt-totais.situacao      = tt-item-embalado.situacao.
                                   
                        END.
                        
                        CASE es-ped-item-embal.espec-emb:
    
                            WHEN "AM" THEN
                                ASSIGN tt-totais.AM = tt-totais.AM + 1.
                            WHEN "CM" THEN
                                ASSIGN tt-totais.CM = tt-totais.CM + 1.
                            WHEN "CP" THEN
                                ASSIGN tt-totais.CP = tt-totais.CP + 1.
                            WHEN "CX" THEN
                                ASSIGN tt-totais.CX = tt-totais.CX + 1.
                            WHEN "EN" THEN
                                ASSIGN tt-totais.EN = tt-totais.EN + 1.
                            WHEN "GR" THEN
                                ASSIGN tt-totais.GR = tt-totais.GR + 1.
                            WHEN "PA" THEN
                                ASSIGN tt-totais.PA = tt-totais.PA + 1.
                            WHEN "OU" THEN
                                ASSIGN tt-totais.AM = tt-totais.OU + 1.
    
                        END CASE.
    
                        ASSIGN tt-totais.cubagem  = tt-totais.cubagem + tt-item-embalado.cubagem
                               tt-totais.peso-liq = tt-totais.peso-liq + tt-item-embalado.peso-liq
                               tt-totais.peso-bru = tt-totais.peso-bru + tt-item-embalado.peso-bru.
                               
                    END.
                    
                    FOR FIRST embarque WHERE
                              embarque.cdd-embarq = es-ped-item-embal.cdd-embarq NO-LOCK:
                              
                        ASSIGN tt-item-embalado.motorista  = embarque.motorista     
                               tt-item-embalado.placa      = embarque.placa
                               tt-item-embalado.transporte = embarque.nome-transp
                               tt-item-embalado.dt-embarq  = embarque.dt-embarque.
                               
                    END.           

                    RELEASE tt-item-embalado-agrup.

                END.

            END.

        END.

    END.

END.

/* ==================== RELATORIO DE NAO EMBARCADOS (i-relatorio = 2) ==================== */

IF so-volumes  = NO AND 
   i-relatorio = 2   AND 
   tt-param.idioma = "Portugues" THEN DO:
   
   chexcelappl:VISIBLE   = FALSE.
    
    ASSIGN FILE-INFO:FILE-NAME  = "esp/escpft4006-nao-embarcados.xls" 
           c-arquivo            = session:temp-directory + "esft4006-nao-embarcados-" + STRING(DAY(TODAY)) + "-" + STRING(MONTH(TODAY)) + "-" + string(year(today)) + "-" + STRING(TIME) + ".xls".
           
    OS-COPY VALUE (FILE-INFO:FULL-PATHNAME) VALUE (c-arquivo).

    ASSIGN chWorkbook = chexcelappl:Workbooks:ADD(c-arquivo).

    // Escreve na planilha 1 
    ASSIGN chWorkSheet = chexcelappl:Sheets:Item(1)
           cell        = chworkbook:activesheet.
           
    ASSIGN  chexcelappl:Calculation          = -4135
            chexcelappl:ScreenUpdating       = FALSE.

    FOR EACH tt-item-embalado WHERE 
             tt-item-embalado.situacao < 3 NO-LOCK,
        FIRST item WHERE
              item.it-codigo = tt-item-embalado.it-codigo NO-LOCK
        BREAK BY tt-item-embalado.nr-pedcli
              BY tt-item-embalado.nr-ord-prod
              BY tt-item-embalado.nr-embalagem
              BY tt-item-embalado.it-codigo
              :

        RUN pi-acompanhar IN h-acomp (INPUT "Gerando Excel: " + tt-item-embalado.it-codigo).

        IF FIRST-OF(tt-item-embalado.nr-ord-prod) THEN DO:

            chexcelappl:Sheets:ITEM("Modelo"):Activate().
            chexcelappl:Sheets:ITEM("Modelo"):Select().
            chexcelappl:Sheets:ITEM("Modelo"):COPY(chexcelappl:Sheets:ITEM(chexcelappl:Sheets:COUNT)).
            IF LC(cOffice) = 'libreoffice' THEN DO:
                chexcelappl:Sheets:ITEM(chexcelappl:Sheets:COUNT):Select().
                chWorkSheet = chexcelappl:Sheets:ITEM(chexcelappl:Sheets:COUNT).
            END.
            ELSE DO:
                chexcelappl:Sheets:ITEM(chexcelappl:Sheets:COUNT - 1):Select().
                chWorkSheet = chexcelappl:Sheets:ITEM(chexcelappl:Sheets:COUNT - 1).
            END.
            chWorkSheet:NAME = "OP " + STRING(tt-item-embalado.nr-ord-prod).
            cell = chworkbook:activesheet.

            ASSIGN chexcelappl:Range("E7") :value = tt-item-embalado.nr-pedcli    
                   chexcelappl:Range("Q7") :value = tt-item-embalado.no-ab-reppri 
                   chexcelappl:Range("AH7"):value = STRING(tt-item-embalado.dt-entrega)    
                   chexcelappl:Range("E8") :value = tt-item-embalado.nome-emit     
                   chexcelappl:Range("E9") :value = STRING(tt-item-embalado.nr-ord-prod)   
                   chexcelappl:Range("O9") :value = tt-item-embalado.c-situacao    
                   chexcelappl:Range("AH9"):value = STRING(tt-item-embalado.qt-ordem)      
                   chexcelappl:Range("E10"):value = tt-item-embalado.item-pai      
                   chexcelappl:Range("S10"):value = tt-item-embalado.desc-item-pai.

            ASSIGN i-linha = 13.

        END.

        IF FIRST-OF(tt-item-embalado.nr-embalagem) THEN DO:

            IF i-linha > 13 THEN DO:

                DO i-cont = 1 TO 4:
                    cell:rows(string(i-linha) + ":" + string(i-linha)):INSERT(-4121).
                END.

                chexcelappl:Range("A11:AL11"):Select().
                chexcelappl:Range("A11:AL11"):COPY().
                chexcelappl:Range("A" + string(i-linha)):Select().
                chexcelappl:ActiveSheet:PASTE().

                ASSIGN i-linha = i-linha + 1.
                
                chexcelappl:Range("A12:AL14"):Select().
                chexcelappl:Range("A12:AL14"):COPY().
                chexcelappl:Range("A" + string(i-linha)):Select().
                chexcelappl:ActiveSheet:PASTE().

                ASSIGN i-linha = i-linha + 1.
                
            END.

            cell:range("Q" + string(i-linha) + ":" + "AI" + string(i-linha)):numberFormat = "@".

            ASSIGN chexcelappl:Range("A"  + string(i-linha)):VALUE  = STRING(tt-item-embalado.qtd-volumes)
                   chexcelappl:Range("E"  + string(i-linha)):VALUE  = tt-item-embalado.espec-emb
                   chexcelappl:Range("G"  + string(i-linha)):VALUE  = tt-item-embalado.dimensao
                   chexcelappl:Range("Q"  + string(i-linha)):VALUE  = TRIM(STRING(tt-item-embalado.cubagem,">>>,>>>,>>>,>>9.99"))   
                   chexcelappl:Range("V"  + string(i-linha)):VALUE  = TRIM(STRING(tt-item-embalado.c-volumes))
                   chexcelappl:Range("AE" + string(i-linha)):VALUE  = TRIM(STRING(tt-item-embalado.peso-bru,">>>,>>>,>>>,>>9.99"))  
                   chexcelappl:Range("AI" + string(i-linha)):VALUE  = TRIM(STRING(tt-item-embalado.peso-liq,">>>,>>>,>>>,>>9.99")). 

            ASSIGN i-altura = 15 * roundup(LENGTH(tt-item-embalado.c-volumes) / 24).

            ASSIGN chexcelappl:range("A" + STRING(i-linha) + ":" + "A" + STRING(i-linha)) :RowHeight = i-altura 
                   chexcelappl:range("V" + STRING(i-linha) + ":" + "V" + STRING(i-linha)) :WrapText  = TRUE.

            ASSIGN i-linha = i-linha + 2.
            
        END.
        
        IF i-linha > 15 THEN DO:
            cell:rows(string(i-linha) + ":" + string(i-linha)):INSERT(-4121).
            chexcelappl:Range("A15:AL15"):Select().
            chexcelappl:Range("A15:AL15"):COPY().
            chexcelappl:Range("A" + string(i-linha)):Select().
            chexcelappl:ActiveSheet:PASTE().
        END.
        
        cell:range("AE" + string(i-linha) + ":" + "AI" + string(i-linha)):numberFormat = "@".
        
        ASSIGN chexcelappl:Range("A"   + string(i-linha)):VALUE  = TRIM(STRING(tt-item-embalado.qt-separada,">>>,>>>,>>>,>>9.99"))
               chexcelappl:Range("E"   + string(i-linha)):VALUE  = tt-item-embalado.un
               chexcelappl:Range("G"   + string(i-linha)):VALUE  = tt-item-embalado.it-codigo
               chexcelappl:Range("N"   + string(i-linha)):VALUE  = tt-item-embalado.desc-item
               chexcelappl:Range("AE"  + string(i-linha)):VALUE  = TRIM(STRING(item.peso-liq,">>>,>>>,>>>,>>9.99")) 
               chexcelappl:Range("AI"  + string(i-linha)):VALUE  = TRIM(STRING(item.peso-liq * tt-item-embalado.qt-separada,">>>,>>>,>>>,>>9.99")).

        ASSIGN i-linha = i-linha + 1.

        IF LAST-OF(tt-item-embalado.nr-ord-prod) THEN DO:
        
            ASSIGN d-cubagem  = 0
                   d-peso-bru = 0
                   d-peso-liq = 0.
                   
            ASSIGN i-AM    = 0
                   i-CX    = 0
                   i-CM    = 0
                   i-CP    = 0
                   i-EN    = 0
                   i-GR    = 0
                   i-PA    = 0
                   i-BO    = 0
                   i-OU    = 0.        
        
            FOR EACH tt-volume WHERE
                     tt-volume.nome-abrev    = tt-item-embalado.nome-abrev   AND
                     tt-volume.nr-pedcli     = tt-item-embalado.nr-pedcli    AND
                     tt-volume.nr-ord-prod   = tt-item-embalado.nr-ord-prod  AND
                     tt-volume.situacao      < 3                             NO-LOCK
                     BREAK BY tt-volume.nr-embalagem:
                     
                CASE tt-volume.espec-emb:
                    WHEN "AM" THEN ASSIGN i-AM = i-AM + 1.
                    WHEN "CM" THEN ASSIGN i-CM = i-CM + 1.
                    WHEN "CP" THEN ASSIGN i-CP = i-CP + 1.
                    WHEN "CX" THEN ASSIGN i-CX = i-CX + 1.
                    WHEN "EN" THEN ASSIGN i-EN = i-EN + 1.
                    WHEN "GR" THEN ASSIGN i-GR = i-GR + 1.
                    WHEN "PA" THEN ASSIGN i-PA = i-PA + 1.
                    WHEN "BO" THEN ASSIGN i-BO = i-BO + 1.
                    WHEN "OU" THEN ASSIGN i-OU = i-OU + 1.
                END CASE.
                
                ASSIGN d-cubagem  = d-cubagem  + tt-volume.cubagem
                       d-peso-bru = d-peso-bru + tt-volume.peso-bru
                       d-peso-liq = d-peso-liq + tt-volume.peso-liq. 
                
            END.
            
            ASSIGN i-linha = i-linha + 2.

            cell:range("AA" + string(i-linha) + ":" + "AI" + string(i-linha)):numberFormat = "@".
            
            ASSIGN chexcelappl:Range("AA" + string(i-linha)):VALUE  = TRIM(STRING(d-cubagem,">>>,>>>,>>>,>>9.99"))   
                   chexcelappl:Range("AE" + string(i-linha)):VALUE  = TRIM(STRING(d-peso-bru,">>>,>>>,>>>,>>9.99"))  
                   chexcelappl:Range("AI" + string(i-linha)):VALUE  = TRIM(STRING(d-peso-liq,">>>,>>>,>>>,>>9.99")). 
    
            ASSIGN i-linha = i-linha + 3.
    
            ASSIGN chexcelappl:Range("A"  + string(i-linha)):VALUE  = STRING(i-AM)
                   chexcelappl:Range("E"  + string(i-linha)):VALUE  = STRING(i-CX)
                   chexcelappl:Range("I"  + string(i-linha)):VALUE  = STRING(i-CM)
                   chexcelappl:Range("N"  + string(i-linha)):VALUE  = STRING(i-CP)
                   chexcelappl:Range("R"  + string(i-linha)):VALUE  = STRING(i-EN)
                   chexcelappl:Range("W"  + string(i-linha)):VALUE  = STRING(i-GR)
                   chexcelappl:Range("AA" + string(i-linha)):VALUE  = STRING(i-PA)
                   chexcelappl:Range("AE" + string(i-linha)):VALUE  = STRING(i-BO)
                   chexcelappl:Range("AI" + string(i-linha)):VALUE  = STRING(i-OU).
                   
             IF tt-param.destino = 1 THEN DO:            
                chexcelappl:ActiveSheet:PrintOut() NO-ERROR.
            END.    
        
        END.

    END.
    
    chexcelappl:DisplayAlerts = FALSE.
    
    /* S¢ deleta a aba Modelo se a i-linha for maior que 0 (ou seja, se gerou abas novas) */
    IF i-linha > 0 THEN DO:
        chexcelappl:Sheets:ITEM("Modelo"):DELETE() NO-ERROR.
    END.
    
    chexcelappl:DisplayAlerts = TRUE.

    ASSIGN  chexcelappl:Calculation          = -4105
            chexcelappl:ScreenUpdating       = TRUE.

    IF tt-param.destino <> 1 THEN DO:        
                
        IF SEARCH(c-arquivo) <> ? THEN        
            OS-DELETE VALUE (c-arquivo).    
    
        chexcelappl:VISIBLE = TRUE.
        
    END.
    ELSE
        chExcelAppl:QUIT().

    IF chExcelappl <> ? THEN DELETE OBJECT chExcelappl NO-ERROR.
    IF chWorkbook <> ? THEN DELETE OBJECT chWorkbook NO-ERROR.
    IF chWorksheet <> ? THEN DELETE OBJECT chWorksheet NO-ERROR.

END.

/* ============================== RELATORIO DE EMBARCADOS (i-relatorio = 3) ============================== */

IF so-volumes  = NO AND 
   i-relatorio = 3  AND
   tt-param.idioma = "Portugues" THEN DO:
   
    chexcelappl:VISIBLE   = FALSE.    
    ASSIGN FILE-INFO:FILE-NAME  = "esp/escpft4006-embarcados.xls" /* Modelo */
           c-arquivo            = session:temp-directory + "esft4006-embarcados-" + STRING(DAY(TODAY)) + "-" + STRING(MONTH(TODAY)) + "-" + string(year(today)) + "-" + STRING(TIME) + ".xls".
    OS-DELETE VALUE (c-arquivo).            
    OS-COPY VALUE (FILE-INFO:FULL-PATHNAME) VALUE (c-arquivo).

    ASSIGN chWorkbook = chexcelappl:Workbooks:ADD(c-arquivo).

    //Escreve na planilha 1 
    ASSIGN chWorkSheet = chexcelappl:Sheets:Item(1)
           cell        = chworkbook:activesheet.
           
    ASSIGN  chexcelappl:Calculation          = -4135
            chexcelappl:ScreenUpdating       = FALSE.

    FOR EACH tt-item-embalado WHERE 
             tt-item-embalado.situacao = 3 AND 
             tt-item-embalado.cdd-embarq >= tt-param.cdd-embarq-ini AND
             tt-item-embalado.cdd-embarq <= tt-param.cdd-embarq-fim NO-LOCK,
        FIRST item WHERE
              item.it-codigo = tt-item-embalado.it-codigo NO-LOCK
        BREAK BY tt-item-embalado.nr-pedcli
              BY tt-item-embalado.nr-ord-prod
              BY tt-item-embalado.nr-seq-embarq
              BY tt-item-embalado.nr-embalagem
              BY tt-item-embalado.it-codigo:

        RUN pi-acompanhar IN h-acomp (INPUT "Gerando Excel: " + tt-item-embalado.it-codigo).

        IF FIRST-OF(tt-item-embalado.nr-seq-embarq) THEN DO:
        
            chexcelappl:Range("A1"):Select().

            chexcelappl:Sheets:ITEM("Modelo"):Activate().
            chexcelappl:Sheets:ITEM("Modelo"):Select().
            chexcelappl:Sheets:ITEM("Modelo"):COPY(chexcelappl:Sheets:ITEM(chexcelappl:Sheets:COUNT)).
            IF LC(cOffice) = 'libreoffice' THEN DO:
                chexcelappl:Sheets:ITEM(chexcelappl:Sheets:COUNT):Select().
                chWorkSheet = chexcelappl:Sheets:ITEM(chexcelappl:Sheets:COUNT).
            END.
            ELSE DO:
                chexcelappl:Sheets:ITEM(chexcelappl:Sheets:COUNT - 1):Select().
                chWorkSheet = chexcelappl:Sheets:ITEM(chexcelappl:Sheets:COUNT - 1).
            END.
            chWorkSheet:NAME = "OP " + STRING(tt-item-embalado.nr-ord-prod) + " Seq " + STRING(tt-item-embalado.nr-seq-embarq).
            cell = chworkbook:activesheet.

            ASSIGN chexcelappl:Range("AI4"):value = STRING(tt-item-embalado.cdd-embarq)
                   chexcelappl:Range("AL4"):value = STRING(tt-item-embalado.nr-seq-embarq)
                   chexcelappl:Range("AI5"):value = STRING(tt-item-embalado.cod-anexo)
                   chexcelappl:Range("E7") :value = tt-item-embalado.nr-pedcli    
                   chexcelappl:Range("Q7") :value = tt-item-embalado.no-ab-reppri 
                   chexcelappl:Range("AH7"):value = STRING(tt-item-embalado.dt-entrega)    
                   chexcelappl:Range("E8") :value = tt-item-embalado.nome-emit     
                   chexcelappl:Range("E9") :value = STRING(tt-item-embalado.nr-ord-prod)   
                   chexcelappl:Range("O9") :value = tt-item-embalado.c-situacao    
                   chexcelappl:Range("AH9"):value = STRING(tt-item-embalado.qt-ordem)      
                   chexcelappl:Range("AH9"):value = STRING(tt-item-embalado.qt-ordem)      
                   chexcelappl:Range("E10"):value = tt-item-embalado.item-pai      
                   chexcelappl:Range("S10"):value = tt-item-embalado.desc-item-pai.

            ASSIGN i-linha = 13.

        END.

        IF FIRST-OF(tt-item-embalado.nr-embalagem) THEN DO:
        
            IF i-linha > 13 THEN DO:

                DO i-cont = 1 TO 4:
                    cell:rows(string(i-linha) + ":" + string(i-linha)):INSERT(-4121).
                END.

                chexcelappl:Range("A11:AL11"):Select().
                chexcelappl:Range("A11:AL11"):COPY().
                chexcelappl:Range("A" + string(i-linha)):Select().
                chexcelappl:ActiveSheet:PASTE().

                ASSIGN i-linha = i-linha + 1.
                
                chexcelappl:Range("A12:AL14"):Select().
                chexcelappl:Range("A12:AL14"):COPY().
                chexcelappl:Range("A" + string(i-linha)):Select().
                chexcelappl:ActiveSheet:PASTE().

                ASSIGN i-linha = i-linha + 1.
                
            END.

            cell:range("AE" + string(i-linha) + ":" + "AI" + string(i-linha)):numberFormat = "@".

            ASSIGN chexcelappl:Range("A"  + string(i-linha)):VALUE  = STRING(tt-item-embalado.qtd-volumes)
                   chexcelappl:Range("E"  + string(i-linha)):VALUE  = tt-item-embalado.espec-emb
                   chexcelappl:Range("G"  + string(i-linha)):VALUE  = tt-item-embalado.dimensao
                   chexcelappl:Range("Q"  + string(i-linha)):VALUE  = TRIM(STRING(tt-item-embalado.cubagem,">>>,>>>,>>>,>>9.99"))       
                   chexcelappl:Range("V"  + string(i-linha)):VALUE  = TRIM(STRING(tt-item-embalado.c-volumes))                       
                   chexcelappl:Range("AE" + string(i-linha)):VALUE  = TRIM(STRING(tt-item-embalado.peso-bru,">>>,>>>,>>>,>>9.99"))     
                   chexcelappl:Range("AI" + string(i-linha)):VALUE  = TRIM(STRING(tt-item-embalado.peso-liq,">>>,>>>,>>>,>>9.99")).    

            ASSIGN i-altura = 15 * roundup(LENGTH(tt-item-embalado.c-volumes) / 24).

            ASSIGN chexcelappl:range("A" + STRING(i-linha) + ":" + "A" + STRING(i-linha)) :RowHeight = i-altura
                   chexcelappl:range("V" + STRING(i-linha) + ":" + "V" + STRING(i-linha)) :WrapText  = TRUE.

            ASSIGN i-linha = i-linha + 2.
            
        END.

        IF i-linha > 15 THEN DO:
            cell:rows(string(i-linha) + ":" + string(i-linha)):INSERT(-4121).
            chexcelappl:Range("A15:AL15"):Select().
            chexcelappl:Range("A15:AL15"):COPY().
            chexcelappl:Range("A" + string(i-linha)):Select().
            chexcelappl:ActiveSheet:PASTE().
        END.

        cell:range("AE" + string(i-linha) + ":" + "AI" + string(i-linha)):numberFormat = "@".

        ASSIGN chexcelappl:Range("A"   + string(i-linha)):VALUE  = TRIM(STRING(tt-item-embalado.qt-separada,">>>,>>>,>>>,>>9.99"))
               chexcelappl:Range("E"   + string(i-linha)):VALUE  = tt-item-embalado.un
               chexcelappl:Range("G"   + string(i-linha)):VALUE  = tt-item-embalado.it-codigo
               chexcelappl:Range("N"   + string(i-linha)):VALUE  = tt-item-embalado.desc-item
               chexcelappl:Range("AE"  + string(i-linha)):VALUE  = TRIM(STRING(item.peso-liq,">>>,>>>,>>>,>>9.99")) 
               chexcelappl:Range("AI"  + string(i-linha)):VALUE  = TRIM(STRING(item.peso-liq * tt-item-embalado.qt-separada,">>>,>>>,>>>,>>9.99")).

        ASSIGN i-linha = i-linha + 1.

        IF LAST-OF(tt-item-embalado.nr-seq-embarq) THEN DO:
        
            ASSIGN d-cubagem  = 0
                   d-peso-bru = 0
                   d-peso-liq = 0.
                   
            ASSIGN i-AM    = 0
                   i-CX    = 0
                   i-CM    = 0
                   i-CP    = 0
                   i-EN    = 0
                   i-GR    = 0
                   i-PA    = 0
                   i-BO    = 0
                   i-OU    = 0.        
        
            FOR EACH tt-volume WHERE
                     tt-volume.nome-abrev    = tt-item-embalado.nome-abrev    AND
                     tt-volume.nr-pedcli     = tt-item-embalado.nr-pedcli     AND
                     tt-volume.nr-ord-prod   = tt-item-embalado.nr-ord-prod   AND
                     tt-volume.nr-seq-embarq = tt-item-embalado.nr-seq-embarq AND
                     tt-volume.situacao      = 3                              NO-LOCK
                     BREAK BY tt-volume.nr-embalagem:
                     
                CASE tt-volume.espec-emb:
                    WHEN "AM" THEN ASSIGN i-AM = i-AM + 1.
                    WHEN "CM" THEN ASSIGN i-CM = i-CM + 1.
                    WHEN "CP" THEN ASSIGN i-CP = i-CP + 1.
                    WHEN "CX" THEN ASSIGN i-CX = i-CX + 1.
                    WHEN "EN" THEN ASSIGN i-EN = i-EN + 1.
                    WHEN "GR" THEN ASSIGN i-GR = i-GR + 1.
                    WHEN "PA" THEN ASSIGN i-PA = i-PA + 1. 
                    WHEN "BO" THEN ASSIGN i-BO = i-BO + 1.
                    WHEN "OU" THEN ASSIGN i-OU = i-OU + 1.
                END CASE.
                
                ASSIGN d-cubagem  = d-cubagem  + tt-volume.cubagem
                       d-peso-bru = d-peso-bru + tt-volume.peso-bru
                       d-peso-liq = d-peso-liq + tt-volume.peso-liq. 
                
            END.
            
            ASSIGN i-linha = i-linha + 2.

            cell:range("AA" + string(i-linha) + ":" + "AI" + string(i-linha)):numberFormat = "@".
            
            ASSIGN chexcelappl:Range("AA" + string(i-linha)):VALUE  = TRIM(STRING(d-cubagem,">>>,>>>,>>>,>>9.99"))   
                   chexcelappl:Range("AE" + string(i-linha)):VALUE  = TRIM(STRING(d-peso-bru,">>>,>>>,>>>,>>9.99"))  
                   chexcelappl:Range("AI" + string(i-linha)):VALUE  = TRIM(STRING(d-peso-liq,">>>,>>>,>>>,>>9.99")). 
    
            ASSIGN i-linha = i-linha + 3.

            ASSIGN chexcelappl:Range("A"  + string(i-linha)):VALUE  = STRING(i-AM)
                   chexcelappl:Range("E"  + string(i-linha)):VALUE  = STRING(i-CX)
                   chexcelappl:Range("I"  + string(i-linha)):VALUE  = STRING(i-CM)
                   chexcelappl:Range("N"  + string(i-linha)):VALUE  = STRING(i-CP)
                   chexcelappl:Range("R"  + string(i-linha)):VALUE  = STRING(i-EN)
                   chexcelappl:Range("W"  + string(i-linha)):VALUE  = STRING(i-GR)
                   chexcelappl:Range("AA" + string(i-linha)):VALUE  = STRING(i-PA)
                   chexcelappl:Range("AE" + string(i-linha)):VALUE  = STRING(i-BO)
                   chexcelappl:Range("AI" + string(i-linha)):VALUE  = STRING(i-OU).
    
            i-linha = i-linha + 2.

            ASSIGN chexcelappl:Range("E"  + string(i-linha)):VALUE  = IF tt-item-embalado.dt-embarq = ? THEN "" ELSE STRING(tt-item-embalado.dt-embarq, "99/99/9999")
                   chexcelappl:Range("L"  + string(i-linha)):VALUE  = tt-item-embalado.placa
                   chexcelappl:Range("U"  + string(i-linha)):VALUE  = tt-item-embalado.transporte
                   chexcelappl:Range("AG" + string(i-linha)):VALUE  = tt-item-embalado.motorista.
                               
            IF tt-param.destino = 1 THEN DO:            
                chexcelappl:ActiveSheet:PrintOut() NO-ERROR.
            END.       

        END.  
    END.
    
    chexcelappl:DisplayAlerts = FALSE.
    
    /* S¢ deleta a aba Modelo se a i-linha for maior que 0 (ou seja, se gerou abas novas) */
    IF i-linha > 0 THEN DO:
        chexcelappl:Sheets:ITEM("Modelo"):DELETE() NO-ERROR.
    END.
    
    chexcelappl:DisplayAlerts = TRUE.

    chexcelappl:Cells:EntireColumn:AutoFit() NO-ERROR.
    Chexcelappl:Calculation          = -4105.
    chexcelappl:ScreenUpdating       = TRUE.

    IF tt-param.destino <> 1 THEN DO:        
                
        IF SEARCH(c-arquivo) <> ? THEN        
            OS-DELETE VALUE (c-arquivo).    
            
        chexcelappl:VISIBLE = TRUE.
        
    END.
    ELSE
        chExcelAppl:QUIT().

    IF chExcelappl <> ? THEN DELETE OBJECT chExcelappl NO-ERROR.
    IF chWorkbook <> ? THEN DELETE OBJECT chWorkbook NO-ERROR.
    IF chWorksheet <> ? THEN DELETE OBJECT chWorksheet NO-ERROR.

END.

IF so-volumes  = YES THEN DO:

    ASSIGN FILE-INFO:FILE-NAME  = "esp/escpft4006-nao-embarcados-vol.xls" /* Modelo */
           c-arquivo            = session:temp-directory + "esft4006-nao-embarcados-vol-" + STRING(DAY(TODAY)) + "-" + STRING(MONTH(TODAY)) + "-" + string(year(today)) + "-" + STRING(TIME) + ".xls".
           
    OS-COPY VALUE (FILE-INFO:FULL-PATHNAME) VALUE (c-arquivo).

    ASSIGN chWorkbook = chexcelappl:Workbooks:ADD(c-arquivo).  

    ASSIGN chWorkSheet = chWorkbook:Sheets:Item(1)
           cell        = chWorkSheet.
           
    ASSIGN  chexcelappl:Calculation          = -4135
            chexcelappl:ScreenUpdating       = FALSE.
   
    FOR EACH tt-item-embalado WHERE
             tt-item-embalado.situacao > 0 AND
             tt-item-embalado.situacao < 3 NO-LOCK,
        FIRST item WHERE
              item.it-codigo = tt-item-embalado.it-codigo NO-LOCK
        BREAK BY tt-item-embalado.nr-pedcli
              BY tt-item-embalado.nr-embalagem:

        RUN pi-acompanhar IN h-acomp (INPUT "Gerando Excel: " + tt-item-embalado.it-codigo).

        IF FIRST-OF(tt-item-embalado.nr-pedcli) THEN DO:
        
            chexcelappl:Range("A1"):Select().

            chexcelappl:Sheets:ITEM("Modelo"):Activate().
            chexcelappl:Sheets:ITEM("Modelo"):Select().
            chexcelappl:Sheets:ITEM("Modelo"):COPY(chexcelappl:Sheets:ITEM(chexcelappl:Sheets:COUNT)).
            IF LC(cOffice) = 'libreoffice' THEN DO:
                chexcelappl:Sheets:ITEM(chexcelappl:Sheets:COUNT):Select().
                chWorkSheet = chexcelappl:Sheets:ITEM(chexcelappl:Sheets:COUNT).
            END.
            ELSE DO:
                chexcelappl:Sheets:ITEM(chexcelappl:Sheets:COUNT - 1):Select().
                chWorkSheet = chexcelappl:Sheets:ITEM(chexcelappl:Sheets:COUNT - 1).
            END.
            chWorkSheet:NAME = "OP " + STRING(tt-item-embalado.nr-ord-prod).
            cell = chworkbook:activesheet.

            ASSIGN chexcelappl:Range("E7") :value = tt-item-embalado.nr-pedcli    
                   chexcelappl:Range("Q7") :value = tt-item-embalado.no-ab-reppri 
                   chexcelappl:Range("AH7"):value = STRING(tt-item-embalado.dt-entrega)    
                   chexcelappl:Range("E8") :value = tt-item-embalado.nome-emit     
                   chexcelappl:Range("E9") :value = STRING(tt-item-embalado.nr-ord-prod)   
                   chexcelappl:Range("O9") :value = tt-item-embalado.c-situacao    
                   chexcelappl:Range("AH9"):value = STRING(tt-item-embalado.qt-ordem)      
                   chexcelappl:Range("E10"):value = tt-item-embalado.item-pai      
                   chexcelappl:Range("S10"):value = tt-item-embalado.desc-item-pai.

            ASSIGN codebar = fn-code128b("|00000|" + tt-item-embalado.nr-pedcli + "|0|0|").

            ASSIGN chexcelappl:Range("K6"):VALUE = codebar.

            ASSIGN i-linha = 13.

            ASSIGN i-linha    = 12
                   i-col      = 1
                   i-cont-vol = 1.
                   
            ASSIGN i-AM    = 0
                   i-CX    = 0
                   i-CM    = 0
                   i-CP    = 0
                   i-EN    = 0
                   i-GR    = 0
                   i-PA    = 0
                   i-OU    = 0.

            RELEASE es-ped-item-separ.
    
            FOR EACH tt-volume WHERE
                     tt-volume.nome-abrev = tt-item-embalado.nome-abrev AND
                     tt-volume.nr-pedcli  = tt-item-embalado.nr-pedcli  AND
                     tt-volume.situacao   < 3                               NO-LOCK
                     BREAK BY tt-volume.nr-embalagem:

                FOR FIRST es-ped-item-separ WHERE
                          es-ped-item-separ.nome-abrev   = tt-volume.nome-abrev   AND
                          es-ped-item-separ.nr-pedcli    = tt-volume.nr-pedcli    AND
                          es-ped-item-separ.nr-embalagem = tt-volume.nr-embalagem NO-LOCK,
                    FIRST b-item WHERE
                          b-item.it-codigo = es-ped-item-separ.it-codigo NO-LOCK:
                END.

                IF FIRST-OF(tt-volume.nr-embalagem) THEN DO:

                    ASSIGN i-milhar = INT(tt-volume.nr-embalagem / 1000)
                           chexcelappl:Range("A"  + string(i-linha - 1)):VALUE  = IF AVAIL es-ped-item-separ AND AVAIL b-ITEM THEN es-ped-item-separ.it-codigo + " - " + b-ITEM.desc-item ELSE ""
                           chexcelappl:Range("A"  + string(i-linha - 1) + ":AI"  + string(i-linha - 1)):MergeCells = TRUE
                           chexcelappl:Range("A"  + string(i-linha - 1) + ":AI"  + string(i-linha - 1)):font:bold  = FALSE.
                END.            
            
                IF i-cont-vol > 6                                       OR
                   i-milhar   < INT(tt-volume.nr-embalagem / 1000) THEN DO:

                    ASSIGN i-linha    = i-linha + 2
                           i-cont-vol = 1
                           i-col      = 1.

                    DO i-cont = 1 TO 3:
                        cell:rows(string(i-linha) + ":" + string(i-linha)):INSERT(0).
                    END.
    
                    ASSIGN i-linha = i-linha + 1.

                    chexcelappl:Range("A12:AL12"):Select().
                    chexcelappl:Range("A12:AL12"):COPY().
                    chexcelappl:Range("A" + string(i-linha)):Select().
                    chexcelappl:ActiveSheet:PASTE().

                    IF i-milhar < INT(tt-volume.nr-embalagem / 1000) THEN DO:

                        DO i-cont = 1 TO 1:
                            cell:rows(string(i-linha) + ":" + string(i-linha)):INSERT(0).
                        END.

                        ASSIGN chexcelappl:Range("AE" + string(i-linha - 1)):VALUE = "TOTAL PESO " + TRIM(STRING(d-total-peso-bru,">>>,>>>,>>>,>>9.99")) + "KG".
                        ASSIGN d-total-peso-bru = 0
                               i-linha  = i-linha + 1.

                        ASSIGN chexcelappl:Range("A"  + string(i-linha - 1)):VALUE  = IF AVAIL es-ped-item-separ THEN es-ped-item-separ.it-codigo + " - " + b-ITEM.desc-item ELSE ""
                               chexcelappl:Range("A"  + string(i-linha - 1) + ":AI"  + string(i-linha - 1)):MergeCells = TRUE
                               chexcelappl:Range("A"  + string(i-linha - 1) + ":AI"  + string(i-linha - 1)):font:bold  = FALSE.

                    END.

                    ASSIGN chexcelappl:Range("A"  + string(i-linha - 1) + ":" + "AL"  + string(i-linha)):interior:colorindex = 2
                           chexcelappl:Range("A"  + string(i-linha - 1) + ":" + "AL"  + string(i-linha)):font:colorindex     = 1.
                    
                    ASSIGN chexcelappl:Range("A"  + string(i-linha)):VALUE  = ""
                           chexcelappl:Range("G"  + string(i-linha)):VALUE  = ""
                           chexcelappl:Range("M"  + string(i-linha)):VALUE  = ""
                           chexcelappl:Range("S"  + string(i-linha)):VALUE  = ""
                           chexcelappl:Range("Y"  + string(i-linha)):VALUE  = ""
                           chexcelappl:Range("AE" + string(i-linha)):VALUE  = "".
                                       
                END.

                chexcelappl:Range(c-coluna[i-col]  + string(i-linha))    :VALUE = STRING(tt-volume.nr-embalagem) + "-" + tt-volume.espec-emb.
                chexcelappl:Range(c-coluna[i-col]  + string(i-linha + 1)):VALUE = TRIM(STRING(tt-volume.peso-bru,">>>,>>>,>>>,>>9.99")) + "KG".

                ASSIGN d-total-peso-bru = d-total-peso-bru + tt-volume.peso-bru.

                IF tt-volume.qt-separada = 0 THEN
                    ASSIGN chexcelappl:Range(c-coluna[i-col]  + string(i-linha)):font:bold             = true
                           chexcelappl:Range(c-coluna[i-col]  + string(i-linha)):font:colorindex      = 2
                           chexcelappl:Range(c-coluna[i-col]  + string(i-linha) + ":" + c-coluna[i-col + 10]  + string(i-linha)):interior:colorindex = 1.
                ELSE
                    ASSIGN chexcelappl:Range(c-coluna[i-col]  + string(i-linha)):font:bold             = true
                           chexcelappl:Range(c-coluna[i-col]  + string(i-linha)):font:colorindex      = 1
                           chexcelappl:Range(c-coluna[i-col]  + string(i-linha) + ":" + c-coluna[i-col + 10]  + string(i-linha)):interior:colorindex = 2.

                ASSIGN i-col      = i-col      + 1
                       i-cont-vol = i-cont-vol + 1
                       i-milhar   = INT(tt-volume.nr-embalagem / 1000).
                       
                CASE tt-volume.espec-emb:
                    WHEN "AM" THEN ASSIGN i-AM = i-AM + 1.
                    WHEN "CM" THEN ASSIGN i-CM = i-CM + 1.
                    WHEN "CP" THEN ASSIGN i-CP = i-CP + 1.
                    WHEN "CX" THEN ASSIGN i-CX = i-CX + 1.
                    WHEN "EN" THEN ASSIGN i-EN = i-EN + 1.
                    WHEN "GR" THEN ASSIGN i-GR = i-GR + 1.
                    WHEN "PA" THEN ASSIGN i-PA = i-PA + 1.
                    WHEN "BO" THEN ASSIGN i-BO = i-BO + 1.
                    WHEN "OU" THEN ASSIGN i-OU = i-OU + 1.
                END CASE.                                      
                        
            END.

            ASSIGN i-linha = i-linha + 2.

            DO i-cont = 1 TO 1:
                cell:rows(string(i-linha) + ":" + string(i-linha)):INSERT(0).
            END.

            ASSIGN chexcelappl:Range("AE" + string(i-linha )):VALUE = "TOTAL PESO " + TRIM(STRING(d-total-peso-bru,">>>,>>>,>>>,>>9.99")) + "KG".
            
            ASSIGN i-linha = i-linha + 3.
            
            ASSIGN chexcelappl:Range("A"  + string(i-linha)):VALUE  = STRING(i-AM)
                   chexcelappl:Range("E"  + string(i-linha)):VALUE  = STRING(i-CX)
                   chexcelappl:Range("I"  + string(i-linha)):VALUE  = STRING(i-CM)
                   chexcelappl:Range("N"  + string(i-linha)):VALUE  = STRING(i-CP)
                   chexcelappl:Range("R"  + string(i-linha)):VALUE  = STRING(i-EN)
                   chexcelappl:Range("W"  + string(i-linha)):VALUE  = STRING(i-GR)
                   chexcelappl:Range("AA" + string(i-linha)):VALUE  = STRING(i-PA)
                   chexcelappl:Range("AE" + string(i-linha)):VALUE  = STRING(i-BO)
                   chexcelappl:Range("AI" + string(i-linha)):VALUE  = STRING(i-OU).
                   
            IF tt-param.destino = 1 THEN DO:
                chexcelappl:Range("A1"):Select().            
                chexcelappl:ActiveSheet:PrintOut() NO-ERROR.
            END.       
        
        END.

    END.
    
    chexcelappl:DisplayAlerts = FALSE.
    
    /* S¢ deleta a aba Modelo se a i-linha for maior que 0 (ou seja, se gerou abas novas) */
    IF i-linha > 0 THEN DO:
        chexcelappl:Sheets:ITEM("Modelo"):DELETE() NO-ERROR.
    END.
    
    chexcelappl:DisplayAlerts = TRUE.

    ASSIGN  chexcelappl:Calculation          = -4105
            chexcelappl:ScreenUpdating       = TRUE.

    IF tt-param.destino <> 1 THEN DO:        
                
        IF SEARCH(c-arquivo) <> ? THEN        
            OS-DELETE VALUE (c-arquivo).    
    
        chexcelappl:VISIBLE = TRUE.
        
    END.
    ELSE
        chExcelAppl:QUIT().

    IF chExcelappl <> ? THEN DELETE OBJECT chExcelappl NO-ERROR.
    IF chWorkbook <> ? THEN DELETE OBJECT chWorkbook NO-ERROR.
    IF chWorksheet <> ? THEN DELETE OBJECT chWorksheet NO-ERROR.

END.

/* ==================== INÖCIO DO BLOCO ESPANHOL ==================== */
IF so-volumes  = NO AND 
   (i-relatorio = 2 OR i-relatorio = 3)  AND
   tt-param.idioma <> "Portugues" THEN DO:  

    IF i-relatorio = 2 THEN ASSIGN i-sit-min = 0 i-sit-max = 2.
    ELSE ASSIGN i-sit-min = 3 i-sit-max = 3.
    
    chexcelappl:VISIBLE   = FALSE.    
    ASSIGN FILE-INFO:FILE-NAME  = "esp/escpft4006-embarcadosESP.xlsx" /* Modelo */
           c-arquivo            = session:temp-directory + "esft4006-embarcados-" + STRING(DAY(TODAY)) + "-" + STRING(MONTH(TODAY)) + "-" + string(year(today)) + "-" + STRING(TIME) + ".xls".
    OS-DELETE VALUE (c-arquivo).       
    OS-COPY VALUE (FILE-INFO:FULL-PATHNAME) VALUE (c-arquivo).

    ASSIGN chWorkbook = chexcelappl:Workbooks:ADD(c-arquivo).

    ASSIGN chWorkSheet = chWorkbook:Sheets:Item(1)
           cell        = chWorkSheet.
           
    ASSIGN  chexcelappl:Calculation          = -4135
            chexcelappl:ScreenUpdating       = FALSE.
            
    FOR EACH tt-item-embalado WHERE 
             tt-item-embalado.situacao >= i-sit-min AND 
             tt-item-embalado.situacao <= i-sit-max AND 
             tt-item-embalado.cdd-embarq >= tt-param.cdd-embarq-ini AND
             tt-item-embalado.cdd-embarq <= tt-param.cdd-embarq-fim NO-LOCK,
        FIRST item WHERE
              item.it-codigo = tt-item-embalado.it-codigo NO-LOCK
        BREAK BY tt-item-embalado.cdd-embarq
              BY tt-item-embalado.nr-pedcli              
              BY tt-item-embalado.nr-ord-prod
              BY tt-item-embalado.nr-seq-embarq
              BY tt-item-embalado.nr-embalagem
              BY tt-item-embalado.it-codigo:

        RUN pi-acompanhar IN h-acomp (INPUT "Gerando Excel: " + tt-item-embalado.it-codigo).

        IF FIRST-OF(tt-item-embalado.nr-pedcli) OR FIRST-OF(tt-item-embalado.cdd-embarq) THEN DO:
        
            chexcelappl:Range("A1"):Select().

            chexcelappl:Sheets:ITEM("Modelo"):Activate().
            chexcelappl:Sheets:ITEM("Modelo"):Select().
            chexcelappl:Sheets:ITEM("Modelo"):COPY(chexcelappl:Sheets:ITEM(chexcelappl:Sheets:COUNT)).
            IF LC(cOffice) = 'libreoffice' THEN DO:
                chexcelappl:Sheets:ITEM(chexcelappl:Sheets:COUNT):Select().
                chWorkSheet = chexcelappl:Sheets:ITEM(chexcelappl:Sheets:COUNT).
            END.
            ELSE DO:
                chexcelappl:Sheets:ITEM(chexcelappl:Sheets:COUNT - 1):Select().
                chWorkSheet = chexcelappl:Sheets:ITEM(chexcelappl:Sheets:COUNT - 1).
            END.
            chWorkSheet:NAME = "Pedido_" + STRING(tt-item-embalado.nr-pedcli) + "_EMB_" + STRING(tt-item-embalado.cdd-embarq).
            cell = chworkbook:activesheet.
            
            FIND FIRST emitente WHERE emitente.nome-abrev = tt-item-embalado.nome-abrev NO-LOCK NO-ERROR.
            ASSIGN 
                 chexcelappl:Range("E8"):value = emitente.nome-emit 
                 chexcelappl:Range("E9"):value = emitente.endereco 
                 chexcelappl:Range("E10"):value = emitente.cidade + " - " + emitente.pais 
                 chexcelappl:Range("E11"):value = "".
                 
            FOR FIRST cont-emit OF emitente NO-LOCK:
                ASSIGN
                    chexcelappl:Range("E12"):value = cont-emit.nome
                    chexcelappl:Range("E13"):value = cont-emit.e-mail
                    chexcelappl:Range("E14"):value = cont-emit.telefone.
            END.
            ASSIGN i-linha = 17.
        END.

        IF FIRST-OF(tt-item-embalado.nr-embalagem) THEN DO:
        
            IF i-linha > 17 THEN DO:

                DO i-cont = 1 TO 4:   
                    cell:rows(string(i-linha) + ":" + string(i-linha)):INSERT(-4121).  
                END.

                chexcelappl:Range("A15:AL15"):Select().
                chexcelappl:Range("A15:AL15"):COPY().
                chexcelappl:Range("A" + string(i-linha)):Select().
                chexcelappl:ActiveSheet:PASTE().

                ASSIGN i-linha = i-linha + 1.
                
                chexcelappl:Range("A16:AL18"):Select().
                chexcelappl:Range("A16:AL18"):COPY().
                chexcelappl:Range("A" + string(i-linha)):Select().
                chexcelappl:ActiveSheet:PASTE().

                ASSIGN i-linha = i-linha + 1.
                
            END.

            cell:range("AE" + string(i-linha) + ":" + "AI" + string(i-linha)):numberFormat = "@".
            
            ASSIGN chexcelappl:Range("A"  + string(i-linha)):VALUE  = STRING(tt-item-embalado.qtd-volumes)
                   chexcelappl:Range("E"  + string(i-linha)):VALUE  = tt-item-embalado.espec-emb
                   chexcelappl:Range("G"  + string(i-linha)):VALUE  = tt-item-embalado.dimensao
                   chexcelappl:Range("Q"  + string(i-linha)):VALUE  = TRIM(STRING(tt-item-embalado.cubagem,">>>,>>>,>>>,>>9.99"))       
                   chexcelappl:Range("V"  + string(i-linha)):VALUE  = TRIM(STRING(tt-item-embalado.c-volumes))                       
                   chexcelappl:Range("AE" + string(i-linha)):VALUE  = TRIM(STRING(tt-item-embalado.peso-bru,">>>,>>>,>>>,>>9.99"))     
                   chexcelappl:Range("AI" + string(i-linha)):VALUE  = TRIM(STRING(tt-item-embalado.peso-liq,">>>,>>>,>>>,>>9.99")).    
              
            ASSIGN i-altura = 15 * roundup(LENGTH(tt-item-embalado.c-volumes) / 24).

            ASSIGN chexcelappl:range("A" + STRING(i-linha) + ":" + "A" + STRING(i-linha)) :RowHeight = i-altura
                   chexcelappl:range("V" + STRING(i-linha) + ":" + "V" + STRING(i-linha)) :WrapText  = TRUE.
            
            ASSIGN i-linha = i-linha + 2.
            
        END.

        IF i-linha > 19 THEN DO:
            cell:rows(string(i-linha) + ":" + string(i-linha)):INSERT(-4121).
            chexcelappl:Range("A19:AL19"):Select().
            chexcelappl:Range("A19:AL19"):COPY().
            chexcelappl:Range("A" + string(i-linha)):Select().
            chexcelappl:ActiveSheet:PASTE().
        END.
        
        cell:range("AE" + string(i-linha) + ":" + "AI" + string(i-linha)):numberFormat = "@".

        ASSIGN chexcelappl:Range("A"   + string(i-linha)):VALUE  = TRIM(STRING(tt-item-embalado.qt-separada,">>>,>>>,>>>,>>9.99"))
               chexcelappl:Range("E"   + string(i-linha)):VALUE  = tt-item-embalado.un
               chexcelappl:Range("G"   + string(i-linha)):VALUE  = tt-item-embalado.it-codigo
               chexcelappl:Range("N"   + string(i-linha)):VALUE  = tt-item-embalado.desc-item
               chexcelappl:Range("AE"  + string(i-linha)):VALUE  = TRIM(STRING(item.peso-liq,">>>,>>>,>>>,>>9.99")) 
               chexcelappl:Range("AI"  + string(i-linha)):VALUE  = TRIM(STRING(item.peso-liq * tt-item-embalado.qt-separada,">>>,>>>,>>>,>>9.99")).
            
        ASSIGN i-linha = i-linha + 1.

        /* Aqui encerra a l¢gica da aba principal sem imprimir o resumo! */
        IF LAST-OF(tt-item-embalado.nr-pedcli) OR LAST-OF(tt-item-embalado.cdd-embarq) THEN DO:
            IF tt-param.destino = 1 THEN DO:
                chexcelappl:Range("A1"):Select().            
                chexcelappl:ActiveSheet:PrintOut() NO-ERROR.
            END.       
        END.  
        
    END. /* Fim do FOR EACH da Lista de Empaque */
    
    /******* INÖCIO DA GERA€ÇO DA ABA RESUMO *******/
    chexcelappl:Sheets:ITEM(1):Select().
    chexcelappl:Sheets:ADD().
    ASSIGN
        chWorkSheet = chexcelappl:Sheets:ITEM(1)
        chWorkSheet:NAME  = "RESUMO"
        cell              = chworkbook:activesheet.   
        
    chexcelappl:Range("A1"):Select().
   
    ASSIGN d-cubagem  = 0
           d-peso-bru = 0
           d-peso-liq = 0
           i-linha    = 1.
            
    ASSIGN i-AM    = 0
           i-CX    = 0
           i-CM    = 0
           i-CP    = 0
           i-EN    = 0
           i-GR    = 0
           i-PA    = 0
           i-BO    = 0
           i-OU    = 0. 
           
    ASSIGN T-AM  = 0
           T-CX  = 0  
           T-CM  = 0
           T-CP  = 0
           T-EN  = 0
           T-GR  = 0
           T-PA  = 0
           T-BO  = 0
           T-OU  = 0 
           T-cubagem  = 0    
           T-peso-bru = 0   
           T-peso-liq = 0.   
            
    FOR EACH tt-volume WHERE tt-volume.situacao >= i-sit-min AND 
                             tt-volume.situacao <= i-sit-max AND
                             tt-volume.cdd-embarq >= tt-param.cdd-embarq-ini AND
                             tt-volume.cdd-embarq <= tt-param.cdd-embarq-fim
                             NO-LOCK BREAK BY tt-volume.nr-pedcli BY tt-volume.cdd-embarq:                
     
        CASE tt-volume.espec-emb:
            WHEN "AM" THEN ASSIGN i-AM = i-AM + 1.
            WHEN "CM" THEN ASSIGN i-CM = i-CM + 1.
            WHEN "CP" THEN ASSIGN i-CP = i-CP + 1.
            WHEN "CX" THEN ASSIGN i-CX = i-CX + 1.
            WHEN "EN" THEN ASSIGN i-EN = i-EN + 1.
            WHEN "GR" THEN ASSIGN i-GR = i-GR + 1.
            WHEN "PA" THEN ASSIGN i-PA = i-PA + 1. 
            WHEN "BO" THEN ASSIGN i-BO = i-BO + 1.
            WHEN "OU" THEN ASSIGN i-OU = i-OU + 1.
        END CASE.
        
        ASSIGN d-cubagem  = d-cubagem  + tt-volume.cubagem
               d-peso-bru = d-peso-bru + tt-volume.peso-bru
               d-peso-liq = d-peso-liq + tt-volume.peso-liq. 
               
        IF LAST-OF (tt-volume.nr-pedcli) OR last-of(tt-volume.cdd-embarq) THEN DO:
        
            ASSIGN i-linha = i-linha + 2.
            cell:range("AA" + string(i-linha) + ":" + "AI" + string(i-linha)):numberFormat = "@".

            ASSIGN 
                chexcelappl:Range("A" + string(i-linha) + ":E" + string(i-linha)):INTERIOR:ColorIndex = 4
                chexcelappl:Range("A" + string(i-linha)):VALUE  = "PEDIDO:"
                chexcelappl:Range("B" + string(i-linha)):VALUE  = tt-volume.nr-pedcli
                chexcelappl:Range("C" + string(i-linha)):VALUE  = tt-volume.nome-abrev
                chexcelappl:Range("D" + string(i-linha)):VALUE  = "EMBARQUE:"
                chexcelappl:Range("E" + string(i-linha)):VALUE  = String(tt-volume.cdd-embarq)
                
                chexcelappl:Range("G" + string(i-linha) + ":I" + string(i-linha)):INTERIOR:ColorIndex = 4
                chexcelappl:Range("G" + string(i-linha)):VALUE  = "CUBICAJE TOTAL"            
                chexcelappl:Range("H" + string(i-linha)):VALUE  = "PESO BRUTO TOTAL"
                chexcelappl:Range("I" + string(i-linha)):VALUE  = "PESO NETO TOTAL".
                
            ASSIGN i-linha = i-linha + 1.
            
            ASSIGN chexcelappl:Range("G" + string(i-linha)):VALUE  = TRIM(STRING(d-cubagem,">>>,>>>,>>>,>>9.99"))   
                   chexcelappl:Range("H" + string(i-linha)):VALUE  = TRIM(STRING(d-peso-bru,">>>,>>>,>>>,>>9.99"))  
                   chexcelappl:Range("I" + string(i-linha)):VALUE  = TRIM(STRING(d-peso-liq,">>>,>>>,>>>,>>9.99")). 

            ASSIGN i-linha = i-linha + 1.

            ASSIGN 
                chexcelappl:Range("A" + string(i-linha) + ":I" + string(i-linha)):INTERIOR:ColorIndex = 4
                chexcelappl:Range("A" + string(i-linha)):VALUE  = "AMARRADOS"
                chexcelappl:Range("B" + string(i-linha)):VALUE  = "CAJAS" 
                chexcelappl:Range("C" + string(i-linha)):VALUE  = "CAJAS DE MADERA"
                chexcelappl:Range("D" + string(i-linha)):VALUE  = "CAJAS DE CARTON"
                chexcelappl:Range("E" + string(i-linha)):VALUE  = "ENREJADOS"
                chexcelappl:Range("F" + string(i-linha)):VALUE  = "SUELTOS"
                chexcelappl:Range("G" + string(i-linha)):VALUE  = "PALLETS"
                chexcelappl:Range("H" + string(i-linha)):VALUE  = "BOBINAS"
                chexcelappl:Range("I" + string(i-linha)):VALUE  = "OTROS".
                
            ASSIGN i-linha = i-linha + 1.
            
            ASSIGN chexcelappl:Range("A" + string(i-linha)):VALUE  = STRING(i-AM)
                   chexcelappl:Range("B" + string(i-linha)):VALUE  = STRING(i-CX)
                   chexcelappl:Range("C" + string(i-linha)):VALUE  = STRING(i-CM)
                   chexcelappl:Range("D" + string(i-linha)):VALUE  = STRING(i-CP)
                   chexcelappl:Range("E" + string(i-linha)):VALUE  = STRING(i-EN)
                   chexcelappl:Range("F" + string(i-linha)):VALUE  = STRING(i-GR)
                   chexcelappl:Range("G" + string(i-linha)):VALUE  = STRING(i-PA)
                   chexcelappl:Range("H" + string(i-linha)):VALUE  = STRING(i-BO)
                   chexcelappl:Range("I" + string(i-linha)):VALUE  = STRING(i-OU).

            ASSIGN i-linha = i-linha + 2.
            
            ASSIGN 
                T-cubagem  = T-cubagem  + d-cubagem  
                T-peso-bru = T-peso-bru + d-peso-bru
                T-peso-liq = T-peso-liq + d-peso-liq                
            
                T-AM = T-AM +  i-AM
                T-CX = T-CX +  i-CX
                T-CM = T-CM +  i-CM
                T-CP = T-CP +  i-CP
                T-EN = T-EN +  i-EN
                T-GR = T-GR +  i-GR
                T-PA = T-PA +  i-PA
                T-BO = T-BO +  i-BO
                T-OU = T-OU +  i-OU.
                
            ASSIGN 
                d-cubagem  = 0
                d-peso-bru = 0
                d-peso-liq = 0
                i-AM    = 0
                i-CX    = 0
                i-CM    = 0
                i-CP    = 0
                i-EN    = 0
                i-GR    = 0
                i-PA    = 0
                i-BO    = 0
                i-OU    = 0.
                
        END.
    END.
    
    ASSIGN i-linha = i-linha + 2.
    cell:range("AA" + string(i-linha) + ":" + "AI" + string(i-linha)):numberFormat = "@".

    ASSIGN 
        chexcelappl:Range("A" + string(i-linha) + ":A" + string(i-linha)):INTERIOR:ColorIndex = 4
        chexcelappl:Range("A" + string(i-linha)):VALUE  = "TOTAL:".
                        
    ASSIGN chexcelappl:Range("G" + string(i-linha) + ":I" + string(i-linha)):INTERIOR:ColorIndex = 4
           chexcelappl:Range("G" + string(i-linha)):VALUE  = "CUBICAJE TOTAL"            
           chexcelappl:Range("H" + string(i-linha)):VALUE  = "PESO BRUTO TOTAL"
           chexcelappl:Range("I" + string(i-linha)):VALUE  = "PESO NETO TOTAL".
           
    ASSIGN i-linha = i-linha + 1.
    
    ASSIGN chexcelappl:Range("G" + string(i-linha)):VALUE  = TRIM(STRING(T-cubagem,">>>,>>>,>>>,>>9.99"))   
           chexcelappl:Range("H" + string(i-linha)):VALUE  = TRIM(STRING(T-peso-bru,">>>,>>>,>>>,>>9.99"))  
           chexcelappl:Range("I" + string(i-linha)):VALUE  = TRIM(STRING(T-peso-liq,">>>,>>>,>>>,>>9.99")). 

    ASSIGN i-linha = i-linha + 1.

    ASSIGN 
        chexcelappl:Range("A" + string(i-linha) + ":I" + string(i-linha)):INTERIOR:ColorIndex = 4
        chexcelappl:Range("A" + string(i-linha)):VALUE  = "AMARRADOS"
        chexcelappl:Range("B" + string(i-linha)):VALUE  = "CAJAS" 
        chexcelappl:Range("C" + string(i-linha)):VALUE  = "CAJAS DE MADERA"
        chexcelappl:Range("D" + string(i-linha)):VALUE  = "CAJAS DE CARTON"
        chexcelappl:Range("E" + string(i-linha)):VALUE  = "ENREJADOS"
        chexcelappl:Range("F" + string(i-linha)):VALUE  = "SUELTOS"
        chexcelappl:Range("G" + string(i-linha)):VALUE  = "PALLETS"
        chexcelappl:Range("H" + string(i-linha)):VALUE  = "BOBINAS"
        chexcelappl:Range("I" + string(i-linha)):VALUE  = "OTROS".
        
    ASSIGN i-linha = i-linha + 1.
    
    ASSIGN chexcelappl:Range("A" + string(i-linha)):VALUE  = STRING(T-AM)
           chexcelappl:Range("B" + string(i-linha)):VALUE  = STRING(T-CX)
           chexcelappl:Range("C" + string(i-linha)):VALUE  = STRING(T-CM)
           chexcelappl:Range("D" + string(i-linha)):VALUE  = STRING(T-CP)
           chexcelappl:Range("E" + string(i-linha)):VALUE  = STRING(T-EN)
           chexcelappl:Range("F" + string(i-linha)):VALUE  = STRING(T-GR)
           chexcelappl:Range("G" + string(i-linha)):VALUE  = STRING(T-PA)
           chexcelappl:Range("H" + string(i-linha)):VALUE  = STRING(T-BO)
           chexcelappl:Range("I" + string(i-linha)):VALUE  = STRING(T-OU).
    
    chWorkbook:Sheets:ITEM(1):Range("A1:ZZ99999"):EntireColumn:AutoFit().
    
    /******* FIM DA GERA€ÇO DA ABA RESUMO *******/

    chexcelappl:DisplayAlerts = FALSE.
    
    /* S¢ deleta a aba Modelo se a i-linha for maior que 0 */
    IF i-linha > 0 THEN DO:
        chexcelappl:Sheets:ITEM("Modelo"):DELETE() NO-ERROR.
    END.
    
    chexcelappl:DisplayAlerts = TRUE.

    chexcelappl:Cells:EntireColumn:AutoFit() NO-ERROR.
    Chexcelappl:Calculation          = -4105.
    chexcelappl:ScreenUpdating       = TRUE.

    IF tt-param.destino <> 1 THEN DO:        
        IF SEARCH(c-arquivo) <> ? THEN        
            OS-DELETE VALUE (c-arquivo).    
        chexcelappl:VISIBLE = TRUE.
    END.
    ELSE
        chExcelAppl:QUIT().

    IF chExcelappl <> ? THEN DELETE OBJECT chExcelappl NO-ERROR.
    IF chWorkbook <> ? THEN DELETE OBJECT chWorkbook NO-ERROR.
    IF chWorksheet <> ? THEN DELETE OBJECT chWorksheet NO-ERROR.

END.

RUN pi-finalizar IN h-acomp.
