{utp/ut-api.i}
{includes/texto.i}
{cep\ceapi001K.i}
{cdp\cd0666.i}

/******************************************************************
A alguem no futuro!!!
Ao dar manutená∆o codigo no futuro.
n∆o xingue, eu estava muito puto quando fiz, embora agora seja vocà 
que ir† ajusta-lo.

Me desculpe!!!

Roberto Lopes.

-> Anotaá‰es:
- o futuro chegou em 11/07/2025, talvez precisarei de um novo futuro
- O futuro chegou mais uma vez, em 15/07/26 kkkkk
Implementada nova regra nas procedures pi-ordemReserva e
pi-transferirSaldo visando a separaá∆o de pedidos de peáas de
reposiá∆o dos demais pedidos.
Implementada regra de transferància de localizaá∆o dos itens das 
prateleiras para RESERVA_ORDEM (pedidos normais) ou SEPARACAO_PRP
(pedidos de peáas de reposiá∆o).

*OBS: tambem acho que precisarei de um novo futuro*.
Vitor Ribeiro.
******************************************************************/

DEFINE VARIABLE arquivo AS CHARACTER   NO-UNDO. 
ASSIGN
    arquivo = "/trab/pasoe/dbprod/temp/alfandega.txt". 

{utp/ut-api-action.i pi-estabelecimento     GET /getEstabelecimentos/ }
{utp/ut-api-action.i pi-getFuncionario      POST /getFunc/ }
{utp/ut-api-action.i pi-dadosItem           POST /getItem/ }
{utp/ut-api-action.i pi-LocEntrada          POST /getLocEnt/ }
{utp/ut-api-action.i pi-saldo               POST /getSaldo/ }
{utp/ut-api-action.i pi-ordem               POST /getOrdem/ }

{utp/ut-api-action.i pi-transferirSaldo     POST /transferirSaldo/ }

{utp/ut-api-action.i pi-locSaida            POST /getLocSaida/ }
{utp/ut-api-action.i pi-locpicking          POST /getLocPicking/ }
{utp/ut-api-action.i pi-dadosItemPick       POST /getItemPick/ }

{utp/ut-api-action.i pi-ordemSepara         POST /getOrdemSepara/ }
{utp/ut-api-action.i pi-pedidoSepara        POST /getPedidoSepara/ }

{utp/ut-api-action.i pi-ordemReserva        POST /setOrdemReserva/ }

{utp/ut-api-action.i pi-getSaidaTransf      POST /getSaidaTransf/ }

{utp/ut-api-action.i pi-validaDepSai        POST /validaDepSai/ }

{utp/ut-api-action.i pi-dadosLote           POST /getLote/ }

{utp/ut-api-action.i pi-ordensAguardando    POST /getOrdensAguardando/ }

{utp/ut-api-notfound.i}

DEFINE VARIABLE l-ok            AS LOGICAL     NO-UNDO.
DEFINE VARIABLE l-kanban        AS LOGICAL     NO-UNDO.
DEFINE VARIABLE l-aloca-manual  AS LOGICAL     NO-UNDO.
DEFINE VARIABLE l-debug         AS LOGICAL     NO-UNDO INIT YES.
DEFINE VARIABLE h-request       AS HANDLE      NO-UNDO.
DEFINE VARIABLE c-tipo          AS CHAR        NO-UNDO.

Define Temp-table tt_erros
    Field cod_erro  As Integer
    Field desc_erro As Character Format "x(256)":U
    Field desc_arq  As Character.

DEF TEMP-TABLE tt_estab
    field cod_estab  AS CHAR
    field nome       as CHAR.

DEF TEMP-TABLE tt_item
    FIELD nr_ordem          AS CHAR   
    FIELD it_codigo         AS CHAR
    FIELD matricula         LIKE funcionario.cdn_funcionario
    FIELD nome_func         AS CHAR 
    field descricao         as CHAR
    field un                as CHAR
    FIELD saldo             AS DEC
    FIELD quantidade        AS DEC
    field cod_estab         AS CHAR
    field cod_dep_ent       AS CHAR
    field cod_loc_ent       AS CHAR
    field cod_dep_sai       AS CHAR
    field cod_loc_sai       AS CHAR
    FIELD depos_sugeridos   AS CHAR
    field matricula_operador AS CHAR
    /* NOVOS CAMPOS PARA CONTROLE DE LOTE NA ENTRADA */
    FIELD lote               AS CHAR
    FIELD lista_lotes        AS CHAR
    FIELD tem_lote           AS LOGICAL.

DEF TEMP-TABLE tt_deposito
    field cod_dep    AS CHAR
    field nome       as CHAR
    FIELD saldo         AS DEC.

DEF TEMP-TABLE tt_localiza
    field cod_localiz    AS CHAR
    field descricao      as CHAR
    FIELD saldo          AS DEC.
    
DEF TEMP-TABLE tt_ordem
    FIELD nr_ordem    AS INT
    FIELD it_codigo   AS CHAR
    FIELD tipo        AS CHAR.
    
DEF TEMP-TABLE tt_reservas
    FIELD nr_ordem    AS INT
    FIELD nr_pedido   AS INT
    FIELD des_pedido  AS CHAR
    FIELD it_codigo   AS CHAR
    FIELD desc_item   AS CHAR
    FIELD cod_depos   AS CHAR
    FIELD cod_loc     AS CHAR
    FIELD desc_loc    AS CHAR
    FIELD quant       AS DEC
    FIELD separa      AS DEC
    FIELD matricula_operador AS CHAR
    FIELD lote        AS CHAR
    FIELD lista_lotes AS CHAR
    FIELD tem_lote    AS LOGICAL.
    
DEF TEMP-TABLE tt_colab
    FIELD matricula LIKE funcionario.cdn_funcionario
    FIELD nome_func LIKE rh_pessoa_fisic.nom_pessoa_fisic.  
    
DEF TEMP-TABLE tt_filtro_aguardando NO-UNDO
    FIELD it_codigo AS CHAR
    FIELD cod_estab AS CHAR
    FIELD modo      AS CHAR.
    
DEF TEMP-TABLE tt_aguardando NO-UNDO
    FIELD numero   AS INT
    FIELD qt_falta AS DEC
    INDEX ch-numero IS PRIMARY UNIQUE numero.
    
def temp-table tt-alocacao no-undo
     field cod-versao-integracao as   integer format "999"
     field tipo-trans            as   integer init 1
     field sit-aloc              as   integer init 1
     field nr-ord-produ          like ord-prod.nr-ord-produ
     field prioridade            as   integer init 3
     field informa-dep           as   logical
     field reaproveita           as   logical
     field aloca-altern          as   logical init ?
     field prog-seg              as   char
     field perc-proporcional     as   decimal init 100.
     
 def temp-table tt-deposito NO-UNDO
     field indicador    as logical format "*/ "
     field cod-depos    like deposito.cod-depos
     field nome         like deposito.nome
     field ind-tipo-dep as char format "x(15)"
     field ind-processo like deposito.ind-processo
     field alocado      like deposito.alocado
     field prioridade   as int init 0
     index deposito is unique primary cod-depos
     index prioridade prioridade.  
     
Def Temp-table tt-erros-req NO-UNDO
    Field i-sequen As Integer
    Field cd-erro  As Integer
    Field mensagem As character.
    
def temp-table ttAlocaReserva no-undo
    field nr-ord-produ as int
    field item-pai     as char
    field cod-roteiro  as char
    field op-codigo    as int
    field it-codigo    as char
    field cod-refer    as char
    field cod-estabel  as char
    field cod-depos    as char
    field cod-localiz  as char
    field dt-vali-lote as date
    field lote-serie   as char
    field quant-aloc   as dec
    FIELD qt-aloc-lote AS DEC 
    field estado       as int   
    field rowid        as rowid . 
    
DEFINE VARIABLE aux-ordem AS INTEGER     NO-UNDO.

PROCEDURE pi-dadosLote:
    DEF INPUT PARAM jsonInput   AS JsonObject NO-UNDO.
    DEF OUTPUT PARAM jsonOutput AS JsonObject NO-UNDO.
    
    DEF BUFFER b-saldo-estoq FOR saldo-estoq.

    ASSIGN h-request = TEMP-TABLE tt_reservas:HANDLE.
    h-request:READ-JSON("longchar",jsonInput:GetJsonText("payload") ,"EMPTY" ).

    FOR FIRST tt_reservas EXCLUSIVE-LOCK:
        IF tt_reservas.lote <> "" THEN DO:
            FIND FIRST saldo-estoq WHERE saldo-estoq.lote = tt_reservas.lote
                                     AND saldo-estoq.qtidade-atu > 0 NO-LOCK NO-ERROR.
            IF AVAIL saldo-estoq THEN DO:
                ASSIGN 
                    tt_reservas.it_codigo   = saldo-estoq.it-codigo
                    tt_reservas.cod_loc     = saldo-estoq.cod-localiz
                    tt_reservas.cod_depos   = saldo-estoq.cod-depos
                    tt_reservas.tem_lote    = YES
                    tt_reservas.lista_lotes = saldo-estoq.lote
                    tt_reservas.quant       = saldo-estoq.qtidade-atu.
                
                FIND FIRST ITEM WHERE ITEM.it-codigo = saldo-estoq.it-codigo NO-LOCK NO-ERROR.
                IF AVAIL ITEM THEN ASSIGN tt_reservas.desc_item = ITEM.desc-item.
                
                FOR EACH b-saldo-estoq NO-LOCK WHERE b-saldo-estoq.cod-localiz = saldo-estoq.cod-localiz
                                                 AND b-saldo-estoq.it-codigo   = saldo-estoq.it-codigo
                                                 AND b-saldo-estoq.qtidade-atu > 0:
                    IF b-saldo-estoq.lote <> "" AND b-saldo-estoq.lote <> " " AND b-saldo-estoq.lote <> ? THEN DO:
                        IF LOOKUP(b-saldo-estoq.lote, tt_reservas.lista_lotes) = 0 THEN
                            ASSIGN tt_reservas.lista_lotes = tt_reservas.lista_lotes + "," + b-saldo-estoq.lote.
                    END.
                END.
            END.
            ELSE DO:
                CREATE tt_erros.
                ASSIGN tt_erros.cod_erro  = 9998
                       tt_erros.desc_erro = "Lote n∆o encontrado no estoque com saldo positivo.".
                jsonOutput = NEW JSONObject().
                jsonOutput:READ(TEMP-TABLE tt_erros:HANDLE).
                RETURN.
            END.
        END.
    END.
    
    jsonOutput = NEW JSONObject().
    jsonOutput:READ(TEMP-TABLE tt_reservas:HANDLE).
END PROCEDURE.

PROCEDURE pi-locSaida:
    DEF INPUT PARAM jsonInput   AS JsonObject NO-UNDO.
    DEF OUTPUT PARAM jsonOutput AS JsonObject NO-UNDO.
    
    ASSIGN
        h-request = TEMP-TABLE tt_reservas:HANDLE.
    h-request:READ-JSON("longchar",jsonInput:GetJsonText("payload") ,"EMPTY" ).
    
    FOR EACH tt_reservas WHERE tt_reservas.cod_loc <> "" AND 
                               tt_reservas.cod_loc <> "RESERVA_ORDEM" AND
                               tt_reservas.separa = 0 :
        FOR FIRST mgcad.localizacao WHERE localizacao.cod-localiz = tt_reservas.cod_loc NO-LOCK:
            tt_reservas.cod_depos = localizacao.cod-dep.
        END.
    END.
    
    jsonOutput = NEW JSONObject().
    jsonOutput:READ(TEMP-TABLE tt_reservas:HANDLE).
END.

