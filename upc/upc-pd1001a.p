/*******************************************************************************
**
** Programa...: upc/upc-pd1001a.p
** Objetivo...: UPC do PD1001A - Consulta Relacionamento Pedidos.
**              Cria duas pastas novas no folder do programa:
**                - OFs: ordens de fabricacao do pedido (upc/upc-pd1001ab1.w)
**                - OCs: ordens de compra do pedido     (upc/upc-pd1001ab2.w)
**              Somente consulta: nao altera o pedido nem grava no banco.
** Padrao.....: o mesmo da UPC do CE0830 (upc/upc-ce0830.p).
** Cadastro...: Manutencao de Programa (bas_prog_dtsul), programa pd1001a,
**              campo "Programa UPC" = upc/upc-pd1001a.r
** Data.......: 05/10/2026
** Alteracao..: 06/10/2026 - pastas OFs/OCs logo depois de Antec. (primeiro
**              par de posicoes livres a partir da 7). O PD1001A abre com 10
**              pastas (Impost, Vendor, Origem e Pg Exp depois de Antec.) e
**              remove essas 4 depois do evento INITIALIZE da UPC; por isso a
**              UPC cria as pastas no INITIALIZE e o monitor upc/upc-pd1001ap.p
**              (pasta Itens) pede o ajuste quando o PD1001A termina de abrir.
**
*******************************************************************************/

/* Parameter Definitions ****************************************************/

DEFINE INPUT PARAMETER p-ind-event  AS CHARACTER     NO-UNDO.
DEFINE INPUT PARAMETER p-ind-object AS CHARACTER     NO-UNDO.
DEFINE INPUT PARAMETER p-wgh-object AS HANDLE        NO-UNDO.
DEFINE INPUT PARAMETER p-wgh-frame  AS WIDGET-HANDLE NO-UNDO.
DEFINE INPUT PARAMETER p-cod-table  AS CHARACTER     NO-UNDO.
DEFINE INPUT PARAMETER p-row-table  AS ROWID         NO-UNDO.

/* Global Variable Definitions **********************************************/

DEFINE NEW GLOBAL SHARED VARIABLE adm-broker-hdl AS HANDLE NO-UNDO.

/* Local Variable Definitions ***********************************************/

DEFINE VARIABLE h-container AS HANDLE NO-UNDO.

DEFINE STREAM s-log.

/* Preprocessor Definitions *************************************************/

/* Rotulo de cada pasta nova, o SmartBrowser instanciado nela e o monitor */
&SCOPED-DEFINE label-of  OFs
&SCOPED-DEFINE label-oc  OCs
&SCOPED-DEFINE browse-of upc/upc-pd1001ab1.w
&SCOPED-DEFINE browse-oc upc/upc-pd1001ab2.w
&SCOPED-DEFINE monitor   upc/upc-pd1001ap.p

/* O PD1001A tem 6 pastas sempre visiveis (Itens, Repres, Embarq, NF, Cond E,
   Antec.): as pastas da UPC entram a partir da 7. O folder aceita ate 20. */
&SCOPED-DEFINE pag-minima  7
&SCOPED-DEFINE max-paginas 20

/* yes = grava o log upc-pd1001a.log na pasta temporaria do Progress (-T) */
&SCOPED-DEFINE log-upc no

/* Function Definitions *****************************************************/

FUNCTION fn-tem-ped-venda RETURNS LOGICAL
    (INPUT p-tabelas AS CHARACTER):
/*------------------------------------------------------------------------------
  Retorna YES se a lista de tabelas de um SmartObject (atributo EXTERNAL-TABLES
  ou INTERNAL-TABLES da ADM, separada por espaco) contem a tabela ped-venda.
------------------------------------------------------------------------------*/
    DEFINE VARIABLE c-lista AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-tab   AS CHARACTER NO-UNDO.
    DEFINE VARIABLE i-tab   AS INTEGER   NO-UNDO.

    IF p-tabelas = ? THEN RETURN NO.

    ASSIGN c-lista = REPLACE(TRIM(p-tabelas), " ":U, ",":U).

    DO i-tab = 1 TO NUM-ENTRIES(c-lista):
        ASSIGN c-tab = TRIM(ENTRY(i-tab, c-lista)).

        /* desconsidera o banco quando a tabela vier qualificada (mgmov.ped-venda) */
        IF NUM-ENTRIES(c-tab, ".":U) > 1 THEN
            ASSIGN c-tab = ENTRY(NUM-ENTRIES(c-tab, ".":U), c-tab, ".":U).

        IF c-tab = "ped-venda":U THEN RETURN YES.
    END.

    RETURN NO.
END FUNCTION.

FUNCTION fn-rotulo RETURNS CHARACTER
    (INPUT p-labels AS CHARACTER,
     INPUT p-pagina AS INTEGER):
/*------------------------------------------------------------------------------
  Rotulo da pagina p-pagina na lista FOLDER-LABELS ("" se nao houver).
------------------------------------------------------------------------------*/
    IF p-labels = ? OR p-pagina < 1 OR p-pagina > NUM-ENTRIES(p-labels, "|":U) THEN
        RETURN "":U.
    RETURN TRIM(ENTRY(p-pagina, p-labels, "|":U)).
END FUNCTION.

FUNCTION fn-nome-objeto RETURNS CHARACTER
    (INPUT p-objeto AS HANDLE):
/*------------------------------------------------------------------------------
  Nome do programa de um procedure handle (para o log).
------------------------------------------------------------------------------*/
    IF NOT VALID-HANDLE(p-objeto) THEN RETURN "?":U.
    IF p-objeto:TYPE <> "PROCEDURE":U THEN RETURN p-objeto:TYPE.
    RETURN p-objeto:FILE-NAME.
END FUNCTION.

/* Main Block ***************************************************************/

/* Depuracao: descomente a mensagem para ver os eventos que chegam na UPC
MESSAGE "Evento.: " p-ind-event  SKIP
        "Objeto.: " p-ind-object SKIP
        "Tabela.: " p-cod-table  SKIP
        "Rowid..: " STRING(p-row-table)
        VIEW-AS ALERT-BOX INFORMATION BUTTONS OK.
*/

