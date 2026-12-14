{include/i-prgvrs.i XXXXXXX 1.00.00.000}

&GLOBAL-DEFINE RTF YES
&SCOPED-DEFINE pagesize 42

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
    FIELD tipo             AS INTEGER.

DEFINE TEMP-TABLE tt-raw-digita NO-UNDO
    FIELD raw-digita       AS RAW.

DEFINE INPUT PARAMETER raw-param AS RAW NO-UNDO.
DEFINE INPUT PARAMETER TABLE FOR tt-raw-digita.

CREATE tt-param.
RAW-TRANSFER raw-param TO tt-param.

{include/i-rpvar.i}
{includes/excel.i}

   DEFINE TEMP-TABLE tt-EstruItem
    FIELD item-mestre   AS CHAR FORMAT "x(16)"
    FIELD item-pai      AS CHAR FORMAT "x(16)"
    FIELD i-seq         AS INT  FORMAT "999999"
    FIELD it-codigo     LIKE mgcad.estrutura.it-codigo
    FIELD qt-usada      AS DECIMAL FORMAT "->>,>>9.9999999999"
    FIELD qtd-compon    LIKE mgcad.estrutura.qtd-compon
    FIELD fator-perda   LIKE mgcad.estrutura.fator-perda
    FIELD fantasma      LIKE estrutura.fantasma
    FIELD qt-saldo      AS DECIMAL FORMAT "->>,>>>,>>9.99"
    FIELD qt-neces      AS DECIMAL FORMAT "->>,>>>,>>9.99"
    FIELD qt-liq        AS DECIMAL FORMAT "->>,>>9.99999".

DEF TEMP-TABLE tt-itens
    FIELD cod-estabel  like ord-prod.cod-estabel
    field it-codigo    like reservas.it-codigo
    field desc-item    like ITEM.desc-item
    field preco-base   like ITEM.preco-base
    field data-base    like ITEM.data-base
    field nr-pedido    like ord-prod.nr-pedido
    field nome-abrev   like ord-prod.nome-abrev 
    field nr-sequencia like ord-prod.nr-sequencia
    field dt-entrega   like ped-item.dt-entrega .
 
DEF VAR h-acomp AS HANDLE NO-UNDO.
RUN utp/ut-acomp.p PERSISTENT SET h-acomp.
RUN pi-inicializar IN h-acomp (INPUT "Processando").
RUN pi-seta-titulo IN h-acomp (INPUT "Buscando Pedidos").
RUN pi-acompanhar  IN h-acomp (INPUT "Iniciando...").

FOR EACH ped-item WHERE ped-item.cod-sit-item < 3 NO-LOCK,
    EACH ped-venda OF ped-item WHERE ped-venda.cod-sit-ped < 3 NO-LOCK
    BY ped-item.dt-entrega:      
    
    RUN pi-acompanhar  IN h-acomp (INPUT STRING(ped-venda.nr-pedcli) + " - " + STRING(ped-item.dt-entrega, "99/99/9999")).            
    
    IF tt-param.tipo = 1 THEN DO:     
        FOR EACH ord-prod WHERE ord-prod.nome-abrev   = ped-item.nome-abrev     AND 
                            ord-prod.nr-pedido    = ped-item.nr-pedcli      AND
                            ord-prod.nr-sequencia = ped-item.nr-sequencia   NO-LOCK:  
            IF ord-prod.nr-linha <> 6 AND
               ord-prod.nr-linha <> 23 AND
               ord-prod.nr-linha <> 24 AND
               ord-prod.nr-linha <> 33 THEN  NEXT.
            
            FOR EACH reservas OF ord-prod NO-LOCK:
                FIND FIRST ITEM OF reservas NO-LOCK NO-ERROR.
                RUN popular.                
            END.                 
        END.
        
    END.
    IF tt-param.tipo = 2 THEN DO:
        EMPTY TEMP-TABLE tt-EstruItem.
        RUN gera-estrutura (ped-item.it-codigo, OUTPUT TABLE tt-EstruItem).
        FOR EACH tt-EstruItem WHERE tt-EstruItem.item-mestre <> tt-EstruItem.it-codigo BY tt-EstruItem.item-mestre BY  tt-EstruItem.item-pai DESC BY tt-EstruItem.it-codigo DESC:
            FIND FIRST ITEM WHERE item.it-codigo = tt-EstruItem.it-codigo NO-LOCK NO-ERROR.
            RUN popular.         
        END.
    END.    
    
END.  

RUN pi-seta-titulo IN h-acomp (INPUT "Gerando excel").
RUN pi-acompanhar  IN h-acomp (INPUT "Iniciando...").
ini-excel("").