PROCEDURE pi-locpicking:
    DEF INPUT PARAM jsonInput   AS JsonObject NO-UNDO.
    DEF OUTPUT PARAM jsonOutput AS JsonObject NO-UNDO.
    DEFINE VARIABLE l-achei AS LOGICAL     NO-UNDO.
    
    DEFINE VARIABLE d-qt-pedida    AS DECIMAL NO-UNDO.
    DEFINE VARIABLE d-qt-separada  AS DECIMAL NO-UNDO.
    DEFINE VARIABLE d-qt-alocada   AS DECIMAL NO-UNDO.
    DEFINE VARIABLE d-saldo-fisico AS DECIMAL NO-UNDO. 
    DEFINE VARIABLE d-necessidade  AS DECIMAL NO-UNDO. 
    
    DEF VAR c-lista-prp   AS CHAR NO-UNDO INITIAL "01,02,03,04,05,42,43,44,45,46,87,88,20,24,21,22,23,25,26,77,28,29".
    DEF VAR l-pedido-prp  AS LOG  NO-UNDO.
    DEF VAR l-pedido-filial AS LOG NO-UNDO INITIAL NO.
    
    ASSIGN h-request = TEMP-TABLE tt_reservas:HANDLE.
    h-request:READ-JSON("longchar",jsonInput:GetJsonText("payload") ,"EMPTY" ).
    
    FIND FIRST tt_reservas EXCLUSIVE-LOCK NO-ERROR.

    IF INDEX(tt_reservas.it_codigo, "|") > 5 THEN 
        ASSIGN tt_reservas.it_codigo = SUBSTRING(tt_reservas.it_codigo, 6, INDEX(tt_reservas.it_codigo, "|") - 6).
    IF INDEX(tt_reservas.it_codigo, ";") > 0 THEN 
        ASSIGN tt_reservas.it_codigo = ENTRY(1, tt_reservas.it_codigo, ";").
        
    IF INDEX(tt_reservas.cod_loc, " - ") > 0 THEN 
        ASSIGN tt_reservas.cod_loc = TRIM(ENTRY(1, tt_reservas.cod_loc, " - ")).
    
    ASSIGN
        tt_reservas.it_codigo = ""
        tt_reservas.cod_depos = ""
        tt_reservas.quant     = 0
        tt_reservas.desc_loc  = "local invalido"
        tt_reservas.desc_item = "Item n∆o encontrado"
        l-achei = NO
        l-pedido-prp = NO
        d-saldo-fisico = 0.
        
    IF tt_reservas.nr_ordem > 0 THEN DO:
        FIND FIRST ord-prod WHERE ord-prod.nr-ord-prod = tt_reservas.nr_ordem NO-LOCK NO-ERROR.
        IF AVAIL ord-prod AND ord-prod.nr-pedido <> "" THEN DO:
            FIND FIRST ped-venda WHERE ped-venda.nome-abrev = ord-prod.nome-abrev
                                   AND ped-venda.nr-pedcli  = ord-prod.nr-pedido NO-LOCK NO-ERROR.
            IF AVAIL ped-venda THEN DO:
                IF CAN-DO(c-lista-prp, STRING(ped-venda.tp-pedido)) THEN 
                    ASSIGN l-pedido-prp = YES.
                /* Regra de Ouro: Clientes Filial (1 e 28991) N«O s∆o PRP e tàm trava */
                IF ped-venda.cod-emitente = 1 OR ped-venda.cod-emitente = 28991 THEN 
                    ASSIGN l-pedido-filial = YES
                           l-pedido-prp    = NO.
            END.
        END.
    END.
    ELSE IF tt_reservas.nr_pedido > 0 THEN DO:
        FIND FIRST ped-venda WHERE ped-venda.nr-pedido = tt_reservas.nr_pedido NO-LOCK NO-ERROR.
        IF AVAIL ped-venda THEN DO:
            IF CAN-DO(c-lista-prp, STRING(ped-venda.tp-pedido)) THEN 
                ASSIGN l-pedido-prp = YES.
            /* Regra de Ouro: Clientes Filial (1 e 28991) N«O s∆o PRP e tàm trava */
            IF ped-venda.cod-emitente = 1 OR ped-venda.cod-emitente = 28991 THEN 
                ASSIGN l-pedido-filial = YES
                       l-pedido-prp    = NO.
        END.
    END.
    
    FOR EACH saldo-estoq WHERE saldo-estoq.cod-localiz  = tt_reservas.cod_loc AND 
                               saldo-estoq.qtidade-atu > 0 NO-LOCK:
       IF tt_reservas.nr_ordem <> 0 THEN DO:
            FOR FIRST reservas WHERE reservas.nr-ord-prod = tt_reservas.nr_ordem AND
                                     reservas.it-codigo   = saldo-estoq.it-codigo NO-LOCK:
                ASSIGN
                    tt_reservas.it_codigo = saldo-estoq.it-codigo
                    tt_reservas.cod_depos = saldo-estoq.cod-dep
                    d-saldo-fisico        = saldo-estoq.qtidade-atu
                    l-achei               = YES.
            END.        
       END.
       ELSE IF tt_reservas.nr_pedido <> 0 THEN DO:
            FOR FIRST ped-venda WHERE ped-venda.nr-pedido = tt_reservas.nr_pedido NO-LOCK,
                FIRST ped-item OF ped-venda WHERE ped-item.it-codigo = saldo-estoq.it-codigo NO-LOCK:
                ASSIGN
                    tt_reservas.it_codigo = saldo-estoq.it-codigo
                    tt_reservas.cod_depos = saldo-estoq.cod-dep
                    d-saldo-fisico        = saldo-estoq.qtidade-atu
                    l-achei               = YES.
            END.
       END.
       ELSE DO:                                 
            ASSIGN
                tt_reservas.it_codigo = saldo-estoq.it-codigo
                tt_reservas.cod_depos = saldo-estoq.cod-dep
                d-saldo-fisico        = saldo-estoq.qtidade-atu
                l-achei               = YES.
      END.
      IF l-achei THEN LEAVE.
    END.
    
    ASSIGN tt_reservas.lista_lotes = ""
           tt_reservas.tem_lote    = NO.
    IF tt_reservas.it_codigo <> "" THEN DO:
        FOR EACH saldo-estoq WHERE saldo-estoq.cod-localiz = tt_reservas.cod_loc AND 
                                   saldo-estoq.it-codigo   = tt_reservas.it_codigo AND
                                   saldo-estoq.qtidade-atu > 0 NO-LOCK:
            IF saldo-estoq.lote <> "" AND saldo-estoq.lote <> " " AND saldo-estoq.lote <> ? THEN DO:
                ASSIGN tt_reservas.tem_lote = YES.
                IF tt_reservas.lista_lotes = "" THEN
                    ASSIGN tt_reservas.lista_lotes = saldo-estoq.lote.
                ELSE IF LOOKUP(saldo-estoq.lote, tt_reservas.lista_lotes) = 0 THEN
                    ASSIGN tt_reservas.lista_lotes = tt_reservas.lista_lotes + "," + saldo-estoq.lote.
            END.
        END.
        IF tt_reservas.lista_lotes <> "" THEN 
            ASSIGN tt_reservas.lote = ENTRY(1, tt_reservas.lista_lotes).
    END.
    
    FOR EACH aloca-reserva WHERE aloca-reserva.nr-ord-prod = tt_reservas.nr_ordem   AND
                                 aloca-reserva.nr-ord-prod <> 0                     AND
                                 aloca-reserva.cod-localiz = tt_reservas.cod_loc    AND
                                 aloca-reserva.cod-depos   <> "CQ"                  AND 
                                 aloca-reserva.quant-aloc  > 0                      NO-LOCK: 
        ASSIGN              
            tt_reservas.it_codigo = aloca-reserva.it-codigo
            tt_reservas.cod_depos = aloca-reserva.cod-dep
            d-saldo-fisico        = aloca-reserva.quant-aloc.                                                                                                                   
    END.
   
    FOR FIRST mgcad.localizacao WHERE localizacao.cod-localiz = tt_reservas.cod_loc NO-LOCK:
        ASSIGN tt_reservas.desc_loc  = localizacao.descricao
               tt_reservas.cod_depos = localizacao.cod-depos.
    END.
    
    /* VALIDAÄÂES DE DEP‡SITO COM A NOVA REGRA FLEX÷VEL DO PRP E TRAVA DA FILIAL */
    IF l-pedido-filial = YES AND (tt_reservas.cod_depos = "PRP" OR tt_reservas.cod_depos = "CQ") THEN DO:
        CREATE tt_erros.
        ASSIGN tt_erros.cod_erro  = 9988
               tt_erros.desc_erro = "Atená∆o: Pedidos de Filial n∆o podem consumir saldo do dep¢sito " + tt_reservas.cod_depos + ".".
        jsonOutput = NEW JSONObject().
        jsonOutput:READ(TEMP-TABLE tt_erros:HANDLE).
        RETURN.
    END.
    ELSE IF l-pedido-prp = YES AND tt_reservas.cod_depos = "CQ" THEN DO:
        CREATE tt_erros.
        ASSIGN tt_erros.cod_erro  = 9988
               tt_erros.desc_erro = "Atená∆o: Pedidos PRP n∆o podem consumir saldo do dep¢sito CQ.".
        jsonOutput = NEW JSONObject().
        jsonOutput:READ(TEMP-TABLE tt_erros:HANDLE).
        RETURN.
    END.
    ELSE IF l-pedido-prp = NO AND l-pedido-filial = NO AND (tt_reservas.cod_depos = "PRP" OR tt_reservas.cod_depos = "CQ") THEN DO:
        CREATE tt_erros.
        ASSIGN tt_erros.cod_erro  = 9988
               tt_erros.desc_erro = "Atená∆o: Pedidos normais n∆o podem consumir do dep¢sito " + tt_reservas.cod_depos + ".".
        jsonOutput = NEW JSONObject().
        jsonOutput:READ(TEMP-TABLE tt_erros:HANDLE).
        RETURN.
    END.

    FOR FIRST ITEM WHERE ITEM.it-codigo = tt_reservas.it_codigo AND 
                         ITEM.it-codigo <> "" NO-LOCK:
        ASSIGN tt_reservas.desc_item = ITEM.desc-item.
    END.

    IF tt_reservas.nr_ordem <> 0 AND tt_reservas.it_codigo <> "" THEN DO:
        RUN pi-necessidadeOrdem (INPUT tt_reservas.nr_ordem, INPUT tt_reservas.it_codigo, OUTPUT d-necessidade).
        
        IF d-necessidade < d-saldo-fisico OR d-saldo-fisico = 0 THEN
            ASSIGN tt_reservas.quant = d-necessidade.
        ELSE
            ASSIGN tt_reservas.quant = d-saldo-fisico.
            
        IF tt_reservas.quant < 0 THEN ASSIGN tt_reservas.quant = 0.
    END.
    ELSE IF tt_reservas.nr_pedido <> 0 AND tt_reservas.it_codigo <> "" THEN DO:
        ASSIGN d-qt-pedida    = 0
               d-qt-separada  = 0
               d-qt-alocada   = 0.
               
        FOR FIRST ped-venda WHERE ped-venda.nr-pedido = tt_reservas.nr_pedido NO-LOCK,
            EACH ped-item OF ped-venda WHERE ped-item.it-codigo = tt_reservas.it_codigo NO-LOCK:
            
            ASSIGN d-qt-pedida = d-qt-pedida + ped-item.qt-pedida.
            
            FOR EACH es-ped-item-separ WHERE es-ped-item-separ.nome-abrev   = ped-item.nome-abrev
                                         AND es-ped-item-separ.nr-pedcli    = ped-item.nr-pedcli
                                         AND es-ped-item-separ.nr-sequencia = ped-item.nr-sequencia
                                         AND es-ped-item-separ.it-codigo    = ped-item.it-codigo NO-LOCK:
                ASSIGN d-qt-separada = d-qt-separada + es-ped-item-separ.qt-separada.
            END.
            
            FOR EACH ped-saldo WHERE ped-saldo.nome-abrev  = ped-item.nome-abrev
                                 AND ped-saldo.nr-pedcli   = ped-item.nr-pedcli
                                 AND ped-saldo.nr-seq-item = ped-item.nr-sequencia 
                                 AND ped-saldo.it-codigo   = ped-item.it-codigo NO-LOCK:
                ASSIGN d-qt-alocada = d-qt-alocada + ped-saldo.qt-aloc-ped.
            END.
        END.
        
        ASSIGN d-necessidade = d-qt-pedida - d-qt-separada - d-qt-alocada.
        
        IF d-necessidade < d-saldo-fisico OR d-saldo-fisico = 0 THEN
            ASSIGN tt_reservas.quant = d-necessidade.
        ELSE
            ASSIGN tt_reservas.quant = d-saldo-fisico.
            
        IF tt_reservas.quant < 0 THEN ASSIGN tt_reservas.quant = 0.
    END.
    ELSE DO:
        ASSIGN tt_reservas.quant = d-saldo-fisico.
    END.
       
    jsonOutput = NEW JSONObject().
    jsonOutput:READ(TEMP-TABLE tt_reservas:HANDLE).