IF NOT VALID-HANDLE(adm-broker-hdl) THEN
    RETURN "OK":U.

RUN pi-log (INPUT SUBSTITUTE("evento=&1 objeto=&2 tabela=&3 programa=&4",
                             p-ind-event, p-ind-object, p-cod-table,
                             fn-nome-objeto(p-wgh-object))).

/* Abertura do PD1001A: cria as pastas OFs e OCs */
IF  p-ind-event  = "INITIALIZE":U
AND p-ind-object = "CONTAINER":U THEN
    RUN pi-cria-pastas.

/* Pasta Itens selecionada (aviso do monitor upc-pd1001ap.p): traz as pastas
   da UPC para logo depois da ultima aba visivel do PD1001A */
IF p-ind-event = "UPC-AJUSTA-PASTAS":U THEN
    RUN pi-ajusta-pastas (INPUT p-wgh-object).

/* A viewer exibiu outro pedido */
IF  p-ind-event  = "DISPLAY":U
AND p-ind-object = "VIEWER":U
AND p-cod-table  = "ped-venda":U
AND p-row-table <> ? THEN DO:
    RUN pi-container-do-objeto (INPUT p-wgh-object, OUTPUT h-container).
    IF VALID-HANDLE(h-container) THEN DO:
        /* contingencia: browsers da UPC sem link RECORD recebem o pedido */
        RUN pi-atualiza-browsers (INPUT h-container).
        /* confere de novo a posicao das pastas da UPC */
        RUN pi-ajusta-pastas (INPUT h-container).
    END.
END.

RETURN "OK":U.

/* Internal Procedures ******************************************************/

PROCEDURE pi-cria-pastas:
/*------------------------------------------------------------------------------
  Cria as pastas OFs e OCs no folder do PD1001A e instancia um SmartBrowser em
  cada uma, do mesmo jeito que a UPC do CE0830 faz com as pastas dela.
------------------------------------------------------------------------------*/
    DEFINE VARIABLE c-labels    AS CHARACTER NO-UNDO.
    DEFINE VARIABLE h-folder    AS HANDLE    NO-UNDO.
    DEFINE VARIABLE h-source    AS HANDLE    NO-UNDO.
    DEFINE VARIABLE i-pag-of    AS INTEGER   NO-UNDO.
    DEFINE VARIABLE i-pag-oc    AS INTEGER   NO-UNDO.
    DEFINE VARIABLE de-row      AS DECIMAL   NO-UNDO.
    DEFINE VARIABLE de-col      AS DECIMAL   NO-UNDO.
    DEFINE VARIABLE de-width    AS DECIMAL   NO-UNDO.
    DEFINE VARIABLE de-height   AS DECIMAL   NO-UNDO.

    IF NOT VALID-HANDLE(p-wgh-object) THEN RETURN.
    IF p-wgh-object:TYPE <> "PROCEDURE":U THEN RETURN.

    /* garante que as pastas so sejam criadas no PD1001A */
    IF INDEX(LC(p-wgh-object:FILE-NAME), "pd1001a":U) = 0 THEN RETURN.

    /* folder do programa: objeto ligado ao container pelo link PAGE */
    RUN pi-acha-folder (INPUT p-wgh-object, OUTPUT h-folder).
    IF NOT VALID-HANDLE(h-folder) THEN RETURN.

    /* rotulos atuais do folder (uma posicao por pagina, separadas por |) */
    RUN get-attribute IN h-folder (INPUT "FOLDER-LABELS":U).
    ASSIGN c-labels = RETURN-VALUE.
    IF c-labels = ? THEN ASSIGN c-labels = "".

    IF LOOKUP("{&label-of}":U, c-labels, "|":U) > 0 THEN RETURN. /* ja criadas */

    RUN pi-log-estado (INPUT p-wgh-object, INPUT "  INITIALIZE antes da UPC").

    /* O folder desenha cada aba na posicao do numero da pagina: as pastas da
       UPC ficam no primeiro par de posicoes livres a partir da 7. Neste momento
       o PD1001A ainda mostra Impost, Vendor, Origem e Pg Exp (posicoes 7 a 10);
       o ajuste final e feito em pi-ajusta-pastas, quando ele remove essas abas. */
    RUN pi-par-livre (INPUT  p-wgh-object, INPUT c-labels, INPUT "":U,
                      INPUT  0,            INPUT 0,
                      OUTPUT i-pag-of,     OUTPUT i-pag-oc).
    IF i-pag-of = 0 THEN RETURN.

    /* quem fornece o pedido (ped-venda) e onde fica o browse da pasta Itens */
    RUN pi-busca-record-source (OUTPUT h-source).
    RUN pi-busca-posicao (OUTPUT de-row,
                          OUTPUT de-col,
                          OUTPUT de-width,
                          OUTPUT de-height).

    /* Pasta OFs - Ordens de Fabricacao */
    RUN create-folder-page  IN h-folder (INPUT i-pag-of, INPUT "{&label-of}":U).
    RUN create-folder-label IN h-folder (INPUT i-pag-of, INPUT "{&label-of}":U).
    RUN pi-cria-browse (INPUT "{&browse-of}":U,
                        INPUT i-pag-of,
                        INPUT h-source,
                        INPUT de-row,
                        INPUT de-col,
                        INPUT de-width,
                        INPUT de-height).

    /* Pasta OCs - Ordens de Compra */
    RUN create-folder-page  IN h-folder (INPUT i-pag-oc, INPUT "{&label-oc}":U).
    RUN create-folder-label IN h-folder (INPUT i-pag-oc, INPUT "{&label-oc}":U).
    RUN pi-cria-browse (INPUT "{&browse-oc}":U,
                        INPUT i-pag-oc,
                        INPUT h-source,
                        INPUT de-row,
                        INPUT de-col,
                        INPUT de-width,
                        INPUT de-height).

    /* monitor da pasta Itens: guarda as abas que o programa tinha agora */
    RUN pi-cria-monitor (INPUT c-labels).

    RUN pi-log-estado (INPUT p-wgh-object, INPUT "  INITIALIZE depois da UPC").
