/*------------------------------------------------------------------------------
  Programa:      esft9989rp.p
  Autor:         Vitor Ribeiro
  Data:          Marco/2026
  Objetivo:      Geracao da planilha de acompanhamento dos pedidos em Excel.
------------------------------------------------------------------------------*/

DEFINE INPUT PARAMETER p-dt-inicio AS DATE      NO-UNDO.
DEFINE INPUT PARAMETER p-dt-fim    AS DATE      NO-UNDO.
DEFINE INPUT PARAMETER p-arquivo   AS CHARACTER NO-UNDO.
DEFINE INPUT PARAMETER p-tipo-rel  AS INTEGER   NO-UNDO. /* 1 = BOX, 2 = Separacao, 3 = Carteira */

DEFINE BUFFER b-mestre FOR item.

DEFINE VARIABLE c-unid-neg         AS CHARACTER NO-UNDO.
DEFINE VARIABLE c-chave-pedido     AS CHARACTER NO-UNDO.
DEFINE VARIABLE c-linhas-validas   AS CHARACTER NO-UNDO.
DEFINE VARIABLE i-cont-tela        AS INTEGER NO-UNDO INITIAL 0.
DEFINE VARIABLE h-acomp            AS HANDLE  NO-UNDO.
DEFINE VARIABLE i-aba-destino      AS INTEGER NO-UNDO.
DEFINE VARIABLE c-mes-atual        AS CHARACTER NO-UNDO.
DEFINE VARIABLE c-caminho-final    AS CHARACTER NO-UNDO.
DEFINE VARIABLE c-caminho-template AS CHARACTER NO-UNDO.

DEFINE VARIABLE c-situacao         AS CHARACTER FORMAT "x(08)" NO-UNDO.
DEFINE VARIABLE c-credito-ped      AS CHARACTER FORMAT "x(20)" NO-UNDO.
DEFINE VARIABLE c-unidade-ped      AS CHARACTER FORMAT "x(40)" NO-UNDO.
DEFINE VARIABLE i-tp-pedido-numero AS INTEGER NO-UNDO.
DEFINE VARIABLE d-ini-carteira     AS DATE NO-UNDO.

DEFINE TEMP-TABLE tt-planilha NO-UNDO
    FIELD aba                   AS INTEGER
    FIELD nr-pedido             AS INTEGER       
    FIELD ped-cliente           AS CHARACTER     
    FIELD data-ped              AS DATE          
    FIELD tp                    AS CHARACTER     
    FIELD cliente               AS CHARACTER     
    FIELD representante         AS CHARACTER     
    FIELD unid-neg              AS CHARACTER     
    FIELD valor-aberto          AS DECIMAL FORMAT "->>>,>>>,>>9.99"   
    FIELD valor-box             AS DECIMAL FORMAT "->>>,>>>,>>9.99"   
    FIELD perc-box              AS DECIMAL FORMAT "->>>,>>>,>>9.99"      
    FIELD cubagem               AS DECIMAL FORMAT "->>>,>>>,>>9.99" 
    FIELD peso-bruto            AS DECIMAL FORMAT "->>>,>>>,>>9.99"
    FIELD qt-total-pedida       AS DECIMAL 
    FIELD qt-total-saldo-fisico AS DECIMAL
    FIELD perc-separacao        AS DECIMAL FORMAT "->>>,>>>,>>9.99"
    FIELD log-prp               AS LOGICAL 
    
    FIELD sit-pedido      AS CHARACTER
    FIELD sit-embarque    AS CHARACTER
    INDEX idx-ped IS PRIMARY UNIQUE nr-pedido.

DEFINE TEMP-TABLE tt-carteira NO-UNDO
    FIELD nr-pedido       AS INTEGER
    FIELD ped-cliente     AS CHARACTER
    FIELD cod-emitente    AS INTEGER
    FIELD nome-abrev      AS CHARACTER
    FIELD cidade          AS CHARACTER
    FIELD estado          AS CHARACTER
    FIELD representante   AS CHARACTER
    FIELD tp-pedido       AS CHARACTER
    FIELD unid-neg        AS CHARACTER
    FIELD dt-implantacao  AS DATE
    FIELD dt-entrega-orig AS DATE
    FIELD dt-entrega      AS DATE
    FIELD dt-ult-alter    AS DATE
    FIELD vl-tot-pedido   AS DECIMAL FORMAT "->>>,>>>,>>9.99"
    FIELD vl-tot-aberto   AS DECIMAL FORMAT "->>>,>>>,>>9.99"
    FIELD sit-pedido      AS CHARACTER
    FIELD sit-credito     AS CHARACTER
    FIELD dt-aprov-cred   AS DATE
    INDEX idx-cart IS PRIMARY UNIQUE nr-pedido.

DEFINE TEMP-TABLE tt-ord-prod-custo LIKE ord-prod
    FIELD id-item-pai     AS INT
    INDEX ch-item-pai id-item-pai ASCENDING.
    
DEFINE TEMP-TABLE tt-item-sem-custo NO-UNDO
    FIELD nome-abrev      LIKE ped-item.nome-abrev
    FIELD nr-pedcli       LIKE ped-item.nr-pedcli   
    FIELD nr-sequencia    LIKE ped-item.nr-sequencia
    FIELD it-codigo       LIKE ped-item.it-codigo
    FIELD nr-ord-prod     LIKE ord-prod.nr-ord-produ
    FIELD cod-componente  AS CHAR
    FIELD desc-componente AS CHAR.

DEFINE TEMP-TABLE tt-infor-item NO-UNDO
    FIELD nr-pedcli          LIKE ped-item.nr-pedcli    
    FIELD nome-abrev         LIKE ped-item.nome-abrev   
    FIELD nr-sequencia       LIKE ped-item.nr-sequencia 
    FIELD cod-refer          LIKE ITEM.cod-refer
    FIELD nr-ord-produ       LIKE ord-prod.nr-ord-produ
    FIELD it-codigo          LIKE ITEM.it-codigo 
    FIELD desc-item          LIKE ITEM.desc-item
    FIELD quantidade         LIKE ord-prod.qt-ordem   
    FIELD qt-ordem           LIKE ord-prod.qt-ordem 
    FIELD qt-produzida       LIKE ord-prod.qt-produzida  
    FIELD sequencia          LIKE ord-prod.sequencia
    FIELD custo-total        AS DEC
    FIELD custo-tot-atendido AS DEC
    FIELD qtd-atendida       AS DEC.
    
DEFINE TEMP-TABLE tt-componente-ord-prod NO-UNDO
    FIELD item-pai             AS CHAR
    FIELD nr-ord-produ         LIKE ord-prod.nr-ord-produ
    FIELD cod-componente       LIKE ITEM.it-codigo 
    FIELD desc-item            LIKE ITEM.desc-item 
    FIELD cod-refer            LIKE ITEM.cod-refer
    FIELD qtd-reserva          AS DEC
    FIELD custo-reserva        AS DEC
    FIELD qtd-atendida         AS DEC
    FIELD custo-atendido       AS DEC
    FIELD qtd-saldo            AS DEC
    FIELD custo-saldo          AS DEC
    FIELD qtd-a-embarcar       AS DEC
    FIELD custo-a-embarcar     AS DEC
    FIELD qtd-embarcada        AS DEC
    FIELD custo-embarcada      AS DEC
    FIELD sdo-a-embarcar       AS DEC
    FIELD sdo-custo-a-embarcar AS DEC
    FIELD vl-medio             AS DEC.

DEFINE BUFFER b-tt-infor-item FOR tt-infor-item.