ASSIGN
    aba:NAME = "Itens"
    aba:range(range(lin, 1, lin, 09)):mergecells = YES
    aba:cells(lin, 1):VALUE = "RELATORIO DE ITENS SEM CUSTO ATUALIZADO" 
    lin = lin + 1                  
    
    aba:cells(lin, 01):VALUE = "Estab."         
    aba:cells(lin, 02):VALUE = "Item"           
    aba:cells(lin, 03):VALUE = "Descri‡Æo"      
    aba:cells(lin, 04):VALUE = "Pre‡o Base"     
    aba:cells(lin, 05):VALUE = "Data Base"      
    aba:cells(lin, 06):VALUE = "Pedido"         
    aba:cells(lin, 07):VALUE = "Nome Abrev"     
    aba:cells(lin, 08):VALUE = "Seq."           
    aba:cells(lin, 09):VALUE = "Prev. entrega"  
    
    aba:columns(01):numberFormat = "@"
    aba:columns(02):numberFormat = "@"
    aba:columns(03):numberFormat = "@"
    aba:columns(04):numberFormat = "#.##0,0000"
    aba:columns(05):numberFormat = "dd/mm/aaaa"
    aba:columns(06):numberFormat = "@"
    aba:columns(07):numberFormat = "@"
    aba:columns(08):numberFormat = "0"   
    aba:columns(09):numberFormat = "dd/mm/aaaa"
    lin = lin + 1.
    
congelar(lin - 1).

FOR EACH tt-itens:  
    RUN pi-acompanhar  IN h-acomp (INPUT tt-itens.it-codigo).
      
    ASSIGN
        aba:cells(lin, 01):VALUE = tt-itens.cod-estabel 
        aba:cells(lin, 02):VALUE = tt-itens.it-codigo   
        aba:cells(lin, 03):VALUE = tt-itens.desc-item   
        aba:cells(lin, 04):VALUE = tt-itens.preco-base.
        
    IF tt-itens.data-base <> ? THEN
        aba:cells(lin, 05):VALUE = tt-itens.data-base.
    ELSE
        aba:cells(lin, 05):VALUE = "".
        
    ASSIGN
        aba:cells(lin, 06):VALUE = tt-itens.nr-pedido   
        aba:cells(lin, 07):VALUE = tt-itens.nome-abrev  
        aba:cells(lin, 08):VALUE = tt-itens.nr-sequencia
        aba:cells(lin, 09):VALUE = tt-itens.dt-entrega  
        lin = lin + 1.
END.

aba:COLUMNS:EntireColumn:AutoFit.
aba:ROWS:EntireRow:AutoFit.
aba:ROWS:EntireRow:VerticalAlignment = -4108.

fim-excel(true).
IF VALID-HANDLE(h-acomp) THEN RUN pi-finalizar IN h-acomp.

PROCEDURE popular:
    DEFINE VARIABLE d-preco-base AS DECIMAL NO-UNDO.
    DEFINE VARIABLE dt-data-base AS DATE    NO-UNDO.

    /* IGNORA OBSOLETOS */
    IF ITEM.cod-obsoleto > 1 THEN RETURN.

    FIND FIRST item-uni-estab WHERE item-uni-estab.it-codigo   = ITEM.it-codigo
                                AND item-uni-estab.cod-estabel = ped-venda.cod-estabel NO-LOCK NO-ERROR.

    IF AVAIL item-uni-estab THEN DO:
        ASSIGN d-preco-base = item-uni-estab.preco-base
               dt-data-base = item-uni-estab.data-base.
    END.
    ELSE DO:
        ASSIGN d-preco-base = ITEM.preco-base
               dt-data-base = ITEM.data-base.
    END.

    IF dt-data-base <> ? AND dt-data-base >= TODAY - 180 THEN RETURN.

    FIND FIRST tt-itens WHERE tt-itens.it-codigo = ITEM.it-codigo NO-LOCK NO-ERROR.
    IF NOT AVAIL tt-itens THEN DO:
        CREATE tt-itens.
        ASSIGN
            tt-itens.cod-estabel  = ped-venda.cod-estabel
            tt-itens.it-codigo    = ITEM.it-codigo
            tt-itens.desc-item    = ITEM.desc-item
            tt-itens.preco-base   = d-preco-base
            tt-itens.data-base    = dt-data-base
            tt-itens.nr-pedido    = ped-item.nr-pedcli
            tt-itens.nome-abrev   = ped-item.nome-abrev 
            tt-itens.nr-sequencia = ped-item.nr-sequencia
            tt-itens.dt-entrega   = ped-item.dt-entrega.
    END.
END PROCEDURE.

PROCEDURE gera-estrutura:
    DEFINE INPUT PARAMETER p-it-codigo AS CHAR NO-UNDO. 
    DEFINE OUTPUT PARAMETER TABLE FOR tt-EstruItem.
    
    EMPTY TEMP-TABLE tt-EstruItem.
    FOR EACH estrutura WHERE estrutura.it-codigo = p-it-codigo AND
                             estrutura.data-inicio  <= TODAY AND
                             estrutura.data-termino >= TODAY NO-LOCK:
        CREATE tt-EstruItem.
        ASSIGN 
            tt-EstruItem.item-mestre = p-it-codigo
            tt-EstruItem.item-pai    = estrutura.it-codigo
            tt-EstruItem.i-seq       = estrutura.sequencia
            tt-EstruItem.it-codigo   = estrutura.es-codigo
            tt-EstruItem.qt-usada    = estrutura.quant-usada
            tt-EstruItem.qtd-compon  = estrutura.qtd-compon
            tt-EstruItem.fator-perda = estrutura.fator-perda
            tt-EstruItem.fantasma    = estrutura.fantasma
            tt-EstruItem.qt-liq      = estrutura.quant-usada.
    END.
END PROCEDURE.

RETURN "OK":U.