END PROCEDURE.

PROCEDURE pi-cria-browse:
/*------------------------------------------------------------------------------
  Instancia um SmartBrowser da UPC na pagina p-pagina do folder e liga o browse
  ao objeto que fornece o pedido.
------------------------------------------------------------------------------*/
    DEFINE INPUT PARAMETER p-programa AS CHARACTER NO-UNDO.
    DEFINE INPUT PARAMETER p-pagina   AS INTEGER   NO-UNDO.
    DEFINE INPUT PARAMETER p-source   AS HANDLE    NO-UNDO.
    DEFINE INPUT PARAMETER p-row      AS DECIMAL   NO-UNDO.
    DEFINE INPUT PARAMETER p-col      AS DECIMAL   NO-UNDO.
    DEFINE INPUT PARAMETER p-width    AS DECIMAL   NO-UNDO.
    DEFINE INPUT PARAMETER p-height   AS DECIMAL   NO-UNDO.

    DEFINE VARIABLE h-browse AS HANDLE NO-UNDO.

    /* Hide-on-Init = yes: o browse so aparece quando a pasta e selecionada */
    RUN pi-init-object (INPUT  p-programa,
                        INPUT  p-pagina,
                        INPUT  "Initial-Lock = NO-LOCK,Hide-on-Init = yes,Disable-on-Init = no,Layout = ,Create-On-Add = ?":U,
                        OUTPUT h-browse).
    IF NOT VALID-HANDLE(h-browse) THEN RETURN.

    /* o pedido chega pelo link RECORD, como nos browsers padrao das outras pastas */
    IF VALID-HANDLE(p-source) THEN
        RUN add-link IN adm-broker-hdl (INPUT p-source,
                                        INPUT "Record":U,
                                        INPUT h-browse).

    RUN set-size     IN h-browse (INPUT p-height, INPUT p-width) NO-ERROR.
    RUN set-position IN h-browse (INPUT p-row, INPUT p-col).
    RUN dispatch     IN h-browse (INPUT "initialize":U).
END PROCEDURE.

PROCEDURE pi-cria-monitor:
/*------------------------------------------------------------------------------
  Instancia o monitor (SmartObject sem tela) na pasta 1 (Itens). Quando o
  PD1001A volta para Itens no fim da abertura, ele chama esta UPC com o evento
  UPC-AJUSTA-PASTAS. So entra se a pasta 1 ja tiver os objetos do programa:
  senao o programa deixaria de criar os objetos dele nessa pasta.
------------------------------------------------------------------------------*/
    DEFINE INPUT PARAMETER p-labels AS CHARACTER NO-UNDO.

    DEFINE VARIABLE c-objetos AS CHARACTER NO-UNDO.
    DEFINE VARIABLE h-monitor AS HANDLE    NO-UNDO.

    RUN get-link-handle IN adm-broker-hdl (INPUT  p-wgh-object,
                                           INPUT  "PAGE1-TARGET":U,
                                           OUTPUT c-objetos).
    IF c-objetos = "" THEN DO:
        RUN pi-log (INPUT "  monitor nao criado: pasta 1 ainda sem objetos").
        RETURN.
    END.

    RUN pi-acha-objeto-upc (INPUT p-wgh-object, INPUT "upc-pd1001ap":U, OUTPUT h-monitor).
    IF VALID-HANDLE(h-monitor) THEN RETURN.

    RUN pi-init-object (INPUT  "{&monitor}":U,
                        INPUT  1,
                        INPUT  "Hide-on-Init = yes":U,
                        OUTPUT h-monitor).
    IF NOT VALID-HANDLE(h-monitor) THEN RETURN.

    RUN pi-grava-abas-iniciais IN h-monitor (INPUT p-labels) NO-ERROR.
    RUN dispatch IN h-monitor (INPUT "initialize":U).
END PROCEDURE.

PROCEDURE pi-init-object:
/*------------------------------------------------------------------------------
  init-object na pagina p-pagina do container. O init-object usa a pagina
  corrente do container; em vez de select-page (que criaria objetos que o
  programa tenha nessa pagina e trocaria a pasta na tela), muda so o atributo
  CURRENT-PAGE e devolve o valor original - como faz o init-pages da ADM.
------------------------------------------------------------------------------*/
    DEFINE INPUT  PARAMETER p-programa  AS CHARACTER NO-UNDO.
    DEFINE INPUT  PARAMETER p-pagina    AS INTEGER   NO-UNDO.
    DEFINE INPUT  PARAMETER p-atributos AS CHARACTER NO-UNDO.
    DEFINE OUTPUT PARAMETER p-objeto    AS HANDLE    NO-UNDO.

    DEFINE VARIABLE c-pag-atual AS CHARACTER NO-UNDO.

    RUN get-attribute IN p-wgh-object (INPUT "CURRENT-PAGE":U).
    ASSIGN c-pag-atual = RETURN-VALUE.
    IF c-pag-atual = ? OR c-pag-atual = "" THEN ASSIGN c-pag-atual = "0":U.

    RUN set-attribute-list IN p-wgh-object (INPUT "CURRENT-PAGE=":U + STRING(p-pagina)).

    RUN init-object IN p-wgh-object (INPUT  p-programa,
                                     INPUT  p-wgh-frame,
                                     INPUT  p-atributos,
                                     OUTPUT p-objeto).

    RUN set-attribute-list IN p-wgh-object (INPUT "CURRENT-PAGE=":U + c-pag-atual).
END PROCEDURE.

