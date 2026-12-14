{includes\excel.i}
{includes\texto.i}

DEFINE INPUT PARAMETER aux-ordem   AS INTEGER       NO-UNDO.
DEFINE INPUT PARAMETER aux-qtd     AS INTEGER       NO-UNDO.
DEFINE VARIABLE de-tempo-prod      AS DECIMAL       NO-UNDO.
DEFINE VARIABLE de-tempo-prep      AS DECIMAL       NO-UNDO.
DEFINE VARIABLE aux-descricao      AS CHARACTER     NO-UNDO.
DEFINE VARIABLE arquivo-excel      AS CHARACTER     NO-UNDO.
DEFINE VARIABLE aux-lin            AS INTEGER       NO-UNDO.
DEFINE VARIABLE barcode            AS HANDLE        NO-UNDO.
DEFINE VARIABLE codebar            AS CHARACTER     NO-UNDO.
DEFINE VARIABLE aux-reporte        AS CHARACTER     NO-UNDO.

DEFINE SHARED VARIABLE c-seg-usuario AS CHARACTER NO-UNDO.

DEFINE VARIABLE i AS INTEGER NO-UNDO. 

DEF VAR h-acomp AS HANDLE NO-UNDO.

DEFINE VARIABLE v-qt-pendente      AS DECIMAL       NO-UNDO.
DEFINE VARIABLE v-saldo-livre      AS DECIMAL       NO-UNDO.
DEFINE VARIABLE v-qt-utilizada     AS DECIMAL       NO-UNDO.
DEFINE VARIABLE v-is-prp           AS LOGICAL       NO-UNDO INITIAL NO.
DEFINE VARIABLE i-passagem         AS INTEGER       NO-UNDO.
DEFINE VARIABLE v-achou-algum      AS LOGICAL       NO-UNDO.
DEFINE VARIABLE v-desc-item        AS CHARACTER     NO-UNDO.
DEFINE VARIABLE v-tipo             AS CHARACTER     NO-UNDO.
DEFINE VARIABLE v-un               AS CHARACTER     NO-UNDO.
DEFINE VARIABLE v-depos-padrao     AS CHARACTER     NO-UNDO.

RUN utp/ut-acomp.p PERSISTENT SET h-acomp.
RUN pi-inicializar IN h-acomp (INPUT "Processando").
RUN pi-seta-titulo IN h-acomp (INPUT "Imprimindo Ordem de Produ‡Æo...").
RUN pi-acompanhar  IN h-acomp (INPUT "Iniciando ImpressÆo").

DEF TEMP-TABLE tt-reservas NO-UNDO LIKE reservas
    FIELD desc-item     AS CHAR
    FIELD faltam        AS DEC
    FIELD disponivel    AS DEC
    FIELD tipo          AS CHAR
    FIELD alocado       AS LOG
    INDEX idx-relatorio IS PRIMARY nr-ord-produ it-codigo cod-depos cod-localiz.
    
DEF TEMP-TABLE tt-ferram
    FIELD ferramenta AS CHAR
    FIELD descricao  AS CHAR
    FIELD localiz    AS CHAR.