END.

PROCEDURE pi-dadosItemPick:
    DEF INPUT PARAM jsonInput   AS JsonObject NO-UNDO.
    DEF OUTPUT PARAM jsonOutput AS JsonObject NO-UNDO.
    
    DEFINE VARIABLE d-qt-pedida    AS DECIMAL NO-UNDO.
    DEFINE VARIABLE d-qt-separada  AS DECIMAL NO-UNDO.
    DEFINE VARIABLE d-qt-alocada   AS DECIMAL NO-UNDO.
    DEFINE VARIABLE d-saldo-fisico AS DECIMAL NO-UNDO. 
    DEFINE VARIABLE d-necessidade  AS DECIMAL NO-UNDO. 
    
    DEF VAR c-lista-prp   AS CHAR NO-UNDO INITIAL "01,02,03,04,05,42,43,44,45,46,87,88,20,24,21,22,23,25,26,77,28,29".
    DEF VAR l-pedido-prp  AS LOG  NO-UNDO.
    DEF VAR l-pedido-filial AS LOG NO-UNDO INITIAL NO.
  
    ASSIGN h-request = TEMP-TABLE tt_reservas:HANDLE.
    h-request:READ-JSON("longchar",jsonInput:GetJsonText("payload") ,"EMPTY" ).
    
    FIND FIRST tt_reservas EXCLUSIVE-LOCK NO-ERROR.

    IF INDEX(tt_reservas.it_codigo, "|") > 5 THEN 
        ASSIGN tt_reservas.it_codigo = SUBSTRING(tt_reservas.it_codigo, 6, INDEX(tt_reservas.it_codigo, "|") - 6).
    IF INDEX(tt_reservas.it_codigo, ";") > 0 THEN 
        ASSIGN tt_reservas.it_codigo = ENTRY(1, tt_reservas.it_codigo, ";").

    ASSIGN tt_reservas.desc_item = "Item n∆o encontrado"
           l-pedido-prp = NO
           l-pedido-filial = NO.
           
    IF tt_reservas.nr_ordem > 0 THEN DO:
        FIND FIRST ord-prod WHERE ord-prod.nr-ord-prod = tt_reservas.nr_ordem NO-LOCK NO-ERROR.
        IF AVAIL ord-prod AND ord-prod.nr-pedido <> "" THEN DO:
            FIND FIRST ped-venda WHERE ped-venda.nome-abrev = ord-prod.nome-abrev
                                   AND ped-venda.nr-pedcli  = ord-prod.nr-pedido NO-LOCK NO-ERROR.
            IF AVAIL ped-venda THEN DO:
                IF CAN-DO(c-lista-prp, STRING(ped-venda.tp-pedido)) THEN 
                    ASSIGN l-pedido-prp = YES.
                /* Regra de Ouro Filial */
                IF ped-venda.cod-emitente = 1 OR ped-venda.cod-emitente = 28991 THEN 
                    ASSIGN l-pedido-filial = YES
                           l-pedido-prp    = NO.
            END.
        END.
    END.
    ELSE IF tt_reservas.nr_pedido > 0 THEN DO:
        FIND FIRST ped-venda WHERE ped-venda.nr-pedido = tt_reservas.nr_pedido NO-LOCK NO-ERROR.
        IF AVAIL ped-venda THEN DO:
            IF CAN-DO(c-lista-prp, STRING(ped-venda.tp-pedido)) THEN 
                ASSIGN l-pedido-prp = YES.
            /* Regra de Ouro Filial */
            IF ped-venda.cod-emitente = 1 OR ped-venda.cod-emitente = 28991 THEN 
                ASSIGN l-pedido-filial = YES
                       l-pedido-prp    = NO.
        END.
    END.
    
    FOR FIRST ITEM WHERE ITEM.it-codigo = tt_reservas.it_codigo AND 
                         ITEM.it-codigo <> "" NO-LOCK:
        ASSIGN tt_reservas.desc_item = ITEM.desc-item.
        
        ASSIGN d-saldo-fisico = 0
               tt_reservas.lista_lotes = ""
               tt_reservas.tem_lote = NO.
               
        IF tt_reservas.cod_loc <> "" AND tt_reservas.cod_loc <> " " THEN DO:
            FOR EACH saldo-estoq WHERE saldo-estoq.cod-localiz = tt_reservas.cod_loc AND 
                                       saldo-estoq.it-codigo   = tt_reservas.it_codigo AND
                                       saldo-estoq.qtidade-atu > 0 NO-LOCK:
                ASSIGN d-saldo-fisico = d-saldo-fisico + saldo-estoq.qtidade-atu.
                
                IF saldo-estoq.lote <> "" AND saldo-estoq.lote <> " " AND saldo-estoq.lote <> ? THEN DO:
                    ASSIGN tt_reservas.tem_lote = YES.
                    IF tt_reservas.lista_lotes = "" THEN
                        ASSIGN tt_reservas.lista_lotes = saldo-estoq.lote.
                    ELSE IF LOOKUP(saldo-estoq.lote, tt_reservas.lista_lotes) = 0 THEN
                        ASSIGN tt_reservas.lista_lotes = tt_reservas.lista_lotes + "," + saldo-estoq.lote.
                END.
            END.
            IF tt_reservas.lista_lotes <> "" THEN 
                ASSIGN tt_reservas.lote = ENTRY(1, tt_reservas.lista_lotes).
        END.
        
        IF tt_reservas.nr_ordem <> 0 THEN DO:
            RUN pi-necessidadeOrdem (INPUT tt_reservas.nr_ordem, INPUT tt_reservas.it_codigo, OUTPUT d-necessidade).
            
            IF d-necessidade < d-saldo-fisico OR d-saldo-fisico = 0 THEN
                ASSIGN tt_reservas.quant = d-necessidade.
            ELSE
                ASSIGN tt_reservas.quant = d-saldo-fisico.
                
            IF tt_reservas.quant < 0 THEN ASSIGN tt_reservas.quant = 0.
        END.
        ELSE IF tt_reservas.nr_pedido <> 0 THEN DO:
            ASSIGN d-qt-pedida    = 0
                   d-qt-separada  = 0
                   d-qt-alocada   = 0.
                   
            FOR FIRST ped-venda WHERE ped-venda.nr-pedido = tt_reservas.nr_pedido NO-LOCK,
                EACH ped-item OF ped-venda WHERE ped-item.it-codigo = tt_reservas.it_codigo NO-LOCK:
                
                ASSIGN d-qt-pedida = d-qt-pedida + ped-item.qt-pedida.
                
                FOR EACH es-ped-item-separ WHERE es-ped-item-separ.nome-abrev   = ped-item.nome-abrev
                                             AND es-ped-item-separ.nr-pedcli    = ped-item.nr-pedcli
                                             AND es-ped-item-separ.nr-sequencia = ped-item.nr-sequencia
                                             AND es-ped-item-separ.it-codigo    = ped-item.it-codigo NO-LOCK:
                    ASSIGN d-qt-separada = d-qt-separada + es-ped-item-separ.qt-separada.
                END.
                
                FOR EACH ped-saldo WHERE ped-saldo.nome-abrev  = ped-item.nome-abrev
                                     AND ped-saldo.nr-pedcli   = ped-item.nr-pedcli
                                     AND ped-saldo.nr-seq-item = ped-item.nr-sequencia 
                                     AND ped-saldo.it-codigo   = ped-item.it-codigo NO-LOCK:
                    ASSIGN d-qt-alocada = d-qt-alocada + ped-saldo.qt-aloc-ped.
                END.
            END.
            
            ASSIGN d-necessidade = d-qt-pedida - d-qt-separada - d-qt-alocada.
            
            IF d-necessidade < d-saldo-fisico OR d-saldo-fisico = 0 THEN
                ASSIGN tt_reservas.quant = d-necessidade.
            ELSE
                ASSIGN tt_reservas.quant = d-saldo-fisico.
                
            IF tt_reservas.quant < 0 THEN ASSIGN tt_reservas.quant = 0.
        END.
        
        IF tt_reservas.cod_loc = "" OR tt_reservas.cod_loc = " " THEN DO:
            /* Modificado o critÇrio de busca por dep¢sito. Agora os pedidos PRP PUDERAM olhar saldos em outros dep¢sitos */
            FOR FIRST saldo-estoq WHERE saldo-estoq.it-codigo   = tt_reservas.it_codigo AND
                                        (saldo-estoq.cod-localiz = "" OR saldo-estoq.cod-localiz = " " OR saldo-estoq.cod-localiz = ?) AND
                                        saldo-estoq.qtidade-atu > 0 AND
                                        saldo-estoq.cod-dep <> "CQ" AND
                                        (l-pedido-filial = NO OR saldo-estoq.cod-dep <> "PRP") AND /* Filial n∆o usa PRP */
                                        (l-pedido-prp = YES OR saldo-estoq.cod-dep <> "PRP") /* Normal n∆o usa PRP. Mas PRP usa tudo! */ NO-LOCK:
                ASSIGN tt_reservas.cod_depos = saldo-estoq.cod-dep.
            END.
            
            IF tt_reservas.cod_depos = "" THEN DO:
                IF tt_reservas.nr_ordem <> 0 THEN DO:
                    FOR FIRST reservas WHERE reservas.nr-ord-prod = tt_reservas.nr_ordem AND
                                             reservas.it-codigo   = tt_reservas.it_codigo NO-LOCK:
                        ASSIGN tt_reservas.cod_depos = reservas.cod-depos.
                    END.
                END.
                IF tt_reservas.cod_depos = "" THEN ASSIGN tt_reservas.cod_depos = ITEM.deposito-pad.
            END.
            
            /* VALIDAÄÂES DE DEP‡SITO COM A NOVA REGRA FLEX÷VEL DO PRP E TRAVA DA FILIAL */
            IF l-pedido-filial = YES AND (tt_reservas.cod_depos = "PRP" OR tt_reservas.cod_depos = "CQ") THEN DO:
                CREATE tt_erros.
                ASSIGN tt_erros.cod_erro  = 9988
                       tt_erros.desc_erro = "Atená∆o: Pedidos de Filial n∆o podem consumir saldo do dep¢sito " + tt_reservas.cod_depos + ".".
                jsonOutput = NEW JSONObject().
                jsonOutput:READ(TEMP-TABLE tt_erros:HANDLE).
                RETURN.
            END.
            ELSE IF l-pedido-prp = YES AND tt_reservas.cod_depos = "CQ" THEN DO:
                CREATE tt_erros.
                ASSIGN tt_erros.cod_erro  = 9988
                       tt_erros.desc_erro = "Atená∆o: Pedidos PRP n∆o podem consumir saldo do dep¢sito CQ.".
                jsonOutput = NEW JSONObject().
                jsonOutput:READ(TEMP-TABLE tt_erros:HANDLE).
                RETURN.
            END.
            ELSE IF l-pedido-prp = NO AND l-pedido-filial = NO AND (tt_reservas.cod_depos = "PRP" OR tt_reservas.cod_depos = "CQ") THEN DO:
                CREATE tt_erros.
                ASSIGN tt_erros.cod_erro  = 9988
                       tt_erros.desc_erro = "Atená∆o: Pedidos normais n∆o podem consumir do dep¢sito " + tt_reservas.cod_depos + ".".
                jsonOutput = NEW JSONObject().
                jsonOutput:READ(TEMP-TABLE tt_erros:HANDLE).
                RETURN.
            END.
        END.
    END.         
    
    jsonOutput = NEW JSONObject().
    jsonOutput:READ(TEMP-TABLE tt_reservas:HANDLE).
END.

