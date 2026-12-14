/* Importa as definicoes e rotinas para trabalhar com Excel */
{includes/excel.i}

/* --- PARAMETROS DE ENTRADA (Vindos da tela .w) --- */
DEFINE INPUT PARAMETER p-area   AS CHARACTER NO-UNDO.
DEFINE INPUT PARAMETER p-dt-ini AS DATE      NO-UNDO.
DEFINE INPUT PARAMETER p-dt-fim AS DATE      NO-UNDO.

/* Variaveis para controle da Localizacao e Datas */
DEF VAR aux-loc        AS CHAR NO-UNDO.
DEF VAR v-delimitador  AS CHAR INIT ";" NO-UNDO.
DEF VAR v-dt-ult-ent   AS DATE NO-UNDO.
DEF VAR v-dt-ult-saida AS DATE NO-UNDO.
DEF VAR v-dt-ult-req   AS DATE NO-UNDO.
DEF VAR v-ult-nfs      AS CHAR NO-UNDO.

/* --- BLOCO DE BARRA DE PROGRESSO --- */
DEF VAR h-acomp AS HANDLE NO-UNDO.
RUN utp/ut-acomp.p PERSISTENT SET h-acomp.
RUN pi-inicializar IN h-acomp (INPUT "Processando").
RUN pi-seta-titulo IN h-acomp (INPUT "Gerando Planilha...").
RUN pi-acompanhar  IN h-acomp (INPUT "Iniciando Excel").
     
/* --- INICIO DA GERACAO DO EXCEL --- */     
ini-excel("").

ASSIGN
    /* Mescla as celulas para o titulo */
    aba:range(range(lin, 1, lin, 10)):mergecells = YES
    aba:cells(lin, 1):VALUE = "RELATÓRIO DE ESTOQUE PARA ALFÂNDEGA" 
    lin = lin + 1     
    
    /* Adicionado o período no cabeçalho do Excel para clareza */
    aba:range(range(lin, 1, lin, 10)):mergecells = YES
    aba:cells(lin, 1):VALUE = "DATA: " + STRING(TODAY, "99/99/9999") + " - PERÍODO: " + STRING(p-dt-ini, "99/99/9999") + " a " + STRING(p-dt-fim, "99/99/9999")
    lin = lin + 1  
    
    /* --- CABECALHO --- */
    aba:cells(lin, 01):VALUE = "Código"
    aba:cells(lin, 02):VALUE = "Descrição"
    aba:cells(lin, 03):VALUE = "Quantidade"
    aba:cells(lin, 04):VALUE = "Local"
    aba:cells(lin, 05):VALUE = "Ult. Entrada"
    aba:cells(lin, 06):VALUE = "Ult. Saida"
    aba:cells(lin, 07):VALUE = "Ult. REQ"
    aba:cells(lin, 08):VALUE = "Ult. NFS"
    
    /* --- FORMATACAO DAS COLUNAS --- */
    aba:columns(01):numberFormat = "@"
    aba:columns(02):numberFormat = "@"
    aba:columns(04):numberFormat = "@"
    aba:columns(03):numberFormat = "#.##0"
    aba:columns(05):numberFormat = "dd/mm/aaaa"
    aba:columns(06):numberFormat = "dd/mm/aaaa"
    aba:columns(07):numberFormat = "dd/mm/aaaa"
    aba:columns(08):numberFormat = "@"
    
    /* Coloca Negrito no cabecalho inteiro */
    aba:range(range(1, 1, lin, 10)):FONT:bold = TRUE
    lin = lin + 1.

    congelar(lin - 1).