DEFINE VARIABLE c-ord-prod              AS CHARACTER NO-UNDO.
DEFINE VARIABLE d-qt-separada           AS DECIMAL   NO-UNDO.
DEFINE VARIABLE d-qt-disp-fat           AS DECIMAL   NO-UNDO.
DEFINE VARIABLE d-vl-disp-fat           AS DECIMAL   NO-UNDO.
DEFINE VARIABLE d-cubagem               AS DECIMAL   NO-UNDO.
DEFINE VARIABLE d-peso-bruto            AS DECIMAL   NO-UNDO.
DEFINE VARIABLE l-vol-com-item          AS LOGICAL   NO-UNDO.
DEFINE VARIABLE d-calc-saldo-fisico     AS DECIMAL NO-UNDO.
DEFINE VARIABLE d-calc-qt-necessaria    AS DECIMAL NO-UNDO.
DEFINE VARIABLE d-total-aberto          AS DECIMAL EXTENT 2 NO-UNDO INITIAL [0, 0].
DEFINE VARIABLE d-total-box             AS DECIMAL EXTENT 2 NO-UNDO INITIAL [0, 0].
DEFINE VARIABLE iLinha                  AS INTEGER EXTENT 2 NO-UNDO INITIAL [11, 11]. 
DEFINE VARIABLE iLinhaCart              AS INTEGER NO-UNDO INITIAL 7.
DEFINE VARIABLE chExcel                 AS COM-HANDLE NO-UNDO.
DEFINE VARIABLE chWorkbook              AS COM-HANDLE NO-UNDO.
DEFINE VARIABLE chWorksheet             AS COM-HANDLE NO-UNDO.
DEFINE VARIABLE chWorksheet2            AS COM-HANDLE NO-UNDO.
DEFINE VARIABLE chWorkActive            AS COM-HANDLE NO-UNDO.
DEFINE VARIABLE chRange                 AS COM-HANDLE NO-UNDO.

RUN utp/ut-acomp.p PERSISTENT SET h-acomp NO-ERROR.
IF VALID-HANDLE(h-acomp) THEN DO:
    RUN pi-inicializar IN h-acomp (INPUT "Processando").
    RUN pi-seta-titulo IN h-acomp (INPUT "Calculando valores...").
    RUN pi-acompanhar  IN h-acomp (INPUT "Mapeando Abas...").
END.

CASE MONTH(TODAY):
    WHEN 1 THEN c-mes-atual = "Janeiro".
    WHEN 2 THEN c-mes-atual = "Fevereiro".
    WHEN 3 THEN c-mes-atual = "Marco".
    WHEN 4 THEN c-mes-atual = "Abril".
    WHEN 5 THEN c-mes-atual = "Maio".
    WHEN 6 THEN c-mes-atual = "Junho".
    WHEN 7 THEN c-mes-atual = "Julho".
    WHEN 8 THEN c-mes-atual = "Agosto".
    WHEN 9 THEN c-mes-atual = "Setembro".
    WHEN 10 THEN c-mes-atual = "Outubro".
    WHEN 11 THEN c-mes-atual = "Novembro".
    WHEN 12 THEN c-mes-atual = "Dezembro".
END CASE.

IF p-tipo-rel = 1 THEN c-caminho-final = SESSION:TEMP-DIR + "Acompanhamento_BOX-" + c-mes-atual + ".xlsx".
ELSE IF p-tipo-rel = 2 THEN c-caminho-final = SESSION:TEMP-DIR + "Acompanhamento_Separacao-" + c-mes-atual + ".xlsx".
ELSE IF p-tipo-rel = 3 THEN c-caminho-final = SESSION:TEMP-DIR + "Acompanhamento_Carteira-" + c-mes-atual + ".xlsx".

FIND FIRST es-integracao-param-atrib WHERE es-integracao-param-atrib.id = 26 
       AND es-integracao-param-atrib.chave-atributo = "linha_valida" NO-LOCK NO-ERROR.
IF AVAIL es-integracao-param-atrib THEN ASSIGN c-linhas-validas = es-integracao-param-atrib.valor.