PROCEDURE pi-ordemReserva:
    DEF INPUT PARAM jsonInput   AS JsonObject NO-UNDO.
    DEF OUTPUT PARAM jsonOutput AS JsonObject NO-UNDO.
    
    DEFINE VARIABLE l-erro AS LOGICAL      NO-UNDO.
    DEFINE VARIABLE h-ceapi001k AS HANDLE      NO-UNDO.
    DEFINE VARIABLE cpapi013 AS HANDLE      NO-UNDO.
    DEFINE VARIABLE aux-dep-ent AS CHARACTER   NO-UNDO.
    DEFINE VARIABLE l-achei AS LOGICAL NO-UNDO.
    DEFINE VARIABLE aux-loc-ent AS CHARACTER   NO-UNDO.
    
    DEFINE VARIABLE d-necessidade AS DECIMAL NO-UNDO.
    DEFINE VARIABLE d-qt-pedida   AS DECIMAL NO-UNDO.
    DEFINE VARIABLE d-qt-separada AS DECIMAL NO-UNDO.
    DEFINE VARIABLE d-qt-alocada  AS DECIMAL NO-UNDO.

    DEF VAR c-lista-prp   AS CHAR NO-UNDO INITIAL "01,02,03,04,05,42,43,44,45,46,87,88,20,24,21,22,23,25,26,77,28,29".
    DEF VAR l-pedido-prp  AS LOG  NO-UNDO.
    DEF VAR l-pedido-filial AS LOG NO-UNDO INITIAL NO.
    
    ASSIGN
        l-erro = no
        h-request = TEMP-TABLE tt_reservas:HANDLE.
        
    h-request:READ-JSON("longchar",jsonInput:GetJsonText("payload") ,"EMPTY" ).
    
    ASSIGN l-erro = NO.
    EMPTY TEMP-TABLE tt_erros.
    
    FOR EACH tt_reservas NO-LOCK where tt_reservas.separa > 0 AND 
                                       tt_reservas.separa <= tt_reservas.quant:
        assign
            tt_reservas.nr_ordem  = IF tt_reservas.nr_ordem = ? THEN 0 ELSE tt_reservas.nr_ordem
            tt_reservas.nr_pedido = IF tt_reservas.nr_pedido = ? THEN 0 ELSE tt_reservas.nr_pedido
            l-pedido-prp          = NO
            l-pedido-filial       = NO. 
            
        IF INDEX(tt_reservas.cod_loc, " - ") > 0 THEN 
            ASSIGN tt_reservas.cod_loc = TRIM(ENTRY(1, tt_reservas.cod_loc, " - ")).
            
        IF tt_reservas.nr_ordem > 0 THEN DO:
            RUN pi-necessidadeOrdem (INPUT tt_reservas.nr_ordem, INPUT tt_reservas.it_codigo, OUTPUT d-necessidade).
            
            IF d-necessidade <= 0 OR tt_reservas.separa > d-necessidade THEN DO:
                CREATE tt_erros.
                ASSIGN
                    tt_erros.cod_erro  = 9988 
                    tt_erros.desc_erro = "Atená∆o: A Ordem j† foi atendida para este item ou a qt informada excede o pendente (" + STRING(MAX(0, d-necessidade)) + " un).".
                jsonOutput = NEW JSONObject().    
                jsonOutput:READ(TEMP-TABLE tt_erros:HANDLE).
                RETURN.
            END.
        END.
        ELSE IF tt_reservas.nr_pedido > 0 THEN DO:
            ASSIGN d-qt-pedida   = 0
                   d-qt-separada = 0
                   d-qt-alocada  = 0
                   d-necessidade = 0.
                   
            FOR FIRST ped-venda WHERE ped-venda.nr-pedido = tt_reservas.nr_pedido NO-LOCK,
                EACH ped-item OF ped-venda WHERE ped-item.it-codigo = tt_reservas.it_codigo NO-LOCK:
                
                ASSIGN d-qt-pedida = d-qt-pedida + ped-item.qt-pedida.
                
                FOR EACH es-ped-item-separ WHERE es-ped-item-separ.nome-abrev   = ped-item.nome-abrev
                                             AND es-ped-item-separ.nr-pedcli    = ped-item.nr-pedcli
                                             AND es-ped-item-separ.nr-sequencia = ped-item.nr-sequencia
                                             AND es-ped-item-separ.it-codigo    = ped-item.it-codigo NO-LOCK:
                    ASSIGN d-qt-separada = d-qt-separada + es-ped-item-separ.qt-separada.
                END.
                
                FOR EACH ped-saldo WHERE ped-saldo.nome-abrev  = ped-item.nome-abrev
                                     AND ped-saldo.nr-pedcli   = ped-item.nr-pedcli
                                     AND ped-saldo.nr-seq-item = ped-item.nr-sequencia 
                                     AND ped-saldo.it-codigo   = ped-item.it-codigo NO-LOCK:
                    ASSIGN d-qt-alocada = d-qt-alocada + ped-saldo.qt-aloc-ped.
                END.
            END.
            
            ASSIGN d-necessidade = d-qt-pedida - d-qt-separada - d-qt-alocada.
            
            IF d-necessidade <= 0 OR tt_reservas.separa > d-necessidade THEN DO:
                CREATE tt_erros.
                ASSIGN
                    tt_erros.cod_erro  = 9988 
                    tt_erros.desc_erro = "Atená∆o: O Pedido j† foi atendido para este item ou a qt informada excede o pendente (" + STRING(MAX(0, d-necessidade)) + " un).".
                jsonOutput = NEW JSONObject().    
                jsonOutput:READ(TEMP-TABLE tt_erros:HANDLE).
                RETURN.
            END.
        END.

        IF tt_reservas.nr_ordem > 0 THEN DO:
            FIND FIRST reservas WHERE reservas.nr-ord-prod =  tt_reservas.nr_ordem AND
                                      reservas.it-codigo   =  tt_reservas.it_codigo EXCLUSIVE-LOCK NO-ERROR.
            FIND FIRST ord-prod OF reservas NO-LOCK NO-ERROR.                                       
            IF NOT avail reservas THEN DO:
                CREATE tt_erros.
                ASSIGN
                    tt_erros.cod_erro  = 99998 
                    tt_erros.desc_erro = "ERRO Item: " +  tt_reservas.it_codigo + " n∆o Ç reserva da ordem".
                jsonOutput = NEW JSONObject().    
                jsonOutput:READ(TEMP-TABLE tt_erros:HANDLE).
                RETURN.  
            END.
            
            IF AVAIL ord-prod AND ord-prod.nr-pedido <> "" THEN DO:
                FIND FIRST ped-venda WHERE ped-venda.nome-abrev = ord-prod.nome-abrev
                                       AND ped-venda.nr-pedcli  = ord-prod.nr-pedido NO-LOCK NO-ERROR.
                IF AVAIL ped-venda THEN DO: 
                    IF CAN-DO(c-lista-prp, STRING(ped-venda.tp-pedido)) THEN 
                        ASSIGN l-pedido-prp = YES.
                    /* Regra de Ouro Filial */
                    IF ped-venda.cod-emitente = 1 OR ped-venda.cod-emitente = 28991 THEN 
                        ASSIGN l-pedido-filial = YES
                               l-pedido-prp    = NO.
                END.
            END.
        END.
        
        IF tt_reservas.nr_pedido > 0 THEN DO:
            FIND FIRST ped-venda WHERE ped-venda.nr-pedido =  tt_reservas.nr_pedido NO-LOCK no-error.
            
            IF AVAIL ped-venda THEN DO: 
                IF CAN-DO(c-lista-prp, STRING(ped-venda.tp-pedido)) THEN 
                    ASSIGN l-pedido-prp = YES.
                /* Regra de Ouro Filial */
                IF ped-venda.cod-emitente = 1 OR ped-venda.cod-emitente = 28991 THEN 
                    ASSIGN l-pedido-filial = YES
                           l-pedido-prp    = NO.
            END.
                    
            FIND FIRST ped-item OF ped-venda WHERE ped-item.it-codigo = tt_reservas.it_codigo NO-LOCK NO-ERROR.
            if avail ped-item then l-achei = yes.
            else do:
                for each ord-prod WHERE ord-prod.nome-abrev   = ped-venda.nome-abrev    AND
                                        ord-prod.nr-pedido    = ped-venda.nr-pedcli     no-lock:
                    for first reserva of ord-prod where reserva.it-codigo = tt_reservas.it_codigo no-lock:
                        l-achei = yes.  
                    end.
                end.
            end.
            if not l-achei then do:     
                CREATE tt_erros.
                ASSIGN
                    tt_erros.cod_erro  = 99998 
                    tt_erros.desc_erro = "ERRO Item: " +  tt_reservas.it_codigo + " n∆o Ç item do pedido.".
                jsonOutput = NEW JSONObject().    
                jsonOutput:READ(TEMP-TABLE tt_erros:HANDLE).
                RETURN.
            end.
        END.
        
        FOR FIRST mgcad.localizacao WHERE mgcad.localizacao.cod-localiz = tt_reservas.cod_loc NO-LOCK:
            ASSIGN tt_reservas.cod_depos = mgcad.localizacao.cod-depos.
        END.
        
        /* VALIDAÄÂES DE DEP‡SITO COM A NOVA REGRA FLEX÷VEL DO PRP E TRAVA DA FILIAL */
        IF l-pedido-filial = YES AND (tt_reservas.cod_depos = "PRP" OR tt_reservas.cod_depos = "CQ") THEN DO:
            CREATE tt_erros.
            ASSIGN tt_erros.cod_erro  = 99998 
                   tt_erros.desc_erro = "ERRO: Pedidos de Filial n∆o podem consumir itens do dep¢sito " + tt_reservas.cod_depos + ".".
            jsonOutput = NEW JSONObject().    
            jsonOutput:READ(TEMP-TABLE tt_erros:HANDLE).
            RETURN.
        END.
        ELSE IF l-pedido-prp = YES AND tt_reservas.cod_depos = "CQ" THEN DO:
            CREATE tt_erros.
            ASSIGN tt_erros.cod_erro  = 99998 
                   tt_erros.desc_erro = "ERRO: Pedidos PRP n∆o podem consumir itens do dep¢sito CQ.".
            jsonOutput = NEW JSONObject().    
            jsonOutput:READ(TEMP-TABLE tt_erros:HANDLE).
            RETURN.
        END.
        ELSE IF l-pedido-prp = NO AND l-pedido-filial = NO AND (tt_reservas.cod_depos = "PRP" OR tt_reservas.cod_depos = "CQ") THEN DO:
            CREATE tt_erros.
            ASSIGN tt_erros.cod_erro  = 99998 
                   tt_erros.desc_erro = "ERRO: Pedidos normais n∆o podem consumir itens do dep¢sito " + tt_reservas.cod_depos + ".".
            jsonOutput = NEW JSONObject().    
            jsonOutput:READ(TEMP-TABLE tt_erros:HANDLE).
            RETURN.
        END.
        
        FIND FIRST ITEM WHERE item.it-codigo = tt_reservas.it_codigo NO-LOCK no-error.
        IF NOT AVAIL ITEM  THEN DO:
            CREATE tt_erros.
            ASSIGN
                tt_erros.cod_erro  = 99998 
                tt_erros.desc_erro = "ERRO Transferir: " +  tt_reservas.it_codigo + " n∆o encontrado."
            jsonOutput = NEW JSONObject().    
            jsonOutput:READ(TEMP-TABLE tt_erros:HANDLE).
            RETURN.     
        END.

        IF l-pedido-prp THEN DO:
            ASSIGN aux-dep-ent = "PRP"
                   aux-loc-ent = "SEPARACAO_PRP".
        END.
        ELSE DO:
            ASSIGN aux-dep-ent = "PRO"
                   aux-loc-ent = "RESERVA_ORDEM".
        END.
    
        EMPTY TEMP-TABLE tt-movto.
        EMPTY TEMP-TABLE tt-erro.
    
        run cep/ceapi001k.p persistent set h-ceapi001k.        
        
        /* BLOCO DE LOCK SILENCIOSO - FIM DO ERRO IN USE NO COLETOR */
        REPEAT:
            /* Se as tabelas estiverem trancadas no momento da transferencia, 
               o loop vai aguardar silenciosamente (NO-WAIT) sem exibir mensagem pro separador */
            IF tt_reservas.nr_ordem > 0 AND AVAIL ord-prod THEN  DO:
                RUN esp/esce1003.p ("desaloca",                 
                                    ord-prod.nr-ord-produ,      
                                    ord-prod.it-codigo,         
                                    tt_reservas.it_codigo,      
                                    "",                         
                                    tt_reservas.cod_depos,      
                                    tt_reservas.cod_loc,        
                                    "",                         
                                    tt_reservas.separa).        
            END.
            ELSE IF tt_reservas.nr_pedido > 0 AND AVAIL ped-venda THEN DO:
                RUN esp/alocapedido.r ("desaloca",
                                        ped-venda.nr-pedido,
                                        tt_reservas.it_codigo,
                                        tt_reservas.separa).
            END.
            
            /* Sai do laáo infinito porque o lock foi bem sucedido */
            LEAVE.
        END.
        /* ======================================================== */
        
        create tt-movto.
        assign 
            tt-movto.cod-versao-integracao  = 1
            tt-movto.cod-prog-orig          = "ALFA"
            tt-movto.tipo-trans             = 2
            tt-movto.esp-docto              = 33
            tt-movto.dt-trans               = TODAY
            tt-movto.ct-codigo              = "6101010009"
            tt-movto.nro-docto              = string(tt_reservas.nr_ordem) + " - " + tt_reservas.matricula_operador 
            tt-movto.cod-depos              = upper(tt_reservas.cod_depos)
            tt-movto.cod-estabel            = IF AVAIL ord-prod THEN upper(ord-prod.cod-estabel) ELSE "1"
            tt-movto.it-codigo              = tt_reservas.it_codigo   
            tt-movto.cod-refer              = item.cod-refer   
            tt-movto.cod-localiz            = upper(tt_reservas.cod_loc)
            tt-movto.lote                   = IF tt_reservas.lote = ? THEN "" ELSE tt_reservas.lote 
            tt-movto.quantidade             = tt_reservas.separa
            tt-movto.un                     = item.un
            tt-movto.usuario                = "integrador"
            tt-movto.nr-ord-produ           = tt_reservas.nr_ordem.

        create tt-movto.
        assign 
            tt-movto.cod-versao-integracao  = 1
            tt-movto.cod-prog-orig          = "ALFA"
            tt-movto.tipo-trans             = 1
            tt-movto.esp-docto              = 33
            tt-movto.dt-trans               = TODAY
            tt-movto.ct-codigo              = "6101010009"
            tt-movto.nro-docto              = string(tt_reservas.nr_ordem) + " - " + tt_reservas.matricula_operador 
            tt-movto.cod-depos              = upper(aux-dep-ent)
            tt-movto.cod-estabel            = IF AVAIL ord-prod THEN upper(ord-prod.cod-estabel) ELSE "1"
            tt-movto.it-codigo              = tt_reservas.it_codigo   
            tt-movto.cod-refer              = item.cod-refer   
            tt-movto.cod-localiz            = upper(aux-loc-ent)
            tt-movto.lote                   = IF tt_reservas.lote = ? THEN "" ELSE tt_reservas.lote 
            tt-movto.quantidade             = tt_reservas.separa
            tt-movto.un                     = item.un
            tt-movto.usuario                = "integrador"
            tt-movto.nr-ord-produ           = tt_reservas.nr_ordem.
        
        run pi-execute in h-ceapi001k (input-output table tt-movto,
                                       input-output table tt-erro,
                                       input NO).
        l-erro = NO.                                       
        delete procedure h-ceapi001k.
        
        FOR EACH tt-erro:
            LOG-MANAGER:WRITE-MESSAGE(">>>>>>>>>>>> " + tt-erro.mensagem).
            CREATE tt_erros.
            ASSIGN
                tt_erros.cod_erro  = tt-erro.cd-erro 
                tt_erros.desc_erro = "ERRO Transferir: " +  tt_reservas.it_codigo + " - " + tt-erro.mensagem
                l-erro = YES.
        END.

        IF l-erro THEN DO:
            jsonOutput = NEW JSONObject().
            jsonOutput:READ(TEMP-TABLE tt_erros:HANDLE).
            RETURN. 
        END.
        ELSE DO:
            /* BLOCO DE LOCK SILENCIOSO PARA A ALOCAÄ«O DO SALDO NO NOVO DEP‡SITO */
            REPEAT:
                IF tt_reservas.nr_ordem > 0 AND AVAIL ord-prod THEN  DO:
                    RUN esp/esce1003.p ("aloca",                    
                                        ord-prod.nr-ord-produ,      
                                        ord-prod.it-codigo,         
                                        tt_reservas.it_codigo,      
                                        "",                         
                                        aux-dep-ent,                
                                        aux-loc-ent,                
                                        IF tt_reservas.lote = ? THEN "" ELSE tt_reservas.lote,
                                        tt_reservas.separa).        
                END.
                ELSE IF tt_reservas.nr_pedido > 0 AND AVAIL ped-venda THEN DO:
                     RUN esp/alocapedido.r ("aloca",
                                            ped-venda.nr-pedido,
                                            tt_reservas.it_codigo,
                                            tt_reservas.separa).
                END.
                
                LEAVE. /* Sai do laáo infinito porque o lock foi bem sucedido */
            END.
            /* ======================================================== */
            
            l-erro = NO.
            IF tt_reservas.nr_ordem > 0 THEN DO:
                FIND FIRST es-resevas-pulmao WHERE es-resevas-pulmao.it-codigo    = tt_reservas.it_codigo AND
                                                   es-resevas-pulmao.nr-ord-produ = ord-prod.nr-ord-produ EXCLUSIVE-LOCK NO-ERROR.
                IF NOT AVAIL es-resevas-pulmao THEN DO:
                    CREATE es-resevas-pulmao.
                    ASSIGN
                        es-resevas-pulmao.it-codigo     = reservas.it-codigo
                        es-resevas-pulmao.nr-ord-produ  = ord-prod.nr-ord-produ
                        es-resevas-pulmao.dt-inicio     = NOW
                        es-resevas-pulmao.qt-separada   = 0.
                END.
                ASSIGN
                    es-resevas-pulmao.dt-fim      = NOW
                    es-resevas-pulmao.qt-separada = es-resevas-pulmao.qt-separada + tt_reservas.separa.
            END.        
            
        END.
        IF AVAIL reservas THEN DO:
            ASSIGN
                reservas.cod-depos   = aux-dep-ent
                reservas.cod-localiz = upper(aux-loc-ent).                
        END.                
                            
    END. /* FECHA FOR EACH tt_reservas */

    CREATE tt_erros.
    ASSIGN  
        tt_erros.cod_erro  = 99999
        tt_erros.desc_erro =  "Item Transferido".
        
    jsonOutput = NEW JSONObject().
    jsonOutput:READ(TEMP-TABLE tt_erros:HANDLE). 
    RETURN.        
