/* *************************************************************************
   Programa: escp9957rp.p
   Objetivo: Relat¢rio Planejado X Produzido
   Autor: Vitor Ribeiro
   Cria‡Æo: Maio/2026
   Atualiza‡äes:
   - ExclusÆo dos CTs 500209 -1 M, 2 M e 3 M.
   - Regra para nÆo misturar linhas zeradas com linhas produzidas na mesma opera‡Æo.
   ************************************************************************* */

DEFINE TEMP-TABLE tt-raw-digita NO-UNDO
   FIELD raw-digita        AS RAW.

DEFINE INPUT PARAMETER p-raw-param   AS RAW NO-UNDO.
DEFINE INPUT PARAMETER TABLE FOR tt-raw-digita.

DEFINE TEMP-TABLE tt-param NO-UNDO
    FIELD destino          AS INTEGER
    FIELD arquivo          AS CHARACTER FORMAT "x(35)"
    FIELD usuario          AS CHARACTER FORMAT "x(12)"
    FIELD data-exec        AS DATE
    FIELD hora-exec        AS INTEGER
    FIELD classifica       AS INTEGER
    FIELD desc-classifica  AS CHARACTER FORMAT "x(40)"
    FIELD modelo-rtf       AS CHARACTER FORMAT "x(35)"
    FIELD l-habilitaRtf    AS LOGICAL
    FIELD dt-ini           AS DATE
    FIELD dt-fim           AS DATE
    FIELD cc-ini           AS CHARACTER
    FIELD cc-fim           AS CHARACTER
    FIELD maq-ini          AS CHARACTER
    FIELD maq-fim          AS CHARACTER.

DEFINE BUFFER b-split FOR split-operac. /* Buffer para pr‚-leitura */

DEFINE VARIABLE h-acomp              AS HANDLE    NO-UNDO.
DEFINE VARIABLE c-status             AS CHARACTER NO-UNDO.
DEFINE VARIABLE c-origem             AS CHARACTER NO-UNDO.
DEFINE VARIABLE t-homem              AS DECIMAL   NO-UNDO.
DEFINE VARIABLE t-ordem              AS DECIMAL   NO-UNDO.
DEFINE VARIABLE v-ccusto             AS CHARACTER NO-UNDO.
DEFINE VARIABLE c-caminho-final      AS CHARACTER NO-UNDO.

/* Vari veis para controle de impressÆo por opera‡Æo */
DEFINE VARIABLE l-ja-imprimiu-zerada AS LOGICAL   NO-UNDO.
DEFINE VARIABLE l-split-zerado       AS LOGICAL   NO-UNDO.
DEFINE VARIABLE l-oper-tem-prod      AS LOGICAL   NO-UNDO.
DEFINE VARIABLE c-ctrab-limpo        AS CHARACTER NO-UNDO.

CREATE tt-param.
RAW-TRANSFER p-raw-param TO BUFFER tt-param.

FIND FIRST tt-param NO-LOCK NO-ERROR.
IF NOT AVAIL tt-param THEN RETURN.

IF tt-param.dt-ini  = ?  THEN tt-param.dt-ini  = DATE(1, 1, 1900).
IF tt-param.dt-fim  = ?  THEN tt-param.dt-fim  = DATE(12, 31, 2099).

// Remove pontos e tra‡os
tt-param.cc-ini = REPLACE(REPLACE(TRIM(tt-param.cc-ini), ".", ""), "-", "").
tt-param.cc-fim = REPLACE(REPLACE(TRIM(tt-param.cc-fim), ".", ""), "-", "").

IF tt-param.maq-fim = "" OR tt-param.maq-fim = ? THEN tt-param.maq-fim = "ZZZZZZZZ".
IF tt-param.cc-fim  = "" OR tt-param.cc-fim  = ? THEN tt-param.cc-fim  = "ZZZZZZZZ".

FIND FIRST param-cp NO-LOCK NO-ERROR.

RUN utp/ut-acomp.p PERSISTENT SET h-acomp.
RUN pi-inicializar IN h-acomp (INPUT "A processar").
RUN pi-seta-titulo IN h-acomp (INPUT "Gerando Relat¢rio...").
RUN pi-acompanhar  IN h-acomp (INPUT "Extraindo Dados...").