IF p-tipo-rel = 1 OR p-tipo-rel = 2 THEN DO:

    FOR EACH ped-venda WHERE ped-venda.dt-entrega >= p-dt-inicio
                         AND ped-venda.dt-entrega <= p-dt-fim NO-LOCK:
                         
        IF ped-venda.cod-emitente = 1 THEN NEXT.
        IF ped-venda.cod-sit-ped = ? OR ped-venda.cod-sit-ped = 3 OR ped-venda.cod-sit-ped = 5 OR ped-venda.cod-sit-ped = 6 THEN NEXT.
        
        ASSIGN c-unid-neg = ""
               i-aba-destino = 0.
        
        CASE TRIM(STRING(ped-venda.tp-pedido)):
            WHEN "30" OR WHEN "31" OR WHEN "11" OR WHEN "12" OR WHEN "14" OR WHEN "15" OR WHEN "18" OR WHEN "32" OR WHEN "33" OR WHEN "34" OR WHEN "36" OR WHEN "50" OR WHEN "51" OR WHEN "52" OR WHEN "54" THEN 
                ASSIGN c-unid-neg = "PROTEINA ANIMAL" i-aba-destino = 1.
            WHEN "13" OR WHEN "35" OR WHEN "53" THEN 
                ASSIGN c-unid-neg = "ARMAZENAGEM"     i-aba-destino = 1.
            WHEN "49" THEN 
                ASSIGN c-unid-neg = "ATIVO"           i-aba-destino = 1.
            WHEN "01" OR WHEN "02" OR WHEN "03" OR WHEN "04" OR WHEN "05" OR WHEN "42" OR WHEN "43" OR WHEN "44" OR WHEN "45" OR WHEN "46" THEN 
                ASSIGN c-unid-neg = "PECAS DE REPOSICAO" i-aba-destino = 2.
            WHEN "60" OR WHEN "61" OR WHEN "62" OR WHEN "63" OR WHEN "65" OR WHEN "82" OR WHEN "83" OR WHEN "84" OR WHEN "86" OR WHEN "70" OR WHEN "71" OR WHEN "72" OR WHEN "73" OR WHEN "75" OR WHEN "90" OR WHEN "91" OR WHEN "92" OR WHEN "94" THEN 
                ASSIGN c-unid-neg = "PROTEINA ANIMAL"    i-aba-destino = 2.
            WHEN "64" OR WHEN "85" OR WHEN "74" OR WHEN "93" THEN 
                ASSIGN c-unid-neg = "ARMAZENAGEM"        i-aba-destino = 2.
            WHEN "87" OR WHEN "88" THEN 
                ASSIGN c-unid-neg = "BONIFICACAO"        i-aba-destino = 2.
            WHEN "20" OR WHEN "24" OR WHEN "21" OR WHEN "22" OR WHEN "23" THEN 
                ASSIGN c-unid-neg = "POS-VENDA"          i-aba-destino = 2.
            WHEN "25" OR WHEN "26" OR WHEN "27" OR WHEN "28" OR WHEN "29" THEN 
                ASSIGN c-unid-neg = "ENGENHARIA"         i-aba-destino = 2.
            WHEN "55" OR WHEN "56" OR WHEN "57" OR WHEN "58" OR WHEN "59" THEN 
                ASSIGN c-unid-neg = "TRANSFERENCIA FILIAL - GO" i-aba-destino = 2.
        END CASE.

        IF i-aba-destino = 0 THEN NEXT.
        
        IF p-tipo-rel = 2 AND i-aba-destino = 2 THEN DO:
            IF CAN-FIND(FIRST ord-prod WHERE ord-prod.nome-abrev = ped-venda.nome-abrev AND ord-prod.nr-pedido = ped-venda.nr-pedcli) THEN NEXT.
        END.

        FIND FIRST tt-planilha WHERE tt-planilha.nr-pedido = ped-venda.nr-pedido NO-ERROR.
        IF NOT AVAIL tt-planilha THEN DO:
            CREATE tt-planilha.
            ASSIGN tt-planilha.aba           = i-aba-destino
                   tt-planilha.nr-pedido     = ped-venda.nr-pedido
                   tt-planilha.ped-cliente   = (IF ped-venda.nr-pedcli <> "" AND ped-venda.nr-pedcli <> ? THEN ped-venda.nr-pedcli ELSE STRING(ped-venda.nr-pedido))
                   tt-planilha.data-ped      = ped-venda.dt-entrega
                   tt-planilha.tp            = STRING(ped-venda.tp-pedido)
                   tt-planilha.cliente       = ped-venda.nome-abrev
                   tt-planilha.representante = ped-venda.no-ab-reppri
                   tt-planilha.unid-neg      = c-unid-neg
                   tt-planilha.valor-aberto  = 0
                   tt-planilha.valor-box     = 0
                   tt-planilha.cubagem       = 0
                   tt-planilha.peso-bruto    = 0
                   tt-planilha.qt-total-pedida = 0
                   tt-planilha.qt-total-saldo-fisico = 0
                   tt-planilha.log-prp = (LOOKUP(TRIM(STRING(ped-venda.tp-pedido)), "1,2,3,4,5,01,02,03,04,05,20,21,22,23,24,25,26,28,29,42,43,44,45,46,77,87,88") > 0).
                   
            IF ped-venda.cod-sit-ped = 1 THEN tt-planilha.sit-pedido = "Aberto".
            ELSE tt-planilha.sit-pedido = "Atd Parc".
        END.

        ASSIGN d-cubagem = 0 d-peso-bruto = 0.
        FOR EACH es-ped-item-embal NO-LOCK WHERE es-ped-item-embal.nome-abrev = ped-venda.nome-abrev 
                                             AND es-ped-item-embal.nr-pedcli  = ped-venda.nr-pedcli 
                                             AND es-ped-item-embal.situacao   < 3:
            IF CAN-FIND(FIRST es-pre-embarque-vol WHERE es-pre-embarque-vol.nome-abrev   = es-ped-item-embal.nome-abrev
                                                    AND es-pre-embarque-vol.nr-pedcli    = es-ped-item-embal.nr-pedcli
                                                    AND es-pre-embarque-vol.nr-embalagem = es-ped-item-embal.nr-embalagem) THEN NEXT.
            ASSIGN l-vol-com-item = NO.
            IF es-ped-item-embal.nr-ord-prod <> 0 AND es-ped-item-embal.nr-ord-prod <> ? THEN
                ASSIGN l-vol-com-item = CAN-FIND(FIRST es-reservas-fat WHERE es-reservas-fat.nr-ord-prod  = es-ped-item-embal.nr-ord-prod
                                                                         AND es-reservas-fat.nr-embalagem = es-ped-item-embal.nr-embalagem).
            IF NOT l-vol-com-item THEN
                ASSIGN l-vol-com-item = CAN-FIND(FIRST es-ped-item-separ WHERE es-ped-item-separ.nome-abrev   = es-ped-item-embal.nome-abrev
                                                                           AND es-ped-item-separ.nr-pedcli    = es-ped-item-embal.nr-pedcli
                                                                           AND es-ped-item-separ.nr-embalagem = es-ped-item-embal.nr-embalagem).
            IF l-vol-com-item AND es-ped-item-embal.comprimento <> ? AND es-ped-item-embal.largura <> ? AND es-ped-item-embal.altura <> ? THEN
                ASSIGN d-cubagem = d-cubagem + ((es-ped-item-embal.comprimento / 1000) * (es-ped-item-embal.largura / 1000) * (es-ped-item-embal.altura / 1000)).
            IF es-ped-item-embal.peso-bru <> ? THEN ASSIGN d-peso-bruto = d-peso-bruto + es-ped-item-embal.peso-bru.
        END.
        ASSIGN tt-planilha.cubagem = tt-planilha.cubagem + d-cubagem tt-planilha.peso-bruto = tt-planilha.peso-bruto + d-peso-bruto.

        FOR EACH ped-item OF ped-venda NO-LOCK WHERE ped-item.cod-sit-item <= 2 AND ped-item.dt-canseq = ?:

            IF i-aba-destino = 2 THEN DO:
                ASSIGN tt-planilha.valor-aberto = tt-planilha.valor-aberto + (ped-item.vl-preuni * (ped-item.qt-pedida - ped-item.qt-atendida + ped-item.qt-devolvida)).
            END.
            ELSE DO:
                IF ped-item.vl-liq-abe <> ? THEN ASSIGN tt-planilha.valor-aberto = tt-planilha.valor-aberto + ped-item.vl-liq-abe.
            END.

            ASSIGN c-ord-prod = "" d-qt-separada = 0.
            RUN pi-calcula-qtde-reporte.

            FOR EACH ord-prod NO-LOCK WHERE ord-prod.nome-abrev = ped-item.nome-abrev AND ord-prod.nr-pedido = ped-item.nr-pedcli AND ord-prod.nr-sequencia = ped-item.nr-sequencia:
                IF c-linhas-validas <> "" AND NOT CAN-DO(c-linhas-validas, STRING(ord-prod.nr-linha)) THEN NEXT.
                ASSIGN c-ord-prod = "X".
                IF ord-prod.it-codigo = ped-item.it-codigo THEN DO:
                    FIND FIRST tt-infor-item WHERE tt-infor-item.nr-ord-prod = ord-prod.nr-ord-prod NO-LOCK NO-ERROR.
                    IF AVAIL tt-infor-item THEN ASSIGN d-qt-separada = tt-infor-item.qtd-atendida.
                END.
            END.

            IF c-ord-prod = "" THEN DO:
                FOR EACH es-ped-item-separ NO-LOCK WHERE es-ped-item-separ.nome-abrev = ped-item.nome-abrev AND es-ped-item-separ.nr-pedcli = ped-item.nr-pedcli AND es-ped-item-separ.nr-sequencia = ped-item.nr-sequencia AND es-ped-item-separ.it-codigo = ped-item.it-codigo:
                    ASSIGN d-qt-separada = d-qt-separada + es-ped-item-separ.qt-separada.
                END.
            END.
            
            ASSIGN d-qt-disp-fat = ROUND(d-qt-separada - ped-item.qt-atendida, 4).
            IF d-qt-disp-fat < 0 THEN ASSIGN d-qt-disp-fat = 0.
            ASSIGN d-vl-disp-fat = ped-item.vl-preuni * d-qt-disp-fat.
            ASSIGN tt-planilha.valor-box = tt-planilha.valor-box + d-vl-disp-fat.

            IF p-tipo-rel = 2 THEN DO:
                IF c-ord-prod = "X" THEN DO:
                    FOR EACH ord-prod NO-LOCK WHERE ord-prod.nome-abrev = ped-item.nome-abrev AND ord-prod.nr-pedido = ped-item.nr-pedcli AND ord-prod.nr-sequencia = ped-item.nr-sequencia:
                        
                        IF c-linhas-validas <> "" AND NOT CAN-DO(c-linhas-validas, STRING(ord-prod.nr-linha)) THEN NEXT.

                        FOR EACH reservas OF ord-prod NO-LOCK:
                            ASSIGN d-calc-qt-necessaria = MAX(0, reservas.quant-orig - reservas.quant-atend).
                            IF d-calc-qt-necessaria > 0 THEN DO:
                                tt-planilha.qt-total-pedida = tt-planilha.qt-total-pedida + 1. 

                                RUN pi-calcula-saldo-fisico (INPUT ped-venda.cod-estab, INPUT reservas.it-codigo, INPUT d-calc-qt-necessaria, INPUT ord-prod.nr-ord-prod, INPUT ped-item.nome-abrev, INPUT ped-item.nr-pedcli, INPUT ped-item.nr-sequencia, INPUT tt-planilha.log-prp, OUTPUT d-calc-saldo-fisico).
                                
                                tt-planilha.qt-total-saldo-fisico = tt-planilha.qt-total-saldo-fisico + (d-calc-saldo-fisico / d-calc-qt-necessaria).
                            END.
                        END.
                    END.
                END.
                ELSE DO:
                    ASSIGN d-calc-qt-necessaria = MAX(0, ped-item.qt-pedida - ped-item.qt-atendida + ped-item.qt-devolvida).
                    IF d-calc-qt-necessaria > 0 THEN DO:
                        tt-planilha.qt-total-pedida = tt-planilha.qt-total-pedida + 1. 

                        RUN pi-calcula-saldo-fisico (INPUT ped-venda.cod-estab, INPUT ped-item.it-codigo, INPUT d-calc-qt-necessaria, INPUT 0, INPUT ped-item.nome-abrev, INPUT ped-item.nr-pedcli, INPUT ped-item.nr-sequencia, INPUT tt-planilha.log-prp, OUTPUT d-calc-saldo-fisico).
                        
                        tt-planilha.qt-total-saldo-fisico = tt-planilha.qt-total-saldo-fisico + (d-calc-saldo-fisico / d-calc-qt-necessaria).
                    END.
                END.
            END. 

        END.
        
        IF tt-planilha.valor-box > tt-planilha.valor-aberto THEN tt-planilha.valor-box = tt-planilha.valor-aberto.
        ASSIGN tt-planilha.valor-aberto = ROUND(tt-planilha.valor-aberto, 2) tt-planilha.valor-box = ROUND(tt-planilha.valor-box, 2)
               tt-planilha.cubagem = ROUND(tt-planilha.cubagem, 2) tt-planilha.peso-bruto = ROUND(tt-planilha.peso-bruto, 2).
    END.

    FOR EACH tt-planilha:
        IF tt-planilha.valor-aberto = 0 THEN DO:
            DELETE tt-planilha.
            NEXT.
        END.

        IF p-tipo-rel = 2 THEN DO:
            IF tt-planilha.qt-total-pedida > 0 THEN 
                tt-planilha.perc-separacao = ROUND((tt-planilha.qt-total-saldo-fisico / tt-planilha.qt-total-pedida), 4).
            ELSE 
                tt-planilha.perc-separacao = 0.
                
            IF tt-planilha.perc-separacao >= 1 THEN DO:
                DELETE tt-planilha.
                NEXT.
            END.

            tt-planilha.valor-box = ROUND(tt-planilha.valor-aberto * tt-planilha.perc-separacao, 2).
        END.
        
        ASSIGN d-total-aberto[tt-planilha.aba] = d-total-aberto[tt-planilha.aba] + tt-planilha.valor-aberto
               d-total-box[tt-planilha.aba]    = d-total-box[tt-planilha.aba]    + tt-planilha.valor-box.
    END.