END.



PROCEDURE pi-getSaidaTransf:
    DEF INPUT PARAM jsonInput   AS JsonObject NO-UNDO.
    DEF OUTPUT PARAM jsonOutput AS JsonObject NO-UNDO.
    DEFINE VARIABLE l-achei AS LOGICAL     NO-UNDO.
    
    ASSIGN
        h-request = TEMP-TABLE tt_item:HANDLE.
        
    h-request:READ-JSON("longchar",jsonInput:GetJsonText("payload") ,"EMPTY" ).
    FIND FIRST tt_item NO-ERROR.
    assign
        tt_item.it_codigo = ""
        tt_item.descricao = "ITEM N«O ENCONTRADO"
        tt_item.tem_lote  = NO
        tt_item.lista_lotes = "".
    
    FOR EACH saldo-estoq WHERE saldo-estoq.cod-localiz = tt_item.cod_loc_sai AND saldo-estoq.qtidade-atu > 0 NO-LOCK:
        FIND FIRST ITEM OF saldo-estoq NO-LOCK NO-ERROR.
        ASSIGN
            tt_item.it_codigo      = ITEM.IT-CODIGO
            tt_item.descricao      = ITEM.desc-item
            tt_item.un             = ITEM.un
            tt_item.saldo          = saldo-estoq.qtidade-atu  
            tt_item.quantidade     = saldo-estoq.qtidade-atu  
            tt_item.cod_dep_sai    = saldo-estoq.cod-dep.
            
        /* IN÷CIO DA L‡GICA DE LOTE */
        IF saldo-estoq.lote <> "" AND saldo-estoq.lote <> " " AND saldo-estoq.lote <> ? THEN DO:
            ASSIGN tt_item.tem_lote = YES.
            IF tt_item.lista_lotes = "" THEN
                ASSIGN tt_item.lista_lotes = saldo-estoq.lote.
            ELSE IF LOOKUP(saldo-estoq.lote, tt_item.lista_lotes) = 0 THEN
                ASSIGN tt_item.lista_lotes = tt_item.lista_lotes + "," + saldo-estoq.lote.
        END.
        /* FIM DA L‡GICA DE LOTE */
    END. 
    
    IF tt_item.lista_lotes <> "" THEN 
        ASSIGN tt_item.lote = ENTRY(1, tt_item.lista_lotes).
            
    jsonOutput = NEW JSONObject().
    jsonOutput:READ(TEMP-TABLE tt_item:HANDLE).
END PROCEDURE.       



PROCEDURE pi-ordemSepara:
    DEF INPUT PARAM jsonInput   AS JsonObject NO-UNDO.
    DEF OUTPUT PARAM jsonOutput AS JsonObject NO-UNDO.
    
    DEF VAR Jobj_reservas AS JsonArray NO-UNDO.
    
    h-request = TEMP-TABLE tt_ordem:HANDLE.
    h-request:READ-JSON("longchar",jsonInput:GetJsonText("payload") ,"EMPTY" ).
    
    FOR FIRST tt_ordem:
        FOR LAST ord-prod NO-LOCK WHERE ord-prod.nr-ord-produ = tt_ordem.nr_ordem:
            FIND FIRST ITEM OF ord-prod NO-LOCK NO-ERROR.
            ASSIGN
                tt_ordem.it_codigo = substring(ord-prod.it-codigo + " - " + ITEM.desc-item, 1, 40).
                
            FOR EACH reservas OF ord-prod NO-LOCK BY reservas.it-codigo:
                FIND FIRST ITEM OF reservas NO-LOCK NO-ERROR.
                IF ITEM.compr-fabric = 1 AND tt_ordem.tipo = "F"  THEN NEXT.
                IF ITEM.compr-fabric = 2 AND tt_ordem.tipo = "C"  THEN NEXT.
                
                FIND FIRST tt_reservas WHERE tt_reservas.it_codigo = reservas.it-codigo NO-ERROR.
                IF NOT AVAIL tt_reservas THEN   DO:
                     CREATE tt_reservas.
                     ASSIGN
                        tt_reservas.it_codigo = reservas.it-codigo
                        tt_reservas.nr_ordem  = ord-prod.nr-ord-produ
                        tt_reservas.desc_item = ITEM.desc-item
                        tt_reservas.cod_depos = reservas.cod-depos. 
                        
                    FOR EACH aloca-reserva WHERE aloca-reserva.nr-ord-prod = reservas.nr-ord-prod AND
                                                 aloca-reserva.it-codigo   = reservas.it-codigo   AND 
                                                 aloca-reserva.item-pai    = reservas.item-pai    AND 
                                                 aloca-reserva.cod-depos  <> "CQ"                 AND 
                                                 aloca-reserva.quant-aloc  > 0                    NO-LOCK: 
                        assign
                                tt_reservas.cod_depos = aloca-reserva.cod-depos.                                                                                            
                   END.                              
                   
                   IF reservas.qt-aloc <= 0 THEN DO:
                        FOR FIRST saldo-estoq WHERE saldo-estoq.it-codigo = reservas.it-codigo   AND
                                                    saldo-estoq.qtidade-atu > 0                 AND 
                                                    saldo-estoq.cod-localiz <> ""               NO-LOCK:
                            assign
                                tt_reservas.cod_depos = reservas.cod-depos.
                        END.
                    END.
                          
                    FOR FIRST  es-resevas-pulmao WHERE es-resevas-pulmao.it-codigo    = tt_reservas.it_codigo AND
                                                       es-resevas-pulmao.nr-ord-produ = tt_reservas.nr_ordem NO-LOCK:
                        tt_reservas.quant = tt_reservas.quant - es-resevas-pulmao.qt-separada. 
                    END.    
                END.
                ASSIGN
                tt_reservas.quant = tt_reservas.quant + reservas.Quant-orig.
            END.    
        END.
    END.
    
    Jobj_reservas = NEW JsonArray().
    Jobj_reservas:READ(TEMP-TABLE tt_reservas:HANDLE).
    
    jsonOutput = NEW JSONObject().
    jsonOutput:READ(TEMP-TABLE tt_ordem:HANDLE).
    jsonOutput:ADD("reservas", Jobj_reservas).
END. 