PROCEDURE pi-ajusta-pastas:
/*------------------------------------------------------------------------------
  Depois que o PD1001A remove as pastas que nao usa, traz as pastas da UPC para
  o primeiro par de posicoes livres a partir da 7 (logo depois de Antec.). Os
  objetos que o programa deixou nessas posicoes (sem aba, inacessiveis ao
  usuario) sao desligados da pagina para nao aparecerem junto com os browsers
  da UPC. Nada e feito com uma pasta da UPC aberta na tela.
------------------------------------------------------------------------------*/
    DEFINE INPUT PARAMETER p-container AS HANDLE NO-UNDO.

    DEFINE VARIABLE c-labels   AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-iniciais AS CHARACTER NO-UNDO.
    DEFINE VARIABLE h-folder   AS HANDLE    NO-UNDO.
    DEFINE VARIABLE h-of       AS HANDLE    NO-UNDO.
    DEFINE VARIABLE h-oc       AS HANDLE    NO-UNDO.
    DEFINE VARIABLE h-monitor  AS HANDLE    NO-UNDO.
    DEFINE VARIABLE i-atual    AS INTEGER   NO-UNDO.
    DEFINE VARIABLE i-pag-of   AS INTEGER   NO-UNDO.
    DEFINE VARIABLE i-pag-oc   AS INTEGER   NO-UNDO.
    DEFINE VARIABLE i-novo-of  AS INTEGER   NO-UNDO.
    DEFINE VARIABLE i-novo-oc  AS INTEGER   NO-UNDO.

    IF NOT VALID-HANDLE(p-container) THEN RETURN.
    IF p-container:TYPE <> "PROCEDURE":U THEN RETURN.
    IF INDEX(LC(p-container:FILE-NAME), "pd1001a":U) = 0 THEN RETURN.

    RUN pi-acha-folder     (INPUT p-container, OUTPUT h-folder).
    RUN pi-acha-objeto-upc (INPUT p-container, INPUT "upc-pd1001ab1":U, OUTPUT h-of).
    RUN pi-acha-objeto-upc (INPUT p-container, INPUT "upc-pd1001ab2":U, OUTPUT h-oc).
    IF NOT VALID-HANDLE(h-folder) OR NOT VALID-HANDLE(h-of) OR NOT VALID-HANDLE(h-oc) THEN
        RETURN.

    RUN pi-pagina-do-objeto (INPUT p-container, INPUT h-of, OUTPUT i-pag-of).
    RUN pi-pagina-do-objeto (INPUT p-container, INPUT h-oc, OUTPUT i-pag-oc).
    IF i-pag-of = 0 OR i-pag-oc = 0 THEN RETURN.

    RUN get-attribute IN h-folder (INPUT "FOLDER-LABELS":U).
    ASSIGN c-labels = RETURN-VALUE.
    IF c-labels = ? THEN ASSIGN c-labels = "".

    /* se o programa reaproveitou a posicao de uma pasta da UPC, nao mexe */
    IF fn-rotulo(c-labels, i-pag-of) <> "{&label-of}":U
    OR fn-rotulo(c-labels, i-pag-oc) <> "{&label-oc}":U THEN DO:
        RUN pi-log (INPUT "  ajuste cancelado: rotulo de pasta da UPC alterado pelo programa").
        RETURN.
    END.

    /* nao mexe com uma pasta da UPC aberta na tela */
    RUN get-attribute IN p-container (INPUT "CURRENT-PAGE":U).
    ASSIGN i-atual = INTEGER(RETURN-VALUE) NO-ERROR.
    IF i-atual = i-pag-of OR i-atual = i-pag-oc THEN RETURN.

    /* abas que o programa tinha no INITIALIZE (guardadas no monitor) */
    RUN pi-acha-objeto-upc (INPUT p-container, INPUT "upc-pd1001ap":U, OUTPUT h-monitor).
    IF VALID-HANDLE(h-monitor) THEN
        RUN pi-le-abas-iniciais IN h-monitor (OUTPUT c-iniciais) NO-ERROR.

    /* posicoes de destino: primeiro par livre a partir da 7 (as posicoes atuais
       das pastas da UPC contam como livres) */
    RUN pi-par-livre (INPUT  p-container, INPUT c-labels, INPUT c-iniciais,
                      INPUT  i-pag-of,    INPUT i-pag-oc,
                      OUTPUT i-novo-of,   OUTPUT i-novo-oc).
    IF i-novo-of = 0 THEN RETURN.

    IF i-novo-of = i-pag-of AND i-novo-oc = i-pag-oc THEN RETURN. /* ja estao no lugar */
    IF i-atual = i-novo-of OR i-atual = i-novo-oc THEN RETURN.

    RUN pi-log-estado (INPUT p-container, INPUT "  antes do ajuste").
    RUN pi-log (INPUT SUBSTITUTE("  ajuste: OFs da pagina &1 para &2, OCs da pagina &3 para &4",
                                 i-pag-of, i-novo-of, i-pag-oc, i-novo-oc)).

    /* 1) tira as abas da UPC das posicoes antigas (a maior primeiro) */
    RUN delete-folder-page IN h-folder (INPUT i-pag-oc).
    RUN delete-folder-page IN h-folder (INPUT i-pag-of).

    /* 2) desliga das posicoes novas os objetos que o programa deixou sem aba */
    RUN pi-libera-pagina (INPUT p-container, INPUT i-novo-of, INPUT h-of, INPUT h-oc).
    RUN pi-libera-pagina (INPUT p-container, INPUT i-novo-oc, INPUT h-of, INPUT h-oc).

    /* 3) troca a pagina dos browsers da UPC */
    RUN remove-link IN adm-broker-hdl (INPUT p-container, INPUT "PAGE":U + STRING(i-pag-of), INPUT h-of).
    RUN remove-link IN adm-broker-hdl (INPUT p-container, INPUT "PAGE":U + STRING(i-pag-oc), INPUT h-oc).
    RUN add-link    IN adm-broker-hdl (INPUT p-container, INPUT "PAGE":U + STRING(i-novo-of), INPUT h-of).
    RUN add-link    IN adm-broker-hdl (INPUT p-container, INPUT "PAGE":U + STRING(i-novo-oc), INPUT h-oc).

    /* 4) abas da UPC nas posicoes novas */
    RUN create-folder-page  IN h-folder (INPUT i-novo-of, INPUT "{&label-of}":U).
    RUN create-folder-label IN h-folder (INPUT i-novo-of, INPUT "{&label-of}":U).
    RUN create-folder-page  IN h-folder (INPUT i-novo-oc, INPUT "{&label-oc}":U).
    RUN create-folder-label IN h-folder (INPUT i-novo-oc, INPUT "{&label-oc}":U).

    RUN pi-log-estado (INPUT p-container, INPUT "  depois do ajuste").