END. /* Fim da Rota 1 e 2 */

IF p-tipo-rel = 3 THEN DO:

    ASSIGN d-ini-carteira = p-dt-inicio.
    IF p-dt-inicio = DATE(1, 1, 1111) AND p-dt-fim = DATE(1, 1, 9999) THEN
        ASSIGN d-ini-carteira = TODAY - 365.

    FOR EACH ped-venda WHERE ped-venda.dt-entrega >= d-ini-carteira
                         AND ped-venda.dt-entrega <= p-dt-fim NO-LOCK:
                         
        IF ped-venda.cod-emitente = 1 THEN NEXT.
        
        IF ped-venda.completo = FALSE THEN NEXT.
        IF ped-venda.cod-sit-ped = 3 THEN NEXT.
        IF ped-venda.cod-sit-ped = 5 THEN NEXT.
        IF ped-venda.cod-sit-ped = 6 THEN NEXT.
        IF ped-venda.cod-sit-ped = 4 AND ped-venda.vl-liq-abe <= 0 THEN NEXT.
        
        CASE ped-venda.cod-sit-ped:
            WHEN 1 THEN ASSIGN c-situacao = "Aberto".
            WHEN 2 THEN ASSIGN c-situacao = "Atd Parc".
            WHEN 4 THEN ASSIGN c-situacao = "Atd Parc".
            OTHERWISE   ASSIGN c-situacao = "?".
        END CASE.

        CASE ped-venda.cod-sit-aval:
            WHEN 1 THEN ASSIGN c-credito-ped = "NÆo Avaliado".
            WHEN 2 THEN ASSIGN c-credito-ped = "Avaliado".
            WHEN 3 THEN ASSIGN c-credito-ped = "Aprovado".
            WHEN 4 THEN ASSIGN c-credito-ped = "NÆo Aprovado".
            WHEN 5 THEN ASSIGN c-credito-ped = "Pendente".
            OTHERWISE   ASSIGN c-credito-ped = "NÆo Avaliado".
        END CASE.

        ASSIGN c-unidade-ped = ""
               i-tp-pedido-numero = INTEGER(ped-venda.tp-pedido) NO-ERROR.
               
        CASE i-tp-pedido-numero:
            WHEN 1 THEN ASSIGN c-unidade-ped = "PE€AS INCUBA€ÇO".
            WHEN 2 THEN ASSIGN c-unidade-ped = "PE€AS MATRIZ".
            WHEN 3 THEN ASSIGN c-unidade-ped = "PE€AS CORTE".
            WHEN 4 THEN ASSIGN c-unidade-ped = "PE€AS ARMAZENAGEM".
            WHEN 5 THEN ASSIGN c-unidade-ped = "PE€AS SUINOCULTURA".
            WHEN 6 THEN ASSIGN c-unidade-ped = "SUINOCULTURA".
            WHEN 11 THEN ASSIGN c-unidade-ped = "EQUIP. MATRIZ".
            WHEN 12 THEN ASSIGN c-unidade-ped = "EQUIP. CORTE".
            WHEN 13 THEN ASSIGN c-unidade-ped = "EQUIP. ARMAZENAGEM".
            WHEN 14 THEN ASSIGN c-unidade-ped = "EQUIP. PERUS".
            WHEN 15 THEN ASSIGN c-unidade-ped = "EQUIP. AVESTRUZ".
            WHEN 18 THEN ASSIGN c-unidade-ped = "EQUIP. SUINOCULTURA".
            WHEN 20 THEN ASSIGN c-unidade-ped = "BONIFICA€ÇO INCUBA€ÇO".
            WHEN 21 THEN ASSIGN c-unidade-ped = "BONIFICA€ÇO CORTE".
            WHEN 22 THEN ASSIGN c-unidade-ped = "BONIFICA€ÇO ARMAZENAGEM".
            WHEN 23 THEN ASSIGN c-unidade-ped = "BONIFICA€ÇO SUINOCULTURA".
            WHEN 24 THEN ASSIGN c-unidade-ped = "BONIFICA€ÇO MATRIZES".
            WHEN 25 THEN ASSIGN c-unidade-ped = "BONIFICA€ÇO ARMAZENAGEM".
            WHEN 26 THEN ASSIGN c-unidade-ped = "BONIFICA€ÇO MATRIZES".
            WHEN 27 THEN ASSIGN c-unidade-ped = "BONIFICA€ÇO INCUBA€ÇO".
            WHEN 28 THEN ASSIGN c-unidade-ped = "BONIFICA€ÇO INCUBA€ÇO".
            WHEN 29 THEN ASSIGN c-unidade-ped = "BONIFICA€ÇO SUINOCULTURA".
            WHEN 30 THEN ASSIGN c-unidade-ped = "EQUIP. INCUBA€ÇO PRATELEIRA".
            WHEN 31 THEN ASSIGN c-unidade-ped = "EQUIP. INCUBA€ÇO CARRINHO".
            WHEN 32 THEN ASSIGN c-unidade-ped = "EQUIP. INCUBA€ÇO".
            WHEN 33 THEN ASSIGN c-unidade-ped = "EQUIP. MATRIZ".
            WHEN 34 THEN ASSIGN c-unidade-ped = "EQUIP. CORTE".
            WHEN 35 THEN ASSIGN c-unidade-ped = "EQUIP. ARMAZENAGEM".
            WHEN 36 THEN ASSIGN c-unidade-ped = "EQUIP. SUINOCULTURA".
            WHEN 42 THEN ASSIGN c-unidade-ped = "PE€AS INCUBA€ÇO".
            WHEN 43 THEN ASSIGN c-unidade-ped = "PE€AS MATRIZ".
            WHEN 44 THEN ASSIGN c-unidade-ped = "PE€AS CORTE".
            WHEN 45 THEN ASSIGN c-unidade-ped = "PE€AS ARMAZENAGEM".
            WHEN 46 THEN ASSIGN c-unidade-ped = "PE€AS SUINOCULTURA".
            WHEN 49 THEN ASSIGN c-unidade-ped = "EMPRESTIMOS DE BENS DO ATIVO IMOBILIZADO".
            WHEN 50 THEN ASSIGN c-unidade-ped = "CORTE".
            WHEN 51 THEN ASSIGN c-unidade-ped = "INCUBA€ÇO".
            WHEN 52 THEN ASSIGN c-unidade-ped = "MATRIZ".
            WHEN 53 THEN ASSIGN c-unidade-ped = "ARMAZENAGEM".
            WHEN 54 THEN ASSIGN c-unidade-ped = "SUINOCULTURA".
            WHEN 55 THEN ASSIGN c-unidade-ped = "TRANFERENCIAS DE BENS DO ATIVO IMOBILIZADO".
            WHEN 56 THEN ASSIGN c-unidade-ped = "TRANSFERENCIAS DE ESTOQUES P/ FILIAL - MT".
            WHEN 57 THEN ASSIGN c-unidade-ped = "TRANSFERENCIAS DE ESTOQUES P/ FILIAL - PR".
            WHEN 58 THEN ASSIGN c-unidade-ped = "TRANSFERENCIAS DE ESTOQUES P/ FILIAL - GO".
            WHEN 59 THEN ASSIGN c-unidade-ped = "TRANSFERENCIAS DE ESTOQUES P/ FILIAL AMPARO (8)".
            WHEN 60 THEN ASSIGN c-unidade-ped = "SERVI€O INCUBA€ÇO PRATELEIRA".
            WHEN 61 THEN ASSIGN c-unidade-ped = "SERVI€O INCUBA€ÇO CARRIMHO".
            WHEN 62 THEN ASSIGN c-unidade-ped = "SERVI€O MATRIZ".
            WHEN 63 THEN ASSIGN c-unidade-ped = "SERVI€O CORTE".
            WHEN 64 THEN ASSIGN c-unidade-ped = "SERVI€O ARMAZENAGEM".
            WHEN 65 THEN ASSIGN c-unidade-ped = "SERVI€O SUINOCULTURA".
            WHEN 70 THEN ASSIGN c-unidade-ped = "SERVI€O INCUBA€ÇO PRATELEIRA".
            WHEN 71 THEN ASSIGN c-unidade-ped = "SERVI€O INCUBA€ÇO CARRINHO".
            WHEN 72 THEN ASSIGN c-unidade-ped = "SERVI€O MATRIZ".
            WHEN 73 THEN ASSIGN c-unidade-ped = "SERVI€O CORTE".
            WHEN 74 THEN ASSIGN c-unidade-ped = "SERVI€O ARMAZENAGEM".
            WHEN 75 THEN ASSIGN c-unidade-ped = "SERVI€O SUINOCULTURA".
            WHEN 82 THEN ASSIGN c-unidade-ped = "SERVI€O INCUBA€ÇO".
            WHEN 83 THEN ASSIGN c-unidade-ped = "SERVI€O MATRIZ".
            WHEN 84 THEN ASSIGN c-unidade-ped = "SERVI€O CORTE".
            WHEN 85 THEN ASSIGN c-unidade-ped = "SERVI€O ARMAZENAGEM".
            WHEN 86 THEN ASSIGN c-unidade-ped = "SERVI€O SUINOCULURA".
            WHEN 87 THEN ASSIGN c-unidade-ped = "BONIFICA€ÇO PROTEÖNA ANIMAL".
            WHEN 88 THEN ASSIGN c-unidade-ped = "BONIFICA€ÇO ARMAZENAGEM".
            WHEN 90 THEN ASSIGN c-unidade-ped = "DEVOLU€ÇO VENDA E RETORNO EMPRESTIMO - CORTE".
            WHEN 91 THEN ASSIGN c-unidade-ped = "DEVOLU€ÇO VENDA E RETORNO EMPRESTIMO - INCUBA€ÇO".
            WHEN 92 THEN ASSIGN c-unidade-ped = "DEVOLU€ÇO VENDA E RETORNO EMPRESTIMO - MATRIZ".
            WHEN 93 THEN ASSIGN c-unidade-ped = "DEVOLU€ÇO VENDA E RETORNO EMPRESTIMO - ARMAZENAGEM".
            WHEN 94 THEN ASSIGN c-unidade-ped = "DEVOLU€ÇO VENDA E RETORNO EMPRESTIMO - SUINOCULTURA".
            OTHERWISE   ASSIGN c-unidade-ped = "".
        END CASE.

        CREATE tt-carteira.
        ASSIGN tt-carteira.nr-pedido       = ped-venda.nr-pedido
               tt-carteira.ped-cliente     = (IF ped-venda.nr-pedcli <> "" AND ped-venda.nr-pedcli <> ? THEN ped-venda.nr-pedcli ELSE STRING(ped-venda.nr-pedido))
               tt-carteira.cod-emitente    = ped-venda.cod-emitente
               tt-carteira.nome-abrev      = ped-venda.nome-abrev
               tt-carteira.cidade          = ped-venda.cidade
               tt-carteira.estado          = ped-venda.estado
               tt-carteira.representante   = ped-venda.no-ab-reppri
               tt-carteira.tp-pedido       = STRING(ped-venda.tp-pedido)
               tt-carteira.unid-neg        = c-unidade-ped
               tt-carteira.dt-implantacao  = ped-venda.dt-implant
               tt-carteira.dt-entrega-orig = ped-venda.dt-entorig
               tt-carteira.dt-entrega      = ped-venda.dt-entrega
               tt-carteira.dt-ult-alter    = ped-venda.dt-useralt
               tt-carteira.vl-tot-pedido   = ped-venda.vl-tot-ped
               tt-carteira.vl-tot-aberto   = ped-venda.vl-liq-abe
               tt-carteira.sit-pedido      = c-situacao
               tt-carteira.sit-credito     = c-credito-ped
               tt-carteira.dt-aprov-cred   = ped-venda.dt-apr-cred.
    END.