c-caminho-final = SESSION:TEMP-DIRECTORY + "Rel - planej X produz.csv".

OUTPUT TO VALUE(c-caminho-final) CONVERT TARGET "iso8859-1".

/* Cabe‡alho CSV */
PUT UNFORMATTED 
    "OP;Opera‡Æo;Data Planejada;Data fim Reporte;Item;Descri‡Æo;Qtd Planej;Qtd Produz;M quina / CT;Origem OP;Status OP;Temp Real Produ (Min);Temp Ordem (Min);Num Homens" SKIP.

FOR EACH ord-prod NO-LOCK 
    WHERE (ord-prod.dt-emissao >= tt-param.dt-ini AND ord-prod.dt-emissao <= tt-param.dt-fim)
       OR (ord-prod.dt-inicio  >= tt-param.dt-ini AND ord-prod.dt-inicio  <= tt-param.dt-fim):
    
    RUN pi-acompanhar IN h-acomp (INPUT "OP: " + STRING(ord-prod.nr-ord-produ)).

    FIND FIRST item WHERE item.it-codigo = ord-prod.it-codigo NO-LOCK NO-ERROR.
    c-status = {ininc/i01in271.i 4 ord-prod.estado}.

    IF AVAIL param-cp AND ord-prod.nr-ord-produ >= param-cp.prim-ord-aut-cp AND ord-prod.nr-ord-produ <= param-cp.ult-ord-aut-cp THEN
        c-origem = "Drummer".
    ELSE IF AVAIL param-cp AND ord-prod.nr-ord-produ >= param-cp.prim-ord-man AND ord-prod.nr-ord-produ <= param-cp.ult-ord-man THEN
        c-origem = "PCP/Encarregado".
    ELSE c-origem = IF ord-prod.nr-ord-produ >= 1000000 THEN "Drummer" ELSE "PCP/Encarregado".

    FOR EACH oper-ord WHERE oper-ord.nr-ord-produ = ord-prod.nr-ord-produ NO-LOCK:
        
        /* Reinicia as vari veis de controle para cada nova opera‡Æo avaliada */
        l-ja-imprimiu-zerada = FALSE.
        l-oper-tem-prod      = FALSE.

        /* PR-LEITURA: Verifica se a Opera‡Æo teve ALGUM split com produ‡Æo v lido */
        FOR EACH b-split WHERE b-split.nr-ord-produ = oper-ord.nr-ord-produ
                           AND b-split.op-codigo    = oper-ord.op-codigo
                           AND b-split.cod-roteiro  = oper-ord.cod-roteiro NO-LOCK:
            
            c-ctrab-limpo = REPLACE(b-split.cod-ctrab, " ", "").
            IF c-ctrab-limpo = "500209-1M" OR c-ctrab-limpo = "500209-2M" OR c-ctrab-limpo = "500209-3M" THEN NEXT.

            IF b-split.qtd-operac-aprov  > 0 OR 
               b-split.tempo-real-operac > 0 OR 
               b-split.tempo-real-prepar > 0 THEN DO:
                l-oper-tem-prod = TRUE.
                LEAVE. /* Encontrou produ‡Æo? Para de procurar nesta opera‡Æo e segue o jogo */
            END.
        END.

        FOR EACH split-operac WHERE split-operac.nr-ord-produ = oper-ord.nr-ord-produ
                                AND split-operac.op-codigo    = oper-ord.op-codigo
                                AND split-operac.cod-roteiro  = oper-ord.cod-roteiro NO-LOCK:
            
            /* ===================================================================== */
            /* FILTRO 1: Desconsiderar os CTs 500209                                 */
            /* ===================================================================== */
            c-ctrab-limpo = REPLACE(split-operac.cod-ctrab, " ", "").
            IF c-ctrab-limpo = "500209-1M" OR c-ctrab-limpo = "500209-2M" OR c-ctrab-limpo = "500209-3M" THEN NEXT.

            v-ccusto = split-operac.cod-area-produc.
            v-ccusto = REPLACE(REPLACE(TRIM(v-ccusto), ".", ""), "-", "").

            IF TRIM(tt-param.maq-ini) <> "" AND TRIM(split-operac.cod-ctrab) < TRIM(tt-param.maq-ini) THEN NEXT.
            IF TRIM(tt-param.maq-fim) <> "ZZZZZZZZ" AND TRIM(split-operac.cod-ctrab) > TRIM(tt-param.maq-fim) THEN NEXT.

            IF tt-param.cc-ini <> "" AND v-ccusto < tt-param.cc-ini THEN NEXT.
            IF tt-param.cc-fim <> "ZZZZZZZZ" AND v-ccusto > tt-param.cc-fim THEN NEXT.

            /* Verifica se o split atual nÆo teve nenhuma produ‡Æo/apontamento */
            l-split-zerado = (split-operac.qtd-operac-aprov  = 0 AND 
                              split-operac.qtd-operac-refgda = 0 AND 
                              split-operac.qtd-operac-retrab = 0 AND 
                              split-operac.tempo-real-operac = 0 AND 
                              split-operac.tempo-real-prepar = 0).

            /* ===================================================================== */
            /* FILTRO 2: Regra para Ocultar as Linhas Zeradas Desnecess rias         */
            /* ===================================================================== */
            IF l-split-zerado = TRUE THEN DO:
                /* Se a opera‡Æo Jµ TEM produ‡Æo em outra m quina, PULA este zerado */
                IF l-oper-tem-prod = TRUE THEN NEXT.
                
                /* Se a opera‡Æo ‚ TODA ZERADA, imprime apenas UM zero e pula o resto */
                IF l-ja-imprimiu-zerada = TRUE THEN NEXT. 
                l-ja-imprimiu-zerada = TRUE. 
            END.
            /* ===================================================================== */

            FIND FIRST operacao WHERE operacao.it-codigo   = ord-prod.it-codigo
                                  AND operacao.cod-roteiro = oper-ord.cod-roteiro
                                  AND operacao.op-codigo   = oper-ord.op-codigo NO-LOCK NO-ERROR.

            ASSIGN t-homem = 0 t-ordem = 0.
            
            IF AVAIL operacao THEN DO:
                /* Conversäes */
                IF operacao.un-med-tempo = 1 THEN /* Horas -> Minutos */
                    ASSIGN t-homem = operacao.tempo-homem * 60.
                ELSE IF operacao.un-med-tempo = 2 THEN /* Minutos */
                    ASSIGN t-homem = operacao.tempo-homem.
                ELSE IF operacao.un-med-tempo = 3 THEN /* Segundos -> Minutos */
                    ASSIGN t-homem = operacao.tempo-homem / 60.
            END.

            t-ordem = t-homem * oper-ord.qtd-previs-operac.

            PUT UNFORMATTED
                ord-prod.nr-ord-produ ";"
                split-operac.op-codigo ";"
                (IF ord-prod.dt-orig <> ? THEN STRING(ord-prod.dt-orig, "99/99/9999") ELSE "") ";"
                (IF split-operac.dat-fim-operac <> ? THEN STRING(split-operac.dat-fim-operac, "99/99/9999") ELSE "") ";"
                ord-prod.it-codigo ";"
                (IF AVAIL item THEN item.desc-item ELSE "") ";"
                TRIM(STRING(oper-ord.qtd-previs-operac, "->>,>>9.999")) ";"  
                TRIM(STRING(split-operac.qtd-operac-aprov, "->>,>>9.999")) ";"
                split-operac.cod-ctrab ";"
                c-origem ";"
                c-status ";"
                TRIM(STRING(split-operac.tempo-real-operac * 60, "->>,>>9.999")) ";"
                TRIM(STRING(t-ordem, "->>,>>9.999")) ";"
                oper-ord.numero-homem SKIP.

        END. /* FOR EACH split-operac */
    END. /* FOR EACH oper-ord */
END. /* FOR EACH ord-prod */

/* Fecha o ficheiro de texto */
OUTPUT CLOSE.

IF VALID-HANDLE(h-acomp) THEN DO: 
    RUN pi-finalizar IN h-acomp. 
    DELETE PROCEDURE h-acomp NO-ERROR. 
END.

MESSAGE "Ficheiro gerado com sucesso em:" SKIP 
        c-caminho-final 
        VIEW-AS ALERT-BOX INFORMATION TITLE "Aviso".

OS-COMMAND NO-WAIT VALUE("start """" " + CHR(34) + c-caminho-final + CHR(34)).