END PROCEDURE.

PROCEDURE pi-par-livre:
/*------------------------------------------------------------------------------
  Primeiro par de posicoes livres consecutivas do folder a partir da 7
  (p-pagina-1 = OFs, p-pagina-2 = OCs); 0 se nao houver.
------------------------------------------------------------------------------*/
    DEFINE INPUT  PARAMETER p-container AS HANDLE    NO-UNDO.
    DEFINE INPUT  PARAMETER p-labels    AS CHARACTER NO-UNDO.
    DEFINE INPUT  PARAMETER p-iniciais  AS CHARACTER NO-UNDO.
    DEFINE INPUT  PARAMETER p-propria-1 AS INTEGER   NO-UNDO.
    DEFINE INPUT  PARAMETER p-propria-2 AS INTEGER   NO-UNDO.
    DEFINE OUTPUT PARAMETER p-pagina-1  AS INTEGER   NO-UNDO.
    DEFINE OUTPUT PARAMETER p-pagina-2  AS INTEGER   NO-UNDO.

    DEFINE VARIABLE i-pag    AS INTEGER NO-UNDO.
    DEFINE VARIABLE l-livre1 AS LOGICAL NO-UNDO.
    DEFINE VARIABLE l-livre2 AS LOGICAL NO-UNDO.

    DO i-pag = {&pag-minima} TO {&max-paginas} - 1:
        RUN pi-posicao-livre (INPUT p-container, INPUT p-labels, INPUT p-iniciais,
                              INPUT p-propria-1, INPUT p-propria-2,
                              INPUT i-pag, OUTPUT l-livre1).
        IF NOT l-livre1 THEN NEXT.

        RUN pi-posicao-livre (INPUT p-container, INPUT p-labels, INPUT p-iniciais,
                              INPUT p-propria-1, INPUT p-propria-2,
                              INPUT i-pag + 1, OUTPUT l-livre2).
        IF NOT l-livre2 THEN NEXT.

        ASSIGN p-pagina-1 = i-pag
               p-pagina-2 = i-pag + 1.
        LEAVE.
    END.
END PROCEDURE.

PROCEDURE pi-posicao-livre:
/*------------------------------------------------------------------------------
  Posicao livre do folder: posicao de uma pasta da UPC (p-propria-1/2) ou
  posicao sem rotulo onde o programa nao tenha objetos - a menos que ali
  existisse uma aba no INITIALIZE (p-iniciais) que o programa removeu depois
  (objetos sem aba, inacessiveis ao usuario).
------------------------------------------------------------------------------*/
    DEFINE INPUT  PARAMETER p-container AS HANDLE    NO-UNDO.
    DEFINE INPUT  PARAMETER p-labels    AS CHARACTER NO-UNDO.
    DEFINE INPUT  PARAMETER p-iniciais  AS CHARACTER NO-UNDO.
    DEFINE INPUT  PARAMETER p-propria-1 AS INTEGER   NO-UNDO.
    DEFINE INPUT  PARAMETER p-propria-2 AS INTEGER   NO-UNDO.
    DEFINE INPUT  PARAMETER p-pagina    AS INTEGER   NO-UNDO.
    DEFINE OUTPUT PARAMETER p-livre     AS LOGICAL   NO-UNDO.

    DEFINE VARIABLE c-objetos AS CHARACTER NO-UNDO.

    /* posicao de uma pasta da UPC */
    IF p-pagina = p-propria-1 OR p-pagina = p-propria-2 THEN DO:
        ASSIGN p-livre = YES.
        RETURN.
    END.

    /* posicao com rotulo: pasta do programa */
    IF fn-rotulo(p-labels, p-pagina) <> "" THEN DO:
        ASSIGN p-livre = NO.
        RETURN.
    END.

    /* posicao sem rotulo: livre se o programa nao tem objetos nela, ou se os
       objetos sao de uma aba que ele removeu depois do INITIALIZE */
    RUN get-link-handle IN adm-broker-hdl (INPUT  p-container,
                                           INPUT  "PAGE":U + STRING(p-pagina) + "-TARGET":U,
                                           OUTPUT c-objetos).
    ASSIGN p-livre = (c-objetos = "") OR (fn-rotulo(p-iniciais, p-pagina) <> "").
END PROCEDURE.

PROCEDURE pi-libera-pagina:
/*------------------------------------------------------------------------------
  Desliga da pagina p-pagina os objetos do programa (a aba deles foi removida
  pelo PD1001A), para que nao aparecam junto com o browser da UPC. Os objetos
  continuam existindo, apenas ocultos.
------------------------------------------------------------------------------*/
    DEFINE INPUT PARAMETER p-container AS HANDLE  NO-UNDO.
    DEFINE INPUT PARAMETER p-pagina    AS INTEGER NO-UNDO.
    DEFINE INPUT PARAMETER p-upc-1     AS HANDLE  NO-UNDO.
    DEFINE INPUT PARAMETER p-upc-2     AS HANDLE  NO-UNDO.

    DEFINE VARIABLE c-objetos AS CHARACTER NO-UNDO.
    DEFINE VARIABLE h-obj     AS HANDLE    NO-UNDO.
    DEFINE VARIABLE i-obj     AS INTEGER   NO-UNDO.

    RUN get-link-handle IN adm-broker-hdl (INPUT  p-container,
                                           INPUT  "PAGE":U + STRING(p-pagina) + "-TARGET":U,
                                           OUTPUT c-objetos).

    DO i-obj = 1 TO NUM-ENTRIES(c-objetos):
        ASSIGN h-obj = WIDGET-HANDLE(ENTRY(i-obj, c-objetos)) NO-ERROR.
        IF NOT VALID-HANDLE(h-obj) THEN NEXT.
        IF h-obj = p-upc-1 OR h-obj = p-upc-2 THEN NEXT.

        RUN pi-log (INPUT SUBSTITUTE("  pagina &1: desligado &2 (aba removida pelo programa)",
                                     p-pagina, fn-nome-objeto(h-obj))).
        RUN dispatch IN h-obj (INPUT "hide":U) NO-ERROR.
        RUN remove-link IN adm-broker-hdl (INPUT p-container,
                                           INPUT "PAGE":U + STRING(p-pagina),
                                           INPUT h-obj).
    END.