END.

CREATE "Excel.Application" chExcel NO-ERROR.
IF NOT VALID-HANDLE(chExcel) THEN DO:
    MESSAGE "Erro ao iniciar o Excel." VIEW-AS ALERT-BOX ERROR.
    RETURN.
END.

chExcel:Visible = FALSE.
chExcel:DisplayAlerts = FALSE.

IF p-tipo-rel = 1 THEN c-caminho-template = SEARCH("ftp/ESFT9989-box.xlsx").
ELSE IF p-tipo-rel = 2 THEN c-caminho-template = SEARCH("ftp/ESFT9989-separacao.xlsx"). 
ELSE IF p-tipo-rel = 3 THEN c-caminho-template = SEARCH("ftp/ESFT9989-carteira.xlsx").

IF c-caminho-template = ? THEN DO:
    MESSAGE "O arquivo modelo (" + (IF p-tipo-rel = 1 THEN "ESFT9989-box.xlsx" ELSE IF p-tipo-rel = 2 THEN "ESFT9989-separacao.xlsx" ELSE "ESFT9989-carteira.xlsx") + ") nao foi encontrado." VIEW-AS ALERT-BOX ERROR TITLE "Erro".
    RELEASE OBJECT chExcel NO-ERROR. RETURN.
END.

chWorkbook = chExcel:Workbooks:Open(c-caminho-template) NO-ERROR.
IF NOT VALID-HANDLE(chWorkbook) THEN DO:
    MESSAGE "Erro ao abrir o template." VIEW-AS ALERT-BOX ERROR TITLE "Erro".
    RELEASE OBJECT chExcel NO-ERROR. RETURN.
END.

/* Aceleracao e Bloqueio de Recalculo (DEVE SER FEITO APOS ABRIR O MODELO) */
chExcel:ScreenUpdating = FALSE.
chExcel:Calculation = -4135.

