/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
{include/i-prgvrs.i esce1000 12.00.00.000}

DEF INPUT PARAMETER p-tipo         AS CHAR NO-UNDO.
DEF INPUT PARAMETER p-nr-ord-prod  AS INT  NO-UNDO.
DEF INPUT PARAMETER p-item-pai     AS CHAR NO-UNDO.
DEF INPUT PARAMETER p-it-codigo    AS CHAR NO-UNDO.
DEF INPUT PARAMETER p-cod-refer    AS CHAR NO-UNDO.
DEF INPUT PARAMETER p-cod-depos    AS CHAR NO-UNDO.
DEF INPUT PARAMETER p-cod-local    AS CHAR NO-UNDO.
DEF INPUT PARAMETER p-lote         AS CHAR NO-UNDO.
DEF INPUT PARAMETER p-quantidade   AS DEC  NO-UNDO.

{cpp/cpapi013.i} /* Defini  o da temp-table de aloca  o */
{TRIGGER/tr-movto-estoq-write.i}
{cdp/cd0666.i}
{utp/ut-glob.i}

DEF BUFFER b-es-aloca-auto FOR es-aloca-auto.

DEF VAR h-cpapi013          AS HANDLE NO-UNDO.
DEF VAR d-qt-saldo-desaloca AS DEC    NO-UNDO.
DEF VAR d-qt-desaloca       AS DEC    NO-UNDO.

IF p-quantidade = 0 THEN
    RETURN "QUANTIDADE IGUAL A 0".

IF p-tipo = "desaloca" THEN DO:

    d-qt-saldo-desaloca = p-quantidade.

    FOR FIRST aloca-reserva WHERE
              aloca-reserva.nr-ord-produ = p-nr-ord-prod  AND 
              aloca-reserva.item-pai     = p-item-pai     AND 
              aloca-reserva.it-codigo    = p-it-codigo    AND 
              aloca-reserva.cod-refer    = p-cod-refer    AND 
              aloca-reserva.cod-depos    = p-cod-depos    AND 
              aloca-reserva.cod-local    = p-cod-local    NO-LOCK:
              
        IF NOT VALID-HANDLE (h-cpapi013) THEN
            RUN cpp/cpapi013.p PERSISTENT SET h-cpapi013 (INPUT        TABLE tt-alocacao,
                                                          INPUT        TABLE tt-deposito,
                                                          INPUT-OUTPUT TABLE tt-erro,
                                                          INPUT        YES).
                                                          
        /*IF d-qt-saldo-desaloca >= aloca-reserva.quant-aloc THEN DO:
        
            d-qt-saldo-desaloca = d-qt-saldo-desaloca - aloca-reserva.quant-aloc.
            d-qt-desaloca = aloca-reserva.quant-aloc.*/        
            run pi-elimina-aloca-manual in h-cpapi013 (input rowid(aloca-reserva)).
            
            
            
        /*END.    
        ELSE DO: 
        
            run pi-mod-aloca-manual in h-cpapi013 (input rowid(aloca-reserva),
                                                   input (aloca-reserva.quant-aloc - d-qt-saldo-desaloca)).
                                                   
            d-qt-saldo-desaloca = d-qt-saldo-desaloca - d-qt-saldo-desaloca.                                                   
            d-qt-desaloca = d-qt-saldo-desaloca.
                                                   
        END.*/
        
        /*CREATE b-es-aloca-auto.
        BUFFER-COPY es-aloca-auto TO b-es-aloca-auto.
        ASSIGN b-es-aloca-auto.tipo       = "Desaloca-Ord-Prod"
               b-es-aloca-auto.observacao = "Desalocado"
               b-es-aloca-auto.quantidade = d-qt-desaloca
               b-es-aloca-auto.dt-trans   = TODAY
               b-es-aloca-auto.hr-trans   = STRING(TIME,"HH:MM:SS")
               b-es-aloca-auto.usuario    = c-seg-usuario.*/
               
        IF d-qt-saldo-desaloca <= 0 THEN
            LEAVE.

    END.
    
END.