END PROCEDURE.

PROCEDURE pi-busca-record-source:
/*------------------------------------------------------------------------------
  Procura o objeto que fornece o pedido (ped-venda) para os browsers da UPC.
  Na Consulta Relacionamento do DDK a SmartQuery do pedido e o RECORD-SOURCE da
  viewer e dos browsers das pastas; os browsers da UPC usam o mesmo objeto.
    1o: SmartQuery que tenha a ped-venda entre as tabelas internas;
    2o: RECORD-SOURCE de um objeto que recebe a ped-venda (viewer ou browser);
    3o: a propria viewer do pedido (como a UPC do CE0830 faz com a do item).
------------------------------------------------------------------------------*/
    DEFINE OUTPUT PARAMETER p-source AS HANDLE NO-UNDO.

    DEFINE VARIABLE c-objetos AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-link    AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-tipo    AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-tab-int AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-tab-ext AS CHARACTER NO-UNDO.
    DEFINE VARIABLE i-obj     AS INTEGER   NO-UNDO.
    DEFINE VARIABLE h-obj     AS HANDLE    NO-UNDO.
    DEFINE VARIABLE h-source  AS HANDLE    NO-UNDO.
    DEFINE VARIABLE h-viewer  AS HANDLE    NO-UNDO.

    RUN get-link-handle IN adm-broker-hdl (INPUT  p-wgh-object,
                                           INPUT  "CONTAINER-TARGET":U,
                                           OUTPUT c-objetos).

    DO i-obj = 1 TO NUM-ENTRIES(c-objetos):
        ASSIGN h-obj = WIDGET-HANDLE(ENTRY(i-obj, c-objetos)) NO-ERROR.
        IF NOT VALID-HANDLE(h-obj) THEN NEXT.

        /* ignora os proprios objetos da UPC */
        IF INDEX(LC(h-obj:FILE-NAME), "upc-pd1001a":U) > 0 THEN NEXT.

        RUN get-attribute IN h-obj (INPUT "TYPE":U) NO-ERROR.
        IF ERROR-STATUS:ERROR THEN NEXT.
        ASSIGN c-tipo = RETURN-VALUE.
        IF c-tipo = ? THEN ASSIGN c-tipo = "".

        RUN get-attribute IN h-obj (INPUT "INTERNAL-TABLES":U) NO-ERROR.
        ASSIGN c-tab-int = RETURN-VALUE.

        RUN get-attribute IN h-obj (INPUT "EXTERNAL-TABLES":U) NO-ERROR.
        ASSIGN c-tab-ext = RETURN-VALUE.

        /* 1o: SmartQuery do pedido */
        IF c-tipo MATCHES "*Query*":U AND fn-tem-ped-venda(c-tab-int) THEN DO:
            ASSIGN p-source = h-obj.
            RETURN.
        END.

        /* objetos que recebem a ped-venda de alguem (viewer, browsers padrao) */
        IF fn-tem-ped-venda(c-tab-ext) THEN DO:
            IF NOT VALID-HANDLE(h-source) THEN DO:
                RUN get-link-handle IN adm-broker-hdl (INPUT  h-obj,
                                                       INPUT  "RECORD-SOURCE":U,
                                                       OUTPUT c-link).
                IF c-link <> "" THEN
                    ASSIGN h-source = WIDGET-HANDLE(ENTRY(1, c-link)) NO-ERROR.
            END.

            IF c-tipo MATCHES "*Viewer*":U AND NOT VALID-HANDLE(h-viewer) THEN
                ASSIGN h-viewer = h-obj.
        END.
    END.

    IF VALID-HANDLE(h-source) THEN
        ASSIGN p-source = h-source.
    ELSE IF VALID-HANDLE(h-viewer) THEN
        ASSIGN p-source = h-viewer.
END PROCEDURE.