IF p-tipo-rel = 1 OR p-tipo-rel = 2 THEN DO:
    chWorksheet = chWorkbook:Sheets:Item(1).
    chWorksheet:Name = "EQUIPAMENTOS".

    IF p-tipo-rel = 1 THEN DO:
        chWorksheet:Range("L2"):Value = STRING(TODAY, "99/99/9999").
        chWorksheet:Range("L2"):HorizontalAlignment = -4131.
        chWorksheet:Range("L3"):Value = "'" + STRING(TIME, "HH:MM").
        chWorksheet:Range("L3"):HorizontalAlignment = -4131.
        IF p-dt-inicio = DATE(1, 1, 1111) AND p-dt-fim = DATE(1, 1, 9999) THEN chWorksheet:Range("L4"):Value = "Tudo".
        ELSE chWorksheet:Range("L4"):Value = STRING(p-dt-inicio, "99/99/9999") + " a " + STRING(p-dt-fim, "99/99/9999").
        chWorksheet:Range("L4"):HorizontalAlignment = -4131.
    END.
    ELSE IF p-tipo-rel = 2 THEN DO:
        chWorksheet:Range("K2"):Value = STRING(TODAY, "99/99/9999").
        chWorksheet:Range("K2"):HorizontalAlignment = -4131.
        chWorksheet:Range("K3"):Value = "'" + STRING(TIME, "HH:MM").
        chWorksheet:Range("K3"):HorizontalAlignment = -4131.
        IF p-dt-inicio = DATE(1, 1, 1111) AND p-dt-fim = DATE(1, 1, 9999) THEN chWorksheet:Range("K4"):Value = "Tudo".
        ELSE chWorksheet:Range("K4"):Value = STRING(p-dt-inicio, "99/99/9999") + " a " + STRING(p-dt-fim, "99/99/9999").
        chWorksheet:Range("K4"):HorizontalAlignment = -4131.
    END.

    chWorksheet:Range("G8"):Value = "R$ " + TRIM(STRING(d-total-aberto[1], "->>>,>>>,>>9.99")).
    chWorksheet:Range("H8"):Value = "R$ " + TRIM(STRING(d-total-box[1], "->>>,>>>,>>9.99")).

    chWorksheet2 = chWorkbook:Sheets:Item(2) NO-ERROR.
    IF VALID-HANDLE(chWorksheet2) THEN DO:
        chWorksheet2:Name = "PECAS DE REPOSICAO".
        
        IF p-tipo-rel = 1 THEN DO:
            chWorksheet2:Range("L2"):Value = STRING(TODAY, "99/99/9999").
            chWorksheet2:Range("L2"):HorizontalAlignment = -4131.
            chWorksheet2:Range("L3"):Value = "'" + STRING(TIME, "HH:MM").
            chWorksheet2:Range("L3"):HorizontalAlignment = -4131.
            IF p-dt-inicio = DATE(1, 1, 1111) AND p-dt-fim = DATE(1, 1, 9999) THEN chWorksheet2:Range("L4"):Value = "Tudo".
            ELSE chWorksheet2:Range("L4"):Value = STRING(p-dt-inicio, "99/99/9999") + " a " + STRING(p-dt-fim, "99/99/9999").
            chWorksheet2:Range("L4"):HorizontalAlignment = -4131.
        END.
        ELSE IF p-tipo-rel = 2 THEN DO:
            chWorksheet2:Range("K2"):Value = STRING(TODAY, "99/99/9999").
            chWorksheet2:Range("K2"):HorizontalAlignment = -4131.
            chWorksheet2:Range("K3"):Value = "'" + STRING(TIME, "HH:MM").
            chWorksheet2:Range("K3"):HorizontalAlignment = -4131.
            IF p-dt-inicio = DATE(1, 1, 1111) AND p-dt-fim = DATE(1, 1, 9999) THEN chWorksheet2:Range("K4"):Value = "Tudo".
            ELSE chWorksheet2:Range("K4"):Value = STRING(p-dt-inicio, "99/99/9999") + " a " + STRING(p-dt-fim, "99/99/9999").
            chWorksheet2:Range("K4"):HorizontalAlignment = -4131.
        END.

        chWorksheet2:Range("G8"):Value = "R$ " + TRIM(STRING(d-total-aberto[2], "->>>,>>>,>>9.99")).
        chWorksheet2:Range("H8"):Value = "R$ " + TRIM(STRING(d-total-box[2], "->>>,>>>,>>9.99")).
    END.

    FOR EACH tt-planilha:

        IF p-tipo-rel = 1 THEN DO:
            IF tt-planilha.valor-aberto > 0 THEN tt-planilha.perc-box = (tt-planilha.valor-box / tt-planilha.valor-aberto).
            tt-planilha.sit-embarque = (IF tt-planilha.perc-box >= 1 THEN "Disponivel para embarque" ELSE "Em processo").
        END.
        ELSE IF p-tipo-rel = 2 THEN DO:
            tt-planilha.sit-embarque = (IF tt-planilha.perc-separacao >= 1 THEN "Disponivel para embarque" ELSE "Em processo").
        END.

        IF tt-planilha.aba = 1 THEN chWorkActive = chWorksheet.
        ELSE IF tt-planilha.aba = 2 AND VALID-HANDLE(chWorksheet2) THEN chWorkActive = chWorksheet2.
        ELSE NEXT.

        IF p-tipo-rel = 1 THEN DO:
            chWorkActive:Range("A" + STRING(iLinha[tt-planilha.aba])):Value = tt-planilha.ped-cliente.
            chWorkActive:Range("C" + STRING(iLinha[tt-planilha.aba])):Value = tt-planilha.cliente.
            chWorkActive:Range("D" + STRING(iLinha[tt-planilha.aba])):Value = tt-planilha.representante.
            chWorkActive:Range("E" + STRING(iLinha[tt-planilha.aba])):Value = tt-planilha.tp.
            chWorkActive:Range("F" + STRING(iLinha[tt-planilha.aba])):Value = tt-planilha.unid-neg.
            chWorkActive:Range("G" + STRING(iLinha[tt-planilha.aba])):Value = tt-planilha.valor-aberto.
            chWorkActive:Range("H" + STRING(iLinha[tt-planilha.aba])):Value = tt-planilha.valor-box.
            chWorkActive:Range("I" + STRING(iLinha[tt-planilha.aba])):Value = tt-planilha.perc-box.
            chWorkActive:Range("J" + STRING(iLinha[tt-planilha.aba])):Value = tt-planilha.cubagem.
            chWorkActive:Range("K" + STRING(iLinha[tt-planilha.aba])):Value = tt-planilha.peso-bruto.
            chWorkActive:Range("L" + STRING(iLinha[tt-planilha.aba])):Value = tt-planilha.sit-pedido.
            chWorkActive:Range("M" + STRING(iLinha[tt-planilha.aba])):Value = tt-planilha.sit-embarque.
            IF tt-planilha.data-ped <> ? THEN chWorkActive:Range("B" + STRING(iLinha[tt-planilha.aba])):Value = tt-planilha.data-ped. ELSE chWorkActive:Range("B" + STRING(iLinha[tt-planilha.aba])):Value = "".
        END.
        ELSE IF p-tipo-rel = 2 THEN DO:
            chWorkActive:Range("A" + STRING(iLinha[tt-planilha.aba])):Value = tt-planilha.ped-cliente.
            chWorkActive:Range("C" + STRING(iLinha[tt-planilha.aba])):Value = tt-planilha.cliente.
            chWorkActive:Range("D" + STRING(iLinha[tt-planilha.aba])):Value = tt-planilha.representante.
            chWorkActive:Range("E" + STRING(iLinha[tt-planilha.aba])):Value = tt-planilha.tp.
            chWorkActive:Range("F" + STRING(iLinha[tt-planilha.aba])):Value = tt-planilha.unid-neg.
            chWorkActive:Range("G" + STRING(iLinha[tt-planilha.aba])):Value = tt-planilha.valor-aberto.
            chWorkActive:Range("H" + STRING(iLinha[tt-planilha.aba])):Value = tt-planilha.valor-box.
            chWorkActive:Range("I" + STRING(iLinha[tt-planilha.aba])):Value = tt-planilha.perc-separacao.
            chWorkActive:Range("J" + STRING(iLinha[tt-planilha.aba])):Value = tt-planilha.sit-pedido.
            chWorkActive:Range("K" + STRING(iLinha[tt-planilha.aba])):Value = tt-planilha.sit-embarque.
            IF tt-planilha.data-ped <> ? THEN chWorkActive:Range("B" + STRING(iLinha[tt-planilha.aba])):Value = tt-planilha.data-ped. ELSE chWorkActive:Range("B" + STRING(iLinha[tt-planilha.aba])):Value = "".
        END.
               
        iLinha[tt-planilha.aba] = iLinha[tt-planilha.aba] + 1.
    END.

    IF iLinha[1] > 11 THEN DO:
        chWorksheet:Columns("B:B"):NumberFormatLocal = "dd/mm/aaaa".
        chWorksheet:Columns("G:H"):NumberFormatLocal = "R$ #.##0,00".
        chWorksheet:Columns("I:I"):NumberFormatLocal = "0,00%".
        IF p-tipo-rel = 1 THEN DO:
            chWorksheet:Columns("J:K"):NumberFormatLocal = "0,00".
            chRange = chWorksheet:Range("A11:N" + STRING(iLinha[1] - 1)).
        END.
        ELSE IF p-tipo-rel = 2 THEN DO:
            chRange = chWorksheet:Range("A11:L" + STRING(iLinha[1] - 1)).
        END.
        chRange:Borders:LineStyle = 1. 
        chRange:HorizontalAlignment = -4108.
    END.
    chWorksheet:Columns("A:N"):AutoFit().

    IF VALID-HANDLE(chWorksheet2) THEN DO:
        IF iLinha[2] > 11 THEN DO:
            chWorksheet2:Columns("B:B"):NumberFormatLocal = "dd/mm/aaaa".
            chWorksheet2:Columns("G:H"):NumberFormatLocal = "R$ #.##0,00".
            chWorksheet2:Columns("I:I"):NumberFormatLocal = "0,00%".
            IF p-tipo-rel = 1 THEN DO:
                chWorksheet2:Columns("J:K"):NumberFormatLocal = "0,00".
                chRange = chWorksheet2:Range("A11:N" + STRING(iLinha[2] - 1)).
            END.
            ELSE IF p-tipo-rel = 2 THEN DO:
                chRange = chWorksheet2:Range("A11:L" + STRING(iLinha[2] - 1)).
            END.
            chRange:Borders:LineStyle = 1. 
            chRange:HorizontalAlignment = -4108.
        END.
        chWorksheet2:Columns("A:N"):AutoFit().
    END.