/* Busca a ordem de produ‡Æo correspondente ao parƒmetro */
FOR LAST ord-prod NO-LOCK WHERE ord-prod.nr-ord-produ = aux-ordem:

    RUN pi-acompanhar IN h-acomp (INPUT "Ordem: " + STRING(ord-prod.nr-ord-produ)).

    /* Identifica se o pedido ‚ do tipo PRP */
    ASSIGN v-is-prp = NO.
    FIND FIRST ped-venda WHERE ped-venda.nome-abrev = ord-prod.nome-abrev 
                           AND ped-venda.nr-pedcli  = ord-prod.nr-pedido NO-LOCK NO-ERROR.
    IF AVAILABLE ped-venda THEN DO:
        v-is-prp = (LOOKUP(TRIM(STRING(ped-venda.tp-pedido)), "1,2,3,4,5,01,02,03,04,05,20,21,22,23,24,25,26,28,29,42,43,44,45,46,77,87,88") > 0).
    END.
    
    FOR EACH oper-ord OF ord-prod NO-LOCK:
        CASE oper-ord.un-med-tempo:
            WHEN 1 THEN ASSIGN de-tempo-prod = oper-ord.tempo-maquin + de-tempo-prod
                               de-tempo-prep = oper-ord.tempo-prepar + de-tempo-prep.
            WHEN 2 THEN ASSIGN de-tempo-prod = (oper-ord.tempo-maquin / 60) + de-tempo-prod
                               de-tempo-prep = (oper-ord.tempo-prepar / 60) + de-tempo-prep.
            WHEN 3 THEN ASSIGN de-tempo-prod = (oper-ord.tempo-maquin / 3600) + de-tempo-prod
                               de-tempo-prep = (oper-ord.tempo-prepar / 3600) + de-tempo-prep.
            WHEN 4 THEN ASSIGN de-tempo-prod = (oper-ord.tempo-maquin * 24) + de-tempo-prod
                               de-tempo-prep = (oper-ord.tempo-prepar * 24) + de-tempo-prep.
        END CASE.
    END.

    ASSIGN de-tempo-prod = de-tempo-prod * ord-prod.qt-ordem
           de-tempo-prep = de-tempo-prep * ord-prod.qt-ordem.
        
    EMPTY TEMP-TABLE tt-ferram.
    
    FOR EACH operacao WHERE operacao.it-codigo    = ord-prod.it-codigo 
                        AND operacao.data-inicio <= TODAY 
                        AND operacao.data-termino >= TODAY NO-LOCK:
                        
        FOR EACH op-ferram OF operacao NO-LOCK:
            FIND FIRST tt-ferram WHERE tt-ferram.ferramenta = op-ferram.ferramenta NO-LOCK NO-ERROR.
            IF NOT AVAILABLE tt-ferram THEN DO:
                FIND FIRST ferr-prod WHERE ferr-prod.cod-ferr-prod = op-ferram.ferramenta NO-LOCK NO-ERROR.
                FIND FIRST equipto   WHERE equipto.cd-equipto      = op-ferram.ferramenta NO-LOCK NO-ERROR.
                
                IF AVAILABLE ferr-prod THEN aux-descricao = ferr-prod.des-ferr-prod.
                ELSE aux-descricao = IF AVAILABLE equipto THEN equipto.descricao ELSE "".
                
                FIND FIRST ITEM WHERE ITEM.it-codigo = op-ferram.ferramenta NO-LOCK NO-ERROR.
            
                CREATE tt-ferram.
                ASSIGN tt-ferram.ferramenta = op-ferram.ferramenta
                       tt-ferram.descricao  = aux-descricao
                       tt-ferram.localiz    = IF AVAILABLE ITEM THEN ITEM.cod-localiz ELSE "".
            END.
        END.
    END.

    EMPTY TEMP-TABLE tt-reservas.

    FOR EACH reservas OF ord-prod
       WHERE NOT CAN-FIND(FIRST es-item-local WHERE es-item-local.cod-estabel  = ord-prod.cod-estabel
                                                AND es-item-local.it-codigo    = reservas.it-codigo
                                                AND es-item-local.dep-flowrack = YES)
       NO-LOCK BREAK BY reservas.it-codigo:
        
        IF FIRST-OF(reservas.it-codigo) THEN DO:
            FIND FIRST ITEM OF reservas NO-LOCK NO-ERROR.
            ASSIGN v-desc-item    = IF AVAILABLE ITEM THEN ITEM.desc-item ELSE ""
                   v-tipo         = IF AVAILABLE ITEM THEN {ininc/i01in172.i 04 ITEM.compr-fabric} ELSE "comprado"
                   v-un           = IF AVAILABLE ITEM THEN ITEM.un ELSE reservas.un
                   v-depos-padrao = IF v-tipo = "fabricado" THEN "PRO" ELSE "ALM"
                   v-qt-pendente  = 0.
        END.
        
        ASSIGN v-qt-pendente = v-qt-pendente + reservas.quant-orig.
        
        IF LAST-OF(reservas.it-codigo) THEN DO:
            ASSIGN v-achou-algum = NO.

            /* PASSO 1: Saldo j  alocado para a OP (Ignorando CQ e CON) */
            
            
            /*FOR EACH aloca-reserva OF reservas WHERE aloca-reserva.nr-ord-prod = aux-ordem 
                                                 AND aloca-reserva.quant-aloc  > 0 
                                                 AND aloca-reserva.cod-depos <> "CQ"
                                                 AND aloca-reserva.cod-depos <> "CON" NO-LOCK:
    
                CREATE tt-reservas.
                
                BUFFER-COPY reservas EXCEPT quant-orig TO tt-reservas.
                
                ASSIGN tt-reservas.desc-item   = v-desc-item
                       tt-reservas.tipo        = v-tipo
                       tt-reservas.un          = v-un
                       tt-reservas.cod-depos   = reservas.cod-depos
                       tt-reservas.cod-localiz = reservas.cod-localiz
                       tt-reservas.Quant-orig  = reservas.quant-orig
                       tt-reservas.disponivel  = aloca-reserva.quant-aloc
                       tt-reservas.alocado     = YES
                       v-qt-pendente           = v-qt-pendente - reservas.quant-orig
                       v-achou-algum           = YES.
            END.  */
            
            FOR EACH aloca-reserva OF reservas WHERE aloca-reserva.nr-ord-prod = aux-ordem 
                                                 AND aloca-reserva.quant-aloc  > 0 
                                                 AND aloca-reserva.cod-depos <> "CQ"
                                                 AND aloca-reserva.cod-depos <> "CON" NO-LOCK:

                v-qt-utilizada = MINIMUM(v-qt-pendente, aloca-reserva.quant-aloc).
                
                IF v-qt-utilizada > 0 THEN DO:
                    CREATE tt-reservas.
                    BUFFER-COPY reservas EXCEPT quant-orig TO tt-reservas.
                    ASSIGN tt-reservas.desc-item   = v-desc-item
                           tt-reservas.tipo        = v-tipo
                           tt-reservas.un          = v-un
                           tt-reservas.cod-depos   = aloca-reserva.cod-depos
                           tt-reservas.cod-localiz = aloca-reserva.cod-localiz
                           tt-reservas.Quant-orig  = v-qt-utilizada
                           tt-reservas.disponivel  = aloca-reserva.quant-aloc
                           tt-reservas.alocado     = YES
                           v-qt-pendente           = v-qt-pendente - v-qt-utilizada
                           v-achou-algum           = YES.
                END.

                IF v-qt-pendente <= 0 THEN LEAVE.
            END.

            /* Passagens PRP e Saldo Livre */
            DO i-passagem = 1 TO 2:
                IF i-passagem = 1 AND v-is-prp = NO THEN NEXT.

                /* PASSO 2: Locais F¡sicos Nomeados */
                IF v-qt-pendente > 0 THEN DO:
                    FOR EACH saldo-estoq WHERE saldo-estoq.it-codigo    = reservas.it-codigo 
                                           AND saldo-estoq.cod-estabel  = ord-prod.cod-estabel 
                                           AND saldo-estoq.cod-localiz <> "RESERVA_ORDEM" 
                                           AND saldo-estoq.cod-localiz <> "SEPARACAO_PRP" 
                                           AND TRIM(saldo-estoq.cod-localiz) <> "" 
                                           AND saldo-estoq.cod-depos <> "CQ" 
                                           AND saldo-estoq.cod-depos <> "CON"
                                           AND ((i-passagem = 1 AND saldo-estoq.cod-depos = "PRP") OR (i-passagem = 2 AND saldo-estoq.cod-depos <> "PRP"))
                                           NO-LOCK
                                           BY (IF saldo-estoq.cod-depos = "PRO" THEN 0 ELSE IF saldo-estoq.cod-depos = "ALM" THEN 1 ELSE 2)
                                           BY saldo-estoq.qtidade-atu DESC:

                        v-saldo-livre = (saldo-estoq.qtidade-atu - saldo-estoq.qt-alocada - saldo-estoq.qt-aloc-prod - saldo-estoq.qt-aloc-ped).

                        IF v-saldo-livre > 0 THEN DO:
                            v-qt-utilizada = MINIMUM(v-qt-pendente, v-saldo-livre).

                            CREATE tt-reservas.
                            BUFFER-COPY reservas EXCEPT quant-orig TO tt-reservas.
                            ASSIGN tt-reservas.desc-item   = v-desc-item
                                   tt-reservas.tipo        = v-tipo
                                   tt-reservas.un          = v-un
                                   tt-reservas.cod-depos   = saldo-estoq.cod-depos
                                   tt-reservas.cod-localiz = saldo-estoq.cod-localiz
                                   tt-reservas.Quant-orig  = v-qt-utilizada
                                   tt-reservas.disponivel  = v-saldo-livre
                                   tt-reservas.alocado     = NO
                                   v-qt-pendente           = v-qt-pendente - v-qt-utilizada
                                   v-achou-algum           = YES.

                            IF v-qt-pendente <= 0 THEN LEAVE.
                        END.
                    END.
                END.

                /* PASSO 3: Locais em Branco */
                IF v-qt-pendente > 0 THEN DO:
                    FOR EACH saldo-estoq WHERE saldo-estoq.it-codigo    = reservas.it-codigo 
                                           AND saldo-estoq.cod-estabel  = ord-prod.cod-estabel 
                                           AND TRIM(saldo-estoq.cod-localiz) = "" 
                                           AND saldo-estoq.cod-depos <> "CQ" 
                                           AND saldo-estoq.cod-depos <> "CON"
                                           AND ((i-passagem = 1 AND saldo-estoq.cod-depos = "PRP") OR (i-passagem = 2 AND saldo-estoq.cod-depos <> "PRP"))
                                           NO-LOCK
                                           BY (IF saldo-estoq.cod-depos = "PRO" THEN 0 ELSE IF saldo-estoq.cod-depos = "ALM" THEN 1 ELSE 2)
                                           BY saldo-estoq.qtidade-atu DESC:

                        v-saldo-livre = (saldo-estoq.qtidade-atu - saldo-estoq.qt-alocada - saldo-estoq.qt-aloc-prod - saldo-estoq.qt-aloc-ped).

                        IF v-saldo-livre > 0 THEN DO:
                            v-qt-utilizada = MINIMUM(v-qt-pendente, v-saldo-livre).

                            CREATE tt-reservas.
                            BUFFER-COPY reservas EXCEPT quant-orig TO tt-reservas.
                            ASSIGN tt-reservas.desc-item   = v-desc-item
                                   tt-reservas.tipo        = v-tipo
                                   tt-reservas.un          = v-un
                                   tt-reservas.cod-depos   = saldo-estoq.cod-depos
                                   tt-reservas.cod-localiz = saldo-estoq.cod-localiz
                                   tt-reservas.Quant-orig  = v-qt-utilizada
                                   tt-reservas.disponivel  = v-saldo-livre
                                   tt-reservas.alocado     = NO
                                   v-qt-pendente           = v-qt-pendente - v-qt-utilizada
                                   v-achou-algum           = YES.

                            IF v-qt-pendente <= 0 THEN LEAVE.
                        END.
                    END.
                END.

                /* PASSO 4: Locais de Sistema */
                IF v-qt-pendente > 0 THEN DO:
                    FOR EACH saldo-estoq WHERE saldo-estoq.it-codigo    = reservas.it-codigo 
                                           AND saldo-estoq.cod-estabel  = ord-prod.cod-estabel 
                                           AND (saldo-estoq.cod-localiz = "RESERVA_ORDEM" OR saldo-estoq.cod-localiz = "SEPARACAO_PRP")
                                           AND saldo-estoq.cod-depos <> "CQ" 
                                           AND saldo-estoq.cod-depos <> "CON"
                                           AND ((i-passagem = 1 AND saldo-estoq.cod-depos = "PRP") OR (i-passagem = 2 AND saldo-estoq.cod-depos <> "PRP"))
                                           NO-LOCK
                                           BY (IF saldo-estoq.cod-depos = "PRO" THEN 0 ELSE IF saldo-estoq.cod-depos = "ALM" THEN 1 ELSE 2)
                                           BY saldo-estoq.qtidade-atu DESC:

                        v-saldo-livre = (saldo-estoq.qtidade-atu - saldo-estoq.qt-alocada - saldo-estoq.qt-aloc-prod - saldo-estoq.qt-aloc-ped).

                        IF v-saldo-livre > 0 THEN DO:
                            v-qt-utilizada = MINIMUM(v-qt-pendente, v-saldo-livre).

                            CREATE tt-reservas.
                            BUFFER-COPY reservas EXCEPT quant-orig TO tt-reservas.
                            ASSIGN tt-reservas.desc-item   = v-desc-item
                                   tt-reservas.tipo        = v-tipo
                                   tt-reservas.un          = v-un
                                   tt-reservas.cod-depos   = saldo-estoq.cod-depos
                                   tt-reservas.cod-localiz = saldo-estoq.cod-localiz
                                   tt-reservas.Quant-orig  = v-qt-utilizada
                                   tt-reservas.disponivel  = v-saldo-livre
                                   tt-reservas.alocado     = NO
                                   v-qt-pendente           = v-qt-pendente - v-qt-utilizada
                                   v-achou-algum           = YES.

                            IF v-qt-pendente <= 0 THEN LEAVE.
                        END.
                    END.
                END.
            END. 

            /* PASSO 5: L¢gica de Falta / Mescla de Saldo Pendente */
            IF v-qt-pendente > 0 THEN DO:
                IF v-achou-algum = NO THEN DO:
                    /* NÆo achou NADA em lugar nenhum. Gera uma £nica linha zerada. */
                    CREATE tt-reservas.
                    BUFFER-COPY reservas EXCEPT quant-orig TO tt-reservas.
                    ASSIGN tt-reservas.desc-item   = v-desc-item
                           tt-reservas.tipo        = v-tipo
                           tt-reservas.un          = v-un
                           tt-reservas.cod-depos   = v-depos-padrao
                           tt-reservas.cod-localiz = ""
                           tt-reservas.Quant-orig  = v-qt-pendente
                           tt-reservas.disponivel  = 0
                           tt-reservas.alocado     = NO.
                END.
                ELSE DO:
                    /* J  tem pelo menos uma localiza‡Æo. Joga a quantidade faltante para a £ltima linha encontrada. */
                    FIND LAST tt-reservas WHERE tt-reservas.it-codigo = reservas.it-codigo NO-ERROR.
                    IF AVAILABLE tt-reservas THEN DO:
                        ASSIGN tt-reservas.Quant-orig = tt-reservas.Quant-orig + v-qt-pendente.
                    END.
                END.
            END.
        END.
    END.