PROCEDURE pi-busca-posicao:
/*------------------------------------------------------------------------------
  Posicao e tamanho dos browsers da UPC: os mesmos do browse padrao da pasta 1
  (Itens). Se nao for possivel ler, usa as medidas tiradas da tela do PD1001A.
------------------------------------------------------------------------------*/
    DEFINE OUTPUT PARAMETER p-row    AS DECIMAL NO-UNDO.
    DEFINE OUTPUT PARAMETER p-col    AS DECIMAL NO-UNDO.
    DEFINE OUTPUT PARAMETER p-width  AS DECIMAL NO-UNDO.
    DEFINE OUTPUT PARAMETER p-height AS DECIMAL NO-UNDO.

    DEFINE VARIABLE c-objetos AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-tipo    AS CHARACTER NO-UNDO.
    DEFINE VARIABLE i-obj     AS INTEGER   NO-UNDO.
    DEFINE VARIABLE h-obj     AS HANDLE    NO-UNDO.
    DEFINE VARIABLE h-frame   AS HANDLE    NO-UNDO.
    DEFINE VARIABLE h-pai     AS HANDLE    NO-UNDO.

    ASSIGN p-row    = 6.6
           p-col    = 6
           p-width  = 84.5
           p-height = 7.5.

    RUN get-link-handle IN adm-broker-hdl (INPUT  p-wgh-object,
                                           INPUT  "PAGE1-TARGET":U,
                                           OUTPUT c-objetos).

    DO i-obj = 1 TO NUM-ENTRIES(c-objetos):
        ASSIGN h-obj = WIDGET-HANDLE(ENTRY(i-obj, c-objetos)) NO-ERROR.
        IF NOT VALID-HANDLE(h-obj) THEN NEXT.

        RUN get-attribute IN h-obj (INPUT "TYPE":U) NO-ERROR.
        IF ERROR-STATUS:ERROR THEN NEXT.
        ASSIGN c-tipo = RETURN-VALUE.
        IF c-tipo = ? OR NOT (c-tipo MATCHES "*Browse*":U) THEN NEXT.

        RUN get-attribute IN h-obj (INPUT "ADM-OBJECT-HANDLE":U) NO-ERROR.
        IF ERROR-STATUS:ERROR THEN NEXT.
        ASSIGN h-frame = WIDGET-HANDLE(RETURN-VALUE) NO-ERROR.
        IF NOT VALID-HANDLE(h-frame) THEN NEXT.
        IF h-frame:TYPE <> "FRAME":U THEN NEXT.

        /* so aproveita se estiver no mesmo frame pai em que a UPC cria os browsers */
        ASSIGN h-pai = h-frame:FRAME NO-ERROR.
        IF h-pai <> p-wgh-frame THEN NEXT.

        IF  h-frame:WIDTH-CHARS  >= 40 AND h-frame:WIDTH-CHARS  <= 150
        AND h-frame:HEIGHT-CHARS >= 3  AND h-frame:HEIGHT-CHARS <= 20 THEN DO:
            ASSIGN p-row    = h-frame:ROW
                   p-col    = h-frame:COLUMN
                   p-width  = h-frame:WIDTH-CHARS
                   p-height = h-frame:HEIGHT-CHARS.
            LEAVE.
        END.
    END.
END PROCEDURE.

PROCEDURE pi-atualiza-browsers:
/*------------------------------------------------------------------------------
  Contingencia: repassa o pedido exibido na viewer para os browsers da UPC que
  nao estiverem ligados por link RECORD (com o link, a ADM ja faz isso sozinha).
------------------------------------------------------------------------------*/
    DEFINE INPUT PARAMETER p-container AS HANDLE NO-UNDO.

    DEFINE VARIABLE c-objetos AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-link    AS CHARACTER NO-UNDO.
    DEFINE VARIABLE h-obj     AS HANDLE    NO-UNDO.
    DEFINE VARIABLE i-obj     AS INTEGER   NO-UNDO.

    RUN get-link-handle IN adm-broker-hdl (INPUT  p-container,
                                           INPUT  "CONTAINER-TARGET":U,
                                           OUTPUT c-objetos).

    DO i-obj = 1 TO NUM-ENTRIES(c-objetos):
        ASSIGN h-obj = WIDGET-HANDLE(ENTRY(i-obj, c-objetos)) NO-ERROR.
        IF NOT VALID-HANDLE(h-obj) THEN NEXT.
        IF INDEX(LC(h-obj:FILE-NAME), "upc-pd1001ab":U) = 0 THEN NEXT.

        RUN get-link-handle IN adm-broker-hdl (INPUT  h-obj,
                                               INPUT  "RECORD-SOURCE":U,
                                               OUTPUT c-link).
        IF c-link <> "" THEN NEXT.

        RUN set-table IN h-obj (INPUT p-row-table) NO-ERROR.
    END.
END PROCEDURE.

PROCEDURE pi-container-do-objeto:
/*------------------------------------------------------------------------------
  Container (janela) de um SmartObject, pelo link CONTAINER.
------------------------------------------------------------------------------*/
    DEFINE INPUT  PARAMETER p-objeto    AS HANDLE NO-UNDO.
    DEFINE OUTPUT PARAMETER p-container AS HANDLE NO-UNDO.

    DEFINE VARIABLE c-container AS CHARACTER NO-UNDO.

    IF NOT VALID-HANDLE(p-objeto) THEN RETURN.
    IF p-objeto:TYPE <> "PROCEDURE":U THEN RETURN.

    RUN get-link-handle IN adm-broker-hdl (INPUT  p-objeto,
                                           INPUT  "CONTAINER-SOURCE":U,
                                           OUTPUT c-container).
    IF c-container = "" THEN RETURN.

    ASSIGN p-container = WIDGET-HANDLE(ENTRY(1, c-container)) NO-ERROR.
END PROCEDURE.

PROCEDURE pi-acha-folder:
/*------------------------------------------------------------------------------
  Folder do container: objeto ligado a ele pelo link PAGE.
------------------------------------------------------------------------------*/
    DEFINE INPUT  PARAMETER p-container AS HANDLE NO-UNDO.
    DEFINE OUTPUT PARAMETER p-folder    AS HANDLE NO-UNDO.

    DEFINE VARIABLE c-folder AS CHARACTER NO-UNDO.

    RUN get-link-handle IN adm-broker-hdl (INPUT  p-container,
                                           INPUT  "PAGE-SOURCE":U,
                                           OUTPUT c-folder).
    IF c-folder = "" THEN RETURN.

    ASSIGN p-folder = WIDGET-HANDLE(ENTRY(1, c-folder)) NO-ERROR.
END PROCEDURE.