PROCEDURE pi-pedidoSepara:
    DEF INPUT PARAM jsonInput   AS JsonObject NO-UNDO.
    DEF OUTPUT PARAM jsonOutput AS JsonObject NO-UNDO.
    
    DEF VAR Jobj_reservas AS JsonArray NO-UNDO.
    
    ASSIGN h-request = TEMP-TABLE tt_reservas:HANDLE.
    h-request:READ-JSON("longchar",jsonInput:GetJsonText("payload") ,"EMPTY" ).
    
    FOR FIRST tt_reservas:
        ASSIGN tt_reservas.des_pedido = "PEDIDO N«O ENCONTRADO".
        
        FOR FIRST ped-venda WHERE ped-venda.nr-pedido = tt_reservas.nr_pedido NO-LOCK:
            ASSIGN tt_reservas.des_pedido = ped-venda.nr-pedcli + " - " + ped-venda.nome-abrev.   
        END.
    END.
    
    Jobj_reservas = NEW JsonArray().
    Jobj_reservas:READ(TEMP-TABLE tt_reservas:HANDLE).
    
    jsonOutput = NEW JSONObject().
    jsonOutput:ADD("reservas", Jobj_reservas).
END. 

PROCEDURE pi-saldo:
    DEF INPUT PARAM jsonInput   AS JsonObject NO-UNDO.
    DEF OUTPUT PARAM jsonOutput AS JsonObject NO-UNDO.
   
    if l-debug then MESSAGE "pi-saldo".

    h-request = TEMP-TABLE tt_item:HANDLE.
    h-request:READ-JSON("longchar",jsonInput:GetJsonText("payload") ,"EMPTY" ).

    FOR FIRST tt_item EXCLUSIVE-LOCK:
        ASSIGN
            tt_item.it_codigo = ""
            tt_item.descricao = "ORDEM N«O ENCONTRADA".
            
        FOR FIRST saldo-estoq WHERE saldo-estoq.cod-localiz = tt_item.cod_loc_sai NO-LOCK:
            FIND FIRST ITEM OF saldo-estoq NO-LOCK NO-ERROR.
            ASSIGN                
                tt_item.it_codigo   = ITEM.it-codigo
                tt_item.descricao   = ITEM.desc-item
                tt_item.un          = ITEM.un
                tt_item.cod_dep_sai = saldo-estoq.cod-depos
                tt_item.cod_loc_sai = saldo-estoq.cod-localiz
                tt_item.saldo       = saldo-estoq.qtidade-atu.
        END.
    END.
    jsonOutput = NEW JSONObject().
    jsonOutput:READ(TEMP-TABLE tt_item:HANDLE).
END. 

PROCEDURE pi-ordem:
    DEF INPUT PARAM jsonInput   AS JsonObject NO-UNDO.
    DEF OUTPUT PARAM jsonOutput AS JsonObject NO-UNDO.
   
    if l-debug then MESSAGE "pi-ordem".

    h-request = TEMP-TABLE tt_item:HANDLE.
    h-request:READ-JSON("longchar",jsonInput:GetJsonText("payload") ,"EMPTY" ).

    FOR FIRST tt_item EXCLUSIVE-LOCK:
    
        IF INDEX(tt_item.nr_ordem, "|") > 5 THEN 
            ASSIGN tt_item.nr_ordem = SUBSTRING(tt_item.nr_ordem, 6, INDEX(tt_item.nr_ordem, "|") - 6).
        IF INDEX(tt_item.nr_ordem, ";") > 0 THEN 
            ASSIGN tt_item.nr_ordem = ENTRY(1, tt_item.nr_ordem, ";").
            
        IF INDEX(tt_item.it_codigo, "|") > 5 THEN 
            ASSIGN tt_item.it_codigo = SUBSTRING(tt_item.it_codigo, 6, INDEX(tt_item.it_codigo, "|") - 6).
        IF INDEX(tt_item.it_codigo, ";") > 0 THEN 
            ASSIGN tt_item.it_codigo = ENTRY(1, tt_item.it_codigo, ";").

        aux-ordem =  INT(tt_item.nr_ordem)  NO-ERROR.
        aux-ordem = IF tt_item.nr_ordem = ? THEN 0 ELSE aux-ordem.
    
        FIND FIRST ITEM WHERE ITEM.it-codigo = tt_item.it_codigo NO-LOCK NO-ERROR.
        ASSIGN
            tt_item.cod_loc_ent = ""
            tt_item.cod_dep_ent = ITEM.deposito-pad
            tt_item.cod_loc_ent = ITEM.cod-localiz.
            
        FOR FIRST ord-prod WHERE ord-prod.nr-ord-prod = aux-ordem AND ord-prod.nr-ord-prod > 0   NO-LOCK :
            FOR FIRST reservas OF ord-prod WHERE reservas.it-codigo = tt_item.it_codigo NO-LOCK:
                
                ASSIGN                
                    tt_item.it_codigo   = ITEM.it-codigo
                    tt_item.descricao   = ITEM.desc-item
                    tt_item.un          = ITEM.un
                    tt_item.cod_dep_ent = reservas.cod-depos
                    tt_item.cod_loc_ent = reservas.cod-localiz
                    tt_item.quantidade  = reservas.quant-orig.
            END.    
        END.
    END.
    jsonOutput = NEW JSONObject().
    jsonOutput:READ(TEMP-TABLE tt_item:HANDLE).
END. 

PROCEDURE pi-estabelecimento:
    DEF INPUT PARAM jsonInput AS JsonObject NO-UNDO.
    DEF OUTPUT PARAM jsonOutput AS JsonObject NO-UNDO.

    if l-debug then MESSAGE "pi-estabelecimento 1".

    FOR EACH estabelec NO-LOCK BY estabelec.cod-estab:
        IF NOT CAN-FIND(FIRST movto-estoq OF estabelec WHERE movto-estoq.dt-trans  >= TODAY - 360) THEN next.
        
        CREATE tt_estab.
        ASSIGN 
            tt_estab.cod_estab  = upper(estabelec.cod-estab)
            tt_estab.nome       = upper(estabelec.nome).
    END.

    if l-debug then MESSAGE "pi-estabelecimento 2".

    jsonOutput = NEW JSONObject().
    jsonOutput:READ(TEMP-TABLE tt_estab:HANDLE).
END.  

PROCEDURE pi-getFuncionario:
    DEF INPUT PARAM jsonInput AS JsonObject NO-UNDO.
    DEF OUTPUT PARAM jsonOutput AS JsonObject NO-UNDO.

    if l-debug then geralog(String(jsonInput:GetJsonText()), arquivo, YES).
    if l-debug then geralog(String(jsonInput:GetJsonText("payload")), arquivo, YES).

    h-request = TEMP-TABLE tt_item:HANDLE.
    h-request:READ-JSON("longchar",jsonInput:GetJsonText("payload") ,"EMPTY" ).

    FOR FIRST tt_item EXCLUSIVE-LOCK:
        if l-debug then geralog("INICIANDO pi-getFuncionario", arquivo, YES).
        if l-debug then geralog(string(tt_item.matricula), arquivo, YES).
       
        FOR FIRST funcionario WHERE funcionario.cdn_funcionario = tt_item.matricula AND
                                    (funcionario.dat_desligto_func > TODAY OR funcionario.dat_desligto_func = ?) NO-LOCK:
            FOR FIRST rh_pessoa_fisic OF funcionario WHERE rh_pessoa_fisic.dat_nascimento NE ? NO-LOCK:
                CREATE tt_colab.
                ASSIGN
                    tt_colab.matricula = funcionario.cdn_funcionario
                    tt_colab.nome_func = UPPER(rh_pessoa_fisic.nom_pessoa_fisic).
            END.
        END.
    END.
    jsonOutput = NEW JSONObject().
    jsonOutput:READ(TEMP-TABLE tt_colab:HANDLE).
END.

PROCEDURE pi-dadosItem:
    DEF INPUT PARAM jsonInput   AS JsonObject NO-UNDO.
    DEF OUTPUT PARAM jsonOutput AS JsonObject NO-UNDO.
    DEFINE VARIABLE aux-item    AS CHARACTER   NO-UNDO.
    DEFINE VARIABLE aux-ordem   AS INTEGER     NO-UNDO.
    DEFINE VARIABLE l-achei     AS LOGICAL     NO-UNDO.
    DEFINE VARIABLE l-modo-prp  AS LOGICAL     NO-UNDO INITIAL NO.

    if l-debug then MESSAGE "pi-dadosItem".

    h-request = TEMP-TABLE tt_item:HANDLE.
    h-request:READ-JSON("longchar",jsonInput:GetJsonText("payload") ,"EMPTY" ).
    l-achei = NO.

    FOR FIRST tt_item EXCLUSIVE-LOCK:
        IF INDEX(tt_item.nr_ordem, "|") > 5 THEN 
            ASSIGN tt_item.nr_ordem = SUBSTRING(tt_item.nr_ordem, 6, INDEX(tt_item.nr_ordem, "|") - 6).
        IF INDEX(tt_item.nr_ordem, ";") > 0 THEN 
            ASSIGN tt_item.nr_ordem = ENTRY(1, tt_item.nr_ordem, ";").
            
        IF INDEX(tt_item.it_codigo, "|") > 5 THEN 
            ASSIGN tt_item.it_codigo = SUBSTRING(tt_item.it_codigo, 6, INDEX(tt_item.it_codigo, "|") - 6).
        IF INDEX(tt_item.it_codigo, ";") > 0 THEN 
            ASSIGN tt_item.it_codigo = ENTRY(1, tt_item.it_codigo, ";").

        IF tt_item.cod_dep_sai = "MODO_PRP" THEN l-modo-prp = YES.
        
        tt_item.descricao = "ITEM N«O ENCONTRADO".
        tt_item.cod_dep_sai = "". 

        aux-ordem =  INT(tt_item.nr_ordem)  NO-ERROR.
        aux-ordem = IF tt_item.nr_ordem = ? THEN 0 ELSE aux-ordem.

        FOR FIRST ITEM WHERE ITEM.it-codigo = tt_item.it_codigo AND 
                             ITEM.it-codigo <> ""   NO-LOCK:
            ASSIGN                
                tt_item.it_codigo   = ITEM.it-codigo
                tt_item.descricao   = ITEM.desc-item
                tt_item.un          = ITEM.un
                tt_item.cod_dep_sai = ITEM.deposito-pad
                tt_item.cod_loc_sai = ITEM.cod-localiz
                l-achei             = YES.
        END. 
        
        IF NOT l-achei AND aux-ordem > 0 THEN DO:
            FIND FIRST ord-prod WHERE ord-prod.nr-ord-produ = aux-ordem NO-LOCK NO-ERROR.
            IF AVAIL ord-prod THEN DO:
                FIND FIRST ITEM OF ord-prod NO-LOCK NO-ERROR.
                IF AVAIL ITEM THEN DO:
                    ASSIGN                
                        tt_item.it_codigo   = ITEM.it-codigo
                        tt_item.descricao   = ITEM.desc-item
                        tt_item.un          = ITEM.un
                        tt_item.cod_dep_sai = ITEM.deposito-pad
                        tt_item.cod_loc_sai = ITEM.cod-localiz
                        l-achei             = YES.
                END.
            END.
        END.

        IF l-achei THEN DO:
            ASSIGN 
                tt_item.cod_dep_ent = ""
                tt_item.cod_loc_ent = ""
                tt_item.lista_lotes = ""
                tt_item.tem_lote    = NO.

            /* ========================================================================================= */
            /* NOVA REGRA (GATILHO DE AUTO-PREENCHIMENTO DE SA÷DA): ALM / 100                            */
            /* ========================================================================================= */
            DEF VAR l-forca-alm AS LOG NO-UNDO INITIAL NO.
            
            /* Verifica se o item possui saldo positivo no dep¢sito ALM e na localizaá∆o 100 */
            FOR FIRST saldo-estoq WHERE saldo-estoq.it-codigo   = tt_item.it_codigo 
                                    AND saldo-estoq.cod-depos   = "ALM" 
                                    AND saldo-estoq.cod-localiz = "100" 
                                    AND saldo-estoq.qtidade-atu > 0 NO-LOCK:
                ASSIGN l-forca-alm = YES.
            END.
            
            IF l-forca-alm THEN DO:
                /* Se achou, sobrep‰e a localizaá∆o padr∆o pelos dados do ALM/100 */
                ASSIGN tt_item.cod_dep_sai = "ALM"
                       tt_item.cod_loc_sai = "100"
                       tt_item.quantidade  = 0. /* Inicializa para acumular */
                       
                /* Soma todos os lotes que estiverem no ALM 100 para trazer a qtidade total pro frontend */
                FOR EACH saldo-estoq WHERE saldo-estoq.it-codigo   = tt_item.it_codigo 
                                       AND saldo-estoq.cod-depos   = "ALM" 
                                       AND saldo-estoq.cod-localiz = "100" 
                                       AND saldo-estoq.qtidade-atu > 0 NO-LOCK:
                    ASSIGN tt_item.quantidade = tt_item.quantidade + saldo-estoq.qtidade-atu.
                END.
            END.
            /* ========================================================================================= */
                
            IF l-modo-prp THEN DO:
                FOR FIRST saldo-estoq WHERE saldo-estoq.it-codigo = tt_item.it_codigo   AND
                                            saldo-estoq.cod-depos = "PRP"               AND
                                            saldo-estoq.qtidade-atu > 0                 AND 
                                            saldo-estoq.cod-localiz <> ""               AND
                                            saldo-estoq.cod-localiz <> "RESERVA_ORDEM"  AND
                                            saldo-estoq.cod-localiz <> "SEPARACAO_PRP"  NO-LOCK:
                    ASSIGN
                        tt_item.cod_dep_ent = saldo-estoq.cod-depos
                        tt_item.cod_loc_ent = saldo-estoq.cod-localiz.
                END.
            END.
            ELSE DO:
                FOR FIRST saldo-estoq WHERE saldo-estoq.it-codigo = tt_item.it_codigo   AND
                                            saldo-estoq.qtidade-atu > 0                 AND 
                                            saldo-estoq.cod-localiz <> ""               AND
                                            saldo-estoq.cod-localiz <> "RESERVA_ORDEM"  AND
                                            saldo-estoq.cod-localiz <> "SEPARACAO_PRP"  NO-LOCK:
                    ASSIGN
                        tt_item.cod_dep_ent = saldo-estoq.cod-depos
                        tt_item.cod_loc_ent = saldo-estoq.cod-localiz.
                END.
            END.
            
            /* Geraá∆o da Lista de Lotes Dispon°veis para Entrada */
            FOR EACH saldo-estoq WHERE saldo-estoq.it-codigo = tt_item.it_codigo AND
                                       saldo-estoq.qtidade-atu > 0 NO-LOCK:
                IF saldo-estoq.lote <> "" AND saldo-estoq.lote <> " " AND saldo-estoq.lote <> ? THEN DO:
                    ASSIGN tt_item.tem_lote = YES.
                    IF tt_item.lista_lotes = "" THEN
                        ASSIGN tt_item.lista_lotes = saldo-estoq.lote.
                    ELSE IF LOOKUP(saldo-estoq.lote, tt_item.lista_lotes) = 0 THEN
                        ASSIGN tt_item.lista_lotes = tt_item.lista_lotes + "," + saldo-estoq.lote.
                END.
            END.
            IF tt_item.lista_lotes <> "" THEN 
                ASSIGN tt_item.lote = ENTRY(1, tt_item.lista_lotes).
                
        END.
        ELSE DO:
            ASSIGN
                tt_item.it_codigo   = "ERRO"
                tt_item.nr_ordem    = ""
                tt_item.cod_dep_ent = ""
                tt_item.cod_loc_ent = "".
        END.    
            
    END.
    jsonOutput = NEW JSONObject().
    jsonOutput:READ(TEMP-TABLE tt_item:HANDLE).