END.

FOR EACH tt-reservas BREAK BY tt-reservas.tipo 
                           BY tt-reservas.cod-depos 
                           BY tt-reservas.it-codigo:
    
    IF FIRST-OF(tt-reservas.tipo) OR FIRST-OF(tt-reservas.cod-depos) THEN DO:
        FIND FIRST ord-prod OF tt-reservas NO-LOCK NO-ERROR. 
        
        IF NOT VALID-HANDLE(barcode) THEN 
            RUN bcp\bcapi016.p PERSISTENT SET barcode.
                
        arquivo-excel = SESSION:TEMP-DIR + "ordemProd_" + STRING(aux-ordem) + STRING(TIME) + "_" + tt-reservas.tipo + ".xlsx".
        OS-DELETE VALUE(arquivo-excel).

        COPY-LOB FROM FILE SEARCH("modelo\escp9980.xlsx") TO FILE arquivo-excel.
        
        ini-excel(arquivo-excel).
        
        FIND FIRST ITEM OF ord-prod NO-LOCK NO-ERROR.
        
        RUN generateCode128B IN barcode (INPUT STRING(ord-prod.nr-ord-produ) + ";" + SUBSTRING(tt-reservas.tipo,1,1),
                                         OUTPUT codebar). 
        
        ASSIGN
            aba:cells(3, 06):VALUE = ord-prod.nr-ord-produ
            aba:cells(3, 09):VALUE = ord-prod.qt-ordem
            aba:cells(3, 12):VALUE = UPPER(ITEM.un)
            aba:cells(4, 06):VALUE = ord-prod.it-codigo + " - " + UPPER(ITEM.desc-item)
            aba:cells(5, 13):VALUE = SUBSTITUTE("&1h&2m", TRUNCATE(de-tempo-prep, 0), TRUNCATE((de-tempo-prep - TRUNCATE(de-tempo-prep, 0)) * 60, 0))
            aba:cells(6, 13):VALUE = SUBSTITUTE("&1h&2m", TRUNCATE(de-tempo-prod, 0), TRUNCATE((de-tempo-prod - TRUNCATE(de-tempo-prod, 0)) * 60, 0))
            aux-reporte            = "".
        
        FOR EACH oper-ord OF ord-prod NO-LOCK BY oper-ord.sequencia:
            FOR EACH split-operac OF oper-ord NO-LOCK BREAK BY split-operac.op-codigo:
                RUN generateCode128B IN barcode (STRING(oper-ord.nr-ord-produ) + ";" + STRING(oper-ord.op-codigo) + ";" + TRIM(split-operac.cod-ctrab),
                                                 OUTPUT aux-reporte). 
                LEAVE.
            END.
            
            FIND LAST grup-maquina OF oper-ord NO-LOCK NO-ERROR.
            aba:cells(5, 06):VALUE = TRIM(oper-ord.gm-codigo) + " - " + (IF AVAILABLE grup-maquina THEN grup-maquina.descricao ELSE "").
            LEAVE.
        END.
        
        ASSIGN
            aba:cells(6, 06):VALUE = codebar
            aba:cells(8, 06):VALUE = aux-reporte
            aba:cells(9, 04):VALUE = ord-prod.dt-emissao            
            aba:cells(9, 07):VALUE = TODAY
            aba:cells(9, 10):VALUE = ord-prod.dt-inicio
            aba:cells(9, 13):VALUE = ord-prod.dt-termino
            aba:cells(12, 2):VALUE = "Itens do tipo: " + tt-reservas.tipo + CHR(10) + "Depositos com * tratam-se de saldo ja alocados para esta ordem"
            lin                    = 16.
    END.
    
    ASSIGN aux-lin = lin.
        
    aba:rows(STRING(lin) + ":" + STRING(lin)):SELECT.
    excel:Selection:COPY.
    lin = lin + 1.
    aba:rows(STRING(lin) + ":" + STRING(lin)):INSERT(-4121).
        
    ASSIGN
        aba:cells(aux-lin, 2):VALUE  = "'" + tt-reservas.it-codigo 
        aba:cells(aux-lin, 4):VALUE  = SUBSTRING(tt-reservas.desc-item, 1, 40)
        aba:cells(aux-lin, 09):VALUE = tt-reservas.Quant-orig
        aba:cells(aux-lin, 10):VALUE = tt-reservas.un
        aba:cells(aux-lin, 11):VALUE = tt-reservas.cod-depos + IF tt-reservas.alocado THEN "*" ELSE ""
        aba:cells(aux-lin, 12):VALUE = tt-reservas.cod-localiz
        aba:cells(aux-lin, 13):VALUE = tt-reservas.disponivel.

    IF LAST-OF(tt-reservas.tipo) OR LAST-OF(tt-reservas.cod-depos) THEN DO:
        aba:rows(STRING(lin) + ":" + STRING(lin)):SELECT.
        excel:SELECTION:DELETE.
        excel:SELECTION:DELETE.
        excel:SELECTION:DELETE.
        excel:SELECTION:DELETE.
        excel:SELECTION:DELETE.
        aba:cells(1, 1):SELECT.
        
        lin = lin + 4.                
        FOR EACH tt-ferram:                    
            aux-lin = lin.
            aba:rows(STRING(lin) + ":" + STRING(lin)):SELECT.
            excel:Selection:COPY.
            lin = lin + 1.
            aba:rows(STRING(lin) + ":" + STRING(lin)):INSERT(-4121).
            
            ASSIGN aba:cells(aux-lin, 2):VALUE  = tt-ferram.ferramenta
                   aba:cells(aux-lin, 4):VALUE  = tt-ferram.descricao
                   aba:cells(aux-lin, 12):VALUE = tt-ferram.localiz.
        END. 
        
        aba:rows(STRING(lin) + ":" + STRING(lin)):SELECT.
        excel:SELECTION:DELETE.
        excel:SELECTION:DELETE.

        FIND FIRST es-ord-prod WHERE es-ord-prod.nr-ord-produ = ord-prod.nr-ord-produ EXCLUSIVE-LOCK NO-ERROR.

        IF AVAILABLE es-ord-prod THEN DO:
            IF es-ord-prod.dt-primeira-imp = ? THEN DO:
                ASSIGN es-ord-prod.dt-primeira-imp   = TODAY
                       es-ord-prod.dt-ultima-imp     = TODAY 
                       es-ord-prod.status-imp        = 3
                       es-ord-prod.user-primeira-imp = c-seg-usuario
                       es-ord-prod.user-ultima-imp   = c-seg-usuario.
            END.
            ELSE DO:
                ASSIGN es-ord-prod.dt-ultima-imp   = TODAY
                       es-ord-prod.status-imp      = 3
                       es-ord-prod.user-ultima-imp = c-seg-usuario.                
            END.
        END.
        
        DO i = 1 TO aux-qtd:
            aba:printout().
        END.
        
        fim-excel(FALSE).
        OS-DELETE VALUE(arquivo-excel).
        
        IF VALID-HANDLE(barcode) THEN 
            DELETE PROCEDURE barcode.            
    END.
END.

IF VALID-HANDLE(h-acomp) THEN RUN pi-finalizar IN h-acomp.