PROCEDURE pi-acha-objeto-upc:
/*------------------------------------------------------------------------------
  Objeto do container cujo nome de programa contem p-nome.
------------------------------------------------------------------------------*/
    DEFINE INPUT  PARAMETER p-container AS HANDLE    NO-UNDO.
    DEFINE INPUT  PARAMETER p-nome      AS CHARACTER NO-UNDO.
    DEFINE OUTPUT PARAMETER p-objeto    AS HANDLE    NO-UNDO.

    DEFINE VARIABLE c-objetos AS CHARACTER NO-UNDO.
    DEFINE VARIABLE h-obj     AS HANDLE    NO-UNDO.
    DEFINE VARIABLE i-obj     AS INTEGER   NO-UNDO.

    RUN get-link-handle IN adm-broker-hdl (INPUT  p-container,
                                           INPUT  "CONTAINER-TARGET":U,
                                           OUTPUT c-objetos).

    DO i-obj = 1 TO NUM-ENTRIES(c-objetos):
        ASSIGN h-obj = WIDGET-HANDLE(ENTRY(i-obj, c-objetos)) NO-ERROR.
        IF NOT VALID-HANDLE(h-obj) THEN NEXT.
        IF INDEX(LC(h-obj:FILE-NAME), LC(p-nome)) > 0 THEN DO:
            ASSIGN p-objeto = h-obj.
            LEAVE.
        END.
    END.
END PROCEDURE.

PROCEDURE pi-pagina-do-objeto:
/*------------------------------------------------------------------------------
  Pagina do folder em que o objeto esta (link PAGEn do container); 0 se nenhuma.
------------------------------------------------------------------------------*/
    DEFINE INPUT  PARAMETER p-container AS HANDLE  NO-UNDO.
    DEFINE INPUT  PARAMETER p-objeto    AS HANDLE  NO-UNDO.
    DEFINE OUTPUT PARAMETER p-pagina    AS INTEGER NO-UNDO.

    DEFINE VARIABLE c-objetos AS CHARACTER NO-UNDO.
    DEFINE VARIABLE i-pag     AS INTEGER   NO-UNDO.

    DO i-pag = 1 TO {&max-paginas}:
        RUN get-link-handle IN adm-broker-hdl (INPUT  p-container,
                                               INPUT  "PAGE":U + STRING(i-pag) + "-TARGET":U,
                                               OUTPUT c-objetos).
        IF LOOKUP(STRING(p-objeto), c-objetos) > 0 THEN DO:
            ASSIGN p-pagina = i-pag.
            LEAVE.
        END.
    END.
END PROCEDURE.

PROCEDURE pi-log:
/*------------------------------------------------------------------------------
  Grava uma linha no log da UPC (pasta temporaria do Progress, -T).
------------------------------------------------------------------------------*/
    DEFINE INPUT PARAMETER p-texto AS CHARACTER NO-UNDO.

&IF "{&log-upc}" = "yes" &THEN
    DEFINE VARIABLE c-arquivo AS CHARACTER NO-UNDO.

    ASSIGN c-arquivo = SESSION:TEMP-DIRECTORY.
    IF c-arquivo = ? THEN ASSIGN c-arquivo = "".
    IF  c-arquivo <> ""
    AND SUBSTRING(c-arquivo, LENGTH(c-arquivo), 1) <> "/":U
    AND SUBSTRING(c-arquivo, LENGTH(c-arquivo), 1) <> CHR(92) THEN
        ASSIGN c-arquivo = c-arquivo + "/":U.
    ASSIGN c-arquivo = c-arquivo + "upc-pd1001a.log":U.

    OUTPUT STREAM s-log TO VALUE(c-arquivo) APPEND.
    PUT STREAM s-log UNFORMATTED
        STRING(TODAY, "99/99/9999":U) " " STRING(TIME, "HH:MM:SS":U) "."
        STRING(MTIME MODULO 1000, "999":U) " " p-texto SKIP.
    OUTPUT STREAM s-log CLOSE.
&ENDIF
END PROCEDURE.

PROCEDURE pi-log-estado:
/*------------------------------------------------------------------------------
  Grava no log a pasta atual, os rotulos do folder e os objetos de cada pagina.
------------------------------------------------------------------------------*/
    DEFINE INPUT PARAMETER p-container AS HANDLE    NO-UNDO.
    DEFINE INPUT PARAMETER p-titulo    AS CHARACTER NO-UNDO.

&IF "{&log-upc}" = "yes" &THEN
    DEFINE VARIABLE h-folder  AS HANDLE    NO-UNDO.
    DEFINE VARIABLE h-obj     AS HANDLE    NO-UNDO.
    DEFINE VARIABLE c-labels  AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-atual   AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-objetos AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-paginas AS CHARACTER NO-UNDO.
    DEFINE VARIABLE i-pag     AS INTEGER   NO-UNDO.
    DEFINE VARIABLE i-obj     AS INTEGER   NO-UNDO.

    IF NOT VALID-HANDLE(p-container) THEN RETURN.

    RUN pi-acha-folder (INPUT p-container, OUTPUT h-folder).
    IF VALID-HANDLE(h-folder) THEN DO:
        RUN get-attribute IN h-folder (INPUT "FOLDER-LABELS":U).
        ASSIGN c-labels = RETURN-VALUE.
    END.
    RUN get-attribute IN p-container (INPUT "CURRENT-PAGE":U).
    ASSIGN c-atual = RETURN-VALUE.

    DO i-pag = 1 TO {&max-paginas}:
        RUN get-link-handle IN adm-broker-hdl (INPUT  p-container,
                                               INPUT  "PAGE":U + STRING(i-pag) + "-TARGET":U,
                                               OUTPUT c-objetos).
        IF c-objetos = "" THEN NEXT.
        ASSIGN c-paginas = c-paginas + " ":U + STRING(i-pag) + "=":U.
        DO i-obj = 1 TO NUM-ENTRIES(c-objetos):
            ASSIGN h-obj = WIDGET-HANDLE(ENTRY(i-obj, c-objetos)) NO-ERROR.
            IF VALID-HANDLE(h-obj) THEN
                ASSIGN c-paginas = c-paginas + (IF i-obj > 1 THEN "+":U ELSE "":U)
                                 + fn-nome-objeto(h-obj).
        END.
    END.

    RUN pi-log (INPUT p-titulo + " | pagina atual=" + (IF c-atual = ? THEN "?" ELSE c-atual)
                     + " | FOLDER-LABELS=" + (IF c-labels = ? THEN "?" ELSE c-labels)
                     + " | objetos por pagina:" + c-paginas).
&ENDIF
END PROCEDURE.