END.    

PROCEDURE pi-validaDepSai:
    DEF INPUT PARAM jsonInput   AS JsonObject NO-UNDO.
    DEF OUTPUT PARAM jsonOutput AS JsonObject NO-UNDO.

    ASSIGN h-request = TEMP-TABLE tt_item:HANDLE.
    h-request:READ-JSON("longchar",jsonInput:GetJsonText("payload") ,"EMPTY" ).

    FOR FIRST tt_item EXCLUSIVE-LOCK:
        IF tt_item.cod_dep_sai = "PRP" THEN DO:
            FOR FIRST saldo-estoq WHERE saldo-estoq.it-codigo = tt_item.it_codigo
                                    AND saldo-estoq.cod-depos = "PRP"
                                    AND saldo-estoq.qtidade-atu > 0 
                                    AND saldo-estoq.cod-localiz <> "RESERVA_ORDEM"
                                    AND saldo-estoq.cod-localiz <> "SEPARACAO_PRP" NO-LOCK:
                ASSIGN
                    tt_item.cod_dep_ent = saldo-estoq.cod-depos
                    tt_item.cod_loc_ent = saldo-estoq.cod-localiz.
            END.
        END.
    END.

    jsonOutput = NEW JSONObject().
    jsonOutput:READ(TEMP-TABLE tt_item:HANDLE).
END PROCEDURE.

PROCEDURE pi-LocEntrada:
    DEF INPUT PARAM jsonInput   AS JsonObject NO-UNDO.
    DEF OUTPUT PARAM jsonOutput AS JsonObject NO-UNDO.
    
    if l-debug then MESSAGE "pi-LocEntrada".

    h-request = TEMP-TABLE tt_item:HANDLE.
    h-request:READ-JSON("longchar",jsonInput:GetJsonText("payload") ,"EMPTY" ).
    
    FOR FIRST tt_item EXCLUSIVE-LOCK:
        FOR FIRST saldo-estoq WHERE saldo-estoq.cod-estabel = tt_item.cod_estab AND
                                    saldo-estoq.it-codigo   <> tt_item.it_codigo  AND
                                    saldo-estoq.cod-localiz  = tt_item.cod_loc_ent  AND
                                    saldo-estoq.qtidade-atu > 0  NO-LOCK:
            CREATE tt_erros.
            ASSIGN
                tt_erros.cod_erro  = 9998
                tt_erros.desc_erro = "O Item " + saldo-estoq.it-codigo + " j† est† no local " + tt_item.cod_loc_ent.
            
            jsonOutput = NEW JSONObject().
            jsonOutput:READ(TEMP-TABLE tt_erros:HANDLE).
            RETURN.                        
        END.
        
        FOR FIRST mgcad.localizacao WHERE mgcad.localizacao.cod-localiz = tt_item.cod_loc_ent NO-LOCK:
            ASSIGN
                tt_item.cod_dep_ent = mgcad.localizacao.cod-depos
                tt_item.cod_loc_ent = mgcad.localizacao.cod-localiz.
        END.
    END.
    jsonOutput = NEW JSONObject().
    jsonOutput:READ(TEMP-TABLE tt_item:HANDLE).
END.

PROCEDURE pi-transferirSaldo:
    DEF INPUT PARAM jsonInput AS JsonObject NO-UNDO.
    DEF OUTPUT PARAM jsonOutput AS JsonObject NO-UNDO.

    LOG-MANAGER:WRITE-MESSAGE(">>>>>>>>>>>>>>>>>>>>>>pi-transferirSaldo").

    DEFINE VARIABLE h-request   AS HANDLE      NO-UNDO.
    DEFINE VARIABLE h-ceapi001k     AS HANDLE      NO-UNDO.
    DEFINE VARIABLE cpapi013        AS HANDLE      NO-UNDO.
    DEFINE VARIABLE l-erro          AS LOGICAL     NO-UNDO.
    DEFINE VARIABLE l-finalizada    AS LOGICAL     NO-UNDO.
    DEFINE VARIABLE aux-ordem       AS INTEGER     NO-UNDO.

    EMPTY TEMP-TABLE tt-movto.
    EMPTY TEMP-TABLE tt-erro.
    EMPTY TEMP-TABLE tt_erros.

    ASSIGN
        l-erro = NO
        h-request = TEMP-TABLE tt_item:HANDLE.

    h-request:READ-JSON("longchar",jsonInput:GetJsonText("payload") ,"EMPTY" ).

    FOR FIRST tt_item NO-LOCK:
        FOR FIRST ITEM WHERE ITEM.it-codigo = tt_item.it_codigo NO-LOCK:
        
            tt_item.cod_estab = IF tt_item.cod_estab = "" THEN "1" ELSE tt_item.cod_estab.
            
            ASSIGN aux-ordem = INT(tt_item.nr_ordem) NO-ERROR.
            IF ERROR-STATUS:ERROR OR tt_item.nr_ordem = ? THEN ASSIGN aux-ordem = 0.

            IF tt_item.cod_loc_ent = "RESERVA_ORDEM" OR tt_item.cod_loc_ent = "SEPARACAO_PRP" THEN DO:
                CREATE tt_erros.
                ASSIGN
                    tt_erros.cod_erro  = 9988
                    tt_erros.desc_erro = "Atená∆o: N∆o Ç permitida a entrada manual nessa localizaá∆o."
                jsonOutput = NEW JSONObject().
                jsonOutput:READ(TEMP-TABLE tt_erros:HANDLE).
                RETURN. 
            END.

            IF tt_item.cod_dep_ent = "" THEN DO:                
                FOR FIRST mgcad.localizacao WHERE localizacao.cod-localiz = tt_item.cod_loc_ent NO-LOCK :
                    tt_item.cod_dep_ent = localizacao.cod-depos.
                END.
            END.
        
            FOR FIRST saldo-estoq WHERE saldo-estoq.it-codigo   <> ITEM.it-codigo AND 
                                        saldo-estoq.cod-estab   = tt_item.cod_estab AND
                                        saldo-estoq.cod-depos   = tt_item.cod_dep_ent AND
                                        saldo-estoq.cod-localiz = tt_item.cod_loc_ent AND 
                                        saldo-estoq.qtidade-atu > 0  NO-LOCK:
                CREATE tt_erros.                                     
                ASSIGN
                    tt_erros.cod_erro  = 9988
                    tt_erros.desc_erro =  "J† existe o item " + saldo-estoq.it-codigo +  " no local informado, consulte a logistica."
                jsonOutput = NEW JSONObject().
                jsonOutput:READ(TEMP-TABLE tt_erros:HANDLE).
                RETURN. 
            END.
            
            l-finalizada = NO.
            run cep/ceapi001k.p persistent set h-ceapi001k.
            LOG-MANAGER:WRITE-MESSAGE(">>>>>>>>>>>>>>>>>>>>>>>Passo1").
            
            IF aux-ordem > 0 THEN DO:
                FIND FIRST ord-prod WHERE ord-prod.nr-ord-produ = aux-ordem NO-LOCK NO-ERROR.
                IF AVAIL ord-prod THEN DO:
                    l-finalizada = IF ord-prod.estado = 8 THEN YES ELSE NO.
                END.
            END.
            
            FIND LAST es-aloca-auto WHERE
                      es-aloca-auto.nr-ord-produ <> 0                     AND
                      es-aloca-auto.nr-ord-produ  = aux-ordem AND
                      es-aloca-auto.it-codigo     = tt_item.it_codigo     AND
                      es-aloca-auto.cod-depos     = tt_item.cod_dep_sai   AND
                      es-aloca-auto.cod-local     = tt_item.cod_loc_sai   NO-LOCK NO-ERROR.                      
            IF AVAIL es-aloca-auto THEN DO: 
            
                RUN esp/esce1000.p ("desaloca",                                          
                                    es-aloca-auto.nr-ord-produ,                           
                                    tt_item.it_codigo,                                    
                                    tt_item.cod_dep_sai,                                  
                                    tt_item.cod_loc_sai,                                  
                                    IF tt_item.lote = ? THEN "" ELSE tt_item.lote,        
                                    tt_item.quantidade).
                                    
            END.
            ELSE DO:
            
                FIND LAST es-aloca-auto WHERE
                          es-aloca-auto.tipo         = "Aloca-Ord-Prod-Kanban" AND
                          es-aloca-auto.it-codigo    = tt_item.it_codigo       AND
                          es-aloca-auto.cod-depos    = tt_item.cod_dep_sai     AND
                          es-aloca-auto.cod-local    = tt_item.cod_loc_sai     NO-LOCK NO-ERROR.                      
                IF AVAIL es-aloca-auto THEN DO:
                
                    l-kanban = YES.
                
                    RUN esp/esce1000.p ("desaloca-kanban",                                    
                                        es-aloca-auto.nr-ord-produ-pai,                       
                                        tt_item.it_codigo,                                    
                                        tt_item.cod_dep_sai,                                  
                                        tt_item.cod_loc_sai,                                  
                                        IF tt_item.lote = ? THEN "" ELSE tt_item.lote,        
                                        tt_item.quantidade).
                
                END.            
            
            END.
            
            FIND FIRST saldo-estoq WHERE
                       saldo-estoq.cod-estabel = tt_item.cod_estab   AND
                       saldo-estoq.it-codigo   = tt_item.it_codigo   AND
                       saldo-estoq.cod-depos   = tt_item.cod_dep_sai AND
                       saldo-estoq.cod-localiz = tt_item.cod_loc_sai AND
                       saldo-estoq.qtidade-atu - saldo-estoq.qt-alocada 
                       - saldo-estoq.qt-aloc-prod 
                       - saldo-estoq.qt-aloc-ped < tt_item.quantidade AND
                       saldo-estoq.qt-aloc-prod >= tt_item.quantidade NO-LOCK NO-ERROR.
            IF AVAIL saldo-estoq THEN DO:
            
                l-kanban = YES.
                l-aloca-manual = YES.
                
                RUN esp/esce1000.p ("desaloca-manual",                                    
                                    0,                                                    
                                    tt_item.it_codigo,                                    
                                    tt_item.cod_dep_sai,                                  
                                    tt_item.cod_loc_sai,                                  
                                    IF tt_item.lote = ? THEN "" ELSE tt_item.lote,        
                                    tt_item.quantidade).
                                    
            END.
                        

            create tt-movto.
            assign 
                tt-movto.cod-versao-integracao  = 1
                tt-movto.cod-prog-orig          = "CE0206"
                tt-movto.tipo-trans             = 2
                tt-movto.esp-docto              = 33
                tt-movto.dt-trans               = TODAY
                tt-movto.ct-codigo              = "6101010009"
                tt-movto.nro-docto              = string(aux-ordem) + " - " + tt_item.matricula_operador
                tt-movto.cod-depos              = upper(tt_item.cod_dep_sai)
                tt-movto.cod-estabel            = upper(tt_item.cod_estab)
                tt-movto.it-codigo              = tt_item.it_codigo   
                tt-movto.cod-refer              = item.cod-refer   
                tt-movto.cod-localiz            = upper(tt_item.cod_loc_sai)
                tt-movto.lote                   = IF tt_item.lote = ? THEN "" ELSE tt_item.lote
                tt-movto.quantidade             = tt_item.quantidade
                tt-movto.un                     = item.un
                tt-movto.usuario                = "integrador"
                tt-movto.nr-ord-produ           = IF AVAIL ord-prod AND NOT l-finalizada THEN ord-prod.nr-ord-produ ELSE 0.

            create tt-movto.
            assign 
                tt-movto.cod-versao-integracao  = 1
                tt-movto.cod-prog-orig          = "CE0206"
                tt-movto.tipo-trans             = 1
                tt-movto.esp-docto              = 33
                tt-movto.dt-trans               = TODAY
                tt-movto.ct-codigo              = "6101010009"
                tt-movto.nro-docto              = string(aux-ordem) + " - " + tt_item.matricula_operador
                tt-movto.cod-depos              = upper(tt_item.cod_dep_ent)
                tt-movto.cod-estabel            = upper(tt_item.cod_estab)
                tt-movto.it-codigo              = tt_item.it_codigo   
                tt-movto.cod-refer              = item.cod-refer   
                tt-movto.cod-localiz            = upper(tt_item.cod_loc_ent)
                tt-movto.lote                   = IF tt_item.lote = ? THEN "" ELSE tt_item.lote 
                tt-movto.quantidade             = tt_item.quantidade
                tt-movto.un                     = item.un
                tt-movto.usuario                = "integrador"
                tt-movto.nr-ord-produ           = IF AVAIL ord-prod AND NOT l-finalizada THEN ord-prod.nr-ord-produ ELSE 0.
             
            LOG-MANAGER:WRITE-MESSAGE(">>>>>>>>>>>>>>>>>>>>>>>Passo2").
            run pi-execute in h-ceapi001k (input-output table tt-movto,
                                           input-output table tt-erro,
                                           input NO).

            delete procedure h-ceapi001k.
            l-erro = NO.
            FOR EACH tt-erro:
                LOG-MANAGER:WRITE-MESSAGE(">>>>>>>>>>>> " + tt-erro.mensagem).
                CREATE tt_erros.
                ASSIGN
                    tt_erros.cod_erro  = tt-erro.cd-erro 
                    tt_erros.desc_erro = tt-erro.mensagem
                    l-erro = YES.
            END. 
            IF l-erro THEN DO:
                jsonOutput = NEW JSONObject().
                jsonOutput:READ(TEMP-TABLE tt_erros:HANDLE).
                RETURN. 
            END.
            
           /* IF AVAIL es-aloca-auto THEN DO:            
            
                RUN esp/esce1000.p (IF l-kanban THEN "aloca-kanban" ELSE "aloca",         
                                    es-aloca-auto.nr-ord-produ,                           
                                    tt_item.it_codigo,                                    
                                    upper(tt_item.cod_dep_ent),                           
                                    upper(tt_item.cod_loc_ent),                           
                                    IF tt_item.lote = ? THEN "" ELSE tt_item.lote,        
                                    tt_item.quantidade).
                                    
            END.
            
            IF l-aloca-manual THEN DO:
            
                RUN esp/esce1000.p ("aloca-kanban",                                       
                                    0,                                                    
                                    tt_item.it_codigo,                                    
                                    upper(tt_item.cod_dep_ent),                           
                                    upper(tt_item.cod_loc_ent),                           
                                    IF tt_item.lote = ? THEN "" ELSE tt_item.lote,        
                                    tt_item.quantidade).
            
            END.*/
                
            CREATE tt_erros.
            ASSIGN
                tt_erros.cod_erro  = 99999
                tt_erros.desc_erro =  "Item Transferido"
                jsonOutput = NEW JSONObject().
            jsonOutput:READ(TEMP-TABLE tt_erros:HANDLE).
            
            RUN cpp/desalocaAlocacaoNegativa.r.
            
            RETURN. 
        END. /* FOR FIRST ITEM */
    END. /* FOR FIRST tt_item */