END. /* Fim Inje‡Æo Rota 1 e 2 */

IF p-tipo-rel = 3 THEN DO:
    chWorksheet = chWorkbook:Sheets:Item(1).
    chWorksheet:Name = "CARTEIRA".

    chWorksheet:Range("N2"):Value = STRING(TODAY, "99/99/9999").
    chWorksheet:Range("N2"):HorizontalAlignment = -4131.
    chWorksheet:Range("N3"):Value = "'" + STRING(TIME, "HH:MM").
    chWorksheet:Range("N3"):HorizontalAlignment = -4131.
    IF p-dt-inicio = DATE(1, 1, 1111) AND p-dt-fim = DATE(1, 1, 9999) THEN chWorksheet:Range("N4"):Value = "Tudo".
    ELSE chWorksheet:Range("N4"):Value = STRING(p-dt-inicio, "99/99/9999") + " a " + STRING(p-dt-fim, "99/99/9999").
    chWorksheet:Range("N4"):HorizontalAlignment = -4131.

    FOR EACH tt-carteira BY tt-carteira.dt-entrega:
        IF tt-carteira.ped-cliente <> ""    THEN chWorksheet:Range("A" + STRING(iLinhaCart)):Value = tt-carteira.ped-cliente. ELSE chWorksheet:Range("A" + STRING(iLinhaCart)):Value = "".
        IF tt-carteira.cod-emitente <> ?    THEN chWorksheet:Range("B" + STRING(iLinhaCart)):Value = tt-carteira.cod-emitente. ELSE chWorksheet:Range("B" + STRING(iLinhaCart)):Value = "".
        IF tt-carteira.nome-abrev <> ""     THEN chWorksheet:Range("C" + STRING(iLinhaCart)):Value = tt-carteira.nome-abrev. ELSE chWorksheet:Range("C" + STRING(iLinhaCart)):Value = "".
        IF tt-carteira.cidade <> ""         THEN chWorksheet:Range("D" + STRING(iLinhaCart)):Value = tt-carteira.cidade. ELSE chWorksheet:Range("D" + STRING(iLinhaCart)):Value = "".
        IF tt-carteira.estado <> ""         THEN chWorksheet:Range("E" + STRING(iLinhaCart)):Value = tt-carteira.estado. ELSE chWorksheet:Range("E" + STRING(iLinhaCart)):Value = "".
        IF tt-carteira.representante <> ""  THEN chWorksheet:Range("F" + STRING(iLinhaCart)):Value = tt-carteira.representante. ELSE chWorksheet:Range("F" + STRING(iLinhaCart)):Value = "".
        IF tt-carteira.tp-pedido <> ""      THEN chWorksheet:Range("G" + STRING(iLinhaCart)):Value = tt-carteira.tp-pedido. ELSE chWorksheet:Range("G" + STRING(iLinhaCart)):Value = "".
        IF tt-carteira.unid-neg <> ""       THEN chWorksheet:Range("H" + STRING(iLinhaCart)):Value = tt-carteira.unid-neg. ELSE chWorksheet:Range("H" + STRING(iLinhaCart)):Value = "".
        
        IF tt-carteira.dt-implantacao <> ?  THEN chWorksheet:Range("I" + STRING(iLinhaCart)):Value = tt-carteira.dt-implantacao.  ELSE chWorksheet:Range("I" + STRING(iLinhaCart)):Value = "".
        IF tt-carteira.dt-entrega-orig <> ? THEN chWorksheet:Range("J" + STRING(iLinhaCart)):Value = tt-carteira.dt-entrega-orig. ELSE chWorksheet:Range("J" + STRING(iLinhaCart)):Value = "".
        IF tt-carteira.dt-entrega <> ?      THEN chWorksheet:Range("K" + STRING(iLinhaCart)):Value = tt-carteira.dt-entrega.      ELSE chWorksheet:Range("K" + STRING(iLinhaCart)):Value = "".
        IF tt-carteira.dt-ult-alter <> ?    THEN chWorksheet:Range("L" + STRING(iLinhaCart)):Value = tt-carteira.dt-ult-alter.    ELSE chWorksheet:Range("L" + STRING(iLinhaCart)):Value = "".
        
        IF tt-carteira.vl-tot-pedido <> ? THEN chWorksheet:Range("M" + STRING(iLinhaCart)):Value = tt-carteira.vl-tot-pedido. ELSE chWorksheet:Range("M" + STRING(iLinhaCart)):Value = 0.
        IF tt-carteira.vl-tot-aberto <> ? THEN chWorksheet:Range("N" + STRING(iLinhaCart)):Value = tt-carteira.vl-tot-aberto. ELSE chWorksheet:Range("N" + STRING(iLinhaCart)):Value = 0.
        
        IF tt-carteira.sit-pedido <> ""     THEN chWorksheet:Range("O" + STRING(iLinhaCart)):Value = tt-carteira.sit-pedido. ELSE chWorksheet:Range("O" + STRING(iLinhaCart)):Value = "".
        IF tt-carteira.sit-credito <> ""    THEN chWorksheet:Range("P" + STRING(iLinhaCart)):Value = tt-carteira.sit-credito. ELSE chWorksheet:Range("P" + STRING(iLinhaCart)):Value = "".
        
        IF tt-carteira.dt-aprov-cred <> ? THEN chWorksheet:Range("Q" + STRING(iLinhaCart)):Value = tt-carteira.dt-aprov-cred. ELSE chWorksheet:Range("Q" + STRING(iLinhaCart)):Value = "".
        
        chWorksheet:Range("R" + STRING(iLinhaCart)):Value = "".

        iLinhaCart = iLinhaCart + 1.
    END.

    IF iLinhaCart > 7 THEN DO:
        chWorksheet:Range("I7:L" + STRING(iLinhaCart - 1)):NumberFormatLocal = "dd/mm/aaaa".
        chWorksheet:Range("Q7:Q" + STRING(iLinhaCart - 1)):NumberFormatLocal = "dd/mm/aaaa".
        chWorksheet:Range("M7:N" + STRING(iLinhaCart - 1)):NumberFormatLocal = "R$ #.##0,00".
        
        chRange = chWorksheet:Range("A7:R" + STRING(iLinhaCart - 1)).
        chRange:Borders:LineStyle = 1.
        chRange:HorizontalAlignment = -4108.
    END.
    chWorksheet:Columns("A:R"):AutoFit().
END.

chExcel:Calculation = -4105.
chExcel:ScreenUpdating = TRUE.

IF VALID-HANDLE(h-acomp) THEN DO: RUN pi-finalizar IN h-acomp. DELETE PROCEDURE h-acomp NO-ERROR. END.

chWorkbook:SaveAs(c-caminho-final, 51,,,,,,,,).
MESSAGE "Arquivo salvo com sucesso em:" SKIP c-caminho-final VIEW-AS ALERT-BOX INFORMATION.

chExcel:Visible = TRUE.
IF VALID-HANDLE(chWorksheet) THEN DO:
    chWorksheet:Activate().
    chWorksheet:Range("A12"):Select(). 
    chExcel:ActiveWindow:FreezePanes = TRUE.
END.

IF VALID-HANDLE(chWorksheet2) THEN DO:
    chWorksheet2:Activate().
    chWorksheet2:Range("A12"):Select(). 
    chExcel:ActiveWindow:FreezePanes = TRUE.