IF p-tipo = "aloca" THEN DO:

    FIND LAST es-aloca-auto WHERE
              es-aloca-auto.nr-ord-produ = p-nr-ord-prod AND 
              es-aloca-auto.it-codigo    = p-it-codigo   NO-LOCK NO-ERROR.
              
    FIND FIRST aloca-reserva WHERE
               aloca-reserva.nr-ord-produ = es-aloca-auto.nr-ord-produ-pai AND 
               aloca-reserva.item-pai     = es-aloca-auto.item-pai         AND 
               aloca-reserva.it-codigo    = es-aloca-auto.it-codigo        AND
               aloca-reserva.cod-refer    = es-aloca-auto.cod-refer        AND 
               aloca-reserva.cod-depos    = p-cod-depos                    AND 
               aloca-reserva.cod-local    = p-cod-local                    AND 
               aloca-reserva.lote         = p-lote                         NO-LOCK NO-ERROR.
    IF AVAIL aloca-reserva THEN DO:
    
        IF NOT VALID-HANDLE (h-cpapi013) THEN
            RUN cpp/cpapi013.p PERSISTENT SET h-cpapi013 (INPUT        TABLE tt-alocacao,
                                                          INPUT        TABLE tt-deposito,
                                                          INPUT-OUTPUT TABLE tt-erro,
                                                          INPUT        YES).
                                                          
        RUN pi-mod-aloca-manual in h-cpapi013 (input rowid(aloca-reserva),
                                               input (aloca-reserva.quant-aloc + p-quantidade)).
                                               
    END.
    ELSE DO:            

        IF NOT VALID-HANDLE(hDBOAlocaReserva) OR
           hDBOAlocaReserva:TYPE <> "PROCEDURE":U OR
           hDBOAlocaReserva:FILE-NAME <> "inbo/boin007a.p":U THEN DO:
            RUN inbo/boin007a.p PERSISTENT SET hDBOAlocaReserva.
        END.
        
        RUN inicializaAPI IN hDBOAlocaReserva.  

        EMPTY TEMP-TABLE ttAlocaReserva.
        
        FOR FIRST reservas WHERE
                  reservas.nr-ord-produ = es-aloca-auto.nr-ord-produ-pai AND
                  reservas.item-pai     = es-aloca-auto.item-pai         AND
                  reservas.it-codigo    = es-aloca-auto.it-codigo        NO-LOCK,
            FIRST ord-prod OF reservas NO-LOCK:
            
            RUN criaTTAlocaReserva IN hDBOAlocaReserva (INPUT reservas.nr-ord-produ,
                                                        INPUT reservas.item-pai,
                                                        INPUT reservas.cod-roteiro,
                                                        INPUT reservas.op-codigo,
                                                        INPUT reservas.it-codigo,
                                                        INPUT reservas.cod-refer,
                                                        INPUT-OUTPUT TABLE ttAlocaReserva).
            CREATE ttAlocaReserva.
            ASSIGN ttAlocaReserva.nr-ord-produ = reservas.nr-ord-produ
                   ttAlocaReserva.item-pai     = reservas.item-pai    
                   ttAlocaReserva.cod-roteiro  = reservas.cod-roteiro 
                   ttAlocaReserva.op-codigo    = reservas.op-codigo   
                   ttAlocaReserva.it-codigo    = reservas.it-codigo   
                   ttAlocaReserva.cod-refer    = reservas.cod-refer   
                   ttAlocaReserva.cod-estabel  = ord-prod.cod-estabel 
                   ttAlocaReserva.cod-depos    = p-cod-depos
                   ttAlocaReserva.cod-localiz  = p-cod-local
                   ttAlocaReserva.lote-serie   = p-lote
                   ttAlocaReserva.quant-aloc   = p-quantidade
                   ttAlocaReserva.qt-aloc-lote = p-quantidade
                   ttAlocaReserva.estado       = 1
                   ttAlocaReserva.rowid        = ?.
                   
            RUN confirmaAlocacao IN hDBOAlocaReserva (INPUT TABLE ttAlocaReserva).
            
            IF VALID-HANDLE (hDBOAlocaReserva) THEN DO:
                RUN destroyAPI IN hDBOAlocaReserva.
                RUN destroy IN hDBOAlocaReserva.
            END.
            
            IF RETURN-VALUE = "NOK":U then do:
            
                FOR EACH RowErrors:
                    ASSIGN es-aloca-auto.observacao = es-aloca-auto.observacao + STRING(RowErrors.ErrorNumber) + "-" + RowErrors.ErrorDescription + "|"
                           es-aloca-auto.situacao   = 2.
                END.
                
                RETURN "NOK".
           
            END.
            
        END.        
        
    END.    
    
    CREATE b-es-aloca-auto.
    BUFFER-COPY es-aloca-auto TO b-es-aloca-auto.
    ASSIGN b-es-aloca-auto.cod-depos   = p-cod-depos
           b-es-aloca-auto.cod-localiz = p-cod-local
           b-es-aloca-auto.lote        = p-lote
           b-es-aloca-auto.quantidade  = p-quantidade
           b-es-aloca-auto.situacao    = 1
           b-es-aloca-auto.tipo        = "Aloca-Ord-Prod"
           b-es-aloca-auto.observacao  = "Alocado"
           b-es-aloca-auto.dt-trans    = TODAY
           b-es-aloca-auto.hr-trans    = STRING(TIME,"HH:MM:SS")
           b-es-aloca-auto.usuario     = c-seg-usuario.

END.