END. /* PROCEDURE pi-transferirSaldo */

PROCEDURE pi-necessidadeOrdem:
    DEF INPUT  PARAM p-nr-ordem    AS INT  NO-UNDO.
    DEF INPUT  PARAM p-it-codigo   AS CHAR NO-UNDO.
    DEF OUTPUT PARAM p-necessidade AS DEC  NO-UNDO.

    DEF BUFFER b-reservas FOR reservas.
    DEF BUFFER b-pulmao   FOR es-resevas-pulmao.

    ASSIGN p-necessidade = 0.

    FOR EACH b-reservas WHERE b-reservas.nr-ord-prod = p-nr-ordem AND
                              b-reservas.it-codigo   = p-it-codigo NO-LOCK:
        ASSIGN p-necessidade = p-necessidade + b-reservas.quant-orig.
    END.

    IF p-necessidade > 0 THEN DO:
        FOR FIRST b-pulmao WHERE b-pulmao.nr-ord-produ = p-nr-ordem AND
                                 b-pulmao.it-codigo    = p-it-codigo NO-LOCK:
            ASSIGN p-necessidade = p-necessidade - b-pulmao.qt-separada.
        END.
    END.
END PROCEDURE.

PROCEDURE pi-necessidadePedido:
    DEF INPUT  PARAM p-nr-pedido   AS INT  NO-UNDO.
    DEF INPUT  PARAM p-it-codigo   AS CHAR NO-UNDO.
    DEF OUTPUT PARAM p-necessidade AS DEC  NO-UNDO.

    DEF BUFFER b-ped-venda FOR ped-venda.
    DEF BUFFER b-ped-item  FOR ped-item.
    DEF BUFFER b-separ     FOR es-ped-item-separ.
    DEF BUFFER b-ped-saldo FOR ped-saldo.

    ASSIGN p-necessidade = 0.

    FOR FIRST b-ped-venda WHERE b-ped-venda.nr-pedido = p-nr-pedido NO-LOCK,
        EACH b-ped-item OF b-ped-venda WHERE b-ped-item.it-codigo = p-it-codigo NO-LOCK:

        ASSIGN p-necessidade = p-necessidade + b-ped-item.qt-pedida.

        FOR EACH b-separ WHERE b-separ.nome-abrev   = b-ped-item.nome-abrev
                           AND b-separ.nr-pedcli    = b-ped-item.nr-pedcli
                           AND b-separ.nr-sequencia = b-ped-item.nr-sequencia
                           AND b-separ.it-codigo    = b-ped-item.it-codigo NO-LOCK:
            ASSIGN p-necessidade = p-necessidade - b-separ.qt-separada.
        END.

        FOR EACH b-ped-saldo WHERE b-ped-saldo.nome-abrev  = b-ped-item.nome-abrev
                               AND b-ped-saldo.nr-pedcli   = b-ped-item.nr-pedcli
                               AND b-ped-saldo.nr-seq-item = b-ped-item.nr-sequencia
                               AND b-ped-saldo.it-codigo   = b-ped-item.it-codigo NO-LOCK:
            ASSIGN p-necessidade = p-necessidade - b-ped-saldo.qt-aloc-ped.
        END.
    END.
END PROCEDURE.

PROCEDURE pi-ordensAguardando:
    DEF INPUT PARAM jsonInput   AS JsonObject NO-UNDO.
    DEF OUTPUT PARAM jsonOutput AS JsonObject NO-UNDO.

    DEF VAR c-lista-prp AS CHAR      NO-UNDO INITIAL "01,02,03,04,05,42,43,44,45,46,87,88,20,24,21,22,23,25,26,77,28,29".
    DEF VAR d-falta     AS DEC       NO-UNDO.
    DEF VAR Jobj_ordens AS JsonArray NO-UNDO.

    EMPTY TEMP-TABLE tt_filtro_aguardando.
    EMPTY TEMP-TABLE tt_aguardando.

    ASSIGN h-request = TEMP-TABLE tt_filtro_aguardando:HANDLE.
    h-request:READ-JSON("longchar", jsonInput:GetJsonText("payload"), "EMPTY").

    FOR FIRST tt_filtro_aguardando WHERE tt_filtro_aguardando.it_codigo <> "":

        IF tt_filtro_aguardando.modo = "prp" THEN DO:
            FOR EACH ped-item WHERE ped-item.it-codigo    = tt_filtro_aguardando.it_codigo
                                AND ped-item.cod-sit-item <= 2 NO-LOCK,
                FIRST ped-venda OF ped-item WHERE ped-venda.cod-estabel = tt_filtro_aguardando.cod_estab
                                              AND ped-venda.log-cotacao = NO NO-LOCK:

                IF NOT CAN-DO(c-lista-prp, STRING(ped-venda.tp-pedido)) THEN NEXT.
                IF ped-venda.cod-emitente = 1 OR ped-venda.cod-emitente = 28991 THEN NEXT.
                IF CAN-FIND(FIRST tt_aguardando WHERE tt_aguardando.numero = ped-venda.nr-pedido) THEN NEXT.

                RUN pi-necessidadePedido (INPUT ped-venda.nr-pedido, INPUT ped-item.it-codigo, OUTPUT d-falta).

                CREATE tt_aguardando.
                ASSIGN tt_aguardando.numero   = ped-venda.nr-pedido
                       tt_aguardando.qt_falta = d-falta.
            END.
        END.
        ELSE DO:
            FOR EACH reservas WHERE reservas.it-codigo = tt_filtro_aguardando.it_codigo NO-LOCK,
                FIRST ord-prod WHERE ord-prod.nr-ord-produ = reservas.nr-ord-produ
                                 AND ord-prod.cod-estabel  = tt_filtro_aguardando.cod_estab
                                 AND ord-prod.estado      >= 3
                                 AND ord-prod.estado      <= 6 NO-LOCK:

                IF CAN-FIND(FIRST tt_aguardando WHERE tt_aguardando.numero = ord-prod.nr-ord-produ) THEN NEXT.

                RUN pi-necessidadeOrdem (INPUT ord-prod.nr-ord-produ, INPUT reservas.it-codigo, OUTPUT d-falta).

                CREATE tt_aguardando.
                ASSIGN tt_aguardando.numero   = ord-prod.nr-ord-produ
                       tt_aguardando.qt_falta = d-falta.
            END.
        END.
    END.

    FOR EACH tt_aguardando WHERE tt_aguardando.qt_falta <= 0:
        DELETE tt_aguardando.
    END.

    Jobj_ordens = NEW JsonArray().
    Jobj_ordens:READ(TEMP-TABLE tt_aguardando:HANDLE).

    jsonOutput = NEW JSONObject().
    jsonOutput:ADD("ordens", Jobj_ordens).
END PROCEDURE.