END.

IF VALID-HANDLE(chWorksheet) THEN chWorksheet:Activate().

RELEASE OBJECT chRange NO-ERROR. 
RELEASE OBJECT chWorksheet NO-ERROR.
RELEASE OBJECT chWorksheet2 NO-ERROR.
RELEASE OBJECT chWorkActive NO-ERROR.
RELEASE OBJECT chWorkbook NO-ERROR. 
RELEASE OBJECT chExcel NO-ERROR.

PROCEDURE pi-calcula-qtde-reporte :
    DEF BUFFER b-tt-infor-item FOR tt-infor-item. DEF BUFFER b-item FOR item.
    EMPTY TEMP-TABLE tt-ord-prod-custo. EMPTY TEMP-TABLE tt-infor-item. EMPTY TEMP-TABLE tt-componente-ord-prod.
    FOR EACH ord-prod WHERE ord-prod.nome-abrev = ped-item.nome-abrev AND ord-prod.nr-pedido = ped-item.nr-pedcli AND ord-prod.nr-sequencia = ped-item.nr-sequencia and (ord-prod.nr-linha = 33 OR ord-prod.nr-linha = 34 OR ord-prod.nr-linha = 24 OR ord-prod.nr-linha = 23 OR ord-prod.nr-linha = 6 ) NO-LOCK:
        CREATE tt-ord-prod-custo. BUFFER-COPY ord-prod TO tt-ord-prod-custo.
        IF ord-prod.it-codigo = ped-item.it-codigo THEN ASSIGN tt-ord-prod-custo.id-item-pai = 1.                               
    END.
    FOR EACH tt-ord-prod-custo USE-INDEX ch-item-pai NO-LOCK:
        CREATE tt-infor-item. BUFFER-COPY tt-ord-prod-custo TO tt-infor-item.
        FOR EACH reservas WHERE reservas.nr-ord-prod = tt-ord-prod-custo.nr-ord-prod NO-LOCK:
            CREATE tt-componente-ord-prod. BUFFER-COPY reservas TO tt-componente-ord-prod.
            ASSIGN tt-componente-ord-prod.cod-componente = reservas.it-codigo.
            FIND FIRST es-preco-base-it WHERE es-preco-base-it.nome-abrev = tt-ord-prod-custo.nome-abrev AND es-preco-base-it.nr-pedcli = tt-ord-prod-custo.nr-pedido AND es-preco-base-it.nr-sequencia = tt-ord-prod-custo.nr-sequencia AND es-preco-base-it.nr-ord-prod = tt-ord-prod-custo.nr-ord-prod AND es-preco-base-it.it-codigo = reservas.it-codigo AND es-preco-base-it.preco-base > 0 NO-LOCK NO-ERROR.                    
            IF AVAIL es-preco-base-it THEN ASSIGN tt-componente-ord-prod.vl-medio = es-preco-base-it.preco-base.
            ELSE DO: FIND FIRST item-uni-estab WHERE item-uni-estab.cod-estabel = tt-ord-prod-custo.cod-estabel AND item-uni-estab.it-codigo = tt-componente-ord-prod.cod-componente AND item-uni-estab.data-base >= TODAY - 180 AND item-uni-estab.preco-base > 0 NO-LOCK NO-ERROR.
                IF AVAIL item-uni-estab THEN ASSIGN tt-componente-ord-prod.vl-medio = item-uni-estab.preco-base.
            END.           
            ASSIGN tt-componente-ord-prod.custo-reserva = reservas.quant-orig * tt-componente-ord-prod.vl-medio tt-componente-ord-prod.custo-atendido = reservas.quant-atend * tt-componente-ord-prod.vl-medio.
            IF tt-ord-prod-custo.id-item-pai = 1 THEN DO:
                FIND FIRST b-tt-infor-item WHERE b-tt-infor-item.it-codigo = tt-componente-ord-prod.cod-componente NO-LOCK NO-ERROR.
                IF AVAIL b-tt-infor-item THEN ASSIGN tt-componente-ord-prod.custo-atendido = b-tt-infor-item.custo-tot-atendido tt-componente-ord-prod.custo-reserva = b-tt-infor-item.custo-total.
            END.
            IF tt-componente-ord-prod.custo-reserva = 0 AND tt-componente-ord-prod.custo-atendido = 0 THEN DO:
                CREATE tt-item-sem-custo. ASSIGN tt-item-sem-custo.nome-abrev = ped-item.nome-abrev tt-item-sem-custo.nr-pedcli = ped-item.nr-pedcli tt-item-sem-custo.nr-sequencia = ped-item.nr-sequencia tt-item-sem-custo.it-codigo = ped-item.it-codigo tt-item-sem-custo.nr-ord-prod = tt-ord-prod-custo.nr-ord-prod tt-item-sem-custo.cod-componente = tt-componente-ord-prod.cod-componente.
                FOR FIRST b-item WHERE b-item.it-codigo = tt-componente-ord-prod.cod-componente NO-LOCK: ASSIGN tt-item-sem-custo.desc-componente = b-item.desc-item. END.
            END.
            ASSIGN tt-infor-item.custo-total = tt-infor-item.custo-total + tt-componente-ord-prod.custo-reserva tt-infor-item.custo-tot-atendido = tt-infor-item.custo-tot-atendido + tt-componente-ord-prod.custo-atendido tt-infor-item.qtd-atendida = (tt-infor-item.custo-tot-atendido / tt-infor-item.custo-total) * tt-ord-prod-custo.qt-ordem.
        END.
    END.
END PROCEDURE.

PROCEDURE pi-calcula-saldo-fisico :
    DEFINE INPUT  PARAMETER p-cod-estab    AS CHARACTER NO-UNDO.
    DEFINE INPUT  PARAMETER p-it-codigo    AS CHARACTER NO-UNDO.
    DEFINE INPUT  PARAMETER p-qt-pedida    AS DECIMAL   NO-UNDO.
    DEFINE INPUT  PARAMETER p-nr-ord-prod  AS INTEGER   NO-UNDO.
    DEFINE INPUT  PARAMETER p-nome-abrev   AS CHARACTER NO-UNDO.
    DEFINE INPUT  PARAMETER p-nr-pedcli    AS CHARACTER NO-UNDO.
    DEFINE INPUT  PARAMETER p-nr-sequencia AS INTEGER   NO-UNDO.
    DEFINE INPUT  PARAMETER p-log-prp      AS LOGICAL   NO-UNDO.
    DEFINE OUTPUT PARAMETER p-saldo-total  AS DECIMAL   NO-UNDO.

    ASSIGN p-saldo-total = 0.

    FOR EACH saldo-estoq WHERE saldo-estoq.it-codigo = p-it-codigo 
                           AND saldo-estoq.cod-estab = p-cod-estab NO-LOCK,
        FIRST deposito OF saldo-estoq NO-LOCK:

        IF saldo-estoq.cod-depos = "CON" OR saldo-estoq.cod-depos = "CQ" THEN NEXT.

        IF deposito.alocado = YES OR (p-log-prp = YES AND saldo-estoq.cod-depos = "PRP") THEN DO:
            p-saldo-total = p-saldo-total + MAX(0, (saldo-estoq.qtidade-atu - saldo-estoq.qt-alocada - saldo-estoq.qt-aloc-prod - saldo-estoq.qt-aloc-ped)).
        END.
    END.

    IF p-nr-ord-prod <> 0 THEN DO:
        FOR EACH aloca-reserva WHERE aloca-reserva.nr-ord-prod = p-nr-ord-prod 
                                 AND aloca-reserva.it-codigo = p-it-codigo NO-LOCK:
            p-saldo-total = p-saldo-total + aloca-reserva.quant-aloc.
        END.
    END.

    FOR EACH ped-saldo WHERE ped-saldo.nome-abrev = p-nome-abrev 
                         AND ped-saldo.nr-pedcli = p-nr-pedcli 
                         AND ped-saldo.nr-seq-item = p-nr-sequencia 
                         AND ped-saldo.it-codigo = p-it-codigo NO-LOCK:
        p-saldo-total = p-saldo-total + ped-saldo.qt-aloc-ped.
    END.

    IF p-saldo-total > p-qt-pedida THEN 
        p-saldo-total = p-qt-pedida.

END PROCEDURE.