/* --- LEITURA DOS DADOS --- */
FOR EACH saldo-estoq NO-LOCK:

    IF saldo-estoq.qtidade-atu <= 0 THEN NEXT.
    
    /* Filtra pela área informada na tela (p-area) */
    IF ENTRY(1, saldo-estoq.cod-localiz, v-delimitador) <> p-area THEN NEXT.
    
    FIND FIRST ITEM WHERE ITEM.it-codigo = saldo-estoq.it-codigo NO-LOCK NO-ERROR.
    RUN pi-acompanhar IN h-acomp (INPUT "Item:" + saldo-estoq.it-codigo).        

    /* Limpa as variaveis de data para o novo item e pega a localizacao */
    ASSIGN 
        v-dt-ult-ent   = ?
        v-dt-ult-saida = ?
        v-dt-ult-req   = ?
        v-ult-nfs      = ""
        aux-loc        = IF saldo-estoq.cod-localiz <> ? THEN saldo-estoq.cod-localiz ELSE "".
    
    
    /* --- BUSCA A ULTIMA ENTRADA NO PERIODO --- */
    FOR EACH movto-estoq NO-LOCK WHERE movto-estoq.it-codigo   = saldo-estoq.it-codigo
                                   AND movto-estoq.cod-estabel = saldo-estoq.cod-estabel
                                   AND movto-estoq.tipo-trans  = 1 /* 1 = entrada */
                                   AND movto-estoq.dt-trans    >= p-dt-ini
                                   AND movto-estoq.dt-trans    <= p-dt-fim 
                                   BY movto-estoq.dt-trans DESC:
                                   
        v-dt-ult-ent = movto-estoq.dt-trans.
        LEAVE. /* Pega a mais recente dentro do periodo e sai do loop */
    END.

    
    /* --- BUSCA A ULTIMA SAIDA NO PERIODO --- */
    FOR EACH movto-estoq NO-LOCK WHERE movto-estoq.it-codigo   = saldo-estoq.it-codigo
                                   AND movto-estoq.cod-estabel = saldo-estoq.cod-estabel
                                   AND movto-estoq.tipo-trans  = 2 /* 2 = Saida */
                                   AND movto-estoq.dt-trans    >= p-dt-ini
                                   AND movto-estoq.dt-trans    <= p-dt-fim
                                   BY movto-estoq.dt-trans DESC:
                                   
        v-dt-ult-saida = movto-estoq.dt-trans.
        LEAVE. /* Pega a mais recente dentro do periodo e sai do loop */
    END.
    
    /* Se não encontrou NENHUMA movimentação (nem entrada, nem saída) no período, pula este item */
    IF v-dt-ult-ent = ? AND v-dt-ult-saida = ? THEN NEXT.

    IF v-dt-ult-saida <> ? THEN
    FOR EACH movto-estoq NO-LOCK WHERE movto-estoq.it-codigo   = saldo-estoq.it-codigo
                                   AND movto-estoq.cod-estabel = saldo-estoq.cod-estabel
                                   AND movto-estoq.tipo-trans  = 2
                                   AND movto-estoq.dt-trans    >= p-dt-ini
                                   AND movto-estoq.dt-trans    <= p-dt-fim
                                   BY movto-estoq.dt-trans DESC
                                   BY movto-estoq.nr-trans DESC:

        IF movto-estoq.cod-depos   <> saldo-estoq.cod-depos
        OR movto-estoq.cod-localiz <> saldo-estoq.cod-localiz THEN NEXT.

        IF movto-estoq.esp-docto = 28 AND v-dt-ult-req = ? THEN
            v-dt-ult-req = movto-estoq.dt-trans.

        IF movto-estoq.esp-docto = 22 AND v-ult-nfs = "" THEN
            v-ult-nfs = TRIM(movto-estoq.nro-docto)
                      + (IF TRIM(movto-estoq.serie-docto) <> "" THEN "/" + TRIM(movto-estoq.serie-docto) ELSE "").

        IF v-dt-ult-req <> ? AND v-ult-nfs <> "" THEN LEAVE.
    END.

    /* --- ESCRITA DOS DADOS NO EXCEL --- */
    ASSIGN
        aba:cells(lin, 01):VALUE = ITEM.it-codigo
        aba:cells(lin, 02):VALUE = ITEM.desc-item
        aba:cells(lin, 03):VALUE = saldo-estoq.qtidade-atu
        
        /* Quebra a Localizacao */
        aba:cells(lin, 04):VALUE = 
            (IF NUM-ENTRIES(aux-loc, v-delimitador) >= 1 THEN ENTRY(1, aux-loc, v-delimitador) ELSE aux-loc) + ";" +
            (IF NUM-ENTRIES(aux-loc, v-delimitador) >= 2 THEN ENTRY(2, aux-loc, v-delimitador) ELSE "") + ";" +
            (IF NUM-ENTRIES(aux-loc, v-delimitador) >= 3 THEN ENTRY(3, aux-loc, v-delimitador) ELSE "") + ";" +
            (IF NUM-ENTRIES(aux-loc, v-delimitador) >= 4 THEN ENTRY(4, aux-loc, v-delimitador) ELSE "") + ";" +
            (IF NUM-ENTRIES(aux-loc, v-delimitador) >= 5 THEN ENTRY(5, aux-loc, v-delimitador) ELSE "").
    
        /* Escreve as datas (Separado do ASSIGN para evitar conflito de Date com Character) */
        IF v-dt-ult-ent <> ? THEN 
        aba:cells(lin, 05):VALUE = v-dt-ult-ent.
        ELSE 
        aba:cells(lin, 05):VALUE = "".
        
        IF v-dt-ult-saida <> ? THEN 
        aba:cells(lin, 06):VALUE = v-dt-ult-saida.
        ELSE 
        aba:cells(lin, 06):VALUE = "".
        
        IF v-dt-ult-req <> ? THEN 
        aba:cells(lin, 07):VALUE = v-dt-ult-req.
        ELSE 
        aba:cells(lin, 07):VALUE = "".
        
        aba:cells(lin, 08):VALUE = v-ult-nfs.
    
        lin = lin + 1.
    
        /* Trava temporaria para testes (altere ou remova quando for rodar o relatorio oficial completo) 
        IF lin > 20 THEN LEAVE.        */
    
    END.

/* --- FINALIZACAO E AJUSTES VISUAIS --- */
aba:COLUMNS:EntireColumn:AutoFit.
aba:ROWS:EntireRow:AutoFit.
aba:ROWS:EntireRow:VerticalAlignment = -4108.

fim-excel(true).

IF VALID-HANDLE(h-acomp) THEN RUN pi-finalizar IN h-acomp.
