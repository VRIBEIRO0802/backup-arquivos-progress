&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v9r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
*/
&Scoped-define WINDOW-NAME C-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS C-Win 
/*------------------------------------------------------------------------

  File: 

  Description: 

  Input Parameters:
      <none>

  Output Parameters:
      <none>

  Author: 

  Created: 

------------------------------------------------------------------------*/
/*          This .W file was created with the Progress AppBuilder.      */
/*----------------------------------------------------------------------*/

/* Create an unnamed pool to store all the widgets created 
     by this procedure. This is a good default which assures
     that this procedure's triggers and internal procedures 
     will execute in this procedure's storage, and that proper
     cleanup will occur on deletion of the procedure. */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

DEF NEW GLOBAL SHARED VAR l-dc-logado AS LOG NO-UNDO.

{utp/ut-glob.i}
{cdp/cdcfgman.i}   /* VariŸvel preprocessador bf_man_sfc_lc      */

{cpp/cpapi301.i}
{cdp/cd0666.i}
{cpp/cpapi301c.i}
{cpp/cpapi301.i20}
{cdp/cd9203.i}
{cpp/cpapi001.i}
{cpp/cpapi012.i}   /* tt-requis */
{cpp/cpapi012.i19}
{cpp/cpapi002.i}
{cpp/cpapi001.i1} /*tt-reservas*/

{sfc/sfapi009.i}  /*tt-param-reporte*/
{sfc/sf0303a.i1}  /*tt-ref*/

{cdp/cdcfgdis.i}
{cdp/cd0667.i -ftapi300}
{eqp/eqapi300.i}

DEF NEW GLOBAL SHARED VAR v_cod_usuar_corren AS CHAR NO-UNDO.
DEF NEW GLOBAL SHARED VAR c-seg-usuario      AS CHAR NO-UNDO.

def var h-cpapi012   as handle  no-undo.

DEF VAR h-acomp      AS HANDLE  NO-UNDO.

def new global shared var v_cod_usuar_corren    as character format "x(12)":U label "Usuario Corr" column-label "Usuario Corr" no-undo.
def new global shared var v_cod_usuar_corren-ok as LOG no-undo.
    
DEFINE TEMP-TABLE tt-erros-login
    FIELD cod-erro  AS INTEGER
    FIELD desc-erro AS CHARACTER FORMAT "x(256)"
    FIELD desc-arq  AS CHARACTER.

DEF TEMP-TABLE tt-ped-item LIKE es-reservas-fat
    FIELD saldo        AS DEC
    FIELD desc-item    AS CHAR
    FIELD qt-pedida    AS DEC
    FIELD quant-saldo  AS DEC
    FIELD quant-orig   AS DEC
    FIELD id-item-pai  AS INT INITIAL 1
    INDEX ch-id-lteira-asc 
    id-leitura DESC.

DEF TEMP-TABLE tt-reportes LIKE es-rep-prod.

DEF TEMP-TABLE tt-volume LIKE es-ped-item-embal
    FIELD id-leitura  AS INT
    INDEX ch-id-lteira-asc 
    id-leitura DESC.

DEF TEMP-TABLE tt-volume-emb LIKE es-ped-item-embal
    FIELD id-leitura  AS INT
    INDEX ch-id-lteira-asc 
    id-leitura DESC.

DEF TEMP-TABLE tt-transporte LIKE transporte.

DEF TEMP-TABLE tt-embarq-abertos LIKE es-pre-embarque-fat.

define temp-table tt-reservas-api no-undo like tt-reservas.

DEFINE VARIABLE i-cod-emitente AS INTEGER     NO-UNDO.
DEF VAR c-lista     AS CHAR NO-UNDO.
DEF VAR i-cont      AS INT  NO-UNDO.
DEF VAR c-volta     AS CHAR NO-UNDO.
DEF VAR d-qtd-lida  AS DEC  NO-UNDO.
def var c-loc as char no-undo.
def var v-saldo as dec format ">>>,>>>,>>9.9999".


Define Temp-table tt-erro-btapi910za
    Field cod-erro  As Integer
    Field desc-erro As Character Format "x(256)":U
    Field desc-arq  As Character.

DEFINE TEMP-TABLE tt-api-param
    FIELD Alocacao-pedidos  AS INTEGER
    FIELD L-acomp           AS LOGICAL
    FIELD h-acomp           AS HANDLE.

DEFINE TEMP-TABLE tt-aloc-ped-venda
    FIELD I-sequen          AS INTEGER          
    FIELD Nome-abrev        AS CHARACTER    
    FIELD Nr-pedcli         AS CHARACTER        
    INDEX Ch-pedido         IS PRIMARY UNIQUE   Nome-abrev  Nr-pedcli.

DEFINE TEMP-TABLE tt-aloc-ped-ent
    FIELD Nome-abrev    AS CHARACTER
    FIELD Nr-pedcli         AS CHARACTER
    FIELD Nr-sequencia  AS INTEGER      
    FIELD It-codigo         AS CHARACTER
    FIELD Cod-refer         AS CHARACTER
    FIELD Nr-entrega    AS INTEGER      
    FIELD Qt-a-alocar   AS DECIMAL              
    INDEX Ch-item-ped   IS PRIMARY UNIQUE 
                        Nome-abrev  
                        Nr-pedcli       
                        Nr-sequencia    
                        It-codigo       
                        Cod-refer       
                        Nr-entrega.

DEFINE TEMP-TABLE tt-item-faturar
    FIELD nome-abrev   LIKE es-ped-item-separ.nome-abrev 
    FIELD nr-pedcli    LIKE es-ped-item-separ.nr-pedcli 
    FIELD nr-sequencia LIKE es-ped-item-separ.nr-sequencia
    FIELD cod-anexo    LIKE es-anexo-fat-ncm.cod-anexo
    FIELD nr-embalagem LIKE es-ped-item-separ.nr-embalagem.

DEF VAR c-cod-barra     AS CHAR NO-UNDO.
DEF VAR i-volume        AS INT  NO-UNDO.
DEF VAR i-id-etiqueta   AS INT  NO-UNDO.
DEF VAR c-nr-pedcli     AS CHAR NO-UNDO.
DEF VAR c-nome-abrev    AS CHAR NO-UNDO.
DEF VAR c-it-codigo-pai AS CHAR NO-UNDO.
DEF VAR c-it-codigo     AS CHAR NO-UNDO.
DEF VAR c-nr-ord-prod   AS CHAR NO-UNDO.
DEF VAR i-nr-ord-prod   AS INT  NO-UNDO.
DEF VAR c-quantidade    AS CHAR NO-UNDO.
DEF VAR d-quantidade    AS DEC  NO-UNDO.
DEF VAR c-navega        AS CHAR NO-UNDO.
DEF VAR i-cdd-embarq    AS INT NO-UNDO.
DEF VAR c-cod-transp    AS CHAR NO-UNDO.
DEF VAR c-placa         AS CHAR NO-UNDO.
DEF VAR c-motorista     AS CHAR NO-UNDO.
DEF VAR c-pedido        AS CHAR NO-UNDO.
DEF VAR l-imp-foto      AS LOG  NO-UNDO.
DEF VAR l-lido          AS LOG  NO-UNDO.
DEF VAR d-tot-peso-liq  AS DEC  NO-UNDO.
DEF VAR d-tot-peso-bru  AS DEC  NO-UNDO.
def var v-ficha         as INTE no-undo.

DEF VAR l-novo-embarque AS LOG NO-UNDO.

def var h-api          as handle              no-undo.

DEF VAR p-nome-abrev    AS CHAR NO-UNDO. 
DEF VAR p-nr-pedcli     AS CHAR NO-UNDO. 
DEF VAR p-nr-embalagem  AS CHAR NO-UNDO. 
DEF VAR p-nr-seq-embarq AS CHAR NO-UNDO. 

DEF VAR p-dir-geracao         AS CHAR                         NO-UNDO.
DEF VAR stat                  AS INT                          NO-UNDO.
DEF VAR c-arquivo-upload      AS CHAR                         NO-UNDO.

DEF VAR i-id-leitura-emb      AS INT                          NO-UNDO.
DEF VAR i-id-leitura-rep-fabr AS INT                          NO-UNDO.

DEF VAR d-total-lido          AS DECIMAL                      NO-UNDO.
DEF VAR d-requisitar          AS DECIMAL                      NO-UNDO.

DEFINE TEMP-TABLE tt-documento    
    FIELD abrir          AS CHARACTER FORMAT "x(1)"
    FIELD documento      AS CHARACTER FORMAT "x(190)". /*[ Nome real do arquivo ]*/

DEF BUFFER b-es-ped-item-fat FOR es-ped-item-fat.
DEF BUFFER b2-es-ped-item-fat FOR es-ped-item-fat.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window
&Scoped-define DB-AWARE no

/* Name of designated FRAME-NAME and/or first browse and/or first query */
&Scoped-define FRAME-NAME f-menu
&Scoped-define BROWSE-NAME br-documento

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES tt-documento tt-embarq-abertos tt-ped-item ~
tt-reportes tt-transporte tt-volume-emb

/* Definitions for BROWSE br-documento                                  */
&Scoped-define FIELDS-IN-QUERY-br-documento tt-documento.documento   
&Scoped-define ENABLED-FIELDS-IN-QUERY-br-documento   
&Scoped-define SELF-NAME br-documento
&Scoped-define QUERY-STRING-br-documento FOR EACH tt-documento
&Scoped-define OPEN-QUERY-br-documento OPEN QUERY {&SELF-NAME} FOR EACH tt-documento.
&Scoped-define TABLES-IN-QUERY-br-documento tt-documento
&Scoped-define FIRST-TABLE-IN-QUERY-br-documento tt-documento


/* Definitions for BROWSE br-documento-emb                              */
&Scoped-define FIELDS-IN-QUERY-br-documento-emb tt-documento.documento   
&Scoped-define ENABLED-FIELDS-IN-QUERY-br-documento-emb   
&Scoped-define SELF-NAME br-documento-emb
&Scoped-define QUERY-STRING-br-documento-emb FOR EACH tt-documento
&Scoped-define OPEN-QUERY-br-documento-emb OPEN QUERY {&SELF-NAME} FOR EACH tt-documento.
&Scoped-define TABLES-IN-QUERY-br-documento-emb tt-documento
&Scoped-define FIRST-TABLE-IN-QUERY-br-documento-emb tt-documento


/* Definitions for BROWSE br-emb-abertos                                */
&Scoped-define FIELDS-IN-QUERY-br-emb-abertos tt-embarq-abertos.nr-seq-embarq tt-embarq-abertos.motorista tt-embarq-abertos.placa   
&Scoped-define ENABLED-FIELDS-IN-QUERY-br-emb-abertos   
&Scoped-define SELF-NAME br-emb-abertos
&Scoped-define QUERY-STRING-br-emb-abertos FOR EACH tt-embarq-abertos
&Scoped-define OPEN-QUERY-br-emb-abertos OPEN QUERY br-emb-abertos FOR EACH tt-embarq-abertos.
&Scoped-define TABLES-IN-QUERY-br-emb-abertos tt-embarq-abertos
&Scoped-define FIRST-TABLE-IN-QUERY-br-emb-abertos tt-embarq-abertos


/* Definitions for BROWSE br-item                                       */
&Scoped-define FIELDS-IN-QUERY-br-item IF tt-ped-item.saldo >= tt-ped-item.quant-saldo THEN "*" ELSE "" tt-ped-item.it-codigo tt-ped-item.desc-item tt-ped-item.quant-orig tt-ped-item.qt-separada   
&Scoped-define ENABLED-FIELDS-IN-QUERY-br-item   
&Scoped-define SELF-NAME br-item
&Scoped-define QUERY-STRING-br-item FOR EACH tt-ped-item USE-INDEX ch-id-lteira-asc
&Scoped-define OPEN-QUERY-br-item OPEN QUERY br-item FOR EACH tt-ped-item USE-INDEX ch-id-lteira-asc.
&Scoped-define TABLES-IN-QUERY-br-item tt-ped-item
&Scoped-define FIRST-TABLE-IN-QUERY-br-item tt-ped-item


/* Definitions for BROWSE br-reporte                                    */
&Scoped-define FIELDS-IN-QUERY-br-reporte tt-reportes.nr-ord-prod tt-reportes.data tt-reportes.hora tt-reportes.usuario tt-reportes.qt-reporte   
&Scoped-define ENABLED-FIELDS-IN-QUERY-br-reporte   
&Scoped-define SELF-NAME br-reporte
&Scoped-define QUERY-STRING-br-reporte FOR EACH tt-reportes
&Scoped-define OPEN-QUERY-br-reporte OPEN QUERY br-reporte FOR EACH tt-reportes.
&Scoped-define TABLES-IN-QUERY-br-reporte tt-reportes
&Scoped-define FIRST-TABLE-IN-QUERY-br-reporte tt-reportes


/* Definitions for BROWSE br-transp                                     */
&Scoped-define FIELDS-IN-QUERY-br-transp tt-transporte.nome tt-transporte.nome-abrev tt-transporte.cod-transp   
&Scoped-define ENABLED-FIELDS-IN-QUERY-br-transp   
&Scoped-define SELF-NAME br-transp
&Scoped-define QUERY-STRING-br-transp FOR EACH tt-transporte
&Scoped-define OPEN-QUERY-br-transp OPEN QUERY br-transp FOR EACH tt-transporte.
&Scoped-define TABLES-IN-QUERY-br-transp tt-transporte
&Scoped-define FIRST-TABLE-IN-QUERY-br-transp tt-transporte


/* Definitions for BROWSE br-volume-emb                                 */
&Scoped-define FIELDS-IN-QUERY-br-volume-emb tt-volume-emb.nr-embalagem tt-volume-emb.nome-abrev tt-volume-emb.nr-pedcli   
&Scoped-define ENABLED-FIELDS-IN-QUERY-br-volume-emb   
&Scoped-define SELF-NAME br-volume-emb
&Scoped-define QUERY-STRING-br-volume-emb FOR EACH tt-volume-emb                                   BY tt-volume-emb.id-leitura DESC                                   BY tt-volume-emb.nr-embalagem
&Scoped-define OPEN-QUERY-br-volume-emb OPEN QUERY br-volume-emb FOR EACH tt-volume-emb                                   BY tt-volume-emb.id-leitura DESC                                   BY tt-volume-emb.nr-embalagem.
&Scoped-define TABLES-IN-QUERY-br-volume-emb tt-volume-emb
&Scoped-define FIRST-TABLE-IN-QUERY-br-volume-emb tt-volume-emb


/* Definitions for FRAME f-embarque                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-f-embarque ~
    ~{&OPEN-QUERY-br-volume-emb}

/* Definitions for FRAME f-foto-emb                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-f-foto-emb ~
    ~{&OPEN-QUERY-br-documento-emb}

/* Definitions for FRAME f-procura-transp                               */
&Scoped-define OPEN-BROWSERS-IN-QUERY-f-procura-transp ~
    ~{&OPEN-QUERY-br-transp}

/* Definitions for FRAME f-reporte-fabrica                              */
&Scoped-define OPEN-BROWSERS-IN-QUERY-f-reporte-fabrica ~
    ~{&OPEN-QUERY-br-reporte}

/* Definitions for FRAME f-selec-emb                                    */
&Scoped-define OPEN-BROWSERS-IN-QUERY-f-selec-emb ~
    ~{&OPEN-QUERY-br-emb-abertos}

/* Definitions for FRAME f-separa-item                                  */
&Scoped-define OPEN-BROWSERS-IN-QUERY-f-separa-item ~
    ~{&OPEN-QUERY-br-item}

/* Definitions for FRAME f-volume                                       */
&Scoped-define OPEN-BROWSERS-IN-QUERY-f-volume ~
    ~{&OPEN-QUERY-br-documento}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS bt-inventario bt-sair 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 Bt-zoom-cliente 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VARIABLE C-Win AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON bt-cancela-leit-2 
     LABEL "Cancelar" 
     SIZE 10 BY 1.

DEFINE BUTTON bt-digitar-2 
     LABEL "Digitar" 
     SIZE 10 BY 1.

DEFINE BUTTON bt-embarcar 
     LABEL "Embarcar" 
     SIZE 10 BY 1.

DEFINE BUTTON bt-novo-emb 
     LABEL "Novo Embarque" 
     SIZE 12 BY 1.

DEFINE BUTTON bt-ok-leit-2 
     LABEL "OK" 
     SIZE 10 BY 1.

DEFINE BUTTON bt-voltar-5 
     LABEL "Voltar" 
     SIZE 10 BY 1.

DEFINE VARIABLE fi-cod-barras AS CHARACTER FORMAT "X(255)":U 
     VIEW-AS FILL-IN 
     SIZE 34.75 BY .87 NO-UNDO.

DEFINE VARIABLE fi-op-leit AS INTEGER FORMAT ">>>>>>>>>>>9":U INITIAL 0 
     LABEL "OP" 
     VIEW-AS FILL-IN 
     SIZE 12 BY .87 NO-UNDO.

DEFINE VARIABLE fi-pedido-leit AS CHARACTER FORMAT "X(256)":U 
     LABEL "Pedido" 
     VIEW-AS FILL-IN 
     SIZE 12 BY .87 NO-UNDO.

DEFINE VARIABLE fi-volume-leit AS INTEGER FORMAT ">>>>>>>>>9":U INITIAL 0 
     LABEL "Volume" 
     VIEW-AS FILL-IN 
     SIZE 12 BY .87 NO-UNDO.

DEFINE BUTTON bt-cancelar-2 
     LABEL "Cancelar" 
     SIZE 10 BY 1.2.

DEFINE BUTTON bt-ok-2 
     LABEL "OK" 
     SIZE 10 BY 1.2.

DEFINE BUTTON Bt-zoom-cliente 
     IMAGE-UP FILE "image/im-sea.bmp":U
     IMAGE-INSENSITIVE FILE "image/ii-sea1.bmp":U
     LABEL "Zoom Cliente" 
     SIZE 5.13 BY .97 TOOLTIP "Zoom Clientes".

DEFINE VARIABLE fi-motorista AS CHARACTER FORMAT "X(60)":U 
     LABEL "Motorista" 
     VIEW-AS FILL-IN 
     SIZE 26.63 BY .87 NO-UNDO.

DEFINE VARIABLE fi-nome-abrev AS CHARACTER FORMAT "X(12)":U 
     LABEL "Transporte" 
     VIEW-AS FILL-IN 
     SIZE 11 BY .87 NO-UNDO.

DEFINE VARIABLE fi-pedido AS CHARACTER FORMAT "X(12)":U 
     LABEL "Pedido" 
     VIEW-AS FILL-IN 
     SIZE 12 BY .87 NO-UNDO.

DEFINE VARIABLE fi-placa AS CHARACTER FORMAT "X(30)":U 
     LABEL "Placa" 
     VIEW-AS FILL-IN 
     SIZE 8.88 BY .87 NO-UNDO.

DEFINE VARIABLE fi-transporte AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 26.63 BY .87 NO-UNDO.

DEFINE BUTTON br-finaliza-2 
     LABEL "Finaliza Embarque" 
     SIZE 14 BY 1.

DEFINE BUTTON bt-cad-emb 
     LABEL "Embarque" 
     SIZE 10 BY 1.

DEFINE BUTTON bt-desembalar 
     LABEL "Desembalar" 
     SIZE 10 BY 1.

DEFINE BUTTON bt-fat-antec 
     LABEL "Fatura Antec." 
     SIZE 12 BY 1.

DEFINE BUTTON bt-fotos-emb 
     LABEL "Fotos" 
     SIZE 10 BY 1.

DEFINE BUTTON bt-voltar-3 
     LABEL "Voltar" 
     SIZE 10 BY 1.

DEFINE VARIABLE fi-nr-pedcli AS CHARACTER FORMAT "X(255)":U 
     VIEW-AS FILL-IN 
     SIZE 11 BY .87 NO-UNDO.

DEFINE VARIABLE fi-nr-seq-embarq AS CHARACTER FORMAT "X(255)":U 
     VIEW-AS FILL-IN 
     SIZE 11 BY .87 NO-UNDO.

DEFINE BUTTON br-finaliza-3 
     LABEL "Finaliza Embarque" 
     SIZE 14 BY 1.

DEFINE BUTTON bt-cancela-antec 
     LABEL "Cancelar" 
     SIZE 14 BY 1.

DEFINE VARIABLE fi-cdd-embarq AS DECIMAL FORMAT ">>>>>>>>>>>>>>>>>>>9":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 14.13 BY .87 NO-UNDO.

DEFINE BUTTON bt-cancelar-3 
     LABEL "Cancelar" 
     SIZE 10 BY 1.2.

DEFINE BUTTON bt-excluir-foto-2 
     LABEL "Excluir Fotos" 
     SIZE 12 BY 1.

DEFINE BUTTON bt-fotos-2 
     LABEL "Importar Fotos" 
     SIZE 12 BY 1.

DEFINE BUTTON bt-ok-3 
     LABEL "OK" 
     SIZE 10 BY 1.2.

DEFINE BUTTON bt-invent 
     LABEL "Inventariar" 
     SIZE 12 BY 1.

DEFINE BUTTON bt-voltar-6 
     LABEL "Voltar" 
     SIZE 10 BY 1.

DEFINE VARIABLE fi-inv-dep AS CHARACTER FORMAT "X(10)":U 
     LABEL "Dep¢sito" 
     VIEW-AS FILL-IN 
     SIZE 10 BY .87 NO-UNDO.

DEFINE VARIABLE fi-inv-dt AS DATE FORMAT "99/99/9999":U 
     LABEL "Data" 
     VIEW-AS FILL-IN 
     SIZE 12 BY .87 NO-UNDO.

DEFINE VARIABLE fi-inv-estab AS CHARACTER FORMAT "X(04)":U INITIAL "1" 
     LABEL "Estabel" 
     VIEW-AS FILL-IN 
     SIZE 5 BY .87 NO-UNDO.

DEFINE VARIABLE fi-inv-ficha AS INTEGER FORMAT ">>>,>>9":U INITIAL 0 
     LABEL "Ficha" 
     VIEW-AS FILL-IN 
     SIZE 10 BY .87 NO-UNDO.

DEFINE VARIABLE fi-inv-item AS CHARACTER FORMAT "X(16)":U 
     LABEL "Item" 
     VIEW-AS FILL-IN 
     SIZE 16 BY .87 NO-UNDO.

DEFINE VARIABLE fi-inv-loc AS CHARACTER FORMAT "X(256)":U 
     LABEL "Loc Invent." 
     VIEW-AS FILL-IN 
     SIZE 15 BY .87 NO-UNDO.

DEFINE VARIABLE fi-inv-local AS CHARACTER FORMAT "X(20)":U 
     LABEL "Localizaá∆o" 
     VIEW-AS FILL-IN 
     SIZE 16 BY .87 NO-UNDO.

DEFINE VARIABLE fi-inv-lot AS CHARACTER FORMAT "X(15)":U 
     LABEL "Lote" 
     VIEW-AS FILL-IN 
     SIZE 15 BY .87 NO-UNDO.

DEFINE VARIABLE fi-inv-qde AS DECIMAL FORMAT ">>>>>>>>>9.9999":U INITIAL 0 
     LABEL "Quantidade" 
     VIEW-AS FILL-IN 
     SIZE 15 BY .87 NO-UNDO.

DEFINE VARIABLE fi-inv-usuar AS CHARACTER FORMAT "X(10)":U 
     LABEL "Usu†rio" 
     VIEW-AS FILL-IN 
     SIZE 10 BY .87 NO-UNDO.

DEFINE VARIABLE fi-inv-sel AS INTEGER 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "1ß", 1,
"2ß", 2,
"3ß", 3,
"Bloq", 4
     SIZE 32.25 BY .87 NO-UNDO.

DEFINE BUTTON bt-cancel 
     LABEL "Cancelar" 
     SIZE 15 BY 1.13.

DEFINE BUTTON bt-ok-4 
     LABEL "OK" 
     SIZE 15 BY 1.13.

DEFINE VARIABLE cod_senha AS CHARACTER FORMAT "X(20)":U 
     LABEL "Senha" 
     VIEW-AS FILL-IN 
     SIZE 21.25 BY 1 NO-UNDO.

DEFINE VARIABLE cod_usuario AS CHARACTER FORMAT "X(50)":U 
     LABEL "Usu†rio" 
     VIEW-AS FILL-IN 
     SIZE 21.25 BY 1 NO-UNDO.

DEFINE IMAGE IMAGE-6
     FILENAME "imagens/logo.png":U TRANSPARENT
     SIZE 34 BY 4.63.

DEFINE BUTTON bt-embarque 
     LABEL "Embarque" 
     SIZE 33.25 BY 1.5.

DEFINE BUTTON bt-inventario 
     LABEL "Invent†rio" 
     SIZE 33.25 BY 1.5.

DEFINE BUTTON bt-reporte-fabrica 
     LABEL "Reporte Ch∆o F†brica" 
     SIZE 33.25 BY 1.5.

DEFINE BUTTON bt-sair 
     LABEL "Sair" 
     SIZE 33.25 BY 1.5.

DEFINE BUTTON bt-separacao 
     LABEL "Separaá∆o" 
     SIZE 33.25 BY 1.5.

DEFINE BUTTON bt-cancela-transp 
     LABEL "Cancelar" 
     SIZE 12 BY 1.

DEFINE BUTTON bt-ok-transp 
     LABEL "OK" 
     SIZE 12 BY 1.

DEFINE VARIABLE fi-nome-transp AS CHARACTER FORMAT "X(255)":U 
     LABEL "Transportadora" 
     VIEW-AS FILL-IN 
     SIZE 22.75 BY .87 NO-UNDO.

DEFINE BUTTON bt-limpa-4 
     LABEL "Limpar" 
     SIZE 10 BY 1.

DEFINE BUTTON bt-voltar-7 
     LABEL "Voltar" 
     SIZE 10 BY 1.

DEFINE VARIABLE fi-cod-operador AS CHARACTER FORMAT "9999999-9":U INITIAL "000000" 
     VIEW-AS FILL-IN 
     SIZE 11.75 BY .87 NO-UNDO.

DEFINE VARIABLE fi-item-op AS CHARACTER FORMAT "X(255)":U 
     VIEW-AS FILL-IN 
     SIZE 34.63 BY .87 NO-UNDO.

DEFINE VARIABLE fi-nom-operador AS CHARACTER FORMAT "X(255)":U 
     VIEW-AS FILL-IN 
     SIZE 22.75 BY .87 NO-UNDO.

DEFINE VARIABLE fi-nr-ord-prod AS INTEGER FORMAT ">>>,>>>,>>9":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 11.75 BY .87 NO-UNDO.

DEFINE VARIABLE fi-qtde-reportada AS DECIMAL FORMAT ">>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Qtde Produzida" 
     VIEW-AS FILL-IN 
     SIZE 8 BY .87 NO-UNDO.

DEFINE VARIABLE fi-qtde-saldo AS DECIMAL FORMAT ">>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Saldo OP" 
     VIEW-AS FILL-IN 
     SIZE 8 BY .87 NO-UNDO.

DEFINE BUTTON bt-cancela-transp-2 
     LABEL "Cancelar" 
     SIZE 12 BY 1.

DEFINE BUTTON bt-ok-transp-2 
     LABEL "OK" 
     SIZE 12 BY 1.

DEFINE BUTTON bt-cancela-separ 
     LABEL "Cancela Separaá∆o" 
     SIZE 14.63 BY 1.

DEFINE BUTTON bt-finaliza 
     LABEL "Finaliza Separaá∆o" 
     SIZE 14 BY 1.

DEFINE BUTTON bt-limpa-2 
     LABEL "Limpar" 
     SIZE 10 BY 1.

DEFINE BUTTON bt-voltar-2 
     LABEL "Voltar" 
     SIZE 10 BY 1.

DEFINE BUTTON bt-volume 
     LABEL "Volume" 
     SIZE 10 BY 1.

DEFINE VARIABLE fi-nr-ord-prod-2 AS CHARACTER FORMAT "X(255)":U 
     VIEW-AS FILL-IN 
     SIZE 11 BY .87 NO-UNDO.

DEFINE VARIABLE fi-volume AS INTEGER FORMAT ">>>>>>>>9":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 11.75 BY .87 NO-UNDO.

DEFINE BUTTON bt-cancela-leit 
     LABEL "Cancelar" 
     SIZE 10 BY 1.

DEFINE BUTTON bt-digitar 
     LABEL "Digitar" 
     SIZE 10 BY 1.

DEFINE BUTTON bt-ok-leit 
     LABEL "OK" 
     SIZE 10 BY 1.

DEFINE BUTTON bt-separar 
     LABEL "Separar" 
     SIZE 10 BY 1.

DEFINE BUTTON bt-voltar-4 
     LABEL "Voltar" 
     SIZE 10 BY 1.

DEFINE BUTTON bt-cancelar 
     LABEL "Cancelar" 
     SIZE 10 BY 1.2.

DEFINE BUTTON bt-excluir-foto 
     LABEL "Excluir Fotos" 
     SIZE 12 BY 1.

DEFINE BUTTON bt-fotos 
     LABEL "Importar Fotos" 
     SIZE 12 BY 1.

DEFINE BUTTON bt-ok 
     LABEL "OK" 
     SIZE 10 BY 1.2.

DEFINE VARIABLE cb-especie AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEM-PAIRS "Amarrados","AM",
                     "Caixa Madeiras","CM",
                     "Caixa Papel∆o","CP",
                     "Caixas","CX",
                     "Engradados","EN",
                     "Granel","GR",
                     "Paletes","PA",
                     "Outros","OU"
     DROP-DOWN-LIST
     SIZE 17.75 BY 1 NO-UNDO.

DEFINE VARIABLE fi-altura AS DECIMAL FORMAT ">>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Altura" 
     VIEW-AS FILL-IN 
     SIZE 8.88 BY .87 NO-UNDO.

DEFINE VARIABLE fi-comprimento AS DECIMAL FORMAT ">>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Comprim." 
     VIEW-AS FILL-IN 
     SIZE 8.88 BY .87 NO-UNDO.

DEFINE VARIABLE fi-embalagem AS CHARACTER FORMAT "X(16)":U 
     LABEL "Embalagem" 
     VIEW-AS FILL-IN 
     SIZE 8 BY .87 NO-UNDO.

DEFINE VARIABLE fi-largura AS DECIMAL FORMAT ">>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Largura" 
     VIEW-AS FILL-IN 
     SIZE 8.88 BY .87 NO-UNDO.

DEFINE VARIABLE fi-nr-embalagem AS INTEGER FORMAT ">>>>>>>>9":U INITIAL 0 
     LABEL "Nr Volume" 
     VIEW-AS FILL-IN 
     SIZE 8 BY .87 NO-UNDO.

DEFINE VARIABLE fi-peso AS DECIMAL FORMAT ">>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Peso" 
     VIEW-AS FILL-IN 
     SIZE 8.88 BY .87 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY br-documento FOR 
      tt-documento SCROLLING.

DEFINE QUERY br-documento-emb FOR 
      tt-documento SCROLLING.

DEFINE QUERY br-emb-abertos FOR 
      tt-embarq-abertos SCROLLING.

DEFINE QUERY br-item FOR 
      tt-ped-item SCROLLING.

DEFINE QUERY br-reporte FOR 
      tt-reportes SCROLLING.

DEFINE QUERY br-transp FOR 
      tt-transporte SCROLLING.

DEFINE QUERY br-volume-emb FOR 
      tt-volume-emb SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE br-documento
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS br-documento C-Win _FREEFORM
  QUERY br-documento DISPLAY
      tt-documento.documento             COLUMN-LABEL "Documento(s)"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 30 BY 6.77
         FONT 4 ROW-HEIGHT-CHARS .54 FIT-LAST-COLUMN.

DEFINE BROWSE br-documento-emb
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS br-documento-emb C-Win _FREEFORM
  QUERY br-documento-emb DISPLAY
      tt-documento.documento             COLUMN-LABEL "Documento(s)"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 33 BY 13
         FONT 4 ROW-HEIGHT-CHARS .54 FIT-LAST-COLUMN.

DEFINE BROWSE br-emb-abertos
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS br-emb-abertos C-Win _FREEFORM
  QUERY br-emb-abertos DISPLAY
      tt-embarq-abertos.nr-seq-embarq  column-label 'Seq.Emb.'  WIDTH 8
      tt-embarq-abertos.motorista      column-label 'Motorista' WIDTH 12
      tt-embarq-abertos.placa          column-label 'Placa'     WIDTH 10
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 34.63 BY 12.77
         FONT 1
         TITLE "Embarques em Aberto" ROW-HEIGHT-CHARS 1 FIT-LAST-COLUMN.

DEFINE BROWSE br-item
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS br-item C-Win _FREEFORM
  QUERY br-item DISPLAY
      IF tt-ped-item.saldo >= tt-ped-item.quant-saldo THEN "*" ELSE ""       column-label 'S'              WIDTH 2
      tt-ped-item.it-codigo      column-label 'Item'           WIDTH 10
      tt-ped-item.desc-item      column-label 'Desc'           WIDTH 3.5
      tt-ped-item.quant-orig     column-label 'Qtde!Separar'   WIDTH 6
      tt-ped-item.qt-separada    column-label 'Qtde!Separada'  WIDTH 6 FORMAT "->>,>>>,>>>,>>9.99"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 34.63 BY 10.4
         FONT 1
         TITLE "Itens Separaá∆o" ROW-HEIGHT-CHARS .58 FIT-LAST-COLUMN.

DEFINE BROWSE br-reporte
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS br-reporte C-Win _FREEFORM
  QUERY br-reporte DISPLAY
      tt-reportes.nr-ord-prod    column-label 'OP'                     WIDTH 6
      tt-reportes.data           column-label 'Data' FORMAT "99/99/99" WIDTH 7
      tt-reportes.hora           column-label 'Hora'                   WIDTH 4
      tt-reportes.usuario        column-label 'Oper.'            FORMAT "999999-9"      WIDTH 5
      tt-reportes.qt-reporte     column-label 'Qt. Rep.'           WIDTH 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 34.63 BY 9.77
         FONT 1
         TITLE "Ultimos Reportes" ROW-HEIGHT-CHARS .58 FIT-LAST-COLUMN.

DEFINE BROWSE br-transp
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS br-transp C-Win _FREEFORM
  QUERY br-transp DISPLAY
      tt-transporte.nome        column-label 'Transportadora'  WIDTH 50
      tt-transporte.nome-abrev  column-label 'Nome Abrev'      WIDTH 12
      tt-transporte.cod-transp
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 34.63 BY 13.47
         FONT 1
         TITLE "Transportadoras" ROW-HEIGHT-CHARS .58 FIT-LAST-COLUMN.

DEFINE BROWSE br-volume-emb
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS br-volume-emb C-Win _FREEFORM
  QUERY br-volume-emb DISPLAY
      tt-volume-emb.nr-embalagem   column-label 'Volume'   WIDTH 8
      tt-volume-emb.nome-abrev     column-label 'Cliente'  WIDTH 12
      tt-volume-emb.nr-pedcli      column-label 'Pedido'   WIDTH 12
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 34.63 BY 10.63
         FONT 1
         TITLE "Volumes Embarque" ROW-HEIGHT-CHARS .58 FIT-LAST-COLUMN.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME f-foto-emb
     bt-fotos-2 AT ROW 1.3 COL 1.75 WIDGET-ID 64
     bt-excluir-foto-2 AT ROW 1.3 COL 13.88 WIDGET-ID 66
     br-documento-emb AT ROW 2.5 COL 2 WIDGET-ID 1200
     bt-ok-3 AT ROW 15.77 COL 2 WIDGET-ID 48
     bt-cancelar-3 AT ROW 15.77 COL 13 WIDGET-ID 50
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COLUMN 1.29 ROW 1.08
         SIZE 35.8 BY 17
         FONT 1
         TITLE "Fotos Embarque" WIDGET-ID 200.

DEFINE FRAME f-reporte-fabrica
     bt-voltar-7 AT ROW 1.13 COL 1.38 WIDGET-ID 134
     bt-limpa-4 AT ROW 1.13 COL 13.38 WIDGET-ID 132
     fi-cod-operador AT ROW 2.7 COL 1.38 NO-LABEL WIDGET-ID 138
     fi-nom-operador AT ROW 2.7 COL 13.25 NO-LABEL WIDGET-ID 136
     fi-nr-ord-prod AT ROW 4.27 COL 1.38 NO-LABEL WIDGET-ID 128
     fi-cod-barras AT ROW 4.27 COL 13.63 NO-LABEL WIDGET-ID 118 FORMAT "X(255)":U
          VIEW-AS FILL-IN 
          SIZE 22.38 BY .87
     fi-item-op AT ROW 5.27 COL 1.38 NO-LABEL WIDGET-ID 146
     br-reporte AT ROW 6.27 COL 1.38 WIDGET-ID 1100
     fi-qtde-reportada AT ROW 16.13 COL 1.12 WIDGET-ID 144
     fi-qtde-saldo AT ROW 16.13 COL 20.75 WIDGET-ID 142
     "Ord. Produá∆o" VIEW-AS TEXT
          SIZE 10.75 BY .53 AT ROW 3.7 COL 1.63 WIDGET-ID 124
          FONT 1
     "C¢digo Barras" VIEW-AS TEXT
          SIZE 10.75 BY .53 AT ROW 3.7 COL 13.63 WIDGET-ID 120
          FONT 1
     "Operador" VIEW-AS TEXT
          SIZE 10.75 BY .53 AT ROW 2.17 COL 1.63 WIDGET-ID 140
          FONT 1
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COLUMN 1.29 ROW 1.08
         SIZE 35.8 BY 17
         FONT 1
         TITLE "REPORTE CH«O FABRICA" WIDGET-ID 200.

DEFINE FRAME f-procura-transp
     fi-nome-transp AT ROW 1.27 COL 1.63 WIDGET-ID 118
     br-transp AT ROW 2.5 COL 1.38 WIDGET-ID 1000
     bt-cancela-transp AT ROW 16 COL 14 WIDGET-ID 120
     bt-ok-transp AT ROW 16.03 COL 1.38 WIDGET-ID 74
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COLUMN 1.29 ROW 1.08
         SIZE 35.8 BY 17
         FONT 1
         TITLE "PROCURAR TRANSPORTADORA" WIDGET-ID 200.

DEFINE FRAME f-login
     cod_usuario AT ROW 7.77 COL 10 COLON-ALIGNED WIDGET-ID 44
     cod_senha AT ROW 9 COL 6.75 WIDGET-ID 42 PASSWORD-FIELD 
     bt-ok-4 AT ROW 12.27 COL 3.13 WIDGET-ID 2
     bt-cancel AT ROW 12.27 COL 18.25 WIDGET-ID 4
     "v1.1 - 23/02/2023" VIEW-AS TEXT
          SIZE 18 BY .53 AT ROW 15.43 COL 9.38 WIDGET-ID 6
          FONT 0
     IMAGE-6 AT ROW 1.37 COL 1.88 WIDGET-ID 46
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COLUMN 1.29 ROW 1.08
         SIZE 35.8 BY 17
         FONT 1
         TITLE "LOGIN" WIDGET-ID 200.

DEFINE FRAME f-cad-embarque
     fi-pedido AT ROW 1.5 COL 7.63 COLON-ALIGNED WIDGET-ID 56
     fi-nome-abrev AT ROW 2.5 COL 7.63 COLON-ALIGNED WIDGET-ID 52
     Bt-zoom-cliente AT ROW 2.5 COL 20.75 WIDGET-ID 74
     fi-transporte AT ROW 3.5 COL 7.63 COLON-ALIGNED NO-LABEL WIDGET-ID 54
     fi-placa AT ROW 4.5 COL 7.63 COLON-ALIGNED WIDGET-ID 60
     fi-motorista AT ROW 5.5 COL 7.63 COLON-ALIGNED WIDGET-ID 58
     bt-ok-2 AT ROW 15.77 COL 2 WIDGET-ID 48
     bt-cancelar-2 AT ROW 15.77 COL 13 WIDGET-ID 50
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COLUMN 1.29 ROW 1.08
         SIZE 35.8 BY 17
         FONT 1
         TITLE "CADASTRA EMBARQUE" WIDGET-ID 200.

DEFINE FRAME f-inventario
     bt-voltar-6 AT ROW 1.13 COL 1.38 WIDGET-ID 132
     bt-invent AT ROW 1.13 COL 24.13 WIDGET-ID 130
     fi-inv-estab AT ROW 2.5 COL 9 COLON-ALIGNED WIDGET-ID 138
     fi-inv-loc AT ROW 3.5 COL 9 COLON-ALIGNED WIDGET-ID 152
     fi-inv-dt AT ROW 4.47 COL 9 COLON-ALIGNED WIDGET-ID 136
     fi-inv-sel AT ROW 5.57 COL 3.38 NO-LABEL WIDGET-ID 126
     fi-inv-local AT ROW 7 COL 9 COLON-ALIGNED WIDGET-ID 154
     fi-cod-barras AT ROW 8 COL 1.38 NO-LABEL WIDGET-ID 118 FORMAT "X(255)":U
          VIEW-AS FILL-IN 
          SIZE 34.75 BY .87
     fi-inv-dep AT ROW 9 COL 9 COLON-ALIGNED WIDGET-ID 134
     fi-inv-item AT ROW 10 COL 9 COLON-ALIGNED WIDGET-ID 142
     fi-inv-ficha AT ROW 11 COL 9 COLON-ALIGNED WIDGET-ID 140
     fi-inv-lot AT ROW 12 COL 9 COLON-ALIGNED WIDGET-ID 146
     fi-inv-qde AT ROW 13 COL 9 COLON-ALIGNED WIDGET-ID 148
     fi-inv-usuar AT ROW 14 COL 9 COLON-ALIGNED WIDGET-ID 124
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COLUMN 1.29 ROW 1.08
         SIZE 35.8 BY 17
         FONT 1
         TITLE "INVENTµRIO" WIDGET-ID 200.

DEFINE FRAME f-volume
     fi-nr-embalagem AT ROW 1.5 COL 8 COLON-ALIGNED WIDGET-ID 36
     fi-embalagem AT ROW 2.5 COL 8 COLON-ALIGNED WIDGET-ID 52
     cb-especie AT ROW 2.5 COL 16.25 COLON-ALIGNED NO-LABEL WIDGET-ID 68
     fi-largura AT ROW 3.5 COL 8 COLON-ALIGNED WIDGET-ID 60
     fi-comprimento AT ROW 4.5 COL 8 COLON-ALIGNED WIDGET-ID 58
     fi-altura AT ROW 5.5 COL 8 COLON-ALIGNED WIDGET-ID 56
     fi-peso AT ROW 6.5 COL 8 COLON-ALIGNED WIDGET-ID 46
     bt-fotos AT ROW 7.63 COL 2 WIDGET-ID 64
     bt-excluir-foto AT ROW 7.63 COL 14.13 WIDGET-ID 66
     br-documento AT ROW 8.77 COL 2 WIDGET-ID 700
     bt-ok AT ROW 15.77 COL 2 WIDGET-ID 48
     bt-cancelar AT ROW 15.77 COL 13 WIDGET-ID 50
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COLUMN 1.29 ROW 1.08
         SIZE 35.8 BY 17
         FONT 1
         TITLE "CADASTRO VOLUME" WIDGET-ID 200.

DEFINE FRAME f-embarque
     bt-voltar-3 AT ROW 1.13 COL 1.38 WIDGET-ID 124
     bt-fat-antec AT ROW 1.13 COL 12.63 WIDGET-ID 146
     bt-cad-emb AT ROW 1.13 COL 25.75 WIDGET-ID 130
     fi-nome-abrev AT ROW 2.7 COL 1.63 NO-LABEL WIDGET-ID 144 FORMAT "X(255)":U
          VIEW-AS FILL-IN 
          SIZE 12 BY .87
     fi-nr-pedcli AT ROW 2.7 COL 13.88 NO-LABEL WIDGET-ID 136
     fi-nr-seq-embarq AT ROW 2.7 COL 25.13 NO-LABEL WIDGET-ID 140
     fi-cod-barras AT ROW 4.3 COL 1.63 NO-LABEL WIDGET-ID 118 FORMAT "X(255)":U
          VIEW-AS FILL-IN 
          SIZE 34.75 BY .87
     br-volume-emb AT ROW 5.27 COL 1.38 WIDGET-ID 800
     br-finaliza-2 AT ROW 16 COL 1.38 WIDGET-ID 74
     bt-fotos-emb AT ROW 16 COL 15.75 WIDGET-ID 132
     bt-desembalar AT ROW 16 COL 26 WIDGET-ID 122
     "Cliente" VIEW-AS TEXT
          SIZE 10.75 BY .53 AT ROW 2.17 COL 1.63 WIDGET-ID 134
          FONT 1
     "C¢digo Barras Volume" VIEW-AS TEXT
          SIZE 16.38 BY .53 AT ROW 3.7 COL 1.63 WIDGET-ID 120
          FONT 1
     "Pedido" VIEW-AS TEXT
          SIZE 10.75 BY .53 AT ROW 2.17 COL 13.88 WIDGET-ID 138
          FONT 1
     "Seq.Embarque" VIEW-AS TEXT
          SIZE 10.88 BY .53 AT ROW 2.17 COL 25.13 WIDGET-ID 142
          FONT 1
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COLUMN 1.29 ROW 1.08
         SIZE 35.8 BY 17
         FONT 1
         TITLE "EMBARQUE - SEPARA VOLUME" WIDGET-ID 200.

DEFINE FRAME f-fatura-antecp
     fi-cdd-embarq AT ROW 1.97 COL 9 NO-LABEL WIDGET-ID 144
     br-finaliza-3 AT ROW 3.2 COL 1.63 WIDGET-ID 148
     bt-cancela-antec AT ROW 3.2 COL 15.75 WIDGET-ID 146
     "Embarque" VIEW-AS TEXT
          SIZE 10.75 BY .53 AT ROW 1.3 COL 9.13 WIDGET-ID 134
          FONT 1
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COLUMN 2.72 ROW 8.75
         SIZE 30 BY 4.25
         FONT 1
         TITLE "Faturamento Atencipado" WIDGET-ID 1400.

DEFINE FRAME f-selec-emb
     fi-nome-abrev AT ROW 1.7 COL 1.63 NO-LABEL WIDGET-ID 132 FORMAT "X(255)":U
          VIEW-AS FILL-IN 
          SIZE 12 BY .87
     fi-nr-pedcli AT ROW 1.7 COL 13.88 NO-LABEL WIDGET-ID 136 FORMAT "X(255)":U
          VIEW-AS FILL-IN 
          SIZE 11 BY .87
     br-emb-abertos AT ROW 2.77 COL 1.63 WIDGET-ID 1300
     bt-cancela-transp-2 AT ROW 16 COL 14 WIDGET-ID 120
     bt-ok-transp-2 AT ROW 16.03 COL 1.38 WIDGET-ID 74
     "Pedido" VIEW-AS TEXT
          SIZE 10.75 BY .53 AT ROW 1.17 COL 13.88 WIDGET-ID 138
          FONT 1
     "Cliente" VIEW-AS TEXT
          SIZE 10.75 BY .53 AT ROW 1.17 COL 1.63 WIDGET-ID 134
          FONT 1
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COLUMN 1.29 ROW 1.08
         SIZE 35.8 BY 17
         FONT 1
         TITLE "SELECIONA EMBARQUE" WIDGET-ID 200.

DEFINE FRAME f-separa-item
     bt-voltar-2 AT ROW 1.17 COL 1.38 WIDGET-ID 38
     bt-limpa-2 AT ROW 1.17 COL 13.38 WIDGET-ID 32
     bt-volume AT ROW 1.17 COL 25.75 WIDGET-ID 130
     fi-nome-abrev AT ROW 2.73 COL 1.63 NO-LABEL WIDGET-ID 132 FORMAT "X(255)":U
          VIEW-AS FILL-IN 
          SIZE 12 BY .87
     fi-nr-pedcli AT ROW 2.73 COL 13.88 NO-LABEL WIDGET-ID 136 FORMAT "X(255)":U
          VIEW-AS FILL-IN 
          SIZE 11 BY .87
     fi-nr-ord-prod-2 AT ROW 2.73 COL 25.13 NO-LABEL WIDGET-ID 140
     fi-cod-barras AT ROW 4.23 COL 1.38 NO-LABEL WIDGET-ID 118 FORMAT "X(255)":U
          VIEW-AS FILL-IN 
          SIZE 22.75 BY .87
     fi-volume AT ROW 4.23 COL 22.38 COLON-ALIGNED NO-LABEL WIDGET-ID 128
     br-item AT ROW 5.33 COL 1.38 WIDGET-ID 100
     bt-finaliza AT ROW 15.83 COL 1.38 WIDGET-ID 74
     bt-cancela-separ AT ROW 15.83 COL 21.63 WIDGET-ID 144
     "Pedido" VIEW-AS TEXT
          SIZE 10.75 BY .53 AT ROW 2.2 COL 13.88 WIDGET-ID 138
          FONT 1
     "Volume" VIEW-AS TEXT
          SIZE 10.75 BY .53 AT ROW 3.7 COL 24.63 WIDGET-ID 124
          FONT 1
     "Cliente" VIEW-AS TEXT
          SIZE 10.75 BY .53 AT ROW 2.2 COL 1.63 WIDGET-ID 134
          FONT 1
     "OP" VIEW-AS TEXT
          SIZE 5 BY .53 AT ROW 2.2 COL 25.13 WIDGET-ID 142
          FONT 1
     "C¢digo Barras" VIEW-AS TEXT
          SIZE 10.75 BY .53 AT ROW 3.7 COL 1.38 WIDGET-ID 120
          FONT 1
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COLUMN 1.29 ROW 1.08
         SIZE 35.8 BY 17
         FONT 1
         TITLE "SEPARAÄ«O ITEM" WIDGET-ID 400.

DEFINE FRAME f-menu
     bt-separacao AT ROW 2.5 COL 2.13 WIDGET-ID 32
     bt-embarque AT ROW 4.2 COL 2.13 WIDGET-ID 34
     bt-reporte-fabrica AT ROW 5.97 COL 2 WIDGET-ID 40
     bt-inventario AT ROW 7.77 COL 2 WIDGET-ID 42
     bt-sair AT ROW 9.5 COL 2 WIDGET-ID 38
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COLUMN 1.29 ROW 1.08
         SIZE 35.8 BY 17
         FONT 1
         TITLE "Menu" WIDGET-ID 200.

DEFINE FRAME f-busca-embarque
     bt-voltar-5 AT ROW 1.13 COL 1.38 WIDGET-ID 122
     bt-embarcar AT ROW 1.13 COL 26.13 WIDGET-ID 120
     fi-cod-barras AT ROW 2.97 COL 1.63 NO-LABEL WIDGET-ID 118
     bt-novo-emb AT ROW 4.17 COL 2 WIDGET-ID 138
     bt-digitar-2 AT ROW 4.27 COL 26 WIDGET-ID 134
     fi-pedido-leit AT ROW 5.5 COL 6 COLON-ALIGNED WIDGET-ID 136
     fi-volume-leit AT ROW 6.5 COL 6 COLON-ALIGNED WIDGET-ID 126
     fi-op-leit AT ROW 7.5 COL 6 COLON-ALIGNED WIDGET-ID 128
     bt-ok-leit-2 AT ROW 8.77 COL 2 WIDGET-ID 130
     bt-cancela-leit-2 AT ROW 8.77 COL 12.38 WIDGET-ID 132
     "C¢digo Barras Volume" VIEW-AS TEXT
          SIZE 16.38 BY .53 AT ROW 2.37 COL 1.63 WIDGET-ID 124
          FONT 1
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COLUMN 1.29 ROW 1.08
         SIZE 35.8 BY 17
         FONT 1
         TITLE "EMBARQUE" WIDGET-ID 200.

DEFINE FRAME f-separa-ped
     bt-voltar-4 AT ROW 1.13 COL 1.38 WIDGET-ID 38
     bt-separar AT ROW 1.13 COL 26.13 WIDGET-ID 32
     fi-cod-barras AT ROW 2.97 COL 1.63 NO-LABEL WIDGET-ID 118 FORMAT "X(255)":U
          VIEW-AS FILL-IN 
          SIZE 34.75 BY .87
     bt-digitar AT ROW 4.27 COL 2 WIDGET-ID 122
     fi-pedido-leit AT ROW 5.5 COL 6 COLON-ALIGNED WIDGET-ID 124
          LABEL "Pedido" FORMAT "X(256)":U
          VIEW-AS FILL-IN 
          SIZE 12 BY .87
     fi-volume-leit AT ROW 6.5 COL 6 COLON-ALIGNED WIDGET-ID 126
          LABEL "Volume" FORMAT ">>>>>>>>>9":U
          VIEW-AS FILL-IN 
          SIZE 12 BY .87
     fi-op-leit AT ROW 7.5 COL 6 COLON-ALIGNED WIDGET-ID 128
          LABEL "OP" FORMAT ">>>>>>>>>>>9":U
          VIEW-AS FILL-IN 
          SIZE 12 BY .87
     bt-ok-leit AT ROW 8.77 COL 2 WIDGET-ID 130
     bt-cancela-leit AT ROW 8.77 COL 12.38 WIDGET-ID 132
     "C¢digo Barras Volume" VIEW-AS TEXT
          SIZE 16.38 BY .53 AT ROW 2.37 COL 1.63 WIDGET-ID 120
          FONT 1
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COLUMN 1.29 ROW 1.08
         SIZE 35.8 BY 17
         FONT 1
         TITLE "SEPARAÄ«O PEDIDOS" WIDGET-ID 400.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Window
   Allow: Basic,Browse,DB-Fields,Window,Query
   Other Settings: COMPILE
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW C-Win ASSIGN
         HIDDEN             = YES
         TITLE              = "ESFT4004 - CASP"
         HEIGHT             = 17.27
         WIDTH              = 36.63
         MAX-HEIGHT         = 44.2
         MAX-WIDTH          = 274.25
         VIRTUAL-HEIGHT     = 44.2
         VIRTUAL-WIDTH      = 274.25
         CONTROL-BOX        = no
         MIN-BUTTON         = no
         MAX-BUTTON         = no
         RESIZE             = no
         SCROLL-BARS        = no
         STATUS-AREA        = no
         BGCOLOR            = ?
         FGCOLOR            = ?
         KEEP-FRAME-Z-ORDER = yes
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW C-Win
  VISIBLE,,RUN-PERSISTENT                                               */
/* REPARENT FRAME */
ASSIGN FRAME f-fatura-antecp:FRAME = FRAME f-embarque:HANDLE.

/* SETTINGS FOR FRAME f-busca-embarque
                                                                        */
/* SETTINGS FOR BUTTON bt-cancela-leit-2 IN FRAME f-busca-embarque
   NO-ENABLE                                                            */
ASSIGN 
       bt-cancela-leit-2:HIDDEN IN FRAME f-busca-embarque           = TRUE.

/* SETTINGS FOR BUTTON bt-digitar-2 IN FRAME f-busca-embarque
   NO-ENABLE                                                            */
ASSIGN 
       bt-digitar-2:HIDDEN IN FRAME f-busca-embarque           = TRUE.

/* SETTINGS FOR BUTTON bt-ok-leit-2 IN FRAME f-busca-embarque
   NO-ENABLE                                                            */
ASSIGN 
       bt-ok-leit-2:HIDDEN IN FRAME f-busca-embarque           = TRUE.

/* SETTINGS FOR FILL-IN fi-cod-barras IN FRAME f-busca-embarque
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN fi-op-leit IN FRAME f-busca-embarque
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       fi-op-leit:HIDDEN IN FRAME f-busca-embarque           = TRUE.

/* SETTINGS FOR FILL-IN fi-pedido-leit IN FRAME f-busca-embarque
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       fi-pedido-leit:HIDDEN IN FRAME f-busca-embarque           = TRUE.

/* SETTINGS FOR FILL-IN fi-volume-leit IN FRAME f-busca-embarque
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       fi-volume-leit:HIDDEN IN FRAME f-busca-embarque           = TRUE.

/* SETTINGS FOR FRAME f-cad-embarque
                                                                        */
/* SETTINGS FOR BUTTON Bt-zoom-cliente IN FRAME f-cad-embarque
   1                                                                    */
/* SETTINGS FOR FILL-IN fi-transporte IN FRAME f-cad-embarque
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME f-embarque
                                                                        */
/* BROWSE-TAB br-volume-emb fi-cod-barras f-embarque */
ASSIGN 
       br-volume-emb:COLUMN-RESIZABLE IN FRAME f-embarque       = TRUE.

/* SETTINGS FOR FILL-IN fi-cod-barras IN FRAME f-embarque
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN fi-nome-abrev IN FRAME f-embarque
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN fi-nr-pedcli IN FRAME f-embarque
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN fi-nr-seq-embarq IN FRAME f-embarque
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FRAME f-fatura-antecp
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME f-fatura-antecp:HIDDEN           = TRUE
       FRAME f-fatura-antecp:SENSITIVE        = FALSE.

/* SETTINGS FOR FILL-IN fi-cdd-embarq IN FRAME f-fatura-antecp
   ALIGN-L                                                              */
/* SETTINGS FOR FRAME f-foto-emb
                                                                        */
/* BROWSE-TAB br-documento-emb bt-excluir-foto-2 f-foto-emb */
/* SETTINGS FOR FRAME f-inventario
                                                                        */
/* SETTINGS FOR FILL-IN fi-cod-barras IN FRAME f-inventario
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN fi-inv-dt IN FRAME f-inventario
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET fi-inv-sel IN FRAME f-inventario
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME f-login
                                                                        */
/* SETTINGS FOR FILL-IN cod_senha IN FRAME f-login
   ALIGN-L                                                              */
/* SETTINGS FOR FRAME f-menu
   NOT-VISIBLE FRAME-NAME                                               */
ASSIGN 
       FRAME f-menu:HIDDEN           = TRUE
       FRAME f-menu:SENSITIVE        = FALSE.

/* SETTINGS FOR BUTTON bt-embarque IN FRAME f-menu
   NO-ENABLE                                                            */
ASSIGN 
       bt-embarque:HIDDEN IN FRAME f-menu           = TRUE.

/* SETTINGS FOR BUTTON bt-reporte-fabrica IN FRAME f-menu
   NO-ENABLE                                                            */
ASSIGN 
       bt-reporte-fabrica:HIDDEN IN FRAME f-menu           = TRUE.

/* SETTINGS FOR BUTTON bt-separacao IN FRAME f-menu
   NO-ENABLE                                                            */
ASSIGN 
       bt-separacao:HIDDEN IN FRAME f-menu           = TRUE.

/* SETTINGS FOR FRAME f-procura-transp
   NOT-VISIBLE                                                          */
/* BROWSE-TAB br-transp fi-nome-transp f-procura-transp */
ASSIGN 
       FRAME f-procura-transp:HIDDEN           = TRUE
       FRAME f-procura-transp:SENSITIVE        = FALSE.

ASSIGN 
       br-transp:COLUMN-RESIZABLE IN FRAME f-procura-transp       = TRUE.

/* SETTINGS FOR FILL-IN fi-nome-transp IN FRAME f-procura-transp
   ALIGN-L                                                              */
/* SETTINGS FOR FRAME f-reporte-fabrica
                                                                        */
/* BROWSE-TAB br-reporte fi-item-op f-reporte-fabrica */
ASSIGN 
       br-reporte:COLUMN-RESIZABLE IN FRAME f-reporte-fabrica       = TRUE.

/* SETTINGS FOR FILL-IN fi-cod-barras IN FRAME f-reporte-fabrica
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN fi-cod-operador IN FRAME f-reporte-fabrica
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN fi-item-op IN FRAME f-reporte-fabrica
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN fi-nom-operador IN FRAME f-reporte-fabrica
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN fi-nr-ord-prod IN FRAME f-reporte-fabrica
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN fi-qtde-reportada IN FRAME f-reporte-fabrica
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN fi-qtde-saldo IN FRAME f-reporte-fabrica
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FRAME f-selec-emb
                                                                        */
/* BROWSE-TAB br-emb-abertos fi-nr-pedcli f-selec-emb */
ASSIGN 
       br-emb-abertos:COLUMN-RESIZABLE IN FRAME f-selec-emb       = TRUE.

/* SETTINGS FOR FILL-IN fi-nome-abrev IN FRAME f-selec-emb
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN fi-nr-pedcli IN FRAME f-selec-emb
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FRAME f-separa-item
                                                                        */
/* BROWSE-TAB br-item fi-volume f-separa-item */
ASSIGN 
       br-item:COLUMN-RESIZABLE IN FRAME f-separa-item       = TRUE.

/* SETTINGS FOR BUTTON bt-cancela-separ IN FRAME f-separa-item
   NO-ENABLE                                                            */
ASSIGN 
       bt-cancela-separ:HIDDEN IN FRAME f-separa-item           = TRUE.

/* SETTINGS FOR FILL-IN fi-cod-barras IN FRAME f-separa-item
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN fi-nome-abrev IN FRAME f-separa-item
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN fi-nr-ord-prod-2 IN FRAME f-separa-item
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN fi-nr-pedcli IN FRAME f-separa-item
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN fi-volume IN FRAME f-separa-item
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME f-separa-ped
                                                                        */
/* SETTINGS FOR BUTTON bt-cancela-leit IN FRAME f-separa-ped
   NO-ENABLE                                                            */
ASSIGN 
       bt-cancela-leit:HIDDEN IN FRAME f-separa-ped           = TRUE.

/* SETTINGS FOR BUTTON bt-digitar IN FRAME f-separa-ped
   NO-ENABLE                                                            */
ASSIGN 
       bt-digitar:HIDDEN IN FRAME f-separa-ped           = TRUE.

/* SETTINGS FOR BUTTON bt-ok-leit IN FRAME f-separa-ped
   NO-ENABLE                                                            */
ASSIGN 
       bt-ok-leit:HIDDEN IN FRAME f-separa-ped           = TRUE.

/* SETTINGS FOR FILL-IN fi-cod-barras IN FRAME f-separa-ped
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN fi-op-leit IN FRAME f-separa-ped
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       fi-op-leit:HIDDEN IN FRAME f-separa-ped           = TRUE.

/* SETTINGS FOR FILL-IN fi-pedido-leit IN FRAME f-separa-ped
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       fi-pedido-leit:HIDDEN IN FRAME f-separa-ped           = TRUE.

/* SETTINGS FOR FILL-IN fi-volume-leit IN FRAME f-separa-ped
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       fi-volume-leit:HIDDEN IN FRAME f-separa-ped           = TRUE.

/* SETTINGS FOR FRAME f-volume
                                                                        */
/* BROWSE-TAB br-documento bt-excluir-foto f-volume */
/* SETTINGS FOR FILL-IN fi-nr-embalagem IN FRAME f-volume
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(C-Win)
THEN C-Win:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE br-documento
/* Query rebuild information for BROWSE br-documento
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH tt-documento
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE br-documento */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE br-documento-emb
/* Query rebuild information for BROWSE br-documento-emb
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH tt-documento
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE br-documento-emb */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE br-emb-abertos
/* Query rebuild information for BROWSE br-emb-abertos
     _START_FREEFORM
OPEN QUERY br-emb-abertos FOR EACH tt-embarq-abertos.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE br-emb-abertos */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE br-item
/* Query rebuild information for BROWSE br-item
     _START_FREEFORM
OPEN QUERY br-item FOR EACH tt-ped-item USE-INDEX ch-id-lteira-asc.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE br-item */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE br-reporte
/* Query rebuild information for BROWSE br-reporte
     _START_FREEFORM
OPEN QUERY br-reporte FOR EACH tt-reportes.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE br-reporte */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE br-transp
/* Query rebuild information for BROWSE br-transp
     _START_FREEFORM
OPEN QUERY br-transp FOR EACH tt-transporte.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE br-transp */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE br-volume-emb
/* Query rebuild information for BROWSE br-volume-emb
     _START_FREEFORM
OPEN QUERY br-volume-emb FOR EACH tt-volume-emb
                                  BY tt-volume-emb.id-leitura DESC
                                  BY tt-volume-emb.nr-embalagem.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE br-volume-emb */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME C-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL C-Win C-Win
ON END-ERROR OF C-Win /* ESFT4004 - CASP */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL C-Win C-Win
ON WINDOW-CLOSE OF C-Win /* ESFT4004 - CASP */
DO:
  QUIT.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-embarque
&Scoped-define SELF-NAME br-finaliza-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL br-finaliza-2 C-Win
ON CHOOSE OF br-finaliza-2 IN FRAME f-embarque /* Finaliza Embarque */
DO:

    RUN esp/ut-msgs.p (INPUT 2,                             
                       INPUT 0,                                  
                       INPUT "Confirma Finalizaá∆o do Embarque?"). 
    IF RETURN-VALUE <> "YES" THEN
        RETURN "NOK".

    RUN pi-valida-foto-emb.
    IF RETURN-VALUE = "NOK" THEN DO:

        RUN esp/ut-msgs.p (INPUT 1,                             
                           INPUT 0,                                  
                           INPUT "Obrigat¢rio Importar Foto(s) Embarque!" ).

        RETURN "NOK".

    END.

    RUN pi-gera-embarq.

    IF RETURN-VALUE = "OK" THEN
        APPLY "CHOOSE":U TO bt-voltar-3 IN FRAME f-embarque. 
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-fatura-antecp
&Scoped-define SELF-NAME br-finaliza-3
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL br-finaliza-3 C-Win
ON CHOOSE OF br-finaliza-3 IN FRAME f-fatura-antecp /* Finaliza Embarque */
DO:

FIND FIRST embarque WHERE embarque.cdd-embarq = INPUT FRAME f-fatura-antecp fi-cdd-embarq NO-ERROR.

IF NOT AVAIL embarque THEN DO:

    RUN utp/ut-msgs.p (INPUT "show":U, 
                       INPUT 17006, 
                       INPUT "Embarque!~~Embarque n∆o encontrado!").

    RETURN "NOK".

END.

FOR EACH pre-fatur WHERE pre-fatur.cdd-embarq = embarque.cdd-embarq NO-LOCK:

    IF NOT CAN-FIND (FIRST tt-volume-emb WHERE
                           tt-volume-emb.id-leitura <> 0                    AND
                           tt-volume-emb.nome-abrev  = pre-fatur.nome-abrev AND
                           tt-volume-emb.nr-pedcli   = pre-fatur.nr-pedcli) THEN DO:

        RUN utp/ut-msgs.p (INPUT "show":U, 
                           INPUT 17006, 
                           INPUT "Embarque!~~Pedido dos Volumes n∆o encontrado no embarque Informado!").
    
        RETURN "NOK".

    END.
END.

FIND FIRST tt-volume-emb WHERE
           tt-volume-emb.id-leitura <> 0 NO-LOCK NO-ERROR.
 
FIND FIRST es-embarque-fat WHERE
           es-embarque-fat.cdd-embarq = embarque.cdd-embarq NO-ERROR.
IF NOT AVAIL es-embarque-fat THEN DO:

    CREATE es-embarque-fat.
    ASSIGN es-embarque-fat.cdd-embarq = embarque.cdd-embarq.
           
END.

ASSIGN embarque.placa     = es-pre-embarque-fat.placa
       embarque.motorista = es-pre-embarque-fat.motorista.
    
BUFFER-COPY embarque except nr-embarque cdd-embarq TO es-embarque-fat.
ASSIGN es-embarque-fat.nome-abrev    = tt-volume-emb.nome-abrev
       es-embarque-fat.nr-pedcli     = tt-volume-emb.nr-pedcli
       es-embarque-fat.nr-seq-embarq = es-pre-embarque-fat.nr-seq-embarq
       es-embarque-fat.cod-anexo     = 0.

FIND CURRENT es-pre-embarque-fat EXCLUSIVE-LOCK.

ASSIGN es-pre-embarque-fat.situacao = 1.

FIND CURRENT es-pre-embarque-fat NO-LOCK.        

FOR EACH tt-volume-emb WHERE tt-volume-emb.id-leitura <> 0 NO-LOCK,
    FIRST es-ped-item-embal WHERE
          es-ped-item-embal.nome-abrev   = tt-volume-emb.nome-abrev   AND
          es-ped-item-embal.nr-pedcli    = tt-volume-emb.nr-pedcli    AND
          es-ped-item-embal.nr-embalagem = tt-volume-emb.nr-embalagem EXCLUSIVE-LOCK: 
       

    ASSIGN es-ped-item-embal.situacao      = 3
           es-ped-item-embal.cdd-embarq    = es-embarque-fat.cdd-embarq
           es-ped-item-embal.nr-seq-embarq = es-embarque-fat.nr-seq-embarq.

END.

RELEASE embarque.
RELEASE res-cli.
RELEASE res-emb.       

RUN utp/ut-msgs.p (INPUT "show":U, 
                   INPUT 15825, 
                   INPUT 'Embarque Antecipado !~~Embarque Antecipado gerado com sucesso Nß ' +  STRING(INPUT FRAME f-fatura-antecp fi-cdd-embarq)).

RELEASE es-pre-embarque-fat.
RELEASE es-ped-item-embal.
RELEASE es-embarque-fat.

APPLY "CHOOSE":U TO bt-voltar-3 IN FRAME f-embarque.  

  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME br-item
&Scoped-define FRAME-NAME f-separa-item
&Scoped-define SELF-NAME br-item
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL br-item C-Win
ON RETURN OF br-item IN FRAME f-separa-item /* Itens Separaá∆o */
DO:

    RUN esp/ut-msgs.p (INPUT 1,                             
                       INPUT 0,                                  
                       INPUT "Leitura Feita no Local errado, clique no campo do Codigo Barras e tente novamente!"). 

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL br-item C-Win
ON ROW-DISPLAY OF br-item IN FRAME f-separa-item /* Itens Separaá∆o */
DO:

    IF tt-ped-item.quant-saldo = 0 THEN
        ASSIGN 
               //tt-ped-item.saldo      :BGCOLOR  IN BROWSE br-item = 2 
               tt-ped-item.it-codigo  :BGCOLOR  IN BROWSE br-item = 2
               tt-ped-item.qt-separada:BGCOLOR  IN BROWSE br-item = 2
               tt-ped-item.quant-orig :BGCOLOR  IN BROWSE br-item = 2
               tt-ped-item.desc-item  :BGCOLOR  IN BROWSE br-item = 2
              
               //tt-ped-item.saldo      :FGCOLOR  IN BROWSE br-item = 15
               tt-ped-item.it-codigo  :FGCOLOR  IN BROWSE br-item = 15
               tt-ped-item.qt-separada:FGCOLOR  IN BROWSE br-item = 15
               tt-ped-item.quant-orig :FGCOLOR  IN BROWSE br-item = 15
               tt-ped-item.desc-item  :FGCOLOR  IN BROWSE br-item = 15.

    ELSE IF tt-ped-item.quant-saldo <> tt-ped-item.quant-orig THEN
        ASSIGN //tt-ped-item.saldo      :BGCOLOR  IN BROWSE br-item = 14
               tt-ped-item.it-codigo  :BGCOLOR  IN BROWSE br-item = 14
               tt-ped-item.qt-separada:BGCOLOR  IN BROWSE br-item = 14
               tt-ped-item.quant-orig :BGCOLOR  IN BROWSE br-item = 14
               tt-ped-item.desc-item  :BGCOLOR  IN BROWSE br-item = 14.



END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME br-reporte
&Scoped-define FRAME-NAME f-reporte-fabrica
&Scoped-define SELF-NAME br-reporte
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL br-reporte C-Win
ON RETURN OF br-reporte IN FRAME f-reporte-fabrica /* Ultimos Reportes */
DO:

    RUN esp/ut-msgs.p (INPUT 1,                             
                       INPUT 0,                                  
                       INPUT "Leitura Feita no Local errado, clique no campo do Codigo Barras e tente novamente!"). 

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL br-reporte C-Win
ON ROW-DISPLAY OF br-reporte IN FRAME f-reporte-fabrica /* Ultimos Reportes */
DO:

    IF tt-reportes.log-1 THEN
        ASSIGN tt-reportes.nr-ord-prod:BGCOLOR  IN BROWSE br-reporte = 14
               tt-reportes.data       :BGCOLOR  IN BROWSE br-reporte = 14
               tt-reportes.hora       :BGCOLOR  IN BROWSE br-reporte = 14
               tt-reportes.usuario    :BGCOLOR  IN BROWSE br-reporte = 14
               tt-reportes.qt-reporte :BGCOLOR  IN BROWSE br-reporte = 14.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME br-volume-emb
&Scoped-define FRAME-NAME f-embarque
&Scoped-define SELF-NAME br-volume-emb
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL br-volume-emb C-Win
ON ROW-DISPLAY OF br-volume-emb IN FRAME f-embarque /* Volumes Embarque */
DO:

    IF tt-volume-emb.id-leitura <> 0 THEN
        ASSIGN tt-volume-emb.nr-embalagem:BGCOLOR  IN BROWSE br-volume-emb = 2
               tt-volume-emb.nome-abrev  :BGCOLOR  IN BROWSE br-volume-emb = 2
               tt-volume-emb.nr-pedcli   :BGCOLOR  IN BROWSE br-volume-emb = 2
              
               tt-volume-emb.nr-embalagem:FGCOLOR  IN BROWSE br-volume-emb = 15
               tt-volume-emb.nome-abrev  :FGCOLOR  IN BROWSE br-volume-emb = 15
               tt-volume-emb.nr-pedcli   :FGCOLOR  IN BROWSE br-volume-emb = 15.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-cad-emb
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-cad-emb C-Win
ON CHOOSE OF bt-cad-emb IN FRAME f-embarque /* Embarque */
DO:

    ASSIGN c-navega = "Embaque".

    ASSIGN l-novo-embarque = NO.

    ASSIGN fi-pedido    :SCREEN-VALUE IN FRAME f-cad-embarque = es-pre-embarque-fat.nr-pedcli
           fi-nome-abrev:SCREEN-VALUE IN FRAME f-cad-embarque = es-pre-embarque-fat.nome-transp
           fi-placa     :SCREEN-VALUE IN FRAME f-cad-embarque = es-pre-embarque-fat.placa
           fi-motorista :SCREEN-VALUE IN FRAME f-cad-embarque = es-pre-embarque-fat.motorista.

    APPLY "LEAVE" TO fi-embalagem IN FRAME f-volume.

    FRAME f-cad-embarque:MOVE-TO-TOP(). 
    FRAME f-cad-embarque:VISIBLE   = YES. 
    FRAME f-cad-embarque:SENSITIVE = YES. 
    FRAME f-embarque:VISIBLE       = NO. 
    FRAME f-embarque:SENSITIVE     = NO. 
    APPLY 'entry' TO fi-nome-abrev IN FRAME f-cad-embarque.
    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-login
&Scoped-define SELF-NAME bt-cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-cancel C-Win
ON CHOOSE OF bt-cancel IN FRAME f-login /* Cancelar */
DO:
  QUIT.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-fatura-antecp
&Scoped-define SELF-NAME bt-cancela-antec
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-cancela-antec C-Win
ON CHOOSE OF bt-cancela-antec IN FRAME f-fatura-antecp /* Cancelar */
DO:

FRAME f-fatura-antecp:VISIBLE   = NO. 
FRAME f-fatura-antecp:SENSITIVE = NO. 
APPLY "entry":U TO fi-cod-barras IN FRAME f-embarque.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-separa-ped
&Scoped-define SELF-NAME bt-cancela-leit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-cancela-leit C-Win
ON CHOOSE OF bt-cancela-leit IN FRAME f-separa-ped /* Cancelar */
DO:
    ASSIGN fi-cod-barras  :SENSITIVE IN FRAME f-separa-ped = YES
           fi-volume-leit :SENSITIVE IN FRAME f-separa-ped = NO
           fi-volume-leit :VISIBLE   IN FRAME f-separa-ped = NO
           fi-pedido-leit :SENSITIVE IN FRAME f-separa-ped = NO
           fi-pedido-leit :VISIBLE   IN FRAME f-separa-ped = NO
           fi-op-leit     :SENSITIVE IN FRAME f-separa-ped = NO
           fi-op-leit     :VISIBLE   IN FRAME f-separa-ped = NO
           bt-ok-leit     :SENSITIVE IN FRAME f-separa-ped = NO
           bt-ok-leit     :VISIBLE   IN FRAME f-separa-ped = NO
           bt-cancela-leit:SENSITIVE IN FRAME f-separa-ped = NO
           bt-cancela-leit:VISIBLE   IN FRAME f-separa-ped = NO.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-busca-embarque
&Scoped-define SELF-NAME bt-cancela-leit-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-cancela-leit-2 C-Win
ON CHOOSE OF bt-cancela-leit-2 IN FRAME f-busca-embarque /* Cancelar */
DO:
    ASSIGN fi-cod-barras    :SENSITIVE IN FRAME f-busca-embarque = YES
           fi-volume-leit   :SENSITIVE IN FRAME f-busca-embarque = NO
           fi-volume-leit   :VISIBLE   IN FRAME f-busca-embarque = NO
           fi-pedido-leit   :SENSITIVE IN FRAME f-busca-embarque = NO
           fi-pedido-leit   :VISIBLE   IN FRAME f-busca-embarque = NO
           fi-op-leit       :SENSITIVE IN FRAME f-busca-embarque = NO
           fi-op-leit       :VISIBLE   IN FRAME f-busca-embarque = NO
           bt-ok-leit-2     :SENSITIVE IN FRAME f-busca-embarque = NO
           bt-ok-leit-2     :VISIBLE   IN FRAME f-busca-embarque = NO
           bt-cancela-leit-2:SENSITIVE IN FRAME f-busca-embarque = NO
           bt-cancela-leit-2:VISIBLE   IN FRAME f-busca-embarque = NO.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-separa-item
&Scoped-define SELF-NAME bt-cancela-separ
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-cancela-separ C-Win
ON CHOOSE OF bt-cancela-separ IN FRAME f-separa-item /* Cancela Separaá∆o */
DO:

    IF INPUT FRAME f-separa-item fi-nr-ord-prod-2 = "0" THEN DO:
    
        FOR FIRST es-ped-item-fat where 
                  es-ped-item-fat.nome-abrev = es-ped-item-fat.nome-abrev AND
                  es-ped-item-fat.nr-pedcli  = es-ped-item-fat.nr-pedcli  AND
                  es-ped-item-fat.it-codigo  = tt-ped-item.it-codigo:
    
            ASSIGN  es-ped-item-fat.separado     = NO
                    es-ped-item-fat.qt-separada  = 0
                    es-ped-item-fat.nr-embalagem = 0
                    es-ped-item-fat.id-leitura   = 0.
                    
            FOR EACH es-ped-item-separ OF es-ped-item-fat:
            
                DELETE es-ped-item-separ.
                
            END.
    
            FOR EACH es-reservas-fat OF es-ped-item-fat:
            
                DELETE es-reservas-fat.
                
            END.
            
        END.
    
        RUN esp/ut-msgs.p (INPUT 1,
                           INPUT 0,
                           INPUT "Necess†rio fazer Estorno Desalocaá∆o de forma manual."). 
    
        RUN pi-atualizar-ped.
        
    END.
    ELSE DO:
    
        FOR EACH es-reservas-fat where 
                 es-reservas-fat.nome-abrev  = es-ped-item-fat.nome-abrev                      AND
                 es-reservas-fat.nr-pedcli   = es-ped-item-fat.nr-pedcli                       AND
                 es-reservas-fat.nr-ord-prod = INT(INPUT FRAME f-separa-item fi-nr-ord-prod-2) AND
                 es-reservas-fat.it-codigo   = tt-ped-item.it-codigo:
    
            DELETE es-reservas-fat.
                
        END.
    
        RUN esp/ut-msgs.p (INPUT 1,
                           INPUT 0,
                           INPUT "Necess†rio fazer Estorno Requisiá∆o de forma manual."). 
    
        RUN pi-atualizar-ped.

    END.    

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-procura-transp
&Scoped-define SELF-NAME bt-cancela-transp
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-cancela-transp C-Win
ON CHOOSE OF bt-cancela-transp IN FRAME f-procura-transp /* Cancelar */
DO:

    FRAME f-cad-embarque:MOVE-TO-TOP().  
    FRAME f-cad-embarque:VISIBLE     = YES. 
    FRAME f-cad-embarque:SENSITIVE   = YES. 
    FRAME f-procura-transp:VISIBLE   = NO. 
    FRAME f-procura-transp:SENSITIVE = NO. 
    APPLY "entry":U TO fi-nome-abrev IN FRAME f-cad-embarque.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-selec-emb
&Scoped-define SELF-NAME bt-cancela-transp-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-cancela-transp-2 C-Win
ON CHOOSE OF bt-cancela-transp-2 IN FRAME f-selec-emb /* Cancelar */
DO:

    FRAME f-busca-embarque:MOVE-TO-TOP().  
    FRAME f-busca-embarque:VISIBLE     = YES. 
    FRAME f-busca-embarque:SENSITIVE   = YES. 
    FRAME f-selec-emb:VISIBLE   = NO. 
    FRAME f-selec-emb:SENSITIVE = NO. 
    APPLY "entry":U TO fi-cod-barras IN FRAME f-busca-embarque.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-volume
&Scoped-define SELF-NAME bt-cancelar
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-cancelar C-Win
ON CHOOSE OF bt-cancelar IN FRAME f-volume /* Cancelar */
DO:

    IF c-navega = "Separa" THEN DO:

        ASSIGN c-navega = "".

        RUN pi-limpa-volume.
        FRAME f-separa-item:MOVE-TO-TOP().  
        FRAME f-separa-item:VISIBLE   = YES. 
        FRAME f-separa-item:SENSITIVE = YES. 
        FRAME f-volume:VISIBLE       = NO. 
        FRAME f-volume:SENSITIVE     = NO. 
    
        APPLY "entry":U TO fi-cod-barras IN FRAME f-separa-item.

    END.
    ELSE DO:

        RUN pi-limpa-volume.
        FRAME f-separa-ped:MOVE-TO-TOP().  
        FRAME f-separa-ped:VISIBLE   = YES. 
        FRAME f-separa-ped:SENSITIVE = YES. 
        FRAME f-volume:VISIBLE       = NO. 
        FRAME f-volume:SENSITIVE     = NO. 
    
        APPLY "entry":U TO fi-cod-barras IN FRAME f-separa-ped.

    END.

    
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-cad-embarque
&Scoped-define SELF-NAME bt-cancelar-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-cancelar-2 C-Win
ON CHOOSE OF bt-cancelar-2 IN FRAME f-cad-embarque /* Cancelar */
DO:

    RUN pi-limpa-embarq.
    FRAME f-busca-embarque:MOVE-TO-TOP(). 
    FRAME f-busca-embarque:VISIBLE     = YES. 
    FRAME f-busca-embarque:SENSITIVE   = YES. 
    FRAME f-cad-embarque:VISIBLE   = NO. 
    FRAME f-cad-embarque:SENSITIVE = NO. 
    APPLY 'entry' TO fi-cod-barras IN FRAME f-busca-embarque.
    
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-foto-emb
&Scoped-define SELF-NAME bt-cancelar-3
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-cancelar-3 C-Win
ON CHOOSE OF bt-cancelar-3 IN FRAME f-foto-emb /* Cancelar */
DO:

    FRAME f-embarque:MOVE-TO-TOP().  
    FRAME f-embarque:VISIBLE   = YES. 
    FRAME f-embarque:SENSITIVE = YES. 
    FRAME f-foto-emb:VISIBLE   = NO. 
    FRAME f-foto-emb:SENSITIVE = NO. 
    APPLY "entry":U TO fi-cod-barras IN FRAME f-embarque.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-embarque
&Scoped-define SELF-NAME bt-desembalar
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-desembalar C-Win
ON CHOOSE OF bt-desembalar IN FRAME f-embarque /* Desembalar */
DO:

    DEF BUFFER b-es-pre-embarque-vol FOR es-pre-embarque-vol.
    DEF BUFFER b-es-pre-embarque-fat FOR es-pre-embarque-fat.
    
    RUN esp/ut-msgs.p (INPUT 2,                             
                       INPUT 0,                                  
                       INPUT "Confirma Desembarque do Volume " + STRING(tt-volume-emb.nr-embalagem) + " ?"). 
    IF RETURN-VALUE <> "YES" THEN
        RETURN "NOK".

    FOR FIRST es-pre-embarque-vol WHERE
              es-pre-embarque-vol.nome-abrev   = tt-volume-emb.nome-abrev   AND
              es-pre-embarque-vol.nr-pedcli    = tt-volume-emb.nr-pedcli    AND
              es-pre-embarque-vol.nr-embalagem = tt-volume-emb.nr-embalagem:

        FOR FIRST es-ped-item-embal WHERE
                  es-ped-item-embal.nome-abrev   = es-pre-embarque-vol.nome-abrev   AND
                  es-ped-item-embal.nr-pedcli    = es-pre-embarque-vol.nr-pedcli    AND
                  es-ped-item-embal.nr-embalagem = es-pre-embarque-vol.nr-embalagem:

            ASSIGN es-ped-item-embal.situacao   = 1
                   es-ped-item-embal.cdd-embarq = 0.

        END.

        DELETE es-pre-embarque-vol.

        IF NOT CAN-FIND (FIRST b-es-pre-embarque-vol WHERE
                               b-es-pre-embarque-vol.nome-abrev = tt-volume-emb.nome-abrev AND
                               b-es-pre-embarque-vol.nr-pedcli  = tt-volume-emb.nr-pedcli) THEN DO:

            run utp/ut-msgs.p (input "show":U,
                               input 27100,
                               input "Excluir PrÇ-Embarque~~N∆o existem mais volumes lidos para o PrÇ-Embarque, Deseja excluir o PrÇ-Embarque ?").
            IF RETURN-VALUE <> "YES" THEN
                RETURN "NOK".
    
            FIND LAST b-es-pre-embarque-fat WHERE
                      b-es-pre-embarque-fat.nome-abrev    = tt-volume-emb.nome-abrev          AND
                      b-es-pre-embarque-fat.nr-pedcli     = tt-volume-emb.nr-pedcli           AND
                      b-es-pre-embarque-fat.nr-seq-embarq = es-pre-embarque-fat.nr-seq-embarq NO-LOCK NO-ERROR.
            IF AVAIL b-es-pre-embarque-fat THEN
                DELETE b-es-pre-embarque-fat.

        END.
              
    END.

    RUN pi-atualiza-embarq.
    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-separa-ped
&Scoped-define SELF-NAME bt-digitar
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-digitar C-Win
ON CHOOSE OF bt-digitar IN FRAME f-separa-ped /* Digitar */
DO:

    ASSIGN fi-cod-barras  :SENSITIVE IN FRAME f-separa-ped = NO
           fi-volume-leit :SENSITIVE IN FRAME f-separa-ped = YES
           fi-volume-leit :VISIBLE   IN FRAME f-separa-ped = YES
           fi-pedido-leit :SENSITIVE IN FRAME f-separa-ped = YES
           fi-pedido-leit :VISIBLE   IN FRAME f-separa-ped = YES
           fi-op-leit     :SENSITIVE IN FRAME f-separa-ped = YES
           fi-op-leit     :VISIBLE   IN FRAME f-separa-ped = YES
           bt-ok-leit     :SENSITIVE IN FRAME f-separa-ped = YES
           bt-ok-leit     :VISIBLE   IN FRAME f-separa-ped = YES
           bt-cancela-leit:SENSITIVE IN FRAME f-separa-ped = YES
           bt-cancela-leit:VISIBLE   IN FRAME f-separa-ped = YES.

    APPLY "entry" TO fi-pedido-leit IN FRAME f-separa-ped.
    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-busca-embarque
&Scoped-define SELF-NAME bt-digitar-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-digitar-2 C-Win
ON CHOOSE OF bt-digitar-2 IN FRAME f-busca-embarque /* Digitar */
DO:

    ASSIGN fi-cod-barras    :SENSITIVE IN FRAME f-busca-embarque = NO
           fi-volume-leit   :SENSITIVE IN FRAME f-busca-embarque = YES
           fi-volume-leit   :VISIBLE   IN FRAME f-busca-embarque = YES
           fi-pedido-leit   :SENSITIVE IN FRAME f-busca-embarque = YES
           fi-pedido-leit   :VISIBLE   IN FRAME f-busca-embarque = YES
           fi-op-leit       :SENSITIVE IN FRAME f-busca-embarque = YES
           fi-op-leit       :VISIBLE   IN FRAME f-busca-embarque = YES
           bt-ok-leit-2     :SENSITIVE IN FRAME f-busca-embarque = YES
           bt-ok-leit-2     :VISIBLE   IN FRAME f-busca-embarque = YES
           bt-cancela-leit-2:SENSITIVE IN FRAME f-busca-embarque = YES
           bt-cancela-leit-2:VISIBLE   IN FRAME f-busca-embarque = YES.

    APPLY "entry" TO fi-pedido-leit IN FRAME f-busca-embarque.
    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-embarcar
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-embarcar C-Win
ON CHOOSE OF bt-embarcar IN FRAME f-busca-embarque /* Embarcar */
DO:

    ASSIGN c-cod-barra = INPUT FRAME f-busca-embarque fi-cod-barras.
    RUN pi-leitura-codigo-barra-vol.
    RUN pi-processa-leitura-vol.
    ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-busca-embarque = "".
    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-menu
&Scoped-define SELF-NAME bt-embarque
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-embarque C-Win
ON CHOOSE OF bt-embarque IN FRAME f-menu /* Embarque */
DO:

    ASSIGN i-id-leitura-emb = 0.
    EMPTY TEMP-TABLE tt-volume.
    {&OPEN-QUERY-br-volume}

    FRAME f-busca-embarque:MOVE-TO-TOP(). 
    FRAME f-busca-embarque:VISIBLE   = YES. 
    FRAME f-busca-embarque:SENSITIVE = YES. 

    APPLY "entry":U TO fi-cod-barras IN FRAME f-busca-embarque.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-volume
&Scoped-define SELF-NAME bt-excluir-foto
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-excluir-foto C-Win
ON CHOOSE OF bt-excluir-foto IN FRAME f-volume /* Excluir Fotos */
DO:

    DEF VAR c-arquivo-orig      AS CHAR NO-UNDO.
    DEF VAR c-arquivo-dest      AS CHAR NO-UNDO.
    DEF VAR arquivo             AS CHAR NO-UNDO.
    DEF VAR c-temp-dir-orig     AS CHAR NO-UNDO.

    ASSIGN p-nome-abrev    = es-ped-item-fat.nome-abrev
           p-nr-pedcli     = es-ped-item-fat.nr-pedcli
           p-nr-embalagem  = INPUT FRAME f-volume fi-nr-embalagem.

    {esp/esft4002.i}

    INPUT FROM OS-DIR(p-dir-geracao) NO-ATTR-LIST.
    
    REPEAT :

        IMPORT arquivo.

        IF arquivo BEGINS '.' THEN
            NEXT.

        ASSIGN c-temp-dir-orig  = p-dir-geracao + "\" + arquivo.

        OS-DELETE VALUE (TRIM(c-temp-dir-orig)).
                
    END.

    RUN pi-buscar-documento.

    //RUN pi-upload-documento.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-foto-emb
&Scoped-define SELF-NAME bt-excluir-foto-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-excluir-foto-2 C-Win
ON CHOOSE OF bt-excluir-foto-2 IN FRAME f-foto-emb /* Excluir Fotos */
DO:

    DEF VAR c-arquivo-orig      AS CHAR NO-UNDO.
    DEF VAR c-arquivo-dest      AS CHAR NO-UNDO.
    DEF VAR arquivo             AS CHAR NO-UNDO.
    DEF VAR c-temp-dir-orig     AS CHAR NO-UNDO.

    ASSIGN p-nome-abrev    = es-ped-item-fat.nome-abrev
           p-nr-pedcli     = es-ped-item-fat.nr-pedcli
           p-nr-seq-embarq = STRING(es-pre-embarque-fat.nr-seq-embarq).

    {esp/esft4002-emb.i}

    INPUT FROM OS-DIR(p-dir-geracao) NO-ATTR-LIST.
    
    REPEAT :

        IMPORT arquivo.

        IF arquivo BEGINS '.' THEN
            NEXT.

        ASSIGN c-temp-dir-orig  = p-dir-geracao + "\" + arquivo.

        OS-DELETE VALUE (TRIM(c-temp-dir-orig)).
                
    END.

    RUN pi-buscar-documento.

    //RUN pi-upload-documento.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-embarque
&Scoped-define SELF-NAME bt-fat-antec
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-fat-antec C-Win
ON CHOOSE OF bt-fat-antec IN FRAME f-embarque /* Fatura Antec. */
DO:

  

    RUN pi-valida-foto-emb.
    IF RETURN-VALUE = "NOK" THEN DO:

        RUN esp/ut-msgs.p (INPUT 1,                             
                           INPUT 0,                                  
                           INPUT "Obrigat¢rio Importar Foto(s) Embarque!" ).

        RETURN "NOK".

    END.  

    FRAME f-fatura-antecp:MOVE-TO-TOP().  
    FRAME f-fatura-antecp:VISIBLE   = YES. 
    FRAME f-fatura-antecp:SENSITIVE = YES. 
    APPLY "entry":U TO fi-cdd-embarq IN FRAME f-fatura-antecp.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-separa-item
&Scoped-define SELF-NAME bt-finaliza
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-finaliza C-Win
ON CHOOSE OF bt-finaliza IN FRAME f-separa-item /* Finaliza Separaá∆o */
DO:
    DEF VAR l-existe-foto AS LOG  NO-UNDO.
    DEF VAR arquivo       AS CHAR NO-UNDO.
    DEF VAR i-situacao    AS INT  NO-UNDO.
    DEF VAR l-n-finalizar AS LOG  NO-UNDO.

    FIND FIRST es-ped-item-embal WHERE
               es-ped-item-embal.nome-abrev   = es-ped-item-fat.nome-abrev          AND
               es-ped-item-embal.nr-pedcli    = es-ped-item-fat.nr-pedcli           AND
               es-ped-item-embal.nr-embalagem = INPUT FRAME f-separa-item fi-volume NO-ERROR.

    IF NOT AVAIL es-ped-item-embal THEN DO:

        MESSAGE "N∆o encontrado Embalagem"
            VIEW-AS ALERT-BOX INFO BUTTONS OK.

        RETURN "NOK".

    END.

    IF  l-lido     = YES AND
        l-imp-foto = NO  THEN DO:

        RUN esp/ut-msgs.p (INPUT 1,                             
                           INPUT 0,                                  
                           INPUT "Obrigat¢rio importar foto(s) para o Volume."). 
        RETURN "NOK".

    END.

    IF i-nr-ord-prod = 0 THEN DO:

        IF NOT CAN-FIND (FIRST es-ped-item-separ WHERE 
                               es-ped-item-separ.nome-abrev   = tt-ped-item.nome-abrev               AND
                               es-ped-item-separ.nr-pedcli    = tt-ped-item.nr-pedcli                AND
                               es-ped-item-separ.nr-sequencia = tt-ped-item.nr-sequencia             AND
                               es-ped-item-separ.it-codigo    = tt-ped-item.it-codigo                AND
                               es-ped-item-separ.nr-embalagem = es-ped-item-separ.nr-embalagem      /*INPUT FRAME f-separa-item fi-volume*/) THEN DO:
                               
            
            RUN esp/ut-msgs.p (INPUT 1,                             
                               INPUT 0,                                  
                               INPUT "N∆o foi realizado nenhuma leitura para Embalagem, n∆o ser† Finalizada!"). 

            ASSIGN l-n-finalizar = YES.
    
        END.

    END.
    ELSE DO:

        IF NOT CAN-FIND (FIRST es-reservas-fat WHERE 
                               es-reservas-fat.nome-abrev   = tt-ped-item.nome-abrev               AND
                               es-reservas-fat.nr-pedcli    = tt-ped-item.nr-pedcli                AND
                               es-reservas-fat.nr-sequencia = tt-ped-item.nr-sequencia             AND
                               es-reservas-fat.nr-ord-prod  = tt-ped-item.nr-ord-prod              AND
                               es-reservas-fat.nr-embalagem = INPUT FRAME f-separa-item fi-volume) THEN DO:

            RUN esp/ut-msgs.p (INPUT 1,                             
                               INPUT 0,                                  
                               INPUT "N∆o foi realizado nenhuma leitura para Embalagem, n∆o ser† Finalizada!"). 

            ASSIGN l-n-finalizar = YES.
    
        END.

    END.

    IF NOT l-n-finalizar THEN DO:
    
        FOR FIRST es-ped-item-embal WHERE
                  es-ped-item-embal.nome-abrev   = es-ped-item-fat.nome-abrev          AND
                  es-ped-item-embal.nr-pedcli    = es-ped-item-fat.nr-pedcli           AND
                  es-ped-item-embal.nr-embalagem = INPUT FRAME f-separa-item fi-volume EXCLUSIVE-LOCK:
                  
            ASSIGN es-ped-item-embal.situacao = 1.

            RUN pi-calcular-pesos.
      
        END.

    END.
    
    ASSIGN l-lido         = NO
           l-imp-foto     = NO
           d-tot-peso-liq = 0
           d-tot-peso-bru = 0.

    RELEASE es-ped-item-embal.
    RELEASE es-ped-item-separ.

    APPLY "choose" TO bt-voltar-2 IN FRAME f-separa-item.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-volume
&Scoped-define SELF-NAME bt-fotos
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-fotos C-Win
ON CHOOSE OF bt-fotos IN FRAME f-volume /* Importar Fotos */
DO:

    DEF VAR c-arquivo-orig      AS CHAR NO-UNDO.
    DEF VAR c-arquivo-dest      AS CHAR NO-UNDO.
    DEF VAR arquivo             AS CHAR NO-UNDO.
    DEF VAR c-temp-dir-orig     AS CHAR NO-UNDO.

    RUN utp/ut-acomp.p PERSISTENT SET h-acomp.
    RUN pi-inicializar IN h-acomp (INPUT "Importando Fotos...").
    
    ASSIGN p-nome-abrev    = es-ped-item-fat.nome-abrev
           p-nr-pedcli     = es-ped-item-fat.nr-pedcli
           p-nr-embalagem  = INPUT FRAME f-volume fi-nr-embalagem.

    {esp/esft4002.i}

    ASSIGN c-arquivo-orig = "\\tsclient\Files".
    ASSIGN FILE-INFO:FILE-NAME  = c-arquivo-orig.
    IF FILE-INFO:FULL-PATHNAME = ? THEN
        ASSIGN c-arquivo-orig = "\\tsclient\Paralle".

    INPUT FROM OS-DIR(c-arquivo-orig) NO-ATTR-LIST.
    
    REPEAT :

        IMPORT arquivo.

        IF arquivo BEGINS '.' THEN
            NEXT.

        ASSIGN c-temp-dir-orig  = c-arquivo-orig + "\" + arquivo.

        OS-COPY VALUE(TRIM(c-temp-dir-orig)) VALUE(p-dir-geracao).

        OS-DELETE VALUE (TRIM(c-temp-dir-orig)).
                
    END.

    RUN pi-buscar-documento.

    ASSIGN l-imp-foto = YES.

    RUN pi-finalizar IN h-acomp.

    //RUN pi-upload-documento.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-foto-emb
&Scoped-define SELF-NAME bt-fotos-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-fotos-2 C-Win
ON CHOOSE OF bt-fotos-2 IN FRAME f-foto-emb /* Importar Fotos */
DO:

    DEF VAR c-arquivo-orig      AS CHAR NO-UNDO.
    DEF VAR c-arquivo-dest      AS CHAR NO-UNDO.
    DEF VAR arquivo             AS CHAR NO-UNDO.
    DEF VAR c-temp-dir-orig     AS CHAR NO-UNDO.

    RUN utp/ut-acomp.p PERSISTENT SET h-acomp.
    RUN pi-inicializar IN h-acomp (INPUT "Importando Fotos...").
    
    ASSIGN p-nome-abrev    = es-ped-item-fat.nome-abrev
           p-nr-pedcli     = es-ped-item-fat.nr-pedcli
           p-nr-seq-embarq = STRING(es-pre-embarque-fat.nr-seq-embarq).

    {esp/esft4002-emb.i}

    ASSIGN c-arquivo-orig = "\\tsclient\Files".
    ASSIGN FILE-INFO:FILE-NAME  = c-arquivo-orig.
    IF FILE-INFO:FULL-PATHNAME = ? THEN
        ASSIGN c-arquivo-orig = "\\tsclient\Paralle".

    INPUT FROM OS-DIR(c-arquivo-orig) NO-ATTR-LIST.
    
    REPEAT :

        IMPORT arquivo.

        IF arquivo BEGINS '.' THEN
            NEXT.

        ASSIGN c-temp-dir-orig  = c-arquivo-orig + "\" + arquivo.

        OS-COPY VALUE(TRIM(c-temp-dir-orig)) VALUE(p-dir-geracao).

        OS-DELETE VALUE (TRIM(c-temp-dir-orig)).
                
    END.

    RUN pi-buscar-documento-emb.

    ASSIGN l-imp-foto = YES.

    RUN pi-finalizar IN h-acomp.

    //RUN pi-upload-documento.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-embarque
&Scoped-define SELF-NAME bt-fotos-emb
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-fotos-emb C-Win
ON CHOOSE OF bt-fotos-emb IN FRAME f-embarque /* Fotos */
DO:

    ASSIGN p-nome-abrev    = es-ped-item-fat.nome-abrev
           p-nr-pedcli     = es-ped-item-fat.nr-pedcli
           p-nr-seq-embarq = STRING(es-pre-embarque-fat.nr-seq-embarq).

    {esp/esft4002-emb.i}

    RUN pi-buscar-documento-emb.

    FRAME f-foto-emb:MOVE-TO-TOP().  
    FRAME f-foto-emb:VISIBLE   = YES. 
    FRAME f-foto-emb:SENSITIVE = YES. 
    FRAME f-embarque:VISIBLE   = NO. 
    FRAME f-embarque:SENSITIVE = NO.
    APPLY "entry":U TO bt-fotos-2 IN FRAME f-foto-emb.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-inventario
&Scoped-define SELF-NAME bt-invent
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-invent C-Win
ON CHOOSE OF bt-invent IN FRAME f-inventario /* Inventariar */
DO:
    RUN pi-traz-inv.
    ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-inventario = "".
    APPLY "entry":U TO fi-cod-barras IN FRAME f-inventario.
    RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-menu
&Scoped-define SELF-NAME bt-inventario
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-inventario C-Win
ON CHOOSE OF bt-inventario IN FRAME f-menu /* Invent†rio */
DO:

    RUN pi-carrega-local-inv.
    FRAME f-inventario:MOVE-TO-TOP(). 
    APPLY "entry":U TO fi-cod-barras IN FRAME f-inventario.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-separa-item
&Scoped-define SELF-NAME bt-limpa-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-limpa-2 C-Win
ON CHOOSE OF bt-limpa-2 IN FRAME f-separa-item /* Limpar */
DO:
   ASSIGN 
    fi-cod-barras = "".

   DISP
    fi-cod-barras 
    WITH FRAME f-separa-item.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-reporte-fabrica
&Scoped-define SELF-NAME bt-limpa-4
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-limpa-4 C-Win
ON CHOOSE OF bt-limpa-4 IN FRAME f-reporte-fabrica /* Limpar */
DO:
   ASSIGN 
    fi-nr-ord-prod = 0
    fi-cod-barras  = "".

   DISP
    fi-nr-ord-prod
    fi-cod-barras 
    WITH FRAME f-reporte-fabrica.

   EMPTY TEMP-TABLE tt-reportes.
   {&OPEN-QUERY-br-reporte}
   
   APPLY "entry":U TO fi-nr-ord-prod IN FRAME f-reporte-fabrica.
   RETURN "NOK".   

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-busca-embarque
&Scoped-define SELF-NAME bt-novo-emb
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-novo-emb C-Win
ON CHOOSE OF bt-novo-emb IN FRAME f-busca-embarque /* Novo Embarque */
DO:

    ASSIGN l-novo-embarque = YES.

    FRAME f-cad-embarque:MOVE-TO-TOP(). 
    FRAME f-cad-embarque:VISIBLE     = YES. 
    FRAME f-cad-embarque:SENSITIVE   = YES. 
    FRAME f-busca-embarque:VISIBLE   = NO. 
    FRAME f-busca-embarque:SENSITIVE = NO. 
    APPLY 'entry' TO fi-pedido IN FRAME f-cad-embarque.
    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-volume
&Scoped-define SELF-NAME bt-ok
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-ok C-Win
ON CHOOSE OF bt-ok IN FRAME f-volume /* OK */
DO:

    FIND FIRST es-ped-item-embal WHERE
               es-ped-item-embal.nome-abrev   = es-ped-item-fat.nome-abrev AND
               es-ped-item-embal.nr-pedcli    = es-ped-item-fat.nr-pedcli  AND
               es-ped-item-embal.nr-embalagem = i-volume                   NO-ERROR.
    IF NOT AVAIL es-ped-item-embal THEN DO:

        CREATE es-ped-item-embal.
        ASSIGN es-ped-item-embal.nome-abrev   = es-ped-item-fat.nome-abrev
               es-ped-item-embal.nr-pedcli    = es-ped-item-fat.nr-pedcli
               es-ped-item-embal.nr-ord-prod  = i-nr-ord-prod
               es-ped-item-embal.nr-embalagem = i-volume.

    END.

    IF INPUT FRAME f-volume cb-especie = "" THEN DO:

        RUN esp/ut-msgs.p (INPUT 1,                             
                           INPUT 0,                                  
                           INPUT "Obrigat¢rio informar EspÇcie Embalagem!"). 
        APPLY 'entry' TO cb-especie IN FRAME f-volume.
        RETURN NO-APPLY.

    END.

    IF INPUT FRAME f-volume fi-largura = 0 THEN DO:

        RUN esp/ut-msgs.p (INPUT 1,                             
                           INPUT 0,                                  
                           INPUT "Obrigat¢rio informar Largura Embalagem!"). 
        APPLY 'entry' TO fi-largura IN FRAME f-volume.
        RETURN NO-APPLY.

    END.

    IF INPUT FRAME f-volume fi-comprimento = 0 THEN DO:

        RUN esp/ut-msgs.p (INPUT 1,                             
                           INPUT 0,                                  
                           INPUT "Obrigat¢rio informar Comprimento Embalagem!"). 
        APPLY 'entry' TO fi-comprimento IN FRAME f-volume.
        RETURN NO-APPLY.

    END.

    IF INPUT FRAME f-volume fi-altura = 0 THEN DO:

        RUN esp/ut-msgs.p (INPUT 1,                             
                           INPUT 0,                                  
                           INPUT "Obrigat¢rio informar Altura Embalagem!"). 
        APPLY 'entry' TO fi-altura IN FRAME f-volume.
        RETURN NO-APPLY.

    END.

    IF INPUT FRAME f-volume fi-peso     = 0     AND 
       INPUT FRAME f-volume cb-especie <> "AM"  AND
       INPUT FRAME f-volume cb-especie <> "GR"  THEN DO:

        RUN esp/ut-msgs.p (INPUT 1,                             
                           INPUT 0,                                  
                           INPUT "Obrigat¢rio informar Peso Embalagem!"). 
        APPLY 'entry' TO fi-peso IN FRAME f-volume.
        RETURN NO-APPLY.

    END.

    ASSIGN es-ped-item-embal.peso-emb    = INPUT FRAME f-volume fi-peso
           es-ped-item-embal.sigla-emb   = INPUT FRAME f-volume fi-embalagem
           es-ped-item-embal.espec-emb   = INPUT FRAME f-volume cb-especie
           es-ped-item-embal.altura      = INPUT FRAME f-volume fi-altura
           es-ped-item-embal.largura     = INPUT FRAME f-volume fi-largura
           es-ped-item-embal.comprimento = INPUT FRAME f-volume fi-comprimento
           es-ped-item-embal.cadastrado  = YES.

    RUN pi-limpa-volume.
    RUN pi-atualizar-ped.

    ASSIGN fi-volume:SCREEN-VALUE IN FRAME f-separa-item = STRING(i-volume).

    FRAME f-separa-item:MOVE-TO-TOP().  
    FRAME f-separa-item:VISIBLE   = YES. 
    FRAME f-separa-item:SENSITIVE = YES. 
    FRAME f-volume:VISIBLE        = NO. 
    FRAME f-volume:SENSITIVE      = NO. 
    APPLY "entry":U TO fi-cod-barras IN FRAME f-separa-item.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-cad-embarque
&Scoped-define SELF-NAME bt-ok-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-ok-2 C-Win
ON CHOOSE OF bt-ok-2 IN FRAME f-cad-embarque /* OK */
DO:
    DEF VAR i-nr-seq-embarq AS INT NO-UNDO.
    
    DEF BUFFER b-es-pre-embarque-fat FOR es-pre-embarque-fat.

    IF INPUT FRAME f-cad-embarque fi-pedido = ""  THEN DO:
    
        RUN esp/ut-msgs.p (INPUT 1,                             
                           INPUT 0,                                  
                           INPUT "Obrigat¢rio Informar Pedido"). 
        APPLY 'entry' TO fi-pedido IN FRAME f-cad-embarque.
        RETURN NO-APPLY.

    END.

    IF NOT CAN-FIND (FIRST transporte WHERE
                           transporte.nome-abrev = INPUT FRAME f-cad-embarque fi-nome-abrev) THEN DO:

        RUN esp/ut-msgs.p (INPUT 1,                             
                           INPUT 0,                                  
                           INPUT "Transportadora Informada Inv†lida"). 
        APPLY 'entry' TO fi-nome-abrev IN FRAME f-cad-embarque.
        RETURN NO-APPLY.

    END.

    IF NOT CAN-FIND (FIRST es-ped-item-embal WHERE
                           es-ped-item-embal.nr-pedcli = INPUT FRAME f-cad-embarque fi-pedido) THEN DO:

        RUN esp/ut-msgs.p (INPUT 1,                             
                           INPUT 0,                                  
                           INPUT "N∆o encontrado Volume para o Pedido Informado"). 
        APPLY 'entry' TO fi-pedido IN FRAME f-cad-embarque.
        RETURN NO-APPLY.

    END.

    FIND FIRST es-ped-item-fat USE-INDEX ch-nr-pedcli WHERE
               es-ped-item-fat.nr-pedcli = INPUT FRAME f-cad-embarque fi-pedido NO-LOCK NO-ERROR.

    IF AVAIL es-ped-item-fat THEN DO:

        IF l-novo-embarque THEN DO:

            FOR LAST b-es-pre-embarque-fat USE-INDEX ch-seq-embarq WHERE 
                     b-es-pre-embarque-fat.nome-abrev = es-ped-item-fat.nome-abrev AND
                     b-es-pre-embarque-fat.nr-pedcli  = es-ped-item-fat.nr-pedcli  NO-LOCK:
            END.                     
            IF AVAIL b-es-pre-embarque-fat THEN
                i-nr-seq-embarq = b-es-pre-embarque-fat.nr-seq-embarq + 1.
            ELSE
                i-nr-seq-embarq = 1.

            CREATE es-pre-embarque-fat.
            ASSIGN es-pre-embarque-fat.nome-abrev    = es-ped-item-fat.nome-abrev
                   es-pre-embarque-fat.nr-pedcli     = es-ped-item-fat.nr-pedcli
                   es-pre-embarque-fat.nr-seq-embarq = i-nr-seq-embarq
                   es-pre-embarque-fat.situacao      = 0.

        END.

        /*
        ELSE DO:


            FIND FIRST es-pre-embarque-fat WHERE 
                       es-pre-embarque-fat.nome-abrev = es-ped-item-fat.nome-abrev AND
                       es-pre-embarque-fat.nr-pedcli  = es-ped-item-fat.nr-pedcli  AND
                       es-pre-embarque-fat.situacao   = 0                          NO-ERROR.

        END.
        */

        FIND CURRENT es-pre-embarque-fat EXCLUSIVE-LOCK.
        
        ASSIGN es-pre-embarque-fat.nome-transp = fi-nome-abrev:SCREEN-VALUE IN FRAME f-cad-embarque
               es-pre-embarque-fat.placa       = fi-placa     :SCREEN-VALUE IN FRAME f-cad-embarque
               es-pre-embarque-fat.motorista   = fi-motorista :SCREEN-VALUE IN FRAME f-cad-embarque.

        FIND CURRENT es-pre-embarque-fat NO-LOCK.
    
        ASSIGN c-cod-transp = INPUT FRAME f-cad-embarque fi-nome-abrev
               c-placa      = INPUT FRAME f-cad-embarque fi-placa
               c-motorista  = INPUT FRAME f-cad-embarque fi-motorista
               c-pedido     = INPUT FRAME f-cad-embarque fi-pedido.
               
        ASSIGN fi-nome-abrev   :SCREEN-VALUE IN FRAME f-embarque = es-pre-embarque-fat.nome-abrev
               fi-nr-pedcli    :SCREEN-VALUE IN FRAME f-embarque = es-pre-embarque-fat.nr-pedcli
               fi-nr-seq-embarq:SCREEN-VALUE IN FRAME f-embarque = STRING(es-pre-embarque-fat.nr-seq-embarq).
       

        RUN pi-atualiza-embarq.

    END.

    RUN pi-limpa-embarq.
    FRAME f-embarque:MOVE-TO-TOP().  
    FRAME f-embarque:VISIBLE       = YES. 
    FRAME f-embarque:SENSITIVE     = YES. 
    FRAME f-cad-embarque:VISIBLE   = NO. 
    FRAME f-cad-embarque:SENSITIVE = NO. 
    APPLY "entry":U TO fi-cod-barras IN FRAME f-embarque.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-foto-emb
&Scoped-define SELF-NAME bt-ok-3
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-ok-3 C-Win
ON CHOOSE OF bt-ok-3 IN FRAME f-foto-emb /* OK */
DO:

    FRAME f-embarque:MOVE-TO-TOP().  
    FRAME f-embarque:VISIBLE   = YES. 
    FRAME f-embarque:SENSITIVE = YES. 
    FRAME f-foto-emb:VISIBLE   = NO. 
    FRAME f-foto-emb:SENSITIVE = NO. 
    APPLY "entry":U TO fi-cod-barras IN FRAME f-embarque.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-login
&Scoped-define SELF-NAME bt-ok-4
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-ok-4 C-Win
ON CHOOSE OF bt-ok-4 IN FRAME f-login /* OK */
DO:


  APPLY 'return' TO cod_senha IN FRAME f-login.
  
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-separa-ped
&Scoped-define SELF-NAME bt-ok-leit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-ok-leit C-Win
ON CHOOSE OF bt-ok-leit IN FRAME f-separa-ped /* OK */
DO:

    ASSIGN i-volume        = INPUT FRAME f-separa-ped fi-volume-leit
           c-nr-pedcli     = INPUT FRAME f-separa-ped fi-pedido-leit
           i-nr-ord-prod   = INPUT FRAME f-separa-ped fi-op-leit.

    IF i-volume = 0 THEN DO:

        RUN esp/ut-msgs.p (INPUT 1,                             
                           INPUT 0,                                  
                           INPUT "Obrigat¢rio informar Volume!"). 
        APPLY 'entry' TO fi-volume-leit IN FRAME f-separa-ped.
        RETURN NO-APPLY.

    END.

    ASSIGN l-lido     = NO
           l-imp-foto = NO.

    RUN pi-processa-leitura-separa.

    ASSIGN fi-volume-leit:SCREEN-VALUE IN FRAME f-separa-ped = "0"
           fi-pedido-leit:SCREEN-VALUE IN FRAME f-separa-ped = ""
           fi-op-leit    :SCREEN-VALUE IN FRAME f-separa-ped = "0".

    APPLY "choose" TO bt-cancela-leit IN FRAME f-separa-ped.
    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-busca-embarque
&Scoped-define SELF-NAME bt-ok-leit-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-ok-leit-2 C-Win
ON CHOOSE OF bt-ok-leit-2 IN FRAME f-busca-embarque /* OK */
DO:

    ASSIGN i-volume        = INPUT FRAME f-busca-embarque fi-volume-leit
           c-nr-pedcli     = INPUT FRAME f-busca-embarque fi-pedido-leit
           i-nr-ord-prod   = INPUT FRAME f-busca-embarque fi-op-leit.

    IF i-volume = 0 THEN DO:

        RUN esp/ut-msgs.p (INPUT 1,                             
                           INPUT 0,                                  
                           INPUT "Obrigat¢rio informar Volume!"). 
        APPLY 'entry' TO fi-volume-leit IN FRAME f-busca-embarque.
        RETURN NO-APPLY.

    END.

    ASSIGN l-lido     = NO
           l-imp-foto = NO.

    RUN pi-processa-leitura-vol.

    ASSIGN fi-volume-leit:SCREEN-VALUE IN FRAME f-busca-embarque = "0"
           fi-pedido-leit:SCREEN-VALUE IN FRAME f-busca-embarque = ""
           fi-op-leit    :SCREEN-VALUE IN FRAME f-busca-embarque = "0".

    APPLY "choose" TO bt-cancela-leit-2 IN FRAME f-busca-embarque.
    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-procura-transp
&Scoped-define SELF-NAME bt-ok-transp
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-ok-transp C-Win
ON CHOOSE OF bt-ok-transp IN FRAME f-procura-transp /* OK */
DO:

    IF AVAIL tt-transporte THEN DO:
    
        ASSIGN fi-nome-abrev:SCREEN-VALUE IN FRAME f-cad-embarque = tt-transporte.nome-abrev.
        APPLY "leave" TO fi-nome-abrev IN FRAME f-cad-embarque.
    
        FRAME f-cad-embarque:MOVE-TO-TOP().  
        FRAME f-cad-embarque:VISIBLE     = YES. 
        FRAME f-cad-embarque:SENSITIVE   = YES. 
        FRAME f-procura-transp:VISIBLE   = NO. 
        FRAME f-procura-transp:SENSITIVE = NO. 
        APPLY "entry":U TO fi-placa IN FRAME f-cad-embarque.

    END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-selec-emb
&Scoped-define SELF-NAME bt-ok-transp-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-ok-transp-2 C-Win
ON CHOOSE OF bt-ok-transp-2 IN FRAME f-selec-emb /* OK */
DO:

    IF AVAIL tt-embarq-abertos THEN DO:

        FOR FIRST es-pre-embarque-fat WHERE
                  es-pre-embarque-fat.nome-abrev    = tt-embarq-abertos.nome-abrev    AND 
                  es-pre-embarque-fat.nr-pedcli     = tt-embarq-abertos.nr-pedcli     AND 
                  es-pre-embarque-fat.nr-seq-embarq = tt-embarq-abertos.nr-seq-embarq NO-LOCK:

            RUN pi-atualiza-embarq.
        
            FRAME f-embarque :MOVE-TO-TOP().  
            FRAME f-embarque :VISIBLE         = YES. 
            FRAME f-embarque :SENSITIVE       = YES. 
            FRAME f-selec-emb:VISIBLE   = NO. 
            FRAME f-selec-emb:SENSITIVE = NO. 
            ASSIGN fi-nome-abrev   :SCREEN-VALUE IN FRAME f-embarque = es-pre-embarque-fat.nome-abrev
                   fi-nr-pedcli    :SCREEN-VALUE IN FRAME f-embarque = es-pre-embarque-fat.nr-pedcli
                   fi-nr-seq-embarq:SCREEN-VALUE IN FRAME f-embarque = STRING(es-pre-embarque-fat.nr-seq-embarq).
            APPLY "entry":U TO fi-cod-barras IN FRAME f-embarque.

        END.

    END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-menu
&Scoped-define SELF-NAME bt-reporte-fabrica
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-reporte-fabrica C-Win
ON CHOOSE OF bt-reporte-fabrica IN FRAME f-menu /* Reporte Ch∆o F†brica */
DO:

    EMPTY TEMP-TABLE tt-reportes.
    {&OPEN-QUERY-br-reporte}

    FRAME f-reporte-fabrica:MOVE-TO-TOP(). 
    APPLY "entry":U TO fi-cod-operador IN FRAME f-reporte-fabrica.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-sair
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-sair C-Win
ON CHOOSE OF bt-sair IN FRAME f-menu /* Sair */
DO:

    QUIT.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bt-separacao
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-separacao C-Win
ON CHOOSE OF bt-separacao IN FRAME f-menu /* Separaá∆o */
DO:

    FRAME f-separa-ped:MOVE-TO-TOP(). 
    APPLY "entry":U TO fi-cod-barras IN FRAME f-separa-ped.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-separa-ped
&Scoped-define SELF-NAME bt-separar
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-separar C-Win
ON CHOOSE OF bt-separar IN FRAME f-separa-ped /* Separar */
DO:

    ASSIGN l-lido     = NO
           l-imp-foto = NO.

    ASSIGN c-cod-barra = INPUT FRAME f-separa-ped fi-cod-barras.
    RUN pi-leitura-codigo-barra.
    RUN pi-processa-leitura-separa.
    ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-separa-ped = "".
    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-separa-item
&Scoped-define SELF-NAME bt-voltar-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-voltar-2 C-Win
ON CHOOSE OF bt-voltar-2 IN FRAME f-separa-item /* Voltar */
DO:

    IF l-lido     = YES AND 
       l-imp-foto = NO THEN DO:
    
        APPLY "CHOOSE":U TO bt-finaliza IN FRAME f-separa-item.

        IF RETURN-VALUE = "NOK" THEN
            RETURN "NOK".

    END.

    APPLY "CHOOSE":U TO bt-limpa-2 IN FRAME f-separa-item. 
    FRAME f-separa-ped:MOVE-TO-TOP().  
    FRAME f-separa-ped:VISIBLE    = YES. 
    FRAME f-separa-ped:SENSITIVE  = YES. 
    FRAME f-separa-item:VISIBLE   = NO. 
    FRAME f-separa-item:SENSITIVE = NO.
    APPLY "entry":U TO fi-cod-barras IN FRAME f-separa-ped.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-embarque
&Scoped-define SELF-NAME bt-voltar-3
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-voltar-3 C-Win
ON CHOOSE OF bt-voltar-3 IN FRAME f-embarque /* Voltar */
DO:

    RUN pi-limpa-embaq.

    FRAME f-busca-embarque:MOVE-TO-TOP().  
    FRAME f-busca-embarque:VISIBLE   = YES. 
    FRAME f-busca-embarque:SENSITIVE = YES. 
    FRAME f-embarque    :VISIBLE   = NO. 
    FRAME f-embarque    :SENSITIVE = NO.
    APPLY "entry":U TO fi-cod-barras IN FRAME f-busca-embarque.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-separa-ped
&Scoped-define SELF-NAME bt-voltar-4
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-voltar-4 C-Win
ON CHOOSE OF bt-voltar-4 IN FRAME f-separa-ped /* Voltar */
DO:
    FRAME f-menu:MOVE-TO-TOP().
    APPLY "entry":U TO bt-separacao IN FRAME f-menu. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-busca-embarque
&Scoped-define SELF-NAME bt-voltar-5
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-voltar-5 C-Win
ON CHOOSE OF bt-voltar-5 IN FRAME f-busca-embarque /* Voltar */
DO:
    FRAME f-menu:MOVE-TO-TOP().
    APPLY "entry":U TO bt-separacao IN FRAME f-menu. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-inventario
&Scoped-define SELF-NAME bt-voltar-6
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-voltar-6 C-Win
ON CHOOSE OF bt-voltar-6 IN FRAME f-inventario /* Voltar */
DO:
    FRAME f-menu:MOVE-TO-TOP().
    APPLY "entry":U TO bt-inventario IN FRAME f-menu. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-reporte-fabrica
&Scoped-define SELF-NAME bt-voltar-7
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-voltar-7 C-Win
ON CHOOSE OF bt-voltar-7 IN FRAME f-reporte-fabrica /* Voltar */
DO:

    APPLY "choose":U TO bt-limpa-4 IN FRAME f-reporte-fabrica. 
    FRAME f-menu:MOVE-TO-TOP().
    APPLY "entry":U TO bt-separacao IN FRAME f-menu. 

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-separa-item
&Scoped-define SELF-NAME bt-volume
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-volume C-Win
ON CHOOSE OF bt-volume IN FRAME f-separa-item /* Volume */
DO:

    ASSIGN c-navega = "Separa".

    FIND FIRST es-ped-item-embal WHERE
               es-ped-item-embal.nome-abrev   = es-ped-item-fat.nome-abrev          AND
               es-ped-item-embal.nr-pedcli    = es-ped-item-fat.nr-pedcli           AND
               es-ped-item-embal.nr-embalagem = INPUT FRAME f-separa-item fi-volume NO-LOCK NO-ERROR.
    IF AVAIL es-ped-item-embal THEN DO:

        ASSIGN fi-embalagem  :SCREEN-VALUE IN FRAME f-volume = es-ped-item-embal.sigla-emb
               cb-especie    :SCREEN-VALUE IN FRAME f-volume = es-ped-item-embal.espec-emb
               fi-altura     :SCREEN-VALUE IN FRAME f-volume = STRING(es-ped-item-embal.altura)
               fi-largura    :SCREEN-VALUE IN FRAME f-volume = STRING(es-ped-item-embal.largura)
               fi-comprimento:SCREEN-VALUE IN FRAME f-volume = STRING(es-ped-item-embal.comprimento)
               fi-peso       :SCREEN-VALUE IN FRAME f-volume = STRING(es-ped-item-embal.peso-emb).

        APPLY "LEAVE" TO fi-embalagem IN FRAME f-volume.

        ASSIGN p-nome-abrev    = es-ped-item-embal.nome-abrev   
               p-nr-pedcli     = es-ped-item-embal.nr-pedcli    
               p-nr-embalagem  = STRING(es-ped-item-embal.nr-embalagem).

        {esp/esft4002.i}

        RUN pi-buscar-documento.

    END.

    FRAME f-volume:MOVE-TO-TOP(). 
    FRAME f-volume:VISIBLE       = YES. 
    FRAME f-volume:SENSITIVE     = YES. 
    FRAME f-separa-item:VISIBLE   = NO. 
    FRAME f-separa-item:SENSITIVE = NO. 
    APPLY 'entry' TO fi-embalagem IN FRAME f-volume.
    ASSIGN fi-nr-embalagem:SCREEN-VALUE IN FRAME f-volume = STRING(i-volume).

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-cad-embarque
&Scoped-define SELF-NAME Bt-zoom-cliente
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bt-zoom-cliente C-Win
ON CHOOSE OF Bt-zoom-cliente IN FRAME f-cad-embarque /* Zoom Cliente */
DO:

    FRAME f-procura-transp:MOVE-TO-TOP().  
    FRAME f-procura-transp:VISIBLE       = YES. 
    FRAME f-procura-transp:SENSITIVE     = YES. 
    FRAME f-cad-embarque:VISIBLE   = NO. 
    FRAME f-cad-embarque:SENSITIVE = NO. 
    APPLY "entry":U TO fi-nome-transp IN FRAME f-procura-transp.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-login
&Scoped-define SELF-NAME cod_senha
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cod_senha C-Win
ON ANY-KEY OF cod_senha IN FRAME f-login /* Senha */
DO.


END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cod_senha C-Win
ON ENTRY OF cod_senha IN FRAME f-login /* Senha */
DO:
    /*
    ASSIGN c-login = ""
           cod-senha:SCREEN-VALUE IN FRAME f-login = c-login.  
           */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cod_senha C-Win
ON RETURN OF cod_senha IN FRAME f-login /* Senha */
DO:

    DEFINE VARIABLE aux-cont  AS INTEGER     NO-UNDO.
    DEFINE VARIABLE max-con  AS INTEGER     NO-UNDO.


    FOR EACH tt-erros-login :
        DELETE tt-erros-login .
    END.
    
    FOR EACH usuar_mestre NO-LOCK  WHERE usuar_mestre.cod_usuario = INPUT FRAME f-login  cod_usuario :
        ASSIGN
            max-con = 1
            aux-cont = 0.
        
        FOR EACH configur WHERE configur.idi_dtsul_usuar_mestre =  usuar_mestre.idi_dtsul AND
                                configur.nom_configur            = "maximum.number.sessions.progress" NO-LOCK :
            max-con = Int(trim(configur.des_val_configur)) NO-ERROR.
        END.
        IF max-con = ? OR max-con = 0 THEN max-con = 1.
        
        FOR EACH emsfnd._connect WHERE _connect._connect-name = usuar_mestre.cod_usuario NO-LOCK :
            aux-cont = aux-cont + 1.        
        END. 
    END.


    IF aux-cont >= max-con AND INPUT FRAME f-login  cod_usuario <> "super" THEN DO:
         RUN  esp/ut-msgs.p (INPUT 1, 
                             INPUT 0,
                             INPUT "Erro Login - " + "Ultrapassou o m†ximo de conex‰es permitidas (" + STRING(max-con) + ") para o usuario: " + INPUT FRAME f-login  cod_usuario).
                             
        RETURN NO-APPLY.                             
    END.

    

    IF ( INPUT FRAME f-login  cod_usuario <> ""  ) AND 
       ( INPUT FRAME f-login  cod_senha   <> ""  ) THEN DO:

        RUN btb/btapi910za.p(INPUT INPUT FRAME f-login  cod_usuario ,
                             INPUT INPUT FRAME f-login  cod_senha ,
                             OUTPUT TABLE tt-erros-login).

        IF CAN-FIND(FIRST tt-erros-login) THEN DO:

            FOR EACH tt-erros-login:

                RUN  esp/ut-msgs.p (INPUT 1, 
                                    INPUT 0,
                                    INPUT "Erro Login - " + tt-erros-login.desc-erro).
                LEAVE.

            END.

            APPLY "entry" TO SELF.

        END.
        ELSE DO:

            IF RETURN-VALUE = 'nok' THEN DO:
               RUN  esp/ut-msgs.p (INPUT 1, 
                                   INPUT 0, 
                                   INPUT "Erro Login - Usu†rio sem permiss∆o." + CHR(10) +
                                         '(' + v_cod_usuar_corren + ')' ).
               RETURN NO-APPLY.
            END. // nok
            
            RUN pi-cria-botoes. // l-dc-logado
            FRAME f-menu:MOVE-TO-TOP().  
            FRAME f-menu:VISIBLE    = YES. 
            FRAME f-menu:SENSITIVE  = YES. 
            FRAME f-login:VISIBLE   = NO. 
            FRAME f-login:SENSITIVE = NO.
            APPLY "entry":U TO bt-sair IN FRAME f-menu.
        END.

    END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-separa-ped
&Scoped-define SELF-NAME fi-cod-barras
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fi-cod-barras C-Win
ON RETURN OF fi-cod-barras IN FRAME f-separa-ped
DO:

    APPLY "choose":U TO bt-separar IN FRAME f-separa-ped. 
    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-separa-item
&Scoped-define SELF-NAME fi-cod-barras
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fi-cod-barras C-Win
ON RETURN OF fi-cod-barras IN FRAME f-separa-item
DO:

    DEF VAR i-id-leitura  AS INT NO-UNDO.
    DEF VAR d-total-saldo AS DEC NO-UNDO.
    
    FOR FIRST es-ped-item-embal WHERE
              es-ped-item-embal.nome-abrev    = es-ped-item-fat.nome-abrev          AND
              es-ped-item-embal.nr-pedcli     = es-ped-item-fat.nr-pedcli           AND
              es-ped-item-embal.nr-embalagem  = INPUT FRAME f-separa-item fi-volume AND
              es-ped-item-embal.situacao     <> 0                                   EXCLUSIVE-LOCK:

        ASSIGN es-ped-item-embal.situacao = 0 
               l-imp-foto                 = NO.
               
    END.

    ASSIGN c-cod-barra = INPUT FRAME f-separa-item fi-cod-barras.
    RUN pi-leitura-codigo-barra-it.
    
    FIND FIRST tt-ped-item WHERE 
               tt-ped-item.it-codigo = c-it-codigo NO-LOCK NO-ERROR.
               
    IF NOT AVAIL tt-ped-item THEN DO:
    
        RUN esp/ut-msgs.p (INPUT 1,                             
                           INPUT 0,                                  
                           INPUT "N∆o encontrado Item para o Pedido do Volume Lido."). 
        ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-separa-item = "".
        APPLY 'entry' TO fi-cod-barras IN FRAME f-separa-item.
        RETURN NO-APPLY.
    
    END.

    IF CAN-FIND (FIRST ITEM WHERE 
                       ITEM.it-codigo = c-it-codigo AND
                      (ITEM.peso-liq  = 0           OR
                       ITEM.peso-bru  = 0))         THEN DO:
    
        RUN esp/ut-msgs.p (INPUT 1,                             
                           INPUT 0,                                  
                           INPUT "Item sem Peso cadastrado, Solicitar Cadastro!"). 
        ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-separa-item = "".
        APPLY 'entry' TO fi-cod-barras IN FRAME f-separa-item.
        RETURN NO-APPLY.
    
    END.

    IF i-nr-ord-prod = 0 THEN DO:

        DO TRANS:

            IF CAN-FIND (FIRST es-ped-item-separ WHERE
                               es-ped-item-separ.nome-abrev   = tt-ped-item.nome-abrev   AND
                               es-ped-item-separ.nr-pedcli    = tt-ped-item.nr-pedcli    AND
                               es-ped-item-separ.it-codigo    = c-it-codigo              AND
                               es-ped-item-separ.id-etiqueta  = i-id-etiqueta)           THEN DO:  

                RUN esp/ut-msgs.p (INPUT 1,                             
                                   INPUT 0,                                  
                                   INPUT "Etiqueta j† Lida!"). 
                ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-separa-item = "".
                APPLY 'entry' TO fi-cod-barras IN FRAME f-separa-item.
                RETURN NO-APPLY.

            END.
            
            IF d-quantidade > tt-ped-item.quant-saldo THEN DO:
    
                RUN esp/ut-msgs.p (INPUT 1,                             
                                   INPUT 0,                                  
                                   INPUT "Quantidade Lida maior que necess†rio para o Pedido."). 
                ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-separa-item = "".
                APPLY 'entry' TO fi-cod-barras IN FRAME f-separa-item.
                RETURN NO-APPLY.
        
            END.
            
            RUN pi-aloca.
            IF RETURN-VALUE = "NOK" THEN DO:

                ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-separa-item = "".
                APPLY 'entry' TO fi-cod-barras IN FRAME f-separa-item.
                UNDO, RETURN NO-APPLY.

            END.
            
        END.

        RUN pi-atualizar-ped.
        
        RELEASE es-ped-item-embal.
        RELEASE es-ped-item-separ.
        RELEASE b-es-ped-item-fat.

        ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-separa-item = "".
        APPLY 'entry' TO fi-cod-barras IN FRAME f-separa-item.
        ASSIGN l-lido = YES.
        RETURN NO-APPLY.
        
    END.
    ELSE DO:

        IF CAN-FIND (FIRST es-reservas-fat WHERE 
                           es-reservas-fat.nome-abrev   = tt-ped-item.nome-abrev   AND
                           es-reservas-fat.nr-pedcli    = tt-ped-item.nr-pedcli    AND
                           es-reservas-fat.nr-sequencia = tt-ped-item.nr-sequencia AND
                           es-reservas-fat.nr-ord-prod  = tt-ped-item.nr-ord-prod  AND
                           es-reservas-fat.it-codigo    = tt-ped-item.it-codigo    AND 
                           es-reservas-fat.id-etiqueta  = i-id-etiqueta) THEN DO:

            RUN esp/ut-msgs.p (INPUT 1,                             
                               INPUT 0,                                  
                               INPUT "Etiqueta j† Lida!"). 
            ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-separa-item = "".
            APPLY 'entry' TO fi-cod-barras IN FRAME f-separa-item.
            RETURN NO-APPLY.

        END.
        
        IF d-quantidade > tt-ped-item.quant-saldo THEN DO:
    
            RUN esp/ut-msgs.p (INPUT 1,                             
                               INPUT 0,                                  
                               INPUT "Quantidade Lida maior que necess†rio para o Pedido."). 
            ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-separa-item = "".
            APPLY 'entry' TO fi-cod-barras IN FRAME f-separa-item.
            RETURN NO-APPLY.
    
        END.

        RUN pi-requisita-requis.
        IF RETURN-VALUE = "NOK" THEN DO:

            FOR EACH tt-erro:
                RUN esp/ut-msgs.p (INPUT 1,                             
                                   INPUT 0,                                  
                                   INPUT "Erro Requisiá∆o : " + string(tt-erro.cd-erro) + " - " + tt-erro.mensagem). 
            END.
            ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-separa-item = "".
            APPLY 'entry' TO fi-cod-barras IN FRAME f-separa-item.
            RETURN NO-APPLY.

        END.

    END.

    ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-separa-item = "".
    APPLY 'entry' TO fi-cod-barras IN FRAME f-separa-item.
    ASSIGN l-lido = YES.
    RETURN NO-APPLY.
    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-embarque
&Scoped-define SELF-NAME fi-cod-barras
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fi-cod-barras C-Win
ON RETURN OF fi-cod-barras IN FRAME f-embarque
DO:

    ASSIGN c-cod-barra = INPUT FRAME f-embarque fi-cod-barras.
    RUN pi-leitura-codigo-barra-emb.
    ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-embarque = "".
    APPLY 'entry' TO fi-cod-barras IN FRAME f-embarque.
    RETURN NO-APPLY.
    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-busca-embarque
&Scoped-define SELF-NAME fi-cod-barras
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fi-cod-barras C-Win
ON RETURN OF fi-cod-barras IN FRAME f-busca-embarque
DO:

    APPLY "choose":U TO bt-embarcar IN FRAME f-busca-embarque. 
    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-reporte-fabrica
&Scoped-define SELF-NAME fi-cod-barras
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fi-cod-barras C-Win
ON RETURN OF fi-cod-barras IN FRAME f-reporte-fabrica
DO:

    DEF VAR d-total-saldo AS DEC NO-UNDO.

    ASSIGN c-cod-barra   = INPUT FRAME f-reporte-fabrica fi-cod-barras
           i-nr-ord-prod = INPUT FRAME f-reporte-fabrica fi-nr-ord-prod.

    RUN pi-leitura-codigo-barra-it.

    FIND FIRST ord-prod WHERE 
               ord-prod.nr-ord-prod = i-nr-ord-prod NO-LOCK NO-ERROR.
               
    IF NOT AVAIL ord-prod THEN DO:
    
        RUN esp/ut-msgs.p (INPUT 1,                             
                           INPUT 0,                                  
                           INPUT "Ordem Produá∆o n∆o encontrada!"). 
        ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-reporte-fabrica = "".
        APPLY 'entry' TO fi-cod-barras IN FRAME f-reporte-fabrica.
        RETURN NO-APPLY.
    
    END.

    IF NOT CAN-FIND (FIRST operador WHERE
                           operador.cod-operador = INPUT FRAME f-reporte-fabrica fi-cod-operador) THEN DO:

        RUN esp/ut-msgs.p (INPUT 1,                             
                           INPUT 0,                                  
                           INPUT "Operador Informado inv†lido!"). 
        ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-reporte-fabrica = "".
        APPLY 'entry' TO fi-cod-operador IN FRAME f-reporte-fabrica.
        RETURN NO-APPLY.

    END.
    
    IF ord-prod.it-codigo <> c-it-codigo THEN DO:

        RUN esp/ut-msgs.p (INPUT 1,                             
                           INPUT 0,                                  
                           INPUT "Item da Etiqueta diferente da Ordem de Produá∆o!"). 
        ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-reporte-fabrica = "".
        APPLY 'entry' TO fi-cod-barras IN FRAME f-reporte-fabrica.
        RETURN NO-APPLY.

    END.

    IF d-quantidade > ord-prod.qt-ordem - ord-prod.qt-produzida  THEN DO:
    
        RUN esp/ut-msgs.p (INPUT 1,                             
                           INPUT 0,                                  
                           INPUT "Quantidade Lida maior que o Saldo da Ordem Produá∆o."). 
        ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-reporte-fabrica = "".
        RETURN NO-APPLY.

    END.
    
    IF CAN-FIND (FIRST es-rep-prod WHERE 
                       es-rep-prod.nr-ord-prod = i-nr-ord-prod  AND
                       es-rep-prod.it-codigo   = c-it-codigo    AND
                       es-rep-prod.id-etiqueta = i-id-etiqueta) THEN DO:

        RUN esp/ut-msgs.p (INPUT 1,                             
                           INPUT 0,                                  
                           INPUT "Etiqueta j† Lida!"). 
        ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-reporte-fabrica = "".
        RETURN NO-APPLY.

    END.

    RUN pi-reportar-fabrica.
    IF RETURN-VALUE = "NOK" THEN DO:

        ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-reporte-fabrica = "".
        RETURN "NOK".

    END.

    RUN pi-atualizar-rep.

    ASSIGN fi-cod-barras :SCREEN-VALUE IN FRAME f-reporte-fabrica = "".

    APPLY "entry" TO fi-cod-barras IN FRAME f-reporte-fabrica.
    RETURN NO-APPLY.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-inventario
&Scoped-define SELF-NAME fi-cod-barras
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fi-cod-barras C-Win
ON RETURN OF fi-cod-barras IN FRAME f-inventario
DO:

    APPLY "choose":U TO bt-invent IN FRAME f-inventario. 
    RETURN NO-APPLY.
    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-reporte-fabrica
&Scoped-define SELF-NAME fi-cod-operador
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fi-cod-operador C-Win
ON LEAVE OF fi-cod-operador IN FRAME f-reporte-fabrica
DO:

    FIND FIRST operador WHERE
               operador.cod-operador = INPUT FRAME f-reporte-fabrica fi-cod-operador NO-LOCK NO-ERROR.
    IF AVAIL operador THEN
        ASSIGN fi-nom-operador:SCREEN-VALUE IN FRAME f-reporte-fabrica = operador.nom-operador.
    ELSE
        ASSIGN fi-nom-operador:SCREEN-VALUE IN FRAME f-reporte-fabrica = "Operador inv†lido".
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fi-cod-operador C-Win
ON RETURN OF fi-cod-operador IN FRAME f-reporte-fabrica
DO:
  APPLY "leave" TO fi-nr-ord-prod IN FRAME f-reporte-fabrica.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-volume
&Scoped-define SELF-NAME fi-embalagem
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fi-embalagem C-Win
ON LEAVE OF fi-embalagem IN FRAME f-volume /* Embalagem */
DO:

    FOR FIRST wm-embalagem WHERE 
              wm-embalagem.cod-embalagem = INPUT FRAME f-volume fi-embalagem NO-LOCK:

        ASSIGN cb-especie    :SCREEN-VALUE IN FRAME f-volume = wm-embalagem.des-embalagem
               fi-largura    :SCREEN-VALUE IN FRAME f-volume = STRING(wm-embalagem.qtd-largura) 
               fi-comprimento:SCREEN-VALUE IN FRAME f-volume = STRING(wm-embalagem.qtd-comprimento)
               fi-altura     :SCREEN-VALUE IN FRAME f-volume = STRING(wm-embalagem.qtd-altura)
               fi-peso       :SCREEN-VALUE IN FRAME f-volume = STRING(wm-embalagem.qtd-peso).

    END.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fi-embalagem C-Win
ON RETURN OF fi-embalagem IN FRAME f-volume /* Embalagem */
DO:

    APPLY "leave" TO fi-embalagem IN FRAME f-volume.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-inventario
&Scoped-define SELF-NAME fi-inv-estab
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fi-inv-estab C-Win
ON LEAVE OF fi-inv-estab IN FRAME f-inventario /* Estabel */
DO:
  
   if INPUT FRAME f-inventario fi-inv-estab = "" then do:
                                   
       message "Precisa Informar o Estabelecimento" view-as alert-box.
       
       ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-inventario = "".
       APPLY "entry":U TO fi-inv-estab IN FRAME f-inventario.
       RETURN NO-APPLY.
          
   END.

   FIND estabelec NO-LOCK 
       WHERE estabelec.cod-estabel = INPUT FRAME f-inventario fi-inv-estab  NO-ERROR.

   IF NOT AVAIL estabelec then do:
                                   
       message "Estabelecimento Inexistente" view-as alert-box.
       
       ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-inventario = "".
       APPLY "entry":U TO fi-inv-estab IN FRAME f-inventario.
       RETURN NO-APPLY.
          
   END.

END.

&Scoped-define SELF-NAME fi-inv-loc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fi-inv-loc C-Win
ON LEAVE OF fi-inv-loc IN FRAME f-inventario /* Estabelecimento */
DO:
  
   if INPUT FRAME f-inventario fi-inv-loc = "" then do:
                                   
       message "Precisa Informar a Locakizaá∆o" view-as alert-box.
       
       ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-inventario = "".
       APPLY "entry":U TO fi-inv-loc IN FRAME f-inventario.
       RETURN NO-APPLY.
          
   END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME fi-inv-loc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fi-inv-loc C-Win
ON LEAVE OF fi-inv-loc IN FRAME f-inventario /* Loc Invent. */
DO:

    FIND FIRST inv-local WHERE
               inv-local.codigo = INPUT FRAME f-inventario fi-inv-loc NO-LOCK NO-ERROR.
    IF AVAIL inv-local THEN
        ASSIGN fi-inv-sel:SCREEN-VALUE IN FRAME f-inventario = STRING(inv-local.contagem)
               fi-inv-dt :SCREEN-VALUE IN FRAME f-inventario = STRING(inv-local.dt-contagem).
    ELSE DO:

        ASSIGN fi-inv-loc:SCREEN-VALUE IN FRAME f-inventario = "".

        RUN esp/ut-msgs.p (INPUT 1,                             
                           INPUT 0,                                  
                           INPUT "Localizaá∆o Inv†lido!").

        RETURN NO-APPLY.

    END.

  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-cad-embarque
&Scoped-define SELF-NAME fi-nome-abrev
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fi-nome-abrev C-Win
ON LEAVE OF fi-nome-abrev IN FRAME f-cad-embarque /* Transporte */
DO:

    FIND FIRST transporte WHERE
               transporte.cod-transp = INT(INPUT FRAME f-cad-embarque fi-nome-abrev) NO-LOCK NO-ERROR.

    IF AVAIL transporte THEN
        ASSIGN fi-nome-abrev:SCREEN-VALUE IN FRAME f-cad-embarque = transporte.nome-abrev
               fi-transporte:SCREEN-VALUE IN FRAME f-cad-embarque = transporte.nome.
    ELSE DO:

        FIND FIRST transporte WHERE 
                   transporte.nome-abrev = INPUT FRAME f-cad-embarque fi-nome-abrev NO-LOCK NO-ERROR.
        IF AVAIL transporte THEN
            ASSIGN fi-transporte:SCREEN-VALUE IN FRAME f-cad-embarque = transporte.nome.
        ELSE
            ASSIGN fi-transporte:SCREEN-VALUE IN FRAME f-cad-embarque = "Transportadora n∆o encontrada!".
    
    END.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fi-nome-abrev C-Win
ON RETURN OF fi-nome-abrev IN FRAME f-cad-embarque /* Transporte */
DO:

    APPLY "leave" TO fi-nome-abrev IN FRAME f-cad-embarque.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-procura-transp
&Scoped-define SELF-NAME fi-nome-transp
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fi-nome-transp C-Win
ON ANY-PRINTABLE OF fi-nome-transp IN FRAME f-procura-transp /* Transportadora */
DO:

    RUN pi-procura-transp.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-reporte-fabrica
&Scoped-define SELF-NAME fi-nr-ord-prod
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fi-nr-ord-prod C-Win
ON LEAVE OF fi-nr-ord-prod IN FRAME f-reporte-fabrica
DO:

    RUN pi-atualizar-rep.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fi-nr-ord-prod C-Win
ON RETURN OF fi-nr-ord-prod IN FRAME f-reporte-fabrica
DO:
  APPLY "leave" TO fi-nr-ord-prod IN FRAME f-reporte-fabrica.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-cad-embarque
&Scoped-define SELF-NAME fi-pedido
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fi-pedido C-Win
ON LEAVE OF fi-pedido IN FRAME f-cad-embarque /* Pedido */
DO:

    /*
    FOR FIRST es-ped-item-fat USE-INDEX ch-nr-pedcli WHERE
              es-ped-item-fat.nr-pedcli = INPUT FRAME f-cad-embarque fi-pedido NO-LOCK,
        FIRST es-pre-embarque-fat WHERE 
              es-pre-embarque-fat.nome-abrev = es-ped-item-fat.nome-abrev AND
              es-pre-embarque-fat.nr-pedcli  = es-ped-item-fat.nr-pedcli  AND
              es-pre-embarque-fat.situacao   = 0                          NO-LOCK:

        ASSIGN fi-nome-abrev:SCREEN-VALUE IN FRAME f-cad-embarque = es-pre-embarque-fat.nome-transp
               fi-placa     :SCREEN-VALUE IN FRAME f-cad-embarque = es-pre-embarque-fat.placa
               fi-motorista :SCREEN-VALUE IN FRAME f-cad-embarque = es-pre-embarque-fat.motorista.

        APPLY "leave" TO fi-nome-abrev IN FRAME f-cad-embarque.

    END.
    */
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fi-pedido C-Win
ON RETURN OF fi-pedido IN FRAME f-cad-embarque /* Pedido */
DO:

    APPLY "leave" TO fi-pedido IN FRAME f-cad-embarque.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-menu
&Scoped-define BROWSE-NAME br-documento
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK C-Win 


/* ***************************  Main Block  *************************** */

/* Set CURRENT-WINDOW: this will parent dialog-boxes and frames.        */
ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}.

SESSION:DATA-ENTRY-RETURN = YES.

/* The CLOSE event can be used from inside or outside the procedure to  */
/* terminate it.                                                        */
ON CLOSE OF THIS-PROCEDURE 
   RUN disable_UI.

/* Best default for GUI applications is...                              */
PAUSE 0 BEFORE-HIDE.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */


MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:

    RUN enable_UI.
    
    {esp\esft4004.i}

    FRAME f-login:MOVE-TO-TOP().
    FRAME f-login:SENSITIVE = YES. 
    FRAME f-login:VISIBLE   = YES. 
  
    APPLY "entry" TO cod_usuario IN FRAME f-login.

/*
  IF NOT THIS-PROCEDURE:PERSISTENT THEN
*/

WAIT-FOR CLOSE OF THIS-PROCEDURE.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI C-Win  _DEFAULT-DISABLE
PROCEDURE disable_UI :
/*------------------------------------------------------------------------------
  Purpose:     DISABLE the User Interface
  Parameters:  <none>
  Notes:       Here we clean-up the user-interface by deleting
               dynamic widgets we have created and/or hide 
               frames.  This procedure is usually called when
               we are ready to "clean-up" after running.
------------------------------------------------------------------------------*/
  /* Delete the WINDOW we created */
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(C-Win)
  THEN DELETE WIDGET C-Win.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI C-Win  _DEFAULT-ENABLE
PROCEDURE enable_UI :
/*------------------------------------------------------------------------------
  Purpose:     ENABLE the User Interface
  Parameters:  <none>
  Notes:       Here we display/view/enable the widgets in the
               user-interface.  In addition, OPEN all queries
               associated with each FRAME and BROWSE.
               These statements here are based on the "Other 
               Settings" section of the widget Property Sheets.
------------------------------------------------------------------------------*/
  DISPLAY fi-cod-barras 
      WITH FRAME f-busca-embarque IN WINDOW C-Win.
  ENABLE bt-voltar-5 bt-embarcar fi-cod-barras bt-novo-emb 
      WITH FRAME f-busca-embarque IN WINDOW C-Win.
  {&OPEN-BROWSERS-IN-QUERY-f-busca-embarque}
  DISPLAY fi-pedido fi-nome-abrev fi-transporte fi-placa fi-motorista 
      WITH FRAME f-cad-embarque IN WINDOW C-Win.
  ENABLE fi-pedido fi-nome-abrev Bt-zoom-cliente fi-placa fi-motorista bt-ok-2 
         bt-cancelar-2 
      WITH FRAME f-cad-embarque IN WINDOW C-Win.
  {&OPEN-BROWSERS-IN-QUERY-f-cad-embarque}
  DISPLAY fi-nome-abrev fi-nr-pedcli fi-nr-seq-embarq fi-cod-barras 
      WITH FRAME f-embarque IN WINDOW C-Win.
  ENABLE bt-voltar-3 bt-fat-antec bt-cad-emb fi-cod-barras br-volume-emb 
         br-finaliza-2 bt-fotos-emb bt-desembalar 
      WITH FRAME f-embarque IN WINDOW C-Win.
  {&OPEN-BROWSERS-IN-QUERY-f-embarque}
  DISPLAY fi-nome-abrev fi-nr-pedcli 
      WITH FRAME f-selec-emb IN WINDOW C-Win.
  ENABLE br-emb-abertos bt-cancela-transp-2 bt-ok-transp-2 
      WITH FRAME f-selec-emb IN WINDOW C-Win.
  {&OPEN-BROWSERS-IN-QUERY-f-selec-emb}
  ENABLE bt-fotos-2 bt-excluir-foto-2 br-documento-emb bt-ok-3 bt-cancelar-3 
      WITH FRAME f-foto-emb IN WINDOW C-Win.
  {&OPEN-BROWSERS-IN-QUERY-f-foto-emb}
  DISPLAY fi-inv-estab fi-inv-loc fi-inv-dt fi-inv-sel fi-inv-local 
          fi-cod-barras fi-inv-dep fi-inv-item fi-inv-ficha fi-inv-lot 
          fi-inv-qde fi-inv-usuar 
      WITH FRAME f-inventario IN WINDOW C-Win.
  ENABLE bt-voltar-6 bt-invent fi-inv-estab fi-inv-loc fi-inv-local 
         fi-cod-barras fi-inv-dep fi-inv-item fi-inv-ficha fi-inv-lot 
         fi-inv-qde fi-inv-usuar 
      WITH FRAME f-inventario IN WINDOW C-Win.
  {&OPEN-BROWSERS-IN-QUERY-f-inventario}
  DISPLAY cod_usuario cod_senha 
      WITH FRAME f-login IN WINDOW C-Win.
  ENABLE IMAGE-6 cod_usuario cod_senha bt-ok-4 bt-cancel 
      WITH FRAME f-login IN WINDOW C-Win.
  {&OPEN-BROWSERS-IN-QUERY-f-login}
  ENABLE bt-inventario bt-sair 
      WITH FRAME f-menu IN WINDOW C-Win.
  {&OPEN-BROWSERS-IN-QUERY-f-menu}
  FRAME f-menu:SENSITIVE = NO.
  DISPLAY fi-nome-transp 
      WITH FRAME f-procura-transp IN WINDOW C-Win.
  ENABLE fi-nome-transp br-transp bt-cancela-transp bt-ok-transp 
      WITH FRAME f-procura-transp IN WINDOW C-Win.
  {&OPEN-BROWSERS-IN-QUERY-f-procura-transp}
  FRAME f-procura-transp:SENSITIVE = NO.
  DISPLAY fi-cod-operador fi-nom-operador fi-nr-ord-prod fi-cod-barras 
          fi-item-op fi-qtde-reportada fi-qtde-saldo 
      WITH FRAME f-reporte-fabrica IN WINDOW C-Win.
  ENABLE bt-voltar-7 bt-limpa-4 fi-cod-operador fi-nr-ord-prod fi-cod-barras 
         br-reporte 
      WITH FRAME f-reporte-fabrica IN WINDOW C-Win.
  {&OPEN-BROWSERS-IN-QUERY-f-reporte-fabrica}
  DISPLAY fi-nome-abrev fi-nr-pedcli fi-nr-ord-prod-2 fi-cod-barras fi-volume 
      WITH FRAME f-separa-item IN WINDOW C-Win.
  ENABLE bt-voltar-2 bt-limpa-2 bt-volume fi-cod-barras br-item bt-finaliza 
      WITH FRAME f-separa-item IN WINDOW C-Win.
  {&OPEN-BROWSERS-IN-QUERY-f-separa-item}
  DISPLAY fi-cod-barras 
      WITH FRAME f-separa-ped IN WINDOW C-Win.
  ENABLE bt-voltar-4 bt-separar fi-cod-barras 
      WITH FRAME f-separa-ped IN WINDOW C-Win.
  {&OPEN-BROWSERS-IN-QUERY-f-separa-ped}
  DISPLAY fi-nr-embalagem fi-embalagem cb-especie fi-largura fi-comprimento 
          fi-altura fi-peso 
      WITH FRAME f-volume IN WINDOW C-Win.
  ENABLE fi-embalagem cb-especie fi-largura fi-comprimento fi-altura fi-peso 
         bt-fotos bt-excluir-foto br-documento bt-ok bt-cancelar 
      WITH FRAME f-volume IN WINDOW C-Win.
  {&OPEN-BROWSERS-IN-QUERY-f-volume}
  DISPLAY fi-cdd-embarq 
      WITH FRAME f-fatura-antecp IN WINDOW C-Win.
  ENABLE fi-cdd-embarq br-finaliza-3 bt-cancela-antec 
      WITH FRAME f-fatura-antecp IN WINDOW C-Win.
  {&OPEN-BROWSERS-IN-QUERY-f-fatura-antecp}
  FRAME f-fatura-antecp:SENSITIVE = NO.
  VIEW C-Win.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-aloca C-Win 
PROCEDURE pi-aloca :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
/*definicao de variaveis*/
DEFINE VARIABLE h-aloc  AS HANDLE  NO-UNDO.
DEF VAR l-alocado       AS LOG     NO-UNDO.
DEF VAR d-total-lido    AS DECIMAL NO-UNDO.
DEF VAR d-alocar        AS DECIMAL NO-UNDO.
DEF VAR i-id-leitura    AS INT     NO-UNDO.
DEF VAR d-total-aloc    AS DEC     NO-UNDO.

DO TRANS:

    RUN pdp/pdapi002.p PERSISTENT SET h-aloc.  
    
    FOR EACH ped-ent WHERE
             ped-ent.nome-abrev = tt-ped-item.nome-abrev AND
             ped-ent.nr-pedcli  = tt-ped-item.nr-pedcli  AND
             ped-ent.it-codigo  = c-it-codigo            /*AND
             ped-ent.qt-pedida - ped-ent.qt-log-aloca > 0*/ EXCLUSIVE-LOCK,
    FIRST b-es-ped-item-fat OF ped-ent EXCLUSIVE-LOCK,         
    FIRST ped-venda OF ped-ent NO-LOCK,     
    FIRST emitente where 
          emitente.nome-abrev = ped-ent.nome-abrev NO-LOCK
          BREAK BY ped-ent.it-codigo:
          
        EMPTY TEMP-TABLE tt-api-param.
        EMPTY TEMP-TABLE tt-aloc-ped-venda.
        EMPTY TEMP-TABLE tt-aloc-ped-ent.
        EMPTY TEMP-TABLE tt-erro.          
          
        IF FIRST(ped-ent.it-codigo) THEN
            ASSIGN d-total-lido = d-quantidade.
    
        IF d-total-lido <= 0 THEN
            LEAVE.
            
        IF ped-ent.qt-pedida - ped-ent.qt-log-aloca > d-total-lido THEN DO:   
            
            IF d-total-lido <= (ped-ent.qt-pedida - ped-ent.qt-log-aloca) THEN
                ASSIGN d-alocar = d-total-lido.
            ELSE
                ASSIGN d-alocar = (ped-ent.qt-pedida - ped-ent.qt-log-aloca).
        
            ASSIGN d-total-lido = d-total-lido - d-alocar.
            
        END.
        ELSE
            ASSIGN d-alocar = d-total-lido.    
    
        ASSIGN d-total-lido = d-total-lido - d-alocar.    
        
        l-alocado = YES.      
        
        CREATE tt-api-param.
        ASSIGN tt-api-param.alocacao-pedidos = IF d-alocar > 0 THEN 2 ELSE 3 /* 1-Mantem 2-Aloca 3-Desaloca */
               tt-api-param.l-acomp          = VALID-HANDLE(h-acomp)
               tt-api-param.h-acomp          = h-acomp.
    
        CREATE tt-aloc-ped-venda.
        
        ASSIGN tt-aloc-ped-venda.i-sequen   = 1
               tt-aloc-ped-venda.nome-abrev = ped-ent.nome-abrev
               tt-aloc-ped-venda.nr-pedcli  = ped-ent.nr-pedcli.
        
        CREATE tt-aloc-ped-ent.
        ASSIGN tt-aloc-ped-ent.nome-abrev   = ped-ent.nome-abrev
               tt-aloc-ped-ent.nr-pedcli    = ped-ent.nr-pedcli
               tt-aloc-ped-ent.nr-sequencia = ped-ent.nr-sequencia
               tt-aloc-ped-ent.it-codigo    = ped-ent.it-codigo
               tt-aloc-ped-ent.cod-refer    = ped-ent.cod-refer
               tt-aloc-ped-ent.nr-entrega   = ped-ent.nr-entrega
               tt-aloc-ped-ent.qt-a-alocar  = d-alocar.
    
        IF CAN-FIND (FIRST tt-aloc-ped-ent) THEN
            RUN pi-alocacao IN h-aloc (INPUT 1,
                                       INPUT TABLE tt-api-param,
                                       INPUT TABLE tt-aloc-ped-venda,
                                       INPUT TABLE tt-aloc-ped-ent,
                                       OUTPUT TABLE tt-erro).
                                       
        IF CAN-FIND (FIRST tt-erro) THEN DO:
    
            FOR EACH tt-erro:
    
                RUN esp/ut-msgs.p (INPUT 1,                             
                                   INPUT 0,                                  
                                   INPUT "Erro Alocaá∆o: " + STRING(tt-erro.cd-erro) + "-" + tt-erro.mensagem ).
    
            END.
    
            UNDO, RETURN 'NOK':U.
    
        END.
        
        FOR LAST b2-es-ped-item-fat USE-INDEX ch-id-leitura WHERE
                 b2-es-ped-item-fat.nome-abrev   = b-es-ped-item-fat.nome-abrev AND
                 b2-es-ped-item-fat.nr-pedcli    = b-es-ped-item-fat.nr-pedcli  NO-LOCK:
        END.
   
        IF AVAIL b2-es-ped-item-fat THEN
            ASSIGN i-id-leitura = b2-es-ped-item-fat.id-leitura + 1.
        ELSE
            ASSIGN i-id-leitura = 1.

        ASSIGN b-es-ped-item-fat.separado     = YES
               b-es-ped-item-fat.qt-separada  = b-es-ped-item-fat.qt-separada + d-alocar
               b-es-ped-item-fat.nr-embalagem = INPUT FRAME f-separa-item fi-volume
               b-es-ped-item-fat.id-leitura   = i-id-leitura.

        CREATE es-ped-item-separ.
        BUFFER-COPY b-es-ped-item-fat TO es-ped-item-separ.
        ASSIGN es-ped-item-separ.qt-separada  = d-alocar
               es-ped-item-separ.id-etiqueta  = i-id-etiqueta
               es-ped-item-separ.id-leitura   = i-id-leitura
               es-ped-item-separ.nr-embalagem = INPUT FRAME f-separa-item fi-volume.
              
    END.
    
    FOR EACH ped-saldo
       WHERE ped-saldo.nome-abrev  = tt-ped-item.nome-abrev
         AND ped-saldo.nr-pedcli   = tt-ped-item.nr-pedcli
         AND ped-saldo.it-codigo   = c-it-codigo
         NO-LOCK:
    
        d-total-aloc = d-total-aloc + ped-saldo.qt-aloc-ped.
         
    END.
    
    IF d-total-aloc < d-alocar THEN DO:
        
        RUN esp/ut-msgs.p (INPUT 1,                             
                           INPUT 0,                                  
                           INPUT "Erro Alocaá∆o1: Pedido n∆o Alocado! Verifique o Saldo do Item").

        UNDO, RETURN 'NOK':U.
        
    END.    

    DELETE PROCEDURE h-aloc.    
    
    IF NOT l-alocado THEN DO:
    
        RUN esp/ut-msgs.p (INPUT 1,                             
                           INPUT 0,                                  
                           INPUT "Erro Alocaá∆o: N∆o existe quantidade dispon°vel para Alocar para o Item Lido!").
     
         RETURN 'NOK':U.
    
    END.
    
END.    

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-alocar-reporte C-Win 
PROCEDURE pi-alocar-reporte :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
/*definicao de variaveis*/
DEFINE VARIABLE h-aloc      AS HANDLE   NO-UNDO.

/* ***** Desalocaªío para pedidos calsse maior que 1 ***** */
EMPTY TEMP-TABLE tt-api-param.
EMPTY TEMP-TABLE tt-aloc-ped-venda.
EMPTY TEMP-TABLE tt-aloc-ped-ent.
EMPTY TEMP-TABLE tt-erro.

RUN pdp/pdapi002.p PERSISTENT SET h-aloc.  

FOR FIRST ord-prod WHERE
          ord-prod.nr-ord-prod = i-nr-ord-prod NO-LOCK,
    FIRST ped-item WHERE
          ped-item.nome-abrev   = ord-prod.nome-abrev   AND
          ped-item.nr-pedcli    = ord-prod.nr-pedido    AND
          ped-item.nr-sequencia = ord-prod.nr-sequencia AND
          ped-item.it-codigo    = ord-prod.it-codigo    EXCLUSIVE-LOCK,
    FIRST ped-venda OF ped-item NO-LOCK,
    EACH ped-ent OF ped-item EXCLUSIVE-LOCK,
    FIRST emitente where 
          emitente.nome-abrev = ped-ent.nome-abrev NO-LOCK:

    CREATE tt-api-param.
    ASSIGN tt-api-param.alocacao-pedidos = IF ord-prod.qt-ordem > 0 THEN 2 ELSE 3 /* 1-Mantem 2-Aloca 3-Desaloca */
           tt-api-param.l-acomp          = VALID-HANDLE(h-acomp)
           tt-api-param.h-acomp          = h-acomp.

    CREATE tt-aloc-ped-venda.
    
    ASSIGN tt-aloc-ped-venda.i-sequen   = 1
           tt-aloc-ped-venda.nome-abrev = ped-ent.nome-abrev
           tt-aloc-ped-venda.nr-pedcli  = ped-ent.nr-pedcli.
    
    CREATE tt-aloc-ped-ent.
    ASSIGN tt-aloc-ped-ent.nome-abrev   = ped-ent.nome-abrev
           tt-aloc-ped-ent.nr-pedcli    = ped-ent.nr-pedcli
           tt-aloc-ped-ent.nr-sequencia = ped-ent.nr-sequencia
           tt-aloc-ped-ent.it-codigo    = ped-ent.it-codigo
           tt-aloc-ped-ent.cod-refer    = ped-ent.cod-refer
           tt-aloc-ped-ent.nr-entrega   = ped-ent.nr-entrega
           tt-aloc-ped-ent.qt-a-alocar  = ord-prod.qt-ordem.

    IF CAN-FIND (FIRST tt-aloc-ped-ent) THEN
        RUN pi-alocacao IN h-aloc (INPUT 1,
                                   INPUT TABLE tt-api-param,
                                   INPUT TABLE tt-aloc-ped-venda,
                                   INPUT TABLE tt-aloc-ped-ent,
                                   OUTPUT TABLE tt-erro).

    DELETE PROCEDURE h-aloc.

    IF CAN-FIND (FIRST tt-erro) THEN DO:

        FOR EACH tt-erro:

            RUN esp/ut-msgs.p (INPUT 1,                             
                               INPUT 0,                                  
                               INPUT "Erro Alocaá∆o: " + STRING(tt-erro.cd-erro) + "-" + tt-erro.mensagem ).

        END.

        RETURN 'NOK':U.

    END.

    IF NOT CAN-FIND (first ped-saldo
                     where ped-saldo.nome-abrev  = ped-ent.nome-abrev
                       and ped-saldo.nr-pedcli   = ped-ent.nr-pedcli
                       and ped-saldo.nr-seq-item = ped-ent.nr-sequencia
                       and ped-saldo.it-codigo   = ped-ent.it-codigo
                       and ped-saldo.cod-refer   = ped-ent.cod-refer
                       and ped-saldo.nr-entrega  = ped-ent.nr-entrega) THEN DO:

        RUN esp/ut-msgs.p (INPUT 1,                             
                           INPUT 0,                                  
                           INPUT "Erro Alocaá∆o2: Pedido n∆o Alocado! Verifique o Saldo do Item").

        RETURN 'NOK':U.

    END.

END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-atualiza-embarq C-Win 
PROCEDURE pi-atualiza-embarq :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
EMPTY TEMP-TABLE tt-volume-emb.

FOR EACH es-ped-item-embal WHERE
         es-ped-item-embal.nome-abrev    = es-pre-embarque-fat.nome-abrev AND
         es-ped-item-embal.nr-pedcli     = es-pre-embarque-fat.nr-pedcli  AND
         es-ped-item-embal.situacao      > 0                              NO-LOCK:
         
    IF CAN-FIND (FIRST es-pre-embarque-vol WHERE
                       es-pre-embarque-vol.nome-abrev     = es-ped-item-embal.nome-abrev       AND
                       es-pre-embarque-vol.nr-pedcli      = es-ped-item-embal.nr-pedcli        AND
                       es-pre-embarque-vol.nr-embalagem   = es-ped-item-embal.nr-embalagem     AND 
                       es-pre-embarque-vol.nr-seq-embarq <> es-pre-embarque-fat.nr-seq-embarq) THEN
        NEXT.                   
         
    FIND FIRST tt-volume-emb OF es-ped-item-embal NO-ERROR.
    IF NOT AVAIL tt-volume-emb THEN DO:
    
        CREATE tt-volume-emb.
        BUFFER-COPY es-ped-item-embal TO tt-volume-emb.

    END.
    
    FOR FIRST es-pre-embarque-vol WHERE
              es-pre-embarque-vol.nome-abrev    = es-ped-item-embal.nome-abrev      AND
              es-pre-embarque-vol.nr-pedcli     = es-ped-item-embal.nr-pedcli       AND
              es-pre-embarque-vol.nr-embalagem  = es-ped-item-embal.nr-embalagem    AND 
              es-pre-embarque-vol.nr-seq-embarq = es-pre-embarque-fat.nr-seq-embarq NO-LOCK:
              
        ASSIGN tt-volume-emb.id-leitura = es-pre-embarque-vol.id-leitura.

    END.

END.

{&OPEN-QUERY-br-volume-emb}

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-atualizar-ped C-Win 
PROCEDURE pi-atualizar-ped :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR i-id AS INT NO-UNDO.

DEF BUFFER b-item FOR item.
DEF BUFFER b-es-ped-item-fat FOR es-ped-item-fat.

EMPTY TEMP-TABLE tt-ped-item.


IF i-nr-ord-prod = 0 THEN DO:

   
    
    FOR EACH ped-item WHERE
             ped-item.nome-abrev = es-ped-item-fat.nome-abrev AND 
             ped-item.nr-pedcli  = es-ped-item-fat.nr-pedcli  NO-LOCK,
        FIRST b-es-ped-item-fat OF ped-item NO-LOCK,
        FIRST ITEM WHERE
              ITEM.it-codigo = ped-item.it-codigo NO-LOCK:
              

        /*IF CAN-FIND (FIRST ord-prod WHERE
                           ord-prod.nome-abrev   = ped-item.nome-abrev   AND
                           ord-prod.nr-pedido    = ped-item.nr-pedcli    AND 
                           ord-prod.nr-sequencia = ped-item.nr-sequencia AND  
                           ord-prod.it-codigo    = ped-item.it-codigo)   THEN
            NEXT.*/
            
       
            

        FIND FIRST tt-ped-item WHERE
                   tt-ped-item.it-codigo = ped-item.it-codigo NO-ERROR.
        IF NOT AVAIL tt-ped-item THEN DO:

            CREATE tt-ped-item.
            ASSIGN tt-ped-item.nome-abrev   = ped-item.nome-abrev  
                   tt-ped-item.nr-pedcli    = ped-item.nr-pedcli   
                   tt-ped-item.nr-sequencia = ped-item.nr-sequencia
                   tt-ped-item.it-codigo    = ped-item.it-codigo.
            
            FOR EACH saldo-estoq WHERE saldo-estoq.it-codigo = ped-item.it-codigo NO-LOCK,
                FIRST deposito OF saldo-estoq WHERE NOT deposito.ind-dep-cq NO-LOCK:             
                tt-ped-item.saldo = tt-ped-item.saldo + (saldo-estoq.qtidade-atu - saldo-estoq.qt-alocada - saldo-estoq.qt-aloc-prod - saldo-estoq.qt-aloc-ped).
            END. 
            
        
                   
                   

        END.

        ASSIGN tt-ped-item.desc-item   = ITEM.desc-item
               tt-ped-item.quant-orig  = tt-ped-item.quant-orig + ped-item.qt-pedida.


        FOR EACH es-ped-item-separ WHERE 
                 es-ped-item-separ.nome-abrev   = ped-item.nome-abrev   AND
                 es-ped-item-separ.nr-pedcli    = ped-item.nr-pedcli    AND
                 es-ped-item-separ.nr-sequencia = ped-item.nr-sequencia AND
                 es-ped-item-separ.it-codigo    = ped-item.it-codigo    NO-LOCK:

            ASSIGN tt-ped-item.qt-separada = tt-ped-item.qt-separada + es-ped-item-separ.qt-separada
                    tt-ped-item.id-leitura  = es-ped-item-separ.id-leitura.

        END.


        ASSIGN tt-ped-item.quant-saldo = tt-ped-item.quant-orig - tt-ped-item.qt-separada.

    END.

    {&OPEN-QUERY-br-item}

END.
ELSE DO:



    FOR FIRST ord-prod WHERE
              ord-prod.nr-ord-prod  = i-nr-ord-prod NO-LOCK,
        EACH reservas OF ord-prod NO-LOCK,
        FIRST b-item WHERE
              b-item.it-codigo = reservas.it-codigo NO-LOCK
              break by reservas.it-codigo:
              
        FIND FIRST es-integracao-param-atrib WHERE es-integracao-param-atrib.id = 26 AND 
                                                      es-integracao-param-atrib.chave-atributo = "linha_valida" NO-LOCK.
         IF NOT CAN-DO (es-integracao-param-atrib.valor, STRING(ord-prod.nr-linha))  THEN NEXT.

        FIND FIRST tt-ped-item WHERE 
                   tt-ped-item.it-codigo = reservas.it-codigo NO-ERROR.

        IF NOT AVAIL tt-ped-item THEN DO:

            CREATE tt-ped-item.
            ASSIGN tt-ped-item.it-codigo = reservas.it-codigo.
            
            
    
            
            FOR EACH saldo-estoq WHERE saldo-estoq.it-codigo = ped-item.it-codigo NO-LOCK,
                FIRST deposito OF saldo-estoq WHERE NOT deposito.ind-dep-cq NO-LOCK:             
                tt-ped-item.saldo = tt-ped-item.saldo + (saldo-estoq.qtidade-atu - saldo-estoq.qt-alocada - saldo-estoq.qt-aloc-prod - saldo-estoq.qt-aloc-ped).
            END.                        
            
            

        END.
        
      

        ASSIGN tt-ped-item.nome-abrev   = ord-prod.nome-abrev        
               tt-ped-item.nr-pedcli    = ord-prod.nr-pedido
               tt-ped-item.nr-sequencia = ord-prod.nr-sequencia
               tt-ped-item.nr-ord-prod  = ord-prod.nr-ord-prod
               tt-ped-item.desc-item    = b-item.desc-item.

        ASSIGN tt-ped-item.quant-orig  = tt-ped-item.quant-orig + reservas.quant-orig
               tt-ped-item.qt-separada = tt-ped-item.qt-separada + reservas.quant-atend.

        FOR FIRST ped-item WHERE
                  ped-item.nome-abrev   = ord-prod.nome-abrev   AND      
                  ped-item.nr-pedcli    = ord-prod.nr-pedido    AND
                  ped-item.nr-sequencia = ord-prod.nr-sequencia AND 
                  ped-item.it-codigo    = ord-prod.it-codigo    NO-LOCK:

            ASSIGN tt-ped-item.id-item-pai = 0.
                  
        END.
        
       

        FOR EACH es-reservas-fat WHERE
                 es-reservas-fat.nome-abrev   = ord-prod.nome-abrev   AND
                 es-reservas-fat.nr-pedcli    = ord-prod.nr-pedido    AND
                 es-reservas-fat.nr-sequencia = ord-prod.nr-sequencia AND 
                 //es-reservas-fat.item-pai     = reservas.item-pai     AND 
                 es-reservas-fat.it-codigo    = reservas.it-codigo    NO-LOCK
            BREAK BY es-reservas-fat.id-leitura:

            ASSIGN tt-ped-item.separado    = es-reservas-fat.separado
                   tt-ped-item.id-leitura  = es-reservas-fat.id-leitura.
                   //tt-ped-item.qt-separada = tt-ped-item.qt-separada + es-reservas-fat.qt-separada.

        END.

        ASSIGN tt-ped-item.quant-saldo = tt-ped-item.quant-orig - tt-ped-item.qt-separada.

    END.
    
    {&OPEN-QUERY-br-item}

END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-atualizar-rep C-Win 
PROCEDURE pi-atualizar-rep :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR i-id AS INT NO-UNDO.

DEF BUFFER b-item FOR item.
DEF BUFFER b-es-ped-item-fat FOR es-ped-item-fat.

EMPTY TEMP-TABLE tt-reportes.

FOR EACH es-rep-prod WHERE
         es-rep-prod.nr-ord-prod = INPUT FRAME f-reporte-fabrica fi-nr-ord-prod NO-LOCK:

    CREATE tt-reportes.
    BUFFER-COPY es-rep-prod TO tt-reportes.

END.

FOR FIRST ord-prod WHERE 
          ord-prod.nr-ord-prod = INPUT FRAME f-reporte-fabrica fi-nr-ord-prod NO-LOCK,
    FIRST ITEM WHERE
          ITEM.it-codigo = ord-prod.it-codigo NO-LOCK:

    ASSIGN fi-qtde-reportada:SCREEN-VALUE IN FRAME f-reporte-fabrica = STRING(ord-prod.qt-produzida)
           fi-qtde-saldo    :SCREEN-VALUE IN FRAME f-reporte-fabrica = STRING(ord-prod.qt-ordem - ord-prod.qt-produzida)
           fi-item-op       :SCREEN-VALUE IN FRAME f-reporte-fabrica = ord-prod.it-codigo + "-" + ITEM.desc-item.

END.

{&OPEN-QUERY-br-reporte}

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-buscar-documento C-Win 
PROCEDURE pi-buscar-documento :
/*--
  **  Procedure...: pi-buscar-documento
  --*/
  
  DEFINE VARIABLE c-tipo        AS CHARACTER                                      NO-UNDO.
  DEFINE VARIABLE c-aux         AS CHARACTER FORMAT "x(190)"                      NO-UNDO.
  DEFINE VARIABLE i-pos         AS INTEGER                                        NO-UNDO.
  DEFINE VARIABLE c-comando     AS CHARACTER                                      NO-UNDO.
  DEFINE VARIABLE arquivo       AS CHARACTER                                      NO-UNDO.
  DEFINE VARIABLE ctime         AS CHARACTER                                      NO-UNDO.

  EMPTY TEMP-TABLE tt-documento.

  INPUT FROM OS-DIR(p-dir-geracao) NO-ATTR-LIST.

  REPEAT :

      IMPORT arquivo.

      IF arquivo BEGINS '.' THEN
          NEXT.

      CREATE tt-documento.
      ASSIGN tt-documento.documento = arquivo.
  
  END.

  {&OPEN-QUERY-br-documento}

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-buscar-documento-emb C-Win 
PROCEDURE pi-buscar-documento-emb :
/*--
  **  Procedure...: pi-buscar-documento
  --*/
  
  DEFINE VARIABLE c-tipo        AS CHARACTER                                      NO-UNDO.
  DEFINE VARIABLE c-aux         AS CHARACTER FORMAT "x(190)"                      NO-UNDO.
  DEFINE VARIABLE i-pos         AS INTEGER                                        NO-UNDO.
  DEFINE VARIABLE c-comando     AS CHARACTER                                      NO-UNDO.
  DEFINE VARIABLE arquivo       AS CHARACTER                                      NO-UNDO.
  DEFINE VARIABLE ctime         AS CHARACTER                                      NO-UNDO.

  EMPTY TEMP-TABLE tt-documento.

  INPUT FROM OS-DIR(p-dir-geracao) NO-ATTR-LIST.

  REPEAT :

      IMPORT arquivo.

      IF arquivo BEGINS '.' THEN
          NEXT.

      CREATE tt-documento.
      ASSIGN tt-documento.documento = arquivo.
  
  END.

  {&OPEN-QUERY-br-documento-emb}

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-calcular-pesos C-Win 
PROCEDURE pi-calcular-pesos :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
IF es-ped-item-embal.nr-ord-prod = 0 THEN DO:

    ASSIGN es-ped-item-embal.peso-liq = 0
           es-ped-item-embal.peso-bru = es-ped-item-embal.peso-emb.

    FOR EACH es-ped-item-separ WHERE 
             es-ped-item-separ.nome-abrev   = es-ped-item-embal.nome-abrev   AND
             es-ped-item-separ.nr-pedcli    = es-ped-item-embal.nr-pedcli    AND
             es-ped-item-separ.nr-embalagem = es-ped-item-embal.nr-embalagem NO-LOCK,
        FIRST ITEM WHERE
              ITEM.it-codigo = es-ped-item-separ.it-codigo NO-LOCK:

        ASSIGN es-ped-item-embal.peso-liq = es-ped-item-embal.peso-liq + (es-ped-item-separ.qt-separada * ITEM.peso-liq)
               es-ped-item-embal.peso-bru = es-ped-item-embal.peso-bru + (es-ped-item-separ.qt-separada * ITEM.peso-bru).

    END.

END.
ELSE DO:

    ASSIGN es-ped-item-embal.peso-liq = 0
           es-ped-item-embal.peso-bru = es-ped-item-embal.peso-emb.

    FOR EACH es-reservas-fat WHERE 
             es-reservas-fat.nome-abrev   = es-ped-item-embal.nome-abrev   AND     
             es-reservas-fat.nr-pedcli    = es-ped-item-embal.nr-pedcli    AND     
             es-reservas-fat.nr-embalagem = es-ped-item-embal.nr-embalagem NO-LOCK,
        FIRST ITEM WHERE
              ITEM.it-codigo = es-reservas-fat.it-codigo NO-LOCK:

        ASSIGN es-ped-item-embal.peso-liq = es-ped-item-embal.peso-liq + (es-reservas-fat.qt-separada * ITEM.peso-liq)
               es-ped-item-embal.peso-bru = es-ped-item-embal.peso-bru + (es-reservas-fat.qt-separada * ITEM.peso-bru).
            
    END.
    
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-carrega-local-inv C-Win 
PROCEDURE pi-carrega-local-inv :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

FOR EACH inv-local:

    fi-inv-loc:add-last(inv-local.codigo) IN FRAME f-inventario NO-ERROR.


END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-checa-anexo C-Win 
PROCEDURE pi-checa-anexo :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR d-qt-separada AS DECIMAL NO-UNDO.
DEF VAR l-erro-emb    AS LOG     NO-UNDO.

EMPTY TEMP-TABLE tt-item-faturar.

FOR EACH tt-volume-emb WHERE
         tt-volume-emb.id-leitura <> 0 NO-LOCK:
         
    FIND FIRST es-ped-item-separ WHERE
               es-ped-item-separ.nome-abrev   = tt-volume-emb.nome-abrev   AND
               es-ped-item-separ.nr-pedcli    = tt-volume-emb.nr-pedcli    AND
               es-ped-item-separ.nr-embalagem = tt-volume-emb.nr-embalagem NO-LOCK NO-ERROR.
    IF NOT AVAIL es-ped-item-separ THEN DO:
    
        RUN esp/ut-msgs.p (INPUT 1,                             
                           INPUT 0,                                  
                           INPUT "ATENÄ«O EMBALAGEM: " + STRING(tt-volume-emb.nr-embalagem) + " SEM ITENS RELACIONADOS!" ).

        ASSIGN l-erro-emb = YES.
    
    END.
    
END.    

IF l-erro-emb THEN
    RETURN "NOK".

FOR EACH tt-volume-emb WHERE
         tt-volume-emb.id-leitura <> 0 NO-LOCK,
    EACH es-ped-item-separ WHERE
         es-ped-item-separ.nome-abrev   = tt-volume-emb.nome-abrev   AND
         es-ped-item-separ.nr-pedcli    = tt-volume-emb.nr-pedcli    AND
         es-ped-item-separ.nr-embalagem = tt-volume-emb.nr-embalagem NO-LOCK,
    FIRST ITEM WHERE
          ITEM.it-codigo = es-ped-item-separ.it-codigo NO-LOCK:
          
    FIND FIRST tt-item-faturar WHERE
               tt-item-faturar.nome-abrev   = es-ped-item-separ.nome-abrev    AND
               tt-item-faturar.nr-pedcli    = es-ped-item-separ.nr-pedcli     AND
               tt-item-faturar.nr-sequencia = es-ped-item-separ.nr-sequencia  AND
               tt-item-faturar.nr-embalagem = es-ped-item-separ.nr-embalagem  NO-ERROR.
    IF NOT AVAIL tt-item-faturar THEN DO:              
               
        CREATE tt-item-faturar.
        ASSIGN tt-item-faturar.nome-abrev   = es-ped-item-separ.nome-abrev
               tt-item-faturar.nr-pedcli    = es-ped-item-separ.nr-pedcli 
               tt-item-faturar.nr-sequencia = es-ped-item-separ.nr-sequencia
               tt-item-faturar.nr-embalagem = es-ped-item-separ.nr-embalagem.
               
        ASSIGN d-qt-separada = d-qt-separada + es-ped-item-separ.qt-separada.
        
    END.    

    FOR FIRST es-anexo-fat-ncm WHERE
              es-anexo-fat-ncm.class-fiscal = ITEM.class-fiscal NO-LOCK:

        ASSIGN tt-item-faturar.cod-anexo = es-anexo-fat-ncm.cod-anexo.

    END.
    
END.

IF d-qt-separada = 0 THEN DO:

    RUN esp/ut-msgs.p (INPUT 1,                             
                       INPUT 0,                                  
                       INPUT "Volumes n∆o possuem quantidade a serem embarcadas, verifique se houve o reporte do item do Pedido!" ).

    RETURN "NOK".

END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-cria-botoes C-Win 
PROCEDURE pi-cria-botoes :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
IF CAN-FIND(FIRST usuar_grp_usuar WHERE
                 (usuar_grp_usuar.cod_grp_usuar   = "LSE"          OR 
                  usuar_grp_usuar.cod_grp_usuar   = "LBA")         AND
                  usuar_grp_usuar.cod_usuario     = c-seg-usuario) THEN
    ASSIGN bt-separacao:SENSITIVE IN FRAME f-menu = YES
           bt-separacao:VISIBLE   IN FRAME f-menu = YES.

IF CAN-FIND(FIRST usuar_grp_usuar WHERE
                 (usuar_grp_usuar.cod_grp_usuar   = "LEM"          OR 
                  usuar_grp_usuar.cod_grp_usuar   = "LBA")         AND
                  usuar_grp_usuar.cod_usuario     = c-seg-usuario) THEN
    ASSIGN bt-embarque:SENSITIVE IN FRAME f-menu = YES
           bt-embarque:VISIBLE   IN FRAME f-menu = YES.

IF CAN-FIND(FIRST usuar_grp_usuar WHERE
                 (usuar_grp_usuar.cod_grp_usuar   = "LRE"          OR 
                  usuar_grp_usuar.cod_grp_usuar   = "LBA")         AND
                  usuar_grp_usuar.cod_usuario     = c-seg-usuario) THEN
    ASSIGN bt-reporte-fabrica:SENSITIVE IN FRAME f-menu = YES
           bt-reporte-fabrica:VISIBLE   IN FRAME f-menu = YES.

IF CAN-FIND(FIRST usuar_grp_usuar WHERE
                  usuar_grp_usuar.cod_grp_usuar   = "LBA"          AND
                  usuar_grp_usuar.cod_usuario     = c-seg-usuario) THEN
    ASSIGN bt-cancela-separ:SENSITIVE IN FRAME f-separa-item = YES
           bt-cancela-separ:VISIBLE   IN FRAME f-separa-item = YES.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-cria-tt-requi C-Win 
PROCEDURE pi-cria-tt-requi :
/*-------------------------------------------------------------------------------------
  Purpose:
    Notes: Correá∆o: Vitor Ribeiro.
             - Regra Flex°vel PRP: Pedidos PRP consomem preferencialmente da "SEPARACAO_PRP" 
               e dep¢sito PRP, mas ficam abertos a usar os demais dep¢sitos.
             - Regra Filial: Se o emitente do pedido for "1" ou "28991", N«O Ç PRP e consome
               da "RESERVA_ORDEM", travando uso do PRP.
-------------------------------------------------------------------------------------*/

DEF VAR c-erro        AS CHAR NO-UNDO.
DEF VAR c-texto       AS CHAR NO-UNDO.
DEF VAR c-cod-depos   AS CHAR NO-UNDO.
DEF VAR c-cod-localiz AS CHAR NO-UNDO.
DEF VAR d-quant-a-req AS DEC  NO-UNDO.
DEF VAR d-requi-saldo AS DEC  NO-UNDO.
DEF VAR l-aloc-req    AS LOG  NO-UNDO.
DEF VAR c-lista-prp   AS CHAR NO-UNDO INITIAL "01,02,03,04,05,42,43,44,45,46,87,88,20,24,21,22,23,25,26,77,28,29".
DEF VAR l-pedido-prp  AS LOG  NO-UNDO INITIAL NO.
DEF VAR l-pedido-filial AS LOG NO-UNDO INITIAL NO.

IF ord-prod.nr-pedido <> "" THEN DO:
    FIND FIRST ped-venda WHERE ped-venda.nome-abrev = ord-prod.nome-abrev
                           AND ped-venda.nr-pedcli  = ord-prod.nr-pedido NO-LOCK NO-ERROR.
    IF AVAIL ped-venda THEN DO:
        IF CAN-DO(c-lista-prp, STRING(ped-venda.tp-pedido)) THEN 
            ASSIGN l-pedido-prp = YES.
            
        /* Trava da Empresa/Filial */
        IF ped-venda.cod-emitente = 1 OR ped-venda.cod-emitente = 28991 THEN 
            ASSIGN l-pedido-filial = YES
                   l-pedido-prp    = NO.
    END.
END.

create ttParam.
assign ttParam.nr-ord-produ = ord-prod.nr-ord-prod
       ttParam.data-requis  = TODAY
       ttParam.deleta-erros = true
       ttParam.ver-dt-saida = false
       ttParam.prog-orig    = ?.

find first item where item.it-codigo = reservas.it-codigo no-lock no-error.

FOR FIRST item-uni-estab WHERE
          item-uni-estab.it-codigo   = reservas.it-codigo AND
          item-uni-estab.cod-estabel = ord-prod.cod-estabel  NO-LOCK:
END.

ASSIGN d-requi-saldo = d-requisitar.

IF l-pedido-prp = YES THEN DO:
    ASSIGN c-cod-depos   = "PRP"
           c-cod-localiz = "SEPARACAO_PRP".
END.
ELSE DO:
    ASSIGN c-cod-depos   = "PRO"
           c-cod-localiz = "RESERVA_ORDEM".
END.

IF CAN-FIND (FIRST aloca-reserva WHERE
                   aloca-reserva.nr-ord-prod = reservas.nr-ord-prod AND
                   aloca-reserva.it-codigo   = reservas.it-codigo)  THEN DO:
                   
    FOR EACH aloca-reserva WHERE
             aloca-reserva.nr-ord-prod = reservas.nr-ord-prod AND
             aloca-reserva.it-codigo   = reservas.it-codigo   AND 
             aloca-reserva.item-pai    = reservas.item-pai    AND 
             aloca-reserva.cod-depos   = c-cod-depos          AND 
             aloca-reserva.cod-localiz = c-cod-localiz        AND
             aloca-reserva.quant-aloc  > 0                    NO-LOCK:
             
        IF d-requi-saldo > aloca-reserva.quant-aloc THEN
            ASSIGN d-quant-a-req = aloca-reserva.quant-aloc
                   d-requi-saldo = d-requi-saldo - aloca-reserva.quant-aloc.
        ELSE
            ASSIGN d-quant-a-req = d-requi-saldo
                   d-requi-saldo = 0.
               
        CREATE ttReqOrd.
        ASSIGN ttReqOrd.dt-saida           = TODAY
               ttReqOrd.tipo-trans         = 1
               ttReqOrd.nr-ord-produ       = reservas.nr-ord-prod
               ttReqOrd.item-pai           = reservas.item-pai
               ttReqOrd.cod-roteiro        = reservas.cod-roteiro
               ttReqOrd.op-codigo          = reservas.op-codigo
               ttReqOrd.it-codigo          = reservas.it-codigo
               ttReqOrd.cod-refer          = reservas.cod-refer
               ttReqOrd.cod-estabel        = ord-prod.cod-estabel
               ttReqOrd.cod-depos          = CAPS(c-cod-depos)
               ttReqOrd.cod-localiz        = CAPS(c-cod-localiz)
               ttReqOrd.lote-serie         = IF aloca-reserva.lote = ? THEN "" ELSE aloca-reserva.lote
               ttReqOrd.log-requisitado    = ?
               ttReqOrd.alternativo-de     = ""
               ttReqOrd.cod-refer          = ""
               ttReqOrd.qtd-requisitd-lote = d-quant-a-req
               ttReqOrd.qt-requis          = d-quant-a-req
               ttReqOrd.qt-aloc            = d-quant-a-req
               ttReqOrd.qt-aloc-lote       = d-quant-a-req.
               
        CREATE tt-requis.
        ASSIGN tt-requis.cod-versao-integracao  = 001
               tt-requis.tipo-trans             = ttReqOrd.tipo-trans
               tt-requis.nr-ord-prod            = ttReqOrd.nr-ord-produ
               tt-requis.procura-saldos         = TRUE
               tt-requis.carrega-reservas       = TRUE
               tt-requis.prog-seg               = "ESFT4004":U
               tt-requis.nro-docto              = STRING(ttReqOrd.nr-ord-produ) 
               tt-requis.serie-docto            = "".
               
        IF d-requi-saldo <= 0 THEN DO:
            l-aloc-req = YES.
            LEAVE.
        END.
                           
    END.                        
END.

IF d-requi-saldo > 0 THEN DO:                  

    FOR FIRST saldo-estoq WHERE
              saldo-estoq.it-codigo   = reservas.it-codigo AND
              saldo-estoq.cod-depos   = c-cod-depos        AND
              saldo-estoq.cod-localiz = c-cod-localiz      AND
              saldo-estoq.qtidade-atu - saldo-estoq.qt-alocada - saldo-estoq.qt-aloc-prod - saldo-estoq.qt-aloc-ped > 0 NO-LOCK:
   
        IF d-requi-saldo > saldo-estoq.qtidade-atu - saldo-estoq.qt-alocada - saldo-estoq.qt-aloc-prod - saldo-estoq.qt-aloc-ped THEN
            ASSIGN d-quant-a-req = saldo-estoq.qtidade-atu - saldo-estoq.qt-alocada - saldo-estoq.qt-aloc-prod - saldo-estoq.qt-aloc-ped
                   d-requi-saldo = d-requi-saldo - (saldo-estoq.qtidade-atu - saldo-estoq.qt-alocada - saldo-estoq.qt-aloc-prod - saldo-estoq.qt-aloc-ped).
        ELSE
            ASSIGN d-quant-a-req = d-requi-saldo
                   d-requi-saldo = 0.
                   
        FIND FIRST ttReqOrd WHERE
                   ttReqOrd.nr-ord-produ = reservas.nr-ord-prod  AND
                   ttReqOrd.item-pai     = reservas.item-pai     AND
                   ttReqOrd.cod-estabel  = ord-prod.cod-estabel  AND
                   ttReqOrd.cod-depos    = c-cod-depos           AND
                   ttReqOrd.cod-localiz  = c-cod-localiz         AND
                   ttReqOrd.it-codigo    = reservas.it-codigo    NO-ERROR.
        IF AVAIL ttReqOrd THEN DO:
            ASSIGN ttReqOrd.qtd-requisitd-lote = ttReqOrd.qtd-requisitd-lote + d-quant-a-req
                   ttReqOrd.qt-requis          = ttReqOrd.qt-requis          + d-quant-a-req.
        END.
        ELSE DO:
            CREATE ttReqOrd.
            ASSIGN ttReqOrd.dt-saida           = TODAY
                   ttReqOrd.it-codigo          = reservas.it-codigo
                   ttReqOrd.cod-depos          = CAPS(c-cod-depos)
                   ttReqOrd.lote-serie         = IF saldo-estoq.lote = ? THEN "" ELSE saldo-estoq.lote 
                   ttReqOrd.cod-localiz        = CAPS(c-cod-localiz)
                   ttReqOrd.tipo-trans         = 1
                   ttReqOrd.nr-ord-produ       = reservas.nr-ord-prod
                   ttReqOrd.item-pai           = reservas.item-pai
                   ttReqOrd.cod-roteiro        = reservas.cod-roteiro
                   ttReqOrd.op-codigo          = reservas.op-codigo
                   ttReqOrd.cod-estabel        = ord-prod.cod-estabel
                   ttReqOrd.log-requisitado    = ?
                   ttReqOrd.alternativo-de     = ""
                   ttReqOrd.cod-refer          = ""
                   ttReqOrd.qtd-requisitd-lote = d-quant-a-req
                   ttReqOrd.qt-requis          = d-quant-a-req.
                   
            CREATE tt-requis.
            ASSIGN tt-requis.cod-versao-integracao  = 001
                   tt-requis.tipo-trans             = ttReqOrd.tipo-trans
                   tt-requis.nr-ord-prod            = ttReqOrd.nr-ord-produ
                   tt-requis.procura-saldos         = TRUE
                   tt-requis.carrega-reservas       = TRUE
                   tt-requis.prog-seg               = "ESFT4004":U
                   tt-requis.nro-docto              = STRING(ttReqOrd.nr-ord-produ) 
                   tt-requis.serie-docto            = "".
        END.
        
        IF d-requi-saldo <= 0 THEN DO:
            l-aloc-req = YES.
        END.
    END.
END.

/* ---------------------------------------------------------------------------------------------- */
/* NOVO FALLBACK FLEX÷VEL: Pedidos PRP buscam em outros dep¢sitos de saldo livre. Filial trava.   */
IF d-requi-saldo > 0 THEN DO:
    FOR FIRST saldo-estoq WHERE
              saldo-estoq.it-codigo   = reservas.it-codigo AND
              (saldo-estoq.cod-localiz = "" OR saldo-estoq.cod-localiz = " " OR saldo-estoq.cod-localiz = ?) AND
              saldo-estoq.qtidade-atu > 0 AND
              saldo-estoq.cod-depos <> "CQ" AND
              (l-pedido-filial = NO OR saldo-estoq.cod-depos <> "PRP") AND 
              (l-pedido-prp = YES OR saldo-estoq.cod-depos <> "PRP") NO-LOCK:

        IF d-requi-saldo > saldo-estoq.qtidade-atu THEN
            ASSIGN d-quant-a-req = saldo-estoq.qtidade-atu
                   d-requi-saldo = d-requi-saldo - saldo-estoq.qtidade-atu.
        ELSE
            ASSIGN d-quant-a-req = d-requi-saldo
                   d-requi-saldo = 0.

        CREATE ttReqOrd.
        ASSIGN ttReqOrd.dt-saida           = TODAY
               ttReqOrd.it-codigo          = reservas.it-codigo
               ttReqOrd.cod-depos          = CAPS(saldo-estoq.cod-depos) 
               ttReqOrd.lote-serie         = IF saldo-estoq.lote = ? THEN "" ELSE saldo-estoq.lote 
               ttReqOrd.cod-localiz        = CAPS(saldo-estoq.cod-localiz)
               ttReqOrd.tipo-trans         = 1
               ttReqOrd.nr-ord-produ       = reservas.nr-ord-prod
               ttReqOrd.item-pai           = reservas.item-pai
               ttReqOrd.cod-roteiro        = reservas.cod-roteiro
               ttReqOrd.op-codigo          = reservas.op-codigo
               ttReqOrd.cod-estabel        = ord-prod.cod-estabel
               ttReqOrd.log-requisitado    = ?
               ttReqOrd.alternativo-de     = ""
               ttReqOrd.cod-refer          = ""
               ttReqOrd.qtd-requisitd-lote = d-quant-a-req
               ttReqOrd.qt-requis          = d-quant-a-req.
               
        CREATE tt-requis.
        ASSIGN tt-requis.cod-versao-integracao  = 001
               tt-requis.tipo-trans             = ttReqOrd.tipo-trans
               tt-requis.nr-ord-prod            = ttReqOrd.nr-ord-produ
               tt-requis.procura-saldos         = TRUE
               tt-requis.carrega-reservas       = TRUE
               tt-requis.prog-seg               = "ESFT4004":U
               tt-requis.nro-docto              = STRING(ttReqOrd.nr-ord-produ) 
               tt-requis.serie-docto            = "".
               
        IF d-requi-saldo <= 0 THEN DO:
            l-aloc-req = YES.
        END.
    END.
END.
/* ---------------------------------------------------------------------------------------------- */

IF l-aloc-req = NO THEN DO:
    RUN pi-finalizar IN h-acomp.
    
    RUN esp/ut-msgs.p (INPUT 1, 0, 
                       INPUT "Atená∆o: Este item n∆o possui saldo suficiente em [" + c-cod-localiz + "]"). 
    RETURN "NOK".
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-desaloca-embarq C-Win 
PROCEDURE pi-desaloca-embarq :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
/*
/*definicao de variaveis*/
DEFINE VARIABLE h-aloc      AS HANDLE   NO-UNDO.

/* ***** Desalocaªío para pedidos calsse maior que 1 ***** */
EMPTY TEMP-TABLE tt-api-param.
EMPTY TEMP-TABLE tt-aloc-ped-venda.
EMPTY TEMP-TABLE tt-aloc-ped-ent.
EMPTY TEMP-TABLE tt-erro.

RUN pdp/pdapi002.p PERSISTENT SET h-aloc.  

/*FOR FIRST ped-item OF b-es-ped-item-fat EXCLUSIVE-LOCK,
FIRST ped-venda OF ped-item NO-LOCK,
EACH ped-ent OF ped-item EXCLUSIVE-LOCK,
FIRST emitente where 
      emitente.nome-abrev = ped-ent.nome-abrev NO-LOCK:*/

    CREATE tt-api-param.
    ASSIGN tt-api-param.alocacao-pedidos = 3 /* 1-Mantem 2-Aloca 3-Desaloca */
           tt-api-param.l-acomp          = VALID-HANDLE(h-acomp)
           tt-api-param.h-acomp          = h-acomp.

    CREATE tt-aloc-ped-venda.
    
    ASSIGN tt-aloc-ped-venda.i-sequen   = 1
           tt-aloc-ped-venda.nome-abrev = ped-ent.nome-abrev
           tt-aloc-ped-venda.nr-pedcli  = ped-ent.nr-pedcli.
    
    CREATE tt-aloc-ped-ent.
    ASSIGN tt-aloc-ped-ent.nome-abrev   = ped-ent.nome-abrev
           tt-aloc-ped-ent.nr-pedcli    = ped-ent.nr-pedcli
           tt-aloc-ped-ent.nr-sequencia = ped-ent.nr-sequencia
           tt-aloc-ped-ent.it-codigo    = ped-ent.it-codigo
           tt-aloc-ped-ent.cod-refer    = ped-ent.cod-refer
           tt-aloc-ped-ent.nr-entrega   = ped-ent.nr-entrega
           tt-aloc-ped-ent.qt-a-alocar  = es-ped-item-separ.qt-separada.

    IF CAN-FIND (FIRST tt-aloc-ped-ent) THEN
        RUN pi-alocacao IN h-aloc (INPUT 1,
                                   INPUT TABLE tt-api-param,
                                   INPUT TABLE tt-aloc-ped-venda,
                                   INPUT TABLE tt-aloc-ped-ent,
                                   OUTPUT TABLE tt-erro).

    DELETE PROCEDURE h-aloc.

    IF CAN-FIND (FIRST tt-erro) THEN DO:

        FOR EACH tt-erro:

            RUN esp/ut-msgs.p (INPUT 1,                             
                               INPUT 0,                                  
                               INPUT "Erro Desaloca Embarque: " + STRING(tt-erro.cd-erro) + "-" + tt-erro.mensagem ).

        END.

        RETURN 'NOK':U.

    END.

    /*
    IF NOT CAN-FIND (first ped-saldo
                     where ped-saldo.nome-abrev  = ped-ent.nome-abrev
                       and ped-saldo.nr-pedcli   = ped-ent.nr-pedcli
                       and ped-saldo.nr-seq-item = ped-ent.nr-sequencia
                       and ped-saldo.it-codigo   = ped-ent.it-codigo
                       and ped-saldo.cod-refer   = ped-ent.cod-refer
                       and ped-saldo.nr-entrega  = ped-ent.nr-entrega) THEN DO:

        RUN esp/ut-msgs.p (INPUT 1,                             
                           INPUT 0,                                  
                           INPUT "Erro Alocaá∆o: Pedido n∆o Alocado! Verifique o Saldo do Item").

        RETURN 'NOK':U.

    END.
    
END.
*/
*/
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-finaliza-embarq C-Win 
PROCEDURE pi-finaliza-embarq :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER b-tt-item-faturar FOR tt-item-faturar.

IF CAN-FIND (FIRST tt-it-pre-fat WHERE
                   tt-it-pre-fat.qt-a-alocar = 0) THEN DO:

    FOR EACH tt-it-pre-fat WHERE
             tt-it-pre-fat.qt-a-alocar = 0 NO-LOCK:

        RUN esp/ut-msgs.p (INPUT 1,                             
                           INPUT 0,                                  
                           INPUT 'Itens sem Quantidade' + '~~' + "Item: " + tt-it-pre-fat.it-codigo + " Seq. Pedido: " + STRING(tt-it-pre-fat.nr-sequencia)).

    END.

    RETURN "NOK".

END.

Run pi-recebe-tt-embarque   In h-api (Input Table tt-embarque).
run pi-trata-tt-embarque    in h-api (input 'MSG', input yes).
Run pi-devolve-tt-erro      In h-api (Output Table tt-erro-ftapi300).

IF CAN-FIND (FIRST tt-erro-ftapi300) THEN DO:

    FOR EACH tt-erro-ftapi300 NO-LOCK:

        RUN esp/ut-msgs.p (INPUT 1,                             
                           INPUT 0,                                  
                           INPUT 'Erro no Embarque!' + '~~ 01' + '(' + STRING(tt-erro-ftapi300.cd-erro) + ') - ' + tt-erro-ftapi300.mensagem).

    END.

    RETURN "NOK".

END.

FOR EACH tt-ped-ent WHERE tt-ped-ent.it-codigo = '36512153-5000':

    MESSAGE 
'nome-abrev   '        tt-ped-ent.nome-abrev   SKIP
'nr-pedcli    '       tt-ped-ent.nr-pedcli    SKIP
'nr-sequencia '       tt-ped-ent.nr-sequencia SKIP
'it-codigo    '       tt-ped-ent.it-codigo    SKIP
'cod-refer    '       tt-ped-ent.cod-refer    SKIP
'nr-entrega   '       tt-ped-ent.nr-entrega   SKIP
'dt-entrega   '       tt-ped-ent.dt-entrega  SKIP   
'qt-a-alocar  '       tt-ped-ent.qt-a-alocar  SKIP
'i-sequen     '       tt-ped-ent.i-sequen     SKIP
'cdd-embarq   '       tt-ped-ent.cdd-embarq  
        
        
        
    
        VIEW-AS ALERT-BOX INFORMATION BUTTONS OK. 
 
  //IF tt-ped-ent.it-codigo = '36512153-5000' THEN  DO:  
  
    DELETE tt-ped-ent. //qt-a-alocar = 0.0001
      
 



END.
     


RUN pi-gera-log-embarque.
run pi-recebe-tt-ped-ent    In h-api (Input Table tt-ped-ent).
run pi-devolve-tt-erro      In h-api (Output Table tt-erro-ftapi300).
IF CAN-FIND (FIRST tt-erro-ftapi300) THEN DO:

    FOR EACH tt-erro-ftapi300 NO-LOCK:

        RUN esp/ut-msgs.p (INPUT 1,                             
                           INPUT 0,                                  
                           INPUT 'Erro no Embarque!' + '~~ 02' + '(' + STRING(tt-erro-ftapi300.cd-erro) + ') - ' + tt-erro-ftapi300.mensagem).

    END.

    RETURN "NOK".

END.

IF CAN-FIND (FIRST tt-aloc-man) THEN DO:

    run pi-recebe-tt-aloc-man   in h-api (input table tt-aloc-man).

    run pi-devolve-tt-erro      In h-api (Output Table tt-erro-ftapi300).
    IF CAN-FIND (FIRST tt-erro-ftapi300) THEN DO:
    
        FOR EACH tt-erro-ftapi300 NO-LOCK:
    
            RUN esp/ut-msgs.p (INPUT 1,                             
                               INPUT 0,                                  
                               INPUT 'Erro no Embarque!' + '~~ 03' + '(' + STRING(tt-erro-ftapi300.cd-erro) + ') - ' + tt-erro-ftapi300.mensagem).
    
        END.
    
        RETURN "NOK".
    
    END.

END.



run pi-trata-tt-ped-ent     In h-api (Input YES).

run pi-devolve-tt-erro      In h-api (Output Table tt-erro-ftapi300).
IF CAN-FIND (FIRST tt-erro-ftapi300) THEN DO:

    FOR EACH tt-erro-ftapi300 NO-LOCK:

        RUN esp/ut-msgs.p (INPUT 1,                             
                           INPUT 0,                                  
                           INPUT 'Erro no Embarque!' + '~~ 04' + '(' + STRING(tt-erro-ftapi300.cd-erro) + ') - ' + tt-erro-ftapi300.mensagem).

    END.

    RETURN "NOK".

END.


IF CAN-FIND (FIRST tt-aloc-man) THEN DO:
    run pi-trata-tt-aloc-man    in h-api (input YES).

    run pi-devolve-tt-erro      In h-api (Output Table tt-erro-ftapi300).
    IF CAN-FIND (FIRST tt-erro-ftapi300) THEN DO:
    
        FOR EACH tt-erro-ftapi300 NO-LOCK:
    
            RUN esp/ut-msgs.p (INPUT 1,                             
                               INPUT 0,                                  
                               INPUT 'Erro no Embarque!' + '~~ 05' + '(' + STRING(tt-erro-ftapi300.cd-erro) + ') - ' + tt-erro-ftapi300.mensagem).
    
        END.
    
        RETURN "NOK".
    
    END.

END.

release res-cli.

find first res-cli
     where res-cli.cdd-embarq = i-cdd-embarq no-lock no-error.
if  available(res-cli) then do:

    run pi-recebe-tt-embarque in h-api   (input table tt-embarque).
    run pi-encerra-embarque   in h-api   (input yes).
    run pi-devolve-tt-erro    in h-api (output table tt-erro-ftapi300). 

END.

RELEASE saldo-estoq.

IF CAN-FIND (FIRST tt-erro-ftapi300) THEN DO:

    FOR EACH tt-erro-ftapi300 NO-LOCK:

        RUN esp/ut-msgs.p (INPUT 1,                             
                           INPUT 0,                                  
                           INPUT 'Erro no Embarque!' + '~~ 06' + '(' + STRING(tt-erro-ftapi300.cd-erro) + ') - ' + tt-erro-ftapi300.mensagem).

    END.

    UNDO, RETURN "NOK".

END.
ELSE DO:

    FIND FIRST embarque WHERE
               embarque.cdd-embarq = i-cdd-embarq NO-ERROR.
    
    IF AVAIL embarque THEN DO:
    
    
        ASSIGN embarque.peso-liq-tot = INT(tt-embarque.peso-liq-tot)
               embarque.peso-bru-tot = INT(tt-embarque.peso-bru-tot)
               embarque.volume       = tt-embarque.volume.
    
        FIND FIRST tt-volume-emb WHERE
                   tt-volume-emb.id-leitura <> 0 NO-LOCK NO-ERROR.
                   
        FIND FIRST es-embarque-fat WHERE
                   es-embarque-fat.cdd-embarq = embarque.cdd-embarq NO-ERROR.
        IF NOT AVAIL es-embarque-fat THEN DO:
        
            CREATE es-embarque-fat.
            ASSIGN es-embarque-fat.cdd-embarq = embarque.cdd-embarq.
                   
        END.
            
        BUFFER-COPY embarque except nr-embarque cdd-embarq TO es-embarque-fat.
        ASSIGN es-embarque-fat.nome-abrev    = tt-volume-emb.nome-abrev
               es-embarque-fat.nr-pedcli     = tt-volume-emb.nr-pedcli
               es-embarque-fat.nr-seq-embarq = es-pre-embarque-fat.nr-seq-embarq
               es-embarque-fat.cod-anexo     = tt-item-faturar.cod-anexo.

               
               
        FIND CURRENT es-pre-embarque-fat EXCLUSIVE-LOCK.

        ASSIGN es-pre-embarque-fat.situacao = 1.
        
        FIND CURRENT es-pre-embarque-fat NO-LOCK.        

        FOR EACH b-tt-item-faturar WHERE
                 b-tt-item-faturar.cod-anexo = tt-item-faturar.cod-anexo NO-LOCK,
            FIRST es-ped-item-embal WHERE
                  es-ped-item-embal.nome-abrev   = b-tt-item-faturar.nome-abrev   AND
                  es-ped-item-embal.nr-pedcli    = b-tt-item-faturar.nr-pedcli    AND
                  es-ped-item-embal.nr-embalagem = b-tt-item-faturar.nr-embalagem EXCLUSIVE-LOCK
            BREAK BY b-tt-item-faturar.nr-embalagem:

            IF FIRST-OF(b-tt-item-faturar.nr-embalagem) THEN DO:
            
                ASSIGN es-ped-item-embal.situacao      = 3
                       es-ped-item-embal.cdd-embarq    = es-embarque-fat.cdd-embarq
                       es-ped-item-embal.nr-seq-embarq = es-embarque-fat.nr-seq-embarq.
                       
                       
                FOR FIRST res-cli WHERE
                          res-cli.cdd-embarq = es-embarque-fat.cdd-embarq:

                    ASSIGN res-cli.peso-liq-tot = INT(tt-embarque.peso-liq-tot)
                           res-cli.peso-bru-tot = INT(tt-embarque.peso-bru-tot)
                           res-cli.volume       = tt-embarque.volume.
                          
                    FIND FIRST res-emb WHERE
                               res-emb.cdd-embarq = res-cli.cdd-embarq           AND
                               res-emb.nr-resumo  = res-cli.nr-resumo            AND
                               res-emb.sigla-emb  = es-ped-item-embal.espec-emb NO-ERROR.
                    IF NOT AVAIL res-emb THEN DO:
                    
                        CREATE res-emb.
                        ASSIGN res-emb.cdd-embarq = res-cli.cdd-embarq
                               res-emb.nr-resumo  = res-cli.nr-resumo
                               res-emb.sigla-emb  = es-ped-item-embal.espec-emb.
                               
                    END.
                    
                    FOR FIRST embalag WHERE
                              embalag.sigla-emb = es-ped-item-embal.espec-emb NO-LOCK:
                              
                        ASSIGN res-emb.desc-vol = embalag.descricao.
                        
                    END.
                    
                    ASSIGN res-emb.qt-volumes = res-emb.qt-volumes + 1.
                    
                END.                              

            END.

        END.
        
        RELEASE embarque.
        RELEASE res-cli.
        RELEASE res-emb.       
        
        RUN utp/ut-msgs.p (INPUT "show":U, 
                           INPUT 15825, 
                           INPUT 'Embarque!~~Embarque gerado com sucesso Nß ' +  STRING(i-cdd-embarq)).

        RETURN "OK".
    END.
    ELSE 
        RUN utp/ut-msgs.p (INPUT "show":U, 
                           INPUT 17006, 
                           INPUT "Embarque!~~Embarque n∆o gerado!").

END.

RELEASE es-pre-embarque-fat.
RELEASE es-ped-item-embal.
RELEASE es-embarque-fat.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-gera-embarq C-Win 
PROCEDURE pi-gera-embarq :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR i-seq          AS INT NO-UNDO.
DEF VAR qt-aloc-ant    AS DEC NO-UNDO.
DEF VAR qtd-a-locar    AS DEC NO-UNDO.
DEF VAR l-processado   AS LOG NO-UNDO.
DEF VAR qtd-locada     AS DEC NO-UNDO.
DEF VAR i-seq-embarq   AS INT NO-UNDO.
DEF VAR d-emb-peso-liq AS DEC NO-UNDO.
DEF VAR d-emb-peso-bru AS DEC NO-UNDO.
DEF VAR d-emb-cubagem  AS DEC NO-UNDO.
DEF VAR c-cod-depos    AS CHAR NO-UNDO.
DEF VAR c-cod-localiz  AS CHAR NO-UNDO.

DEF BUFFER b-es-embarque-fat FOR es-embarque-fat.
DEF BUFFER b-tt-volume-emb FOR tt-volume-emb.

run eqp/eqapi300.p persistent set h-api.

ASSIGN i-cdd-embarq = 0.

blk_embarque:
DO TRANS:
    DO ON QUIT UNDO blk_embarque, LEAVE:  /* ON QUIT E ON STOP FORÄAM O SERVIDOR A DESFAZER SE O SERVIDOR CAIR OU O USUµRIO PERDER A CONEX«O */
        DO ON STOP UNDO blk_embarque, LEAVE:
            DO ON ERROR UNDO blk_embarque, LEAVE:
    
                RUN pi-checa-anexo.
                IF RETURN-VALUE = "NOK" THEN
                    RETURN "NOK".
                    
                FOR EACH tt-item-faturar  NO-LOCK,
                    EACH es-ped-item-separ WHERE
                         es-ped-item-separ.nome-abrev   = tt-item-faturar.nome-abrev   AND
                         es-ped-item-separ.nr-pedcli    = tt-item-faturar.nr-pedcli    AND
                         es-ped-item-separ.nr-sequencia = tt-item-faturar.nr-sequencia AND
                         es-ped-item-separ.nr-embalagem = tt-item-faturar.nr-embalagem NO-LOCK,
                    FIRST ped-item WHERE
                          ped-item.nome-abrev   = es-ped-item-separ.nome-abrev   AND
                          ped-item.nr-pedcli    = es-ped-item-separ.nr-pedcli    AND
                          ped-item.nr-sequencia = es-ped-item-separ.nr-sequencia NO-LOCK,
                    FIRST ped-venda OF ped-item NO-LOCK,
                    FIRST ped-ent OF ped-item WHERE
                          ped-ent.nome-abrev    =  ped-item.nome-abrev
                    and   ped-ent.nr-pedcli     =  ped-item.nr-pedcli
                    and   ped-ent.nr-sequencia  =  ped-item.nr-sequencia
                    and   ped-ent.it-codigo     =  ped-item.it-codigo
                    and   ped-ent.cod-refer     =  ped-item.cod-refer
                    NO-LOCK
                    BREAK BY tt-item-faturar.cod-anexo
                          BY tt-item-faturar.nr-embalagem:
            
                    FOR FIRST ITEM WHERE
                              ITEM.it-codigo = ped-item.it-codigo EXCLUSIVE-LOCK:
            
                        item.ind-imp-desc = 4.
            
                    END.
            
                    RELEASE ITEM.
            
                    IF FIRST-OF(tt-item-faturar.cod-anexo) THEN DO:
            
                        empty temp-table tt-embarque.
                        empty temp-table tt-ped-ent.
                        empty temp-table tt-it-pre-fat.
                        empty temp-table tt-aloc-man.
                        empty temp-table tt-ped-venda.
            
                        //IF i-cdd-embarq = 0 THEN DO:
            
                        find last embarque no-lock no-error.
                        assign i-cdd-embarq = if available(embarque)
                                              then embarque.cdd-embarq + 1
                                              else 1.
            
                        /*END.
                        ELSE 
                            i-cdd-embarq = i-cdd-embarq + 1.*/
            
                        CREATE tt-embarque.
                        ASSIGN tt-embarque.cdd-embarq   = i-cdd-embarq
                               tt-embarque.cod-estabel  = ped-venda.cod-estabel
                               tt-embarque.dt-embarque  = TODAY
                               tt-embarque.identific    = c-seg-usuario
                               tt-embarque.cod-rota     = ""
                               tt-embarque.nome-transp  = es-pre-embarque-fat.nome-transp
                               tt-embarque.placa        = es-pre-embarque-fat.placa
                               tt-embarque.motorista    = es-pre-embarque-fat.motorista
                               tt-embarque.usuario      = c-seg-usuario
                               tt-embarque.i-sequen     = 1
                               tt-embarque.ind-oper     = 1
                               //tt-embarque.peso-liq-tot = d-emb-peso-liq                             
                               //tt-embarque.peso-bru-tot = d-emb-peso-bru
                               //tt-embarque.volume       = d-emb-cubagem
                               .
                                
                               
                    END.
                    
                    IF FIRST-OF(tt-item-faturar.nr-embalagem) THEN DO:
                    
                        FOR FIRST es-ped-item-embal WHERE
                                  es-ped-item-embal.nome-abrev   = es-ped-item-separ.nome-abrev   AND
                                  es-ped-item-embal.nr-pedcli    = es-ped-item-separ.nr-pedcli    AND
                                  es-ped-item-embal.nr-embalagem = es-ped-item-separ.nr-embalagem NO-LOCK:
              
                           ASSIGN tt-embarque.peso-liq-tot = tt-embarque.peso-liq-tot + es-ped-item-embal.peso-liq
                                  tt-embarque.peso-bru-tot = tt-embarque.peso-bru-tot + es-ped-item-embal.peso-bru
                                  tt-embarque.volume       = tt-embarque.volume  + ((es-ped-item-embal.comprimento / 1000) * (es-ped-item-embal.largura / 1000) * (es-ped-item-embal.altura / 1000)).
              
              
                        END.       
                        
                    END.
                    
                    FIND FIRST tt-ped-venda WHERE
                               tt-ped-venda.nome-abrev  = ped-venda.nome-abrev AND
                               tt-ped-venda.nr-pedcli   = ped-venda.nr-pedcli  NO-ERROR.
                    IF NOT AVAIL tt-ped-venda THEN DO:
                    
                        create tt-ped-venda.
                        assign tt-ped-venda.i-sequen    = 1
                               tt-ped-venda.cdd-embarq  = i-cdd-embarq
                               tt-ped-venda.nome-abrev  = ped-venda.nome-abrev
                               tt-ped-venda.nr-pedcli   = ped-venda.nr-pedcli
                               tt-ped-venda.ind-oper    = 1.
            
                    END.
            
                    find first tt-ped-ent where
                               tt-ped-ent.nome-abrev   = ped-ent.nome-abrev    and
                               tt-ped-ent.nr-pedcli    = ped-ent.nr-pedcli     and
                               tt-ped-ent.nr-sequencia = ped-ent.nr-sequencia  and
                               tt-ped-ent.it-codigo    = ped-ent.it-codigo     and
                               tt-ped-ent.cod-refer    = ped-ent.cod-refer     and
                               tt-ped-ent.nr-entrega   = ped-ent.nr-entrega    no-error.
                    if not avail tt-ped-ent then do:           
                               
                        CREATE tt-ped-ent.
                        ASSIGN tt-ped-ent.nome-abrev   = ped-ent.nome-abrev
                               tt-ped-ent.nr-pedcli    = ped-ent.nr-pedcli
                               tt-ped-ent.nr-sequencia = ped-ent.nr-sequencia
                               tt-ped-ent.it-codigo    = ped-ent.it-codigo
                               tt-ped-ent.cod-refer    = ped-ent.cod-refer
                               tt-ped-ent.nr-entrega   = ped-ent.nr-entrega
                               tt-ped-ent.i-sequen     = 1
                               tt-ped-ent.cdd-embarq   = i-cdd-embarq.
                               
                    end.
                    
                    ASSIGN tt-ped-ent.qt-a-alocar = tt-ped-ent.qt-a-alocar + es-ped-item-separ.qt-separada.
            
                    find first tt-it-pre-fat where
                               tt-it-pre-fat.nome-abrev   = ped-ent.nome-abrev    and
                               tt-it-pre-fat.nr-pedcli    = ped-ent.nr-pedcli     and   
                               tt-it-pre-fat.nr-sequencia = ped-ent.nr-sequencia  and   
                               tt-it-pre-fat.it-codigo    = ped-ent.it-codigo     and
                               tt-it-pre-fat.nr-entrega   = ped-ent.nr-entrega    no-error.
                    if not avail tt-it-pre-fat then do:            
            
                        CREATE tt-it-pre-fat.
                        ASSIGN tt-it-pre-fat.cdd-embarq   = i-cdd-embarq                
                               tt-it-pre-fat.nr-resumo    = 0    
                               tt-it-pre-fat.nome-abrev   = ped-ent.nome-abrev          
                               tt-it-pre-fat.nr-pedcli    = ped-ent.nr-pedcli           
                               tt-it-pre-fat.nr-sequencia = ped-ent.nr-sequencia        
                               tt-it-pre-fat.it-codigo    = ped-ent.it-codigo           
                               tt-it-pre-fat.i-sequen     = i-seq
                               tt-it-pre-fat.nr-entrega   = ped-ent.nr-entrega.
                               
                    end.
            
                    assign tt-it-pre-fat.qt-a-alocar = tt-it-pre-fat.qt-a-alocar + es-ped-item-separ.qt-separada.
            
                    FOR FIRST item WHERE
                              item.it-codigo = ped-ent.it-codigo NO-LOCK:
                              
                        ASSIGN c-cod-depos   = item.deposito-pad
                               c-cod-localiz = item.cod-localiz.                  
                              
                    END.
                    
                    FOR FIRST item-uni-estab WHERE
                              item-uni-estab.it-codigo   = ped-ent.it-codigo     AND
                              item-uni-estab.cod-estabel = ped-venda.cod-estabel NO-LOCK:
                              
                        ASSIGN c-cod-depos   = item-uni-estab.deposito-pad
                               c-cod-localiz = item-uni-estab.cod-localiz.                  
                              
                    END.
            
                    FIND first ped-saldo
                         where ped-saldo.nome-abrev  = ped-ent.nome-abrev
                           and ped-saldo.nr-pedcli   = ped-ent.nr-pedcli
                           and ped-saldo.nr-seq-item = ped-ent.nr-sequencia
                           and ped-saldo.it-codigo   = ped-ent.it-codigo
                           and ped-saldo.cod-refer   = ped-ent.cod-refer
                           and ped-saldo.nr-entrega  = ped-ent.nr-entrega
                        NO-LOCK NO-ERROR.
            
                    IF NOT AVAIL ped-saldo THEN DO:
                    
                        FIND FIRST saldo-estoq WHERE
                                   saldo-estoq.it-codigo   = ped-ent.it-codigo AND
                                   saldo-estoq.cod-depos   = c-cod-depos       AND
                                   saldo-estoq.cod-localiz = c-cod-localiz     AND
                                   saldo-estoq.qtidade-atu - saldo-estoq.qt-alocada - saldo-estoq.qt-aloc-prod - saldo-estoq.qt-aloc-ped >= es-ped-item-separ.qt-separada NO-LOCK NO-ERROR.
                        IF NOT AVAIL saldo-estoq THEN DO:
                          
                            FOR EACH deposito WHERE
                                     deposito.cons-saldo = YES NO-LOCK,
                                FIRST saldo-estoq WHERE
                                      saldo-estoq.it-codigo   = ped-ent.it-codigo AND
                                      saldo-estoq.cod-depos   = deposito.cod-depos AND
                                      saldo-estoq.qtidade-atu - saldo-estoq.qt-alocada - saldo-estoq.qt-aloc-prod - saldo-estoq.qt-aloc-ped >= es-ped-item-separ.qt-separada NO-LOCK:
                                        
                                ASSIGN c-cod-depos   = saldo-estoq.cod-depos
                                       c-cod-localiz = saldo-estoq.cod-localiz.
                                  
                            END.
                          
                        END.
                
                        find first tt-aloc-man where
                                   tt-aloc-man.nome-abrev   = ped-ent.nome-abrev           and  
                                   tt-aloc-man.nr-pedcli    = ped-ent.nr-pedcli            and
                                   tt-aloc-man.nr-sequencia = ped-ent.nr-sequencia         and
                                   tt-aloc-man.it-codigo    = ped-ent.it-codigo            and
                                   tt-aloc-man.nr-entrega   = ped-ent.nr-entrega           and 
                                   tt-aloc-man.cod-estabel  = ped-venda.cod-estabel        and
                                   tt-aloc-man.cod-depos    = c-cod-depos                  and
                                   tt-aloc-man.cod-localiz  = c-cod-localiz                no-error.
                        if not avail tt-aloc-man then do:           
                                                    
                            CREATE tt-aloc-man.
                            ASSIGN tt-aloc-man.cdd-embarq   = i-cdd-embarq
                                   tt-aloc-man.nr-resumo    = 0
                                   tt-aloc-man.nome-abrev   = ped-ent.nome-abrev  
                                   tt-aloc-man.nr-pedcli    = ped-ent.nr-pedcli   
                                   tt-aloc-man.nr-sequencia = ped-ent.nr-sequencia
                                   tt-aloc-man.it-codigo    = ped-ent.it-codigo   
                                   tt-aloc-man.cod-estabel  = ped-venda.cod-estabel
                                   tt-aloc-man.cod-depos    = c-cod-depos
                                   tt-aloc-man.cod-localiz  = c-cod-localiz
                                   tt-aloc-man.i-sequen     = 1
                                   tt-aloc-man.nr-entrega   = ped-ent.nr-entrega.
                                   
                        end.
                        
                        assign tt-aloc-man.qt-a-alocar = tt-aloc-man.qt-a-alocar + es-ped-item-separ.qt-separada.           
            
                    END.
            
                    IF LAST-OF(tt-item-faturar.cod-anexo) THEN DO:
                    
                        RUN pi-finaliza-embarq.
                        
                        IF RETURN-VALUE = "NOK" THEN DO:
                        
                            UNDO blk_embarque, LEAVE. /* DESFAZ A TRANSAÄ«O (ROLLBACK) e o LEAVE faz pular para o final, n∆o use RETURN */
                        END.    
            
                    END.
            
                END.
                
            END.
            
        END.            
                
    END.                

END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-gera-log-embarque C-Win 
PROCEDURE pi-gera-log-embarque :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

    output to value("c:\temp\tt-volume-" + string(i-cdd-embarq) + ".csv").    
    for each tt-volume:
        export delimiter ";" tt-volume.
    end.    
    output close.    
    
    output to value("c:\temp\tt-ped-venda-" + string(i-cdd-embarq) + ".csv").
    
    for each tt-ped-venda:
        export delimiter ";" tt-ped-venda.
    end.
    
    output close.
    
    output to value("c:\temp\tt-ped-ent-" + string(i-cdd-embarq) + ".csv").
    
    for each tt-ped-ent:
        export delimiter ";" tt-ped-ent.
    end.
    
    output close.
    
    output to value("c:\temp\tt-it-pre-fat-" + string(i-cdd-embarq) + ".csv").
    
    for each tt-it-pre-fat:
        export delimiter ";" tt-it-pre-fat.
    end.
    
    output close.
    
    output to value("c:\temp\tt-aloc-man-" + string(i-cdd-embarq) + ".csv").
    
    PUT "cdd-embarq;nr-resumo;nome-abrev;nr-pedcli;nr-sequencia;it-codigo;cod-estabel;cod-depos;cod-localiz;lote;cod-refer;qt-a-alocar;i-sequen;nr-entrega" skip.
    
    for each tt-aloc-man:
        export delimiter ";" tt-aloc-man.
    end.
    
    output close.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-grava-inv C-Win 
PROCEDURE pi-grava-inv :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FIND FIRST inventario where 
           inventario.nr-ficha  = INPUT FRAME f-inventario fi-inv-ficha AND
           inventario.it-codigo = INPUT FRAME f-inventario fi-inv-item  AND
           inventario.dt-saldo  = INPUT FRAME f-inventario fi-inv-dt    NO-ERROR.

if INPUT FRAME f-inventario fi-inv-sel = 1 then
   if inventario.val-apurado[1] = ? then
      assign inventario.val-apurado[1]      = INPUT FRAME f-inventario fi-inv-qde
             inventario.cod-confte-contag-1 = INPUT FRAME f-inventario fi-inv-usuar.       
   else    
      assign inventario.val-apurado[1]      = inventario.val-apurado[1] + INPUT FRAME f-inventario fi-inv-qde
             inventario.cod-confte-contag-1 = INPUT FRAME f-inventario fi-inv-usuar.       
else       
if INPUT FRAME f-inventario fi-inv-sel = 2 then
   if inventario.val-apurado[2] = ? then
      assign inventario.val-apurado[2]      = INPUT FRAME f-inventario fi-inv-qde
             inventario.cod-confte-contag-2 = INPUT FRAME f-inventario fi-inv-usuar.       
   else    
      assign inventario.val-apurado[2]      = inventario.val-apurado[2] + INPUT FRAME f-inventario fi-inv-qde
             inventario.cod-confte-contag-2 = INPUT FRAME f-inventario fi-inv-usuar.       
else       
   if inventario.val-apurado[3] = ? then
      assign inventario.val-apurado[3]      = INPUT FRAME f-inventario fi-inv-qde
             inventario.cod-confte-contag-3 = INPUT FRAME f-inventario fi-inv-usuar.       
   else    
      assign inventario.val-apurado[3]      = inventario.val-apurado[3] + INPUT FRAME f-inventario fi-inv-qde
             inventario.cod-confte-contag-3 = INPUT FRAME f-inventario fi-inv-usuar.       

FIND FIRST es-inventario WHERE
           es-inventario.nr-ficha    = inventario.nr-ficha                 and
           es-inventario.dt-saldo    = inventario.dt-saldo                 and
           es-inventario.it-codigo   = inventario.it-codigo                and
           es-inventario.cod-localiz = INPUT FRAME f-inventario fi-inv-loc no-error.

if avail es-inventario then do:

    if INPUT FRAME f-inventario fi-inv-sel = 1 then
        assign es-inventario.qde-apurada[1] = IF es-inventario.qde-apurada[1] = ? THEN INPUT FRAME f-inventario fi-inv-qde ELSE es-inventario.qde-apurada[1] + INPUT FRAME f-inventario fi-inv-qde
               es-inventario.usuario[1]     = c-seg-usuario.
    else       
    if INPUT FRAME f-inventario fi-inv-sel = 2 then
        assign es-inventario.qde-apurada[2] = IF es-inventario.qde-apurada[2] = ? THEN INPUT FRAME f-inventario fi-inv-qde ELSE es-inventario.qde-apurada[2] + INPUT FRAME f-inventario fi-inv-qde
               es-inventario.usuario[2]     = c-seg-usuario.
    else       
        assign es-inventario.qde-apurada[3] = IF es-inventario.qde-apurada[3] = ? THEN INPUT FRAME f-inventario fi-inv-qde ELSE es-inventario.qde-apurada[3] + INPUT FRAME f-inventario fi-inv-qde
               es-inventario.usuario[3]     = c-seg-usuario.

end.
else do:

    create es-inventario.  
    assign es-inventario.nr-ficha    = inventario.nr-ficha
           es-inventario.dt-saldo    = inventario.dt-saldo
           es-inventario.it-codigo   = inventario.it-codigo
           es-inventario.cod-localiz = INPUT FRAME f-inventario fi-inv-loc
           es-inventario.analise     = "Sim".
                
    if INPUT FRAME f-inventario fi-inv-sel = 1 then
        assign es-inventario.qde-apurada[1] = INPUT FRAME f-inventario fi-inv-qde
               es-inventario.usuario[1]     = c-seg-usuario.
    else       
    if INPUT FRAME f-inventario fi-inv-sel = 2 then
        assign es-inventario.qde-apurada[2] = INPUT FRAME f-inventario fi-inv-qde
               es-inventario.usuario[2]     = c-seg-usuario.                
    else       
        assign es-inventario.qde-apurada[3] = INPUT FRAME f-inventario fi-inv-qde
               es-inventario.usuario[3]     = c-seg-usuario.

end.

if INPUT FRAME f-inventario fi-inv-sel = 1 and
   inventario.valor-contab             = 0 then do:

    assign v-saldo = 0.
    
    for each saldo-estoq
       where saldo-estoq.cod-estabel = INPUT FRAME f-inventario fi-inv-estab and
             saldo-estoq.it-codigo   = INPUT FRAME f-inventario fi-inv-item  and
             saldo-estoq.cod-depos   = INPUT FRAME f-inventario fi-inv-dep   /*and
             saldo-estoq.cod-local   = INPUT FRAME f-inventario fi-inv-local*/ NO-LOCK:
             
          assign v-saldo = v-saldo + saldo-estoq.qtidade-atu.
                   
    end.
          
    assign inventario.valor-contab = v-saldo.
               
end.        
   
if (inventario.val-apurado[1]  = inventario.val-apurado[2] OR
    inventario.val-apurado[3] <> ?)                        AND
    es-inventario.analise      = "N∆o"                     THEN
    assign inventario.situacao = 4.

message "*** Contagem Registrada ***   "         SKIP
  "Item: " INPUT FRAME f-inventario fi-inv-item  SKIP
  "Qtde: " INPUT FRAME f-inventario fi-inv-qde 
  view-as alert-box.
     
ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-inventario = "".
APPLY "entry":U TO fi-cod-barras IN FRAME f-inventario.
RETURN NO-APPLY.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-leitura-codigo-barra C-Win 
PROCEDURE pi-leitura-codigo-barra :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
ASSIGN i-volume        = 0
       c-nr-pedcli     = ""
       c-it-codigo-pai = ""
       c-nr-ord-prod   = ""
       i-nr-ord-prod   = 0.

IF c-cod-barra = "" THEN
    RETURN NO-APPLY.

IF c-cod-barra BEGINS "|" THEN DO:

    ASSIGN i-volume    = INT(ENTRY(2,c-cod-barra,"|")) NO-ERROR.
    
    ASSIGN c-nr-pedcli = ENTRY(3,c-cod-barra,"|") NO-ERROR.
    
    ASSIGN c-it-codigo-pai = ENTRY(4,c-cod-barra,"|") NO-ERROR.
    
    ASSIGN i-nr-ord-prod = INT(ENTRY(5,c-cod-barra,"|")) NO-ERROR.
    
    IF ERROR-STATUS:ERROR AND ERROR-STATUS:NUM-MESSAGES <> 0 THEN DO:
    
        ASSIGN c-cod-barra = "".
        RETURN NO-APPLY.
    
    END.

END.
ELSE DO:

    ASSIGN i-volume = INT(SUBSTRING(c-cod-barra,1,5)) NO-ERROR.
    
    ASSIGN c-nr-pedcli = SUBSTRING(c-cod-barra,6,INDEX(c-cod-barra," ")) NO-ERROR.
    
    ASSIGN c-it-codigo-pai = substring(c-cod-barra,18,INDEX(c-cod-barra,"V")) NO-ERROR.
    
    ASSIGN c-it-codigo-pai = SUBSTRING(c-it-codigo-pai,1,INDEX(c-it-codigo-pai," ")) NO-ERROR.
    
    ASSIGN c-nr-ord-prod = SUBSTRING(c-cod-barra,INDEX(c-cod-barra,c-it-codigo-pai),INDEX(c-cod-barra,"V")) NO-ERROR.
    
    ASSIGN c-nr-ord-prod = SUBSTRING(c-nr-ord-prod,INDEX(c-nr-ord-prod," "),INDEX(c-nr-ord-prod,"V")) NO-ERROR.
    
    ASSIGN i-nr-ord-prod = INT(SUBSTRING(c-nr-ord-prod,1,LENGTH(c-nr-ord-prod) - 1)) NO-ERROR.
    
    IF ERROR-STATUS:ERROR AND ERROR-STATUS:NUM-MESSAGES <> 0 THEN DO:
    
        ASSIGN c-cod-barra = "".
        RETURN NO-APPLY.
    
    END.
    
END.    

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-leitura-codigo-barra-emb C-Win 
PROCEDURE pi-leitura-codigo-barra-emb :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR i-id-leitura AS INT NO-UNDO.

DEF BUFFER b-es-pre-embarque-vol FOR es-pre-embarque-vol.

IF c-cod-barra = "" THEN
    RETURN NO-APPLY.


IF c-cod-barra BEGINS "|" THEN DO:

    ASSIGN i-volume    = INT(ENTRY(2,c-cod-barra,"|")) NO-ERROR.
    
    ASSIGN c-nr-pedcli = ENTRY(3,c-cod-barra,"|") NO-ERROR.
    
    ASSIGN c-it-codigo-pai = ENTRY(4,c-cod-barra,"|") NO-ERROR.
    
    ASSIGN i-nr-ord-prod = INT(ENTRY(5,c-cod-barra,"|")) NO-ERROR.
    
    IF ERROR-STATUS:ERROR AND ERROR-STATUS:NUM-MESSAGES <> 0 THEN DO:
    
        ASSIGN c-cod-barra = "".
        RETURN NO-APPLY.
    
    END.

END.
ELSE DO:

    ASSIGN i-volume = INT(SUBSTRING(c-cod-barra,1,5)) NO-ERROR.
    
    ASSIGN c-nr-pedcli = SUBSTRING(c-cod-barra,6,INDEX(c-cod-barra," ")) NO-ERROR.
    
    ASSIGN c-it-codigo-pai = substring(c-cod-barra,18,INDEX(c-cod-barra,"V")) NO-ERROR.
    
    ASSIGN c-it-codigo-pai = SUBSTRING(c-it-codigo-pai,1,INDEX(c-it-codigo-pai," ")) NO-ERROR.
    
    ASSIGN c-nr-ord-prod = SUBSTRING(c-cod-barra,INDEX(c-cod-barra,c-it-codigo-pai),INDEX(c-cod-barra,"V")) NO-ERROR.
    
    ASSIGN c-nr-ord-prod = SUBSTRING(c-nr-ord-prod,INDEX(c-nr-ord-prod," "),INDEX(c-nr-ord-prod,"V")) NO-ERROR.
    
    ASSIGN i-nr-ord-prod = INT(SUBSTRING(c-nr-ord-prod,1,LENGTH(c-nr-ord-prod) - 1)) NO-ERROR.
    
    IF ERROR-STATUS:ERROR AND ERROR-STATUS:NUM-MESSAGES <> 0 THEN DO:
    
        ASSIGN c-cod-barra = "".
        RETURN NO-APPLY.
    
    END.
    
END.

IF NOT CAN-FIND (FIRST tt-volume-emb WHERE
                       tt-volume-emb.nr-pedcli    = c-nr-pedcli AND
                       tt-volume-emb.nr-embalagem = i-volume)   THEN DO:

    RUN esp/ut-msgs.p (INPUT 1,                             
                       INPUT 0,                                  
                       INPUT "Pedido/Volume n∆o encontrado para esse Pedido!"). 
    APPLY 'entry' TO fi-cod-barras IN FRAME f-separa-ped.
    RETURN NO-APPLY.

END.

IF CAN-FIND (FIRST es-pre-embarque-vol WHERE 
                   es-pre-embarque-vol.nome-abrev   = es-pre-embarque-fat.nome-abrev AND
                   es-pre-embarque-vol.nr-pedcli    = es-pre-embarque-fat.nr-pedcli  AND
                   es-pre-embarque-vol.nr-embalagem = i-volume)                      THEN DO:

    RUN esp/ut-msgs.p (INPUT 1,                             
                       INPUT 0,                                  
                       INPUT "Volume j† lido!"). 
    APPLY 'entry' TO fi-cod-barras IN FRAME f-separa-ped.
    RETURN NO-APPLY.

END.

IF CAN-FIND (FIRST es-ped-item-embal WHERE
                   es-ped-item-embal.nome-abrev   = es-pre-embarque-fat.nome-abrev AND     
                   es-ped-item-embal.nr-pedcli    = es-pre-embarque-fat.nr-pedcli  AND     
                   es-ped-item-embal.nr-embalagem = i-volume                       AND
                   es-ped-item-embal.situacao     = 0)                             THEN DO:

    RUN esp/ut-msgs.p (INPUT 1,                             
                       INPUT 0,                                  
                       INPUT "Embalagem est† em separaá∆o n∆o Ç poss°vel Embarcar!!"). 
    APPLY 'entry' TO fi-cod-barras IN FRAME f-separa-ped.
    RETURN NO-APPLY.


END.

/*
IF CAN-FIND (FIRST es-ped-item-embal WHERE
                   es-ped-item-embal.nome-abrev   = es-pre-embarque-fat.nome-abrev AND     
                   es-ped-item-embal.nr-pedcli    = es-pre-embarque-fat.nr-pedcli  AND     
                   es-ped-item-embal.nr-embalagem = i-volume                       AND
                   es-ped-item-embal.situacao     = 3)                             THEN DO:

    RUN esp/ut-msgs.p (INPUT 1,                             
                       INPUT 0,                                  
                       INPUT "Embalagem j† Embarcada!!"). 
    APPLY 'entry' TO fi-cod-barras IN FRAME f-separa-ped.
    RETURN NO-APPLY.


END.
*/

ASSIGN i-id-leitura-emb = 0.

FOR EACH b-es-pre-embarque-vol WHERE 
         b-es-pre-embarque-vol.nome-abrev = es-pre-embarque-fat.nome-abrev AND
         b-es-pre-embarque-vol.nr-pedcli  = es-pre-embarque-fat.nr-pedcli  NO-LOCK
         BREAK BY b-es-pre-embarque-vol.id-leitura-emb:
         
         ASSIGN i-id-leitura-emb = b-es-pre-embarque-vol.id-leitura-emb.
         
END.

ASSIGN i-id-leitura-emb = i-id-leitura-emb + 1.

CREATE es-pre-embarque-vol.
ASSIGN es-pre-embarque-vol.nome-abrev     = es-pre-embarque-fat.nome-abrev
       es-pre-embarque-vol.nr-pedcli      = es-pre-embarque-fat.nr-pedcli
       es-pre-embarque-vol.nr-embalagem   = i-volume
       es-pre-embarque-vol.id-leitura-emb = i-id-leitura-emb
       es-pre-embarque-vol.nr-seq-embarq  = es-pre-embarque-fat.nr-seq-embarq.

MESSAGE "Volume: " + STRING(i-volume) + " Embarcado!"
    VIEW-AS ALERT-BOX INFO BUTTONS OK.

/*
FIND FIRST tt-volume-emb WHERE
           tt-volume-emb.nr-pedcli    = c-nr-pedcli AND
           tt-volume-emb.nr-embalagem = i-volume    NO-LOCK NO-ERROR.

IF AVAIL tt-volume-emb THEN
    ASSIGN tt-volume-emb.id-leitura = i-id-leitura-emb.
*/    

RUN pi-atualiza-embarq.
//{&OPEN-QUERY-br-volume-emb}
           
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-leitura-codigo-barra-it C-Win 
PROCEDURE pi-leitura-codigo-barra-it :
/*------------------------------------------------------------------------------
  Purpose:
    Notes: Acrescentado correá∆o para limpeza da vari†vel c-loc;
           08/07/26 - Vitor Ribeiro.
------------------------------------------------------------------------------*/
DEF VAR l-etiq-nova AS LOG NO-UNDO.

/* Limpa a vari†vel c-loc */
ASSIGN i-id-etiqueta = 0
       c-it-codigo   = ""
       c-quantidade  = ""
       d-quantidade  = 0
       c-loc         = "". 

IF c-cod-barra = "" THEN
    RETURN NO-APPLY.

IF INDEX(c-cod-barra,"|") > 0 THEN
    ASSIGN l-etiq-nova = YES.

ASSIGN c-cod-barra   = REPLACE(c-cod-barra,"      ","|") NO-ERROR.

ASSIGN i-id-etiqueta = INT(SUBSTRING(c-cod-barra,1,5)) NO-ERROR.

ASSIGN c-it-codigo   = SUBSTRING(ENTRY(1,c-cod-barra,"|"),6,16) NO-ERROR.

IF ERROR-STATUS:ERROR AND ERROR-STATUS:NUM-MESSAGES <> 0 THEN DO:

    ASSIGN c-cod-barra = "".
    RETURN NO-APPLY.

END.

ASSIGN c-quantidade  = REPLACE(ENTRY(2,c-cod-barra,"|"),".",",") NO-ERROR.

IF c-quantidade = "" THEN
    ASSIGN c-quantidade  = REPLACE(ENTRY(3,c-cod-barra,"|"),".",",") NO-ERROR.
    
IF c-quantidade = "" THEN
    MESSAGE "Erro na leitura da quantidade da etiqueta" VIEW-AS ALERT-BOX.    

IF l-etiq-nova THEN DO:

    d-quantidade = DEC(c-quantidade).
    
    /* Captura a localizaá∆o da nova etiqueta (Assumindo que ser† a Posiá∆o 4) */
    IF NUM-ENTRIES(c-cod-barra, "|") >= 4 THEN DO:
        ASSIGN c-loc = ENTRY(4, c-cod-barra, "|") NO-ERROR.
        IF ERROR-STATUS:ERROR THEN ASSIGN c-loc = "".
    END.

END.
ELSE DO:
    d-quantidade = DEC(SUBSTRING(c-quantidade,1,LENGTH(c-quantidade) - 1)).
END.
    
IF d-quantidade = 0 THEN
    MESSAGE "Erro na leitura da quantidade da etiqueta" VIEW-AS ALERT-BOX.    

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-leitura-codigo-barra-vol C-Win 
PROCEDURE pi-leitura-codigo-barra-vol :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
ASSIGN i-volume        = 0
       c-nr-pedcli     = ""
       c-it-codigo-pai = ""
       c-nr-ord-prod   = ""
       i-nr-ord-prod   = 0.

IF c-cod-barra BEGINS "|" THEN DO:

    ASSIGN i-volume    = INT(ENTRY(2,c-cod-barra,"|")) NO-ERROR.
    
    ASSIGN c-nr-pedcli = ENTRY(3,c-cod-barra,"|") NO-ERROR.
    
    ASSIGN c-it-codigo-pai = ENTRY(4,c-cod-barra,"|") NO-ERROR.
    
    ASSIGN i-nr-ord-prod = INT(ENTRY(5,c-cod-barra,"|")) NO-ERROR.
    
    IF ERROR-STATUS:ERROR AND ERROR-STATUS:NUM-MESSAGES <> 0 THEN DO:
    
        ASSIGN c-cod-barra = "".
        RETURN NO-APPLY.
    
    END.

END.
ELSE DO:

    ASSIGN i-volume = INT(SUBSTRING(c-cod-barra,1,5)) NO-ERROR.
    
    ASSIGN c-nr-pedcli = SUBSTRING(c-cod-barra,6,INDEX(c-cod-barra," ")) NO-ERROR.
    
    ASSIGN c-it-codigo-pai = substring(c-cod-barra,18,INDEX(c-cod-barra,"V")) NO-ERROR.
    
    ASSIGN c-it-codigo-pai = SUBSTRING(c-it-codigo-pai,1,INDEX(c-it-codigo-pai," ")) NO-ERROR.
    
    ASSIGN c-nr-ord-prod = SUBSTRING(c-cod-barra,INDEX(c-cod-barra,c-it-codigo-pai),INDEX(c-cod-barra,"V")) NO-ERROR.
    
    ASSIGN c-nr-ord-prod = SUBSTRING(c-nr-ord-prod,INDEX(c-nr-ord-prod," "),INDEX(c-nr-ord-prod,"V")) NO-ERROR.
    
    ASSIGN i-nr-ord-prod = INT(SUBSTRING(c-nr-ord-prod,1,LENGTH(c-nr-ord-prod) - 1)) NO-ERROR.
    
    IF ERROR-STATUS:ERROR AND ERROR-STATUS:NUM-MESSAGES <> 0 THEN DO:
    
        ASSIGN c-cod-barra = "".
        RETURN NO-APPLY.
    
    END.
    
END.    

FIND FIRST es-ped-item-fat WHERE
           es-ped-item-fat.nr-pedcli = c-nr-pedcli NO-LOCK NO-ERROR.
IF NOT AVAIL es-ped-item-fat AND 
   c-nr-pedcli <> ""         THEN DO:

    RUN esp/ut-msgs.p (INPUT 1,                             
                       INPUT 0,                                  
                       INPUT "N∆o encontrado Pedido para o C¢digo de Barras informado."). 
    APPLY 'entry' TO fi-cod-barras IN FRAME f-separa-ped.
    RETURN NO-APPLY.

END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-limpa-embaq C-Win 
PROCEDURE pi-limpa-embaq :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

ASSIGN 
    fi-cod-barras = "".

DISP
    fi-cod-barras 
WITH FRAME f-separa-item.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-limpa-embarq C-Win 
PROCEDURE pi-limpa-embarq :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

ASSIGN fi-nome-abrev    :SCREEN-VALUE IN FRAME f-cad-embarque = ""
       fi-transporte    :SCREEN-VALUE IN FRAME f-cad-embarque = ""
       fi-placa         :SCREEN-VALUE IN FRAME f-cad-embarque = ""
       fi-motorista     :SCREEN-VALUE IN FRAME f-cad-embarque = ""
       fi-pedido        :SCREEN-VALUE IN FRAME f-cad-embarque = "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-limpa-volume C-Win 
PROCEDURE pi-limpa-volume :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

ASSIGN fi-nr-embalagem:SCREEN-VALUE IN FRAME f-volume = ""
       fi-embalagem   :SCREEN-VALUE IN FRAME f-volume = ""
       cb-especie     :SCREEN-VALUE IN FRAME f-volume = "AM"
       fi-altura      :SCREEN-VALUE IN FRAME f-volume = ""
       fi-largura     :SCREEN-VALUE IN FRAME f-volume = ""
       fi-comprimento :SCREEN-VALUE IN FRAME f-volume = ""
       fi-peso        :SCREEN-VALUE IN FRAME f-volume = "".

EMPTY TEMP-TABLE tt-documento.
{&OPEN-QUERY-br-documento}


END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-menu C-Win 
PROCEDURE pi-menu :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

    APPLY "close":U TO THIS-PROCEDURE.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-processa-leitura-separa C-Win 
PROCEDURE pi-processa-leitura-separa :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

FIND FIRST es-ped-item-fat WHERE
           es-ped-item-fat.nr-pedcli = c-nr-pedcli NO-LOCK NO-ERROR.
IF NOT AVAIL es-ped-item-fat THEN DO:

    RUN esp/ut-msgs.p (INPUT 1,                             
                       INPUT 0,                                  
                       INPUT "N∆o encontrado Pedido para o C¢digo de Barras informado."). 
    APPLY 'entry' TO fi-cod-barras IN FRAME f-separa-ped.
    RETURN NO-APPLY.

END.

/*
FIND FIRST ped-venda WHERE 
           ped-venda.nome-abrev    = es-ped-item-fat.nome-abrev AND
           ped-venda.nr-pedcli     = es-ped-item-fat.nr-pedcli  AND
           ped-venda.cod-sit-aval <> 3                          NO-LOCK NO-ERROR.
IF AVAIL ped-venda THEN DO:

    RUN utp/ut-msgs.p (INPUT "show",
                       INPUT 17006, /*Erro*/
                       INPUT "Pedido n∆o aprovado n∆o pode ser Separado!").

    RETURN "NOK".

END.
*/

IF NOT can-find (first es-ped-item-fat WHERE
                       es-ped-item-fat.nr-pedcli = c-nr-pedcli and
                       es-ped-item-fat.liberado) THEN DO:

    RUN esp/ut-msgs.p (INPUT 1,                             
                        INPUT 0,                                  
                        INPUT "Pedido ainda n∆o Liberado para Separaá∆o."). 
    APPLY 'entry' TO fi-cod-barras IN FRAME f-separa-ped.
    RETURN NO-APPLY.

END.

IF CAN-FIND (FIRST es-ped-item-embal WHERE
                   es-ped-item-embal.nr-pedcli    = c-nr-pedcli AND
                   es-ped-item-embal.nr-embalagem = i-volume    AND
                   es-ped-item-embal.situacao     = 3)          THEN DO:

    RUN esp/ut-msgs.p (INPUT 1,                             
                       INPUT 0,                                  
                       INPUT "Embalagem j† embarcada, n∆o Ç poss°vel adicionar Item."). 
    APPLY 'entry' TO fi-cod-barras IN FRAME f-separa-ped.
    RETURN NO-APPLY.

END.


IF NOT CAN-FIND (FIRST es-ped-item-embal WHERE
                       es-ped-item-embal.nr-pedcli    = c-nr-pedcli AND
                       es-ped-item-embal.nr-embalagem = i-volume    AND 
                       es-ped-item-embal.cadastrado)                THEN DO:
                       
                 

    FRAME f-volume:MOVE-TO-TOP(). 
    FRAME f-volume:VISIBLE       = YES. 
    FRAME f-volume:SENSITIVE     = YES. 
    FRAME f-separa-ped:VISIBLE   = NO. 
    FRAME f-separa-ped:SENSITIVE = NO. 
    APPLY 'entry' TO fi-embalagem IN FRAME f-volume.
    ASSIGN fi-nr-embalagem :SCREEN-VALUE IN FRAME f-volume = STRING(i-volume)
           fi-nome-abrev   :SCREEN-VALUE IN FRAME f-separa-item = es-ped-item-fat.nome-abrev
           fi-nr-pedcli    :SCREEN-VALUE IN FRAME f-separa-item = es-ped-item-fat.nr-pedcli 
           fi-nr-ord-prod-2:SCREEN-VALUE IN FRAME f-separa-item = STRING(i-nr-ord-prod).
    
END.
ELSE DO:


    
    RUN pi-atualizar-ped.
    
    ASSIGN fi-volume       :SCREEN-VALUE IN FRAME f-separa-item = STRING(i-volume)
           fi-nome-abrev   :SCREEN-VALUE IN FRAME f-separa-item = es-ped-item-fat.nome-abrev
           fi-nr-pedcli    :SCREEN-VALUE IN FRAME f-separa-item = es-ped-item-fat.nr-pedcli 
           fi-nr-ord-prod-2:SCREEN-VALUE IN FRAME f-separa-item = STRING(i-nr-ord-prod).

    FRAME f-separa-item:MOVE-TO-TOP(). 
    FRAME f-separa-item:VISIBLE   = YES. 
    FRAME f-separa-item:SENSITIVE = YES. 
    FRAME f-separa-ped:VISIBLE    = NO. 
    FRAME f-separa-ped:SENSITIVE  = NO. 
    APPLY "entry":U TO fi-cod-barras IN FRAME f-separa-item.

END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-processa-leitura-vol C-Win 
PROCEDURE pi-processa-leitura-vol :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR i-emb-abertos   AS INT NO-UNDO.
DEF VAR i-nr-seq-embarq AS INT NO-UNDO.

IF c-nr-pedcli = "" THEN DO:

    FRAME f-cad-embarque:MOVE-TO-TOP(). 
    FRAME f-cad-embarque:VISIBLE     = YES. 
    FRAME f-cad-embarque:SENSITIVE   = YES. 
    FRAME f-busca-embarque:VISIBLE   = NO. 
    FRAME f-busca-embarque:SENSITIVE = NO. 
    APPLY 'entry' TO fi-pedido IN FRAME f-cad-embarque.

    RETURN.

END.

EMPTY TEMP-TABLE tt-embarq-abertos.

FOR EACH es-pre-embarque-fat WHERE
         es-pre-embarque-fat.nr-pedcli = c-nr-pedcli NO-LOCK:
         
    release pre-fatur.
    
    FOR EACH es-embarque-fat WHERE
             es-embarque-fat.nome-abrev    =  es-pre-embarque-fat.nome-abrev    AND 
             es-embarque-fat.nr-pedcli     =  es-pre-embarque-fat.nr-pedcli     AND 
             es-embarque-fat.nr-seq-embarq =  es-pre-embarque-fat.nr-seq-embarq NO-LOCK,
        FIRST embarque WHERE
              embarque.cdd-embarq = es-embarque-fat.cdd-embarq NO-LOCK,
        FIRST pre-fatur  WHERE
              pre-fatur.cdd-embarq = es-embarque-fat.cdd-embarq AND 
              pre-fatur.nome-abrev = es-embarque-fat.nome-abrev AND 
              pre-fatur.nr-pedcli  = es-embarque-fat.nr-pedcli  NO-LOCK:
    END.         
    
    IF AVAIL pre-fatur THEN
        NEXT.

    CREATE tt-embarq-abertos.
    BUFFER-COPY es-pre-embarque-fat TO tt-embarq-abertos.
    
    c-nome-abrev    = es-pre-embarque-fat.nome-abrev.
    i-emb-abertos   = i-emb-abertos + 1.
    i-nr-seq-embarq = es-pre-embarque-fat.nr-seq-embarq.     

END.

IF i-emb-abertos = 0 THEN DO:

    ASSIGN l-novo-embarque = YES.

    FRAME f-cad-embarque:MOVE-TO-TOP(). 
    FRAME f-cad-embarque:VISIBLE     = YES. 
    FRAME f-cad-embarque:SENSITIVE   = YES. 
    FRAME f-busca-embarque:VISIBLE   = NO. 
    FRAME f-busca-embarque:SENSITIVE = NO. 
    APPLY 'entry' TO fi-nome-abrev IN FRAME f-cad-embarque.
    ASSIGN fi-pedido:SCREEN-VALUE IN FRAME f-cad-embarque = c-nr-pedcli.
    
END.
ELSE IF i-emb-abertos > 1 THEN DO:

    FRAME f-selec-emb:MOVE-TO-TOP(). 
    FRAME f-selec-emb:VISIBLE        = YES. 
    FRAME f-selec-emb:SENSITIVE      = YES. 
    FRAME f-busca-embarque:VISIBLE   = NO. 
    FRAME f-busca-embarque:SENSITIVE = NO. 
    APPLY 'entry' TO br-emb-abertos IN FRAME f-selec-emb.
    ASSIGN fi-nome-abrev:SCREEN-VALUE IN FRAME f-selec-emb = c-nome-abrev
           fi-nr-pedcli :SCREEN-VALUE IN FRAME f-selec-emb = c-nr-pedcli.

    {&OPEN-QUERY-br-emb-abertos}

END.
ELSE DO:

    FIND LAST es-pre-embarque-fat WHERE
              es-pre-embarque-fat.nr-pedcli     = c-nr-pedcli     AND 
              es-pre-embarque-fat.nr-seq-embarq = i-nr-seq-embarq NO-LOCK NO-ERROR.          

    RUN pi-atualiza-embarq.
    
    FRAME f-embarque:MOVE-TO-TOP().  
    FRAME f-embarque:VISIBLE         = YES. 
    FRAME f-embarque:SENSITIVE       = YES. 
    FRAME f-busca-embarque:VISIBLE   = NO. 
    FRAME f-busca-embarque:SENSITIVE = NO. 
    ASSIGN fi-nome-abrev   :SCREEN-VALUE IN FRAME f-embarque = es-pre-embarque-fat.nome-abrev
           fi-nr-pedcli    :SCREEN-VALUE IN FRAME f-embarque = es-pre-embarque-fat.nr-pedcli
           fi-nr-seq-embarq:SCREEN-VALUE IN FRAME f-embarque = STRING(es-pre-embarque-fat.nr-seq-embarq).
    APPLY "entry":U TO fi-cod-barras IN FRAME f-embarque.

END.
    


END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-procura-transp C-Win 
PROCEDURE pi-procura-transp :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

EMPTY TEMP-TABLE tt-transporte.

FOR EACH transporte WHERE 
         transporte.nome MATCHES "*" + INPUT FRAME f-procura-transp fi-nome-transp + "*" NO-LOCK:

    CREATE tt-transporte.
    BUFFER-COPY transporte TO tt-transporte.

END.

{&OPEN-QUERY-br-transp}

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-reportar C-Win 
PROCEDURE pi-reportar :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR l-fraciona AS LOG NO-UNDO.
DEF VAR h-cpapi301   AS HANDLE NO-UNDO.

DEF BUFFER b-tt-ped-item FOR tt-ped-item.

DO TRANS:

    FOR FIRST param-cp EXCLUSIVE-LOCK:
        ASSIGN param-cp.ver-req = NO.
    END. 
    
    RELEASE param-cp.
    
    FOR FIRST ord-prod WHERE
              ord-prod.nr-ord-prod = i-nr-ord-prod           AND 
              ord-prod.qt-ordem - ord-prod.qt-produzida  > 0 NO-LOCK:

        ASSIGN l-fraciona = NO.
        
        FOR FIRST item WHERE
                  item.it-codigo = ord-prod.it-codigo AND 
                  item.fraciona  = NO                 AND
                  
                  (ITEM.nr-linha = 6  OR
                   ITEM.nr-linha = 23 OR
                   ITEM.nr-linha = 24 OR 
                   ITEM.nr-linha = 33 OR
                   ITEM.nr-linha = 34)    
                  
                  EXCLUSIVE-LOCK:
            ASSIGN item.fraciona = YES.
        END.
    
        EMPTY TEMP-TABLE tt-rep-prod.            
        EMPTY TEMP-TABLE tt-erro.
    
        CREATE tt-rep-prod.
        Assign tt-rep-prod.tipo                     = 1   /* ordem */
              tt-rep-prod.nr-ord-produ              = ord-prod.nr-ord-produ
              tt-rep-prod.cod-versao-integracao     = 001
              tt-rep-prod.it-codigo                 = ord-prod.it-codigo
              tt-rep-prod.carrega-reservas          = no
              tt-rep-prod.procura-saldos            = no
              tt-rep-prod.requis-automatica         = no
              tt-rep-prod.cod-depos-sai             = ? /* When Avail item-uni-estab*/
              tt-rep-prod.cod-local-sai             = ? 
              tt-rep-prod.data                      = today
              tt-rep-prod.un                        = ord-prod.un
              tt-rep-prod.qt-reporte                = ord-prod.qt-ordem - ord-prod.qt-produzida 
              tt-rep-prod.cod-depos                 = ord-prod.cod-depos 
              tt-rep-prod.nro-docto                 = STRING(ord-prod.nr-ord-prod)
              tt-rep-prod.serie                     = ""
              tt-rep-prod.dt-vali-lote              = ?
              tt-rep-prod.lote                      = ""
              tt-rep-prod.nr-reporte                = ?
              tt-rep-prod.cod-localiz               = ""
              tt-rep-prod.baixa-reservas            = 0
              tt-rep-prod.pto-controle              = 0
              tt-rep-prod.cod-refer                 = ord-prod.cod-refer
              tt-rep-prod.cod-roteiro               = ord-prod.cod-roteiro
              tt-rep-prod.it-oper                   = ord-prod.it-codigo
              tt-rep-prod.sequencia                 = ord-prod.sequencia
              tt-rep-prod.nro-ord-seq               = ord-prod.nr-sequencia 
              tt-rep-prod.op-codigo                 = 0
              tt-rep-prod.baixa-reservas            = 0
              tt-rep-prod.time-out                  = 30
              tt-rep-prod.tentativas                = 99
              tt-rep-prod.prog-seg                  = "ESFT4004"
              tt-rep-prod.finaliza-ordem            = no
              tt-rep-prod.finaliza-oper             = no
              tt-rep-prod.reserva                   = no
              tt-rep-prod.linha                     = 0
              tt-rep-prod.cod-versao-integracao     = 1.
              
        run cpp/cpapi001.p  (input-output table tt-rep-prod,
                             input        table tt-refugo,
                             input        table tt-res-neg,
                             input        table tt-apont-mob,
                             input-output table tt-erro,
                             input        no).

        IF CAN-FIND(FIRST tt-erro) then do:

            FOR EACH tt-erro :

                RUN esp/ut-msgs.p (INPUT 1,
                                   INPUT 0,
                                   INPUT "Erro Reporte: " + string(tt-erro.cd-erro) + " - " + tt-erro.mensagem).

            END.
            
            UNDO, RETURN "NOK".

        END.
        
        IF ord-prod.qt-ordem - ord-prod.qt-produzida <= 0 THEN DO:

            if not valid-handle (h-cpapi301) 
                then run cpp/cpapi301.p persistent set h-cpapi301 (input-output table tt-ord-prod,
                                                                   input-output table tt-reapro,
                                                                   input-output table tt-erro,
                                                                   input yes).
            
            find current ord-prod exclusive-lock no-error.
            
            run pi-finalizar-ordem-producao in h-cpapi301 (buffer ord-prod,
                                                           input yes). /* Altera estado da ordem */
            
            find current ord-prod no-lock no-error.                
    
        END.

        IF tt-ped-item.id-item-pai = 0 THEN DO:

            FIND FIRST tt-rep-prod NO-LOCK NO-ERROR.

            RUN esp\esft4003-cria-item-separ.p (ord-prod.nome-abrev,  
                                                ord-prod.nr-pedido,   
                                                ord-prod.nr-sequencia,
                                                ord-prod.it-codigo,   
                                                ord-prod.cod-refer,   
                                                tt-rep-prod.qt-reporte).

        END.

        IF l-fraciona THEN DO:
        
            FOR FIRST item WHERE
                      item.it-codigo = ord-prod.it-codigo EXCLUSIVE-LOCK:
                ASSIGN item.fraciona = NO.
            END.
            
        END.    

    END.
    
    FOR FIRST param-cp EXCLUSIVE-LOCK:
        ASSIGN param-cp.ver-req = YES.
    END.
    RELEASE param-cp.

END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-reportar-fabrica C-Win 
PROCEDURE pi-reportar-fabrica :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEFINE variable totalRefugo as decimal NO-UNDO.
define variable sfapi009 as handle    no-undo.
DEF VAR h-cpapi301   AS HANDLE NO-UNDO.

EMPTY TEMP-TABLE tt-param-reporte.
EMPTY TEMP-TABLE tt-import-rep-oper.
EMPTY TEMP-TABLE tt-reservas.
EMPTY TEMP-TABLE tt-ref.

DO TRANS:

    RUN pi-verifica-fracao.
    IF RETURN-VALUE <> "OK" THEN
        RETURN "FRACAO".


    CREATE tt-import-rep-oper.
    ASSIGN tt-import-rep-oper.nr-ord-prod           = ord-prod.nr-ord-prod
           tt-import-rep-oper.dat-inic-rep          = TODAY 
           tt-import-rep-oper.dat-fim-rep           = TODAY 
           tt-import-rep-oper.dat-inic-setup        = TODAY 
           tt-import-rep-oper.dat-fim-setup         = TODAY 
           tt-import-rep-oper.hr-inic-rep           = 0
           tt-import-rep-oper.hr-fim-rep            = 2
           tt-import-rep-oper.hr-inic-setup         = 0
           tt-import-rep-oper.hr-fim-setup          = 2
           tt-import-rep-oper.qtd-produzida         = d-quantidade
           tt-import-rep-oper.it-codigo             = ord-prod.it-codigo
           tt-import-rep-oper.finaliza              = YES
           tt-import-rep-oper.linha                 = ord-prod.nr-linha
           tt-import-rep-oper.cod-operador          = INPUT FRAME f-reporte-fabrica fi-cod-operador
           tt-import-rep-oper.tipo-rep              = ord-prod.tipo  /* Reporte por Ordem */                                                                   
           tt-import-rep-oper.lote-serie            = ""
           tt-import-rep-oper.dat-valid-lote        = ?
           tt-import-rep-oper.cod-refer             = ord-prod.cod-refer.

    run sfc/sfapi009.p persistent set sfapi009 (input 205, input table tt-import-rep-oper, output table tt-erro).

    if can-find(first tt-erro) then do:

        FOR EACH tt-erro NO-LOCK:

            RUN esp/ut-msgs.p (INPUT 1,
                               INPUT 0,
                               INPUT "Erro Reporte Fabrica: " + string(tt-erro.cd-erro) + " - " + tt-erro.mensagem).
        
        END.

        UNDO, RETURN "NOK".

    END.


    FIND first tt-import-rep-oper no-lock NO-ERROR.
    IF not avail tt-import-rep-oper then DO:

        RUN esp/ut-msgs.p (INPUT 1,
                           INPUT 0,
                           INPUT 'Sem itens para reportar').
        
        UNDO, RETURN "NOK".

    END.

    ASSIGN totalRefugo = 0.

    RUN retornaParametrosDefault in sfapi009(output table tt-param-reporte).

    for each tt-param-reporte:
        case tt-param-reporte.cod-param:
            when 'l-on-line'                        then assign tt-param-reporte.log-result-param = no.
            when 'l-msg-parada-sobrep-continua'     then assign tt-param-reporte.log-result-param = no.
            when 'l-msg-reservas-n-requis-continua' then assign tt-param-reporte.log-result-param = no.
            when 'l-msg-requisita-saldo-disponivel' then assign tt-param-reporte.log-result-param = no.
            when 'l-msg-nao-req-sem-saldo-sific'    then assign tt-param-reporte.log-result-param = no.
            when 'l-msg-qtd-menor-rep-ant'          then assign tt-param-reporte.log-result-param = yes.
            when 'l-msg-sem-reporte-ggf'            then assign tt-param-reporte.log-result-param = yes.
            when 'l-msg-sem-reporte-mob'            then assign tt-param-reporte.log-result-param = yes.
            when 'l-busca-saldos'                   then assign tt-param-reporte.log-result-param = no.
            when 'l-requisicao-automatica'          then assign tt-param-reporte.log-result-param = no.
            when 'i-baixa-reservas'                 then assign tt-param-reporte.dec-result-param = 0.
            when 'l-msg-finaliza-split-operac'      then assign tt-param-reporte.log-result-param = YES.
            when 'l-informa-deposito'               then assign tt-param-reporte.log-result-param = no.
            when 'l-msg-termina-com-operac-incompl' then assign tt-param-reporte.log-result-param = no.
            when 'l-msg-termina-ordem'              then assign tt-param-reporte.log-result-param = NO.
            when 'l-msg-reporta-tempo-dif-real'     then assign tt-param-reporte.log-result-param = yes.
        end case.
    end.

    run recebeParametros in sfapi009(input table tt-param-reporte).

    find last split-operac where 
              split-operac.nr-ord-produ     = ord-prod.nr-ord-produ AND
              split-operac.gm-codigo        = "500209"              AND
              split-operac.ind-estado-split < 5                     NO-LOCK NO-ERROR.

    find last ctrab where 
              ctrab.cod-ctrab = split-operac.cod-ctrab NO-LOCK NO-ERROR.
               
    run setaRowSplitCtrab in sfapi009(rowid(split-operac), rowid(ctrab)).

    EMPTY TEMP-TABLE tt-erro.
    
    run retornaTTErro                 in sfapi009(output table tt-erro).

    if can-find(first tt-erro) then do:

        FOR EACH tt-erro NO-LOCK:

            RUN esp/ut-msgs.p (INPUT 1,
                               INPUT 0,
                               INPUT "#1 Erro Reporte Fabrica: " + string(tt-erro.cd-erro) + " - " + tt-erro.mensagem).

        END.

        UNDO, RETURN "NOK".

    END.
    
    run recebeValorCampos in sfapi009('equipe'           ,tt-import-rep-oper.cod-equipe                 ,?,?                                ,?).
    run recebeValorCampos in sfapi009('operador'         ,tt-import-rep-oper.cod-operador               ,?,?                                ,?).
    run recebeValorCampos in sfapi009('dat-inic-reporte' ,?                                             ,?,?                                ,tt-import-rep-oper.dat-inic-rep).
    run recebeValorCampos in sfapi009('hra-inic-rep'     ,tt-import-rep-oper.hr-inic-rep                ,?,?                                ,?).
    run recebeValorCampos in sfapi009('dat-fim-reporte'  ,?                                             ,?,?                                ,tt-import-rep-oper.dat-fim-rep).
    run recebeValorCampos in sfapi009('hra-fim-rep'      ,tt-import-rep-oper.hr-fim-rep                 ,?,?                                ,?).
    run recebeValorCampos in sfapi009('qtd-aprov'        ,?                                             ,?,tt-import-rep-oper.qtd-produzida ,?).
    run recebeValorCampos in sfapi009('lote-acab'        ,tt-import-rep-oper.lote-serie                 ,?,?                                ,?).
    run recebeValorCampos in sfapi009('dt-valid-lote'    ,?                                             ,?,?                                ,tt-import-rep-oper.dat-valid-lote).
    
    session:set-wait-state('general').

    run pi-cria-tt-reservas-alocacoes in sfapi009.
    run pi-retorna-tt-reservas        in sfapi009(output table tt-reservas-api).
    run pi-recebe-tt-reservas         in sfapi009(input  table tt-reservas-api).
    run processaReporte               in sfapi009.

    EMPTY TEMP-TABLE tt-erro.

    run retornaTTErro                 in sfapi009(output table tt-erro).

    session:set-wait-state('').

    if can-find(first tt-erro) then do:

        FOR EACH tt-erro NO-LOCK:

            RUN esp/ut-msgs.p (INPUT 1,
                               INPUT 0,
                               INPUT "#2 Erro Reporte Fabrica: " + string(tt-erro.cd-erro) + " - " + tt-erro.mensagem).

        END.

        UNDO, RETURN "NOK".

    END.
    
    RUN pi-busca-tt-rep-prod IN sfapi009(OUTPUT TABLE tt-rep-prod).
    
    FOR EACH tt-rep-prod NO-LOCK:

        CREATE es-rep-prod.
        BUFFER-COPY tt-rep-prod TO es-rep-prod.
        ASSIGN es-rep-prod.id-etiqueta = i-id-etiqueta
               es-rep-prod.nr-ord-prod = INPUT FRAME f-reporte-fabrica fi-nr-ord-prod
               es-rep-prod.usuario     = INPUT FRAME f-reporte-fabrica fi-cod-operador
               es-rep-prod.hora        = STRING(TIME,"HH:MM").

    END.

    IF ord-prod.qt-ordem - ord-prod.qt-produzida <= 0 THEN DO:

        if not valid-handle (h-cpapi301) 
            then run cpp/cpapi301.p persistent set h-cpapi301 (input-output table tt-ord-prod,
                                                               input-output table tt-reapro,
                                                               input-output table tt-erro,
                                                               input yes).
        
        find current ord-prod exclusive-lock no-error.
        
        run pi-finalizar-ordem-producao in h-cpapi301 (buffer ord-prod,
                                                       input yes). /* Altera estado da ordem */
        
        find current ord-prod no-lock no-error.                

    END.
    
    RUN finalizaAPI IN sfapi009.

END.

IF VALID-HANDLE(sfapi009) THEN DO:
    DELETE PROCEDURE sfapi009 no-error.
    ASSIGN sfapi009 = ?.
END.    

RELEASE es-rep-prod.
RELEASE ord-prod.
RELEASE rep-oper.
RELEASE req-ord.
RELEASE oper-ord.
    
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-requisita-requis C-Win 
PROCEDURE pi-requisita-requis :
/*--------------------------------------------------------------------------------------------------
  Purpose
    Notes: Correá∆o: Vitor Ribeiro.
             - Integrada a busca de Local em Branco flex°vel (PRP livre, Normal/Filial travado).
             - SANITIZAÄ«O (CAPS) nos parÉmetros do TTReqOrd e Alternativo-De.
--------------------------------------------------------------------------------------------------*/
DEF VAR l-fraciona    AS LOG NO-UNDO.
DEF VAR i-id-leitura  AS INT NO-UNDO.
DEF VAR d-total-saldo AS DEC NO-UNDO.
DEF VAR l-achou-lote  AS LOG NO-UNDO.
DEF VAR r-reserva-fat AS ROWID NO-UNDO. 

DEF VAR c-lista-prp     AS CHAR NO-UNDO INITIAL "01,02,03,04,05,42,43,44,45,46,87,88,20,24,21,22,23,25,26,77,28,29".
DEF VAR l-pedido-prp    AS LOG  NO-UNDO INITIAL NO.
DEF VAR l-pedido-filial AS LOG  NO-UNDO INITIAL NO.

DEF BUFFER b-es-reservas-fat FOR es-reservas-fat.
DEF BUFFER b-item-frac       FOR item.
DEF BUFFER b-saldo-faxina    FOR saldo-estoq.
DEF BUFFER b-reserva-upd     FOR reservas. 

EMPTY temp-table ttParam.
EMPTY temp-table ttReqOrd.
EMPTY temp-table tt-requis.
EMPTY TEMP-TABLE tt-erro.

if not valid-handle(h-cpapi012) then
    run cpp/cpapi012.p persistent set h-cpapi012(input        table tt-requis,
                                                 input-output table tt-erro,
                                                 input        yes).     

DO TRANS:

    RUN utp/ut-acomp.p PERSISTENT SET h-acomp.
    RUN pi-inicializar IN h-acomp (INPUT "Requisitando Item...").
    
    /* Configuraá∆o das Regras do Pedido para a busca de estoque flex°vel */
    FOR FIRST ord-prod WHERE ord-prod.nr-ord-prod = tt-ped-item.nr-ord-prod NO-LOCK:
        IF ord-prod.nr-pedido <> "" THEN DO:
            FIND FIRST ped-venda WHERE ped-venda.nome-abrev = ord-prod.nome-abrev
                                   AND ped-venda.nr-pedcli  = ord-prod.nr-pedido NO-LOCK NO-ERROR.
            IF AVAIL ped-venda THEN DO:
                IF CAN-DO(c-lista-prp, STRING(ped-venda.tp-pedido)) THEN 
                    ASSIGN l-pedido-prp = YES.
                    
                IF ped-venda.cod-emitente = 1 OR ped-venda.cod-emitente = 28991 THEN 
                    ASSIGN l-pedido-filial = YES
                           l-pedido-prp    = NO.
            END.
        END.
    END.

    ASSIGN l-fraciona = NO.

    /* 1. FRAÄ«O DO ITEM (Lock r†pido e silencioso) */
    REPEAT:
        FIND FIRST b-item-frac WHERE b-item-frac.it-codigo = tt-ped-item.it-codigo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        IF LOCKED b-item-frac THEN DO:
            PAUSE 1 NO-MESSAGE.
            NEXT.
        END.
        LEAVE.
    END.
    IF AVAIL b-item-frac AND b-item-frac.fraciona = NO  
                         AND (b-item-frac.nr-linha = 6  OR
                              b-item-frac.nr-linha = 23 OR
                              b-item-frac.nr-linha = 24 OR 
                              b-item-frac.nr-linha = 33 OR
                              b-item-frac.nr-linha = 34)   
    
    THEN DO:
        ASSIGN b-item-frac.fraciona = YES
               l-fraciona           = YES.
    END.

    /* FAXINA DE ALOCAÄÂES */
    FOR FIRST ord-prod WHERE ord-prod.nr-ord-prod = tt-ped-item.nr-ord-prod NO-LOCK:
        FOR EACH aloca-reserva WHERE aloca-reserva.nr-ord-prod = ord-prod.nr-ord-prod
                                 AND aloca-reserva.it-codigo   = tt-ped-item.it-codigo EXCLUSIVE-LOCK:
            
            REPEAT:
                FIND FIRST b-saldo-faxina WHERE b-saldo-faxina.cod-estabel = ord-prod.cod-estabel
                                            AND b-saldo-faxina.it-codigo   = aloca-reserva.it-codigo
                                            AND b-saldo-faxina.cod-depos   = aloca-reserva.cod-depos
                                            AND b-saldo-faxina.cod-localiz = aloca-reserva.cod-localiz
                                            AND b-saldo-faxina.lote        = aloca-reserva.lote EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
                IF LOCKED b-saldo-faxina THEN DO:
                    PAUSE 1 NO-MESSAGE.
                    NEXT.
                END.
                LEAVE.
            END.
            
            IF AVAIL b-saldo-faxina THEN DO:
                ASSIGN b-saldo-faxina.qt-aloc-prod = b-saldo-faxina.qt-aloc-prod - aloca-reserva.quant-aloc.
                IF b-saldo-faxina.qt-aloc-prod < 0 THEN ASSIGN b-saldo-faxina.qt-aloc-prod = 0.
            END.
            
            DELETE aloca-reserva.
        END.
    END.
  
    /* LOOP DE REQUISIÄ«O */
    FOR FIRST ord-prod WHERE
              ord-prod.nr-ord-prod = tt-ped-item.nr-ord-prod NO-LOCK,
        EACH reservas WHERE
             reservas.nr-ord-prod = ord-prod.nr-ord-prod      AND
             reservas.it-codigo   = tt-ped-item.it-codigo     AND
             reservas.quant-orig - reservas.quant-atend > 0 NO-LOCK
        BREAK BY reservas.it-codigo:
        
        IF FIRST(reservas.it-codigo) THEN
            ASSIGN d-total-lido = d-quantidade.

        IF d-total-lido <= 0 THEN
            LEAVE.
            
        EMPTY temp-table ttReqOrd.
        EMPTY temp-table tt-requis.
        EMPTY TEMP-TABLE tt-erro.
            
        FIND FIRST b-reserva-upd WHERE ROWID(b-reserva-upd) = ROWID(reservas) EXCLUSIVE-LOCK NO-ERROR.
        IF AVAIL b-reserva-upd THEN ASSIGN b-reserva-upd.quant-aloc = 0.

        IF d-total-lido <= (reservas.quant-orig - reservas.quant-atend) THEN
            ASSIGN d-requisitar = d-total-lido.
        ELSE
            ASSIGN d-requisitar = (reservas.quant-orig - reservas.quant-atend).

        ASSIGN d-total-lido = d-total-lido - d-requisitar.

        RUN pi-cria-tt-requi.
        IF RETURN-VALUE = "NOK" THEN DO:
            ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-separa-item = "".
            RETURN "NOK".
        END.    

        FOR LAST b-es-reservas-fat USE-INDEX ch-id-leitura WHERE
                 b-es-reservas-fat.nome-abrev   = tt-ped-item.nome-abrev   AND
                 b-es-reservas-fat.nr-pedcli    = tt-ped-item.nr-pedcli    AND
                 b-es-reservas-fat.nr-sequencia = tt-ped-item.nr-sequencia NO-LOCK:
        END.
    
        IF AVAIL b-es-reservas-fat THEN
            ASSIGN i-id-leitura = b-es-reservas-fat.id-leitura + 1.
        ELSE
            ASSIGN i-id-leitura = 1.
            
        CREATE es-reservas-fat.
        ASSIGN es-reservas-fat.nome-abrev   = tt-ped-item.nome-abrev  
               es-reservas-fat.nr-pedcli    = tt-ped-item.nr-pedcli   
               es-reservas-fat.nr-sequencia = tt-ped-item.nr-sequencia
               es-reservas-fat.nr-ord-prod  = tt-ped-item.nr-ord-prod
               es-reservas-fat.item-pai     = reservas.item-pai    
               es-reservas-fat.it-codigo    = reservas.it-codigo
               es-reservas-fat.id-leitura   = i-id-leitura
               es-reservas-fat.id-etiqueta  = i-id-etiqueta
               es-reservas-fat.qt-separada  = d-requisitar
               es-reservas-fat.separado     = YES
               es-reservas-fat.nr-embalagem = INPUT FRAME f-separa-item fi-volume.  

        ASSIGN r-reserva-fat = ROWID(es-reservas-fat).

        /* ========================================================================================= */
        /* ALOCAÄ«O PRê-CONSUMO: Aloca a quantidade exata com SANITIZAÄ«O DE TEXTO                   */
        /* ========================================================================================= */
        FOR EACH ttReqOrd EXCLUSIVE-LOCK:
            
            ASSIGN ttReqOrd.nr-ord-produ = tt-ped-item.nr-ord-prod
                   l-achou-lote          = NO.
                   
            IF ttReqOrd.lote-serie = "" THEN DO:
                FOR FIRST saldo-estoq WHERE
                          saldo-estoq.cod-estabel = ttReqOrd.cod-estabel AND
                          saldo-estoq.it-codigo   = ttReqOrd.it-codigo   AND
                          saldo-estoq.cod-refer   = ttReqOrd.cod-refer   AND
                          saldo-estoq.cod-depos   = ttReqOrd.cod-depos   AND
                          saldo-estoq.cod-localiz = ttReqOrd.cod-localiz AND
                          saldo-estoq.qtidade-atu >= ttReqOrd.qt-requis  NO-LOCK:
                    
                    ASSIGN ttReqOrd.lote-serie = saldo-estoq.lote
                           l-achou-lote        = YES.
                END.        
    
                IF l-achou-lote = NO THEN DO:
                    FOR FIRST saldo-estoq WHERE
                              saldo-estoq.cod-estabel = ttReqOrd.cod-estabel AND
                              saldo-estoq.it-codigo   = ttReqOrd.it-codigo   AND
                              saldo-estoq.cod-refer   = ttReqOrd.cod-refer   AND
                              (saldo-estoq.cod-localiz = "" OR saldo-estoq.cod-localiz = " " OR saldo-estoq.cod-localiz = ?) AND
                              saldo-estoq.qtidade-atu >= ttReqOrd.qt-requis  AND
                              saldo-estoq.cod-depos <> "CQ" AND
                              (l-pedido-filial = NO OR saldo-estoq.cod-depos <> "PRP") AND 
                              (l-pedido-prp = YES OR saldo-estoq.cod-depos <> "PRP") NO-LOCK:
                        
                        ASSIGN ttReqOrd.cod-depos   = CAPS(saldo-estoq.cod-depos)
                               ttReqOrd.cod-localiz = CAPS(saldo-estoq.cod-localiz)
                               ttReqOrd.lote-serie  = saldo-estoq.lote.
                    END.
                END.
            END.
            
            /* Foráa CAPS para montagem da chave alternativa da TOTVS */
            ASSIGN ttReqOrd.alternativo-de = CAPS(ttReqOrd.cod-depos) + "|" + CAPS(ttReqOrd.cod-localiz).
            
            /* CHAMADA PERFEITA DA ALOCAÄ«O */
            RUN esp/esce1003.p ("aloca",
                                ttReqOrd.nr-ord-produ,
                                ttReqOrd.item-pai,
                                ttReqOrd.it-codigo,
                                ttReqOrd.cod-refer,
                                ttReqOrd.cod-depos,
                                ttReqOrd.cod-localiz,
                                ttReqOrd.lote-serie,
                                ttReqOrd.qt-requis).
                                
            /* Tratamento Erro 27713 */
            ASSIGN ttReqOrd.qt-aloc      = ttReqOrd.qt-requis
                   ttReqOrd.qt-aloc-lote = ttReqOrd.qt-requis.
        END.        

        RUN pi-requisita-manual in h-cpapi012(input table ttParam,
                                              input table ttReqOrd,
                                              input table ttReqAltern,
                                              input-output table tt-erro).
                                            
        IF CAN-FIND(first tt-erro) THEN DO:
            FIND es-reservas-fat WHERE ROWID(es-reservas-fat) = r-reserva-fat EXCLUSIVE-LOCK NO-ERROR.
            IF AVAIL es-reservas-fat THEN DELETE es-reservas-fat.
    
            IF l-fraciona AND AVAIL b-item-frac THEN ASSIGN b-item-frac.fraciona = NO.

            RELEASE b-item-frac.
            RELEASE b-reserva-upd.
            RELEASE reservas.
            RELEASE ord-prod.
            RUN pi-finalizar IN h-acomp.
            UNDO, RETURN "NOK". 
        END.
        
        RUN pi-processa-requis in h-cpapi012(input table tt-requis,
                                             input-output table tt-erro,
                                             input yes).
                                             
        IF CAN-FIND(first tt-erro) THEN DO:
            FIND es-reservas-fat WHERE ROWID(es-reservas-fat) = r-reserva-fat EXCLUSIVE-LOCK NO-ERROR.
            IF AVAIL es-reservas-fat THEN DELETE es-reservas-fat.
        
            IF l-fraciona AND AVAIL b-item-frac THEN ASSIGN b-item-frac.fraciona = NO.

            RELEASE b-item-frac.
            RELEASE b-reserva-upd.
            RELEASE reservas.
            RELEASE ord-prod.
            RUN pi-finalizar IN h-acomp.
            ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-separa-item = "".
            UNDO, RETURN "NOK". 
        END.

    END. /* EACH reservas */
    
    IF l-fraciona AND AVAIL b-item-frac THEN DO:
        ASSIGN b-item-frac.fraciona = NO.
    END.
    
END. /* DO TRANS */

RELEASE b-item-frac.
RELEASE b-reserva-upd.
RELEASE reservas.
RELEASE ord-prod.

ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-separa-item = "".
RUN pi-atualizar-ped.
APPLY "ENTRY" TO fi-cod-barras IN FRAME f-separa-item.

if valid-handle(h-cpapi012) then
    delete procedure h-cpapi012.

RUN pi-finalizar IN h-acomp.
RETURN "OK".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-requisitar-pai C-Win 
PROCEDURE pi-requisitar-pai :
/*-------------------------------------------------------------------------------------
  Purpose: 
    Notes: Correá∆o: Vitor Ribeiro.
             - Integrada a busca de Local em Branco flex°vel (PRP livre, Normal/Filial travado).
             - SANITIZAÄ«O (CAPS) nos locais para compatibilidade de chaves.
-------------------------------------------------------------------------------------*/
empty temp-table ttParam.
empty temp-table ttReqOrd.
empty temp-table tt-requis.
EMPTY TEMP-TABLE tt-erro.

DEF BUFFER b-ord-prod FOR ord-prod.
DEF BUFFER b-item-frac FOR item.

DEF VAR c-erro     AS CHAR NO-UNDO.
DEF VAR c-texto    AS CHAR NO-UNDO.
DEF VAR l-fraciona AS LOG  NO-UNDO.

DEF VAR c-lista-prp     AS CHAR NO-UNDO INITIAL "01,02,03,04,05,42,43,44,45,46,87,88,20,24,21,22,23,25,26,77,28,29".
DEF VAR l-pedido-prp    AS LOG  NO-UNDO INITIAL NO.
DEF VAR l-pedido-filial AS LOG  NO-UNDO INITIAL NO.
DEF VAR c-cod-depos     AS CHAR NO-UNDO.
DEF VAR c-cod-localiz   AS CHAR NO-UNDO.

RUN utp/ut-acomp.p PERSISTENT SET h-acomp.
RUN pi-inicializar IN h-acomp (INPUT "Requisitando Item...").

if not valid-handle(h-cpapi012) then
    run cpp/cpapi012.p persistent set h-cpapi012(input        table tt-requis,
                                                 input-output table tt-erro,
                                                 input        yes).

FIND FIRST tt-rep-prod NO-LOCK NO-ERROR.
IF NOT AVAIL tt-rep-prod THEN DO:
    RUN pi-finalizar IN h-acomp.
    RETURN "REPORTADO".
END.    

FOR FIRST ord-prod WHERE 
          ord-prod.nr-ord-prod = i-nr-ord-prod NO-LOCK,
    FIRST ped-item WHERE
          ped-item.nome-abrev   = ord-prod.nome-abrev   AND
          ped-item.nr-pedcli    = ord-prod.nr-pedido    AND
          ped-item.nr-sequencia = ord-prod.nr-sequencia NO-LOCK,
    FIRST b-ord-prod WHERE
          b-ord-prod.nome-abrev   = ped-item.nome-abrev   AND
          b-ord-prod.nr-pedido    = ped-item.nr-pedcli    AND
          b-ord-prod.nr-sequencia = ped-item.nr-sequencia AND
          b-ord-prod.it-codigo    = ped-item.it-codigo    NO-LOCK:

    DO TRANS:
    
        IF b-ord-prod.nr-pedido <> "" THEN DO:
            FIND FIRST ped-venda WHERE ped-venda.nome-abrev = b-ord-prod.nome-abrev
                                   AND ped-venda.nr-pedcli  = b-ord-prod.nr-pedido NO-LOCK NO-ERROR.
            IF AVAIL ped-venda THEN DO:
                IF CAN-DO(c-lista-prp, STRING(ped-venda.tp-pedido)) THEN 
                    ASSIGN l-pedido-prp = YES.
                    
                /* Trava Filial */
                IF ped-venda.cod-emitente = 1 OR ped-venda.cod-emitente = 28991 THEN 
                    ASSIGN l-pedido-filial = YES
                           l-pedido-prp    = NO.
            END.
        END.
    
        create ttParam.
        assign ttParam.nr-ord-produ = b-ord-prod.nr-ord-prod
               ttParam.data-requis  = TODAY
               ttParam.deleta-erros = true
               ttParam.ver-dt-saida = false
               ttParam.prog-orig    = ?.
        
        find first item where item.it-codigo = ord-prod.it-codigo no-lock no-error.
        
        FOR FIRST item-uni-estab WHERE
                  item-uni-estab.it-codigo   = ord-prod.it-codigo AND
                  item-uni-estab.cod-estabel = b-ord-prod.cod-estabel  NO-LOCK:
        END.
        
        ASSIGN l-fraciona = NO.
            
        /* LOCK SILENCIOSO */
        REPEAT:
            FIND FIRST b-item-frac WHERE b-item-frac.it-codigo = ord-prod.it-codigo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
            IF LOCKED b-item-frac THEN DO:
                PAUSE 1 NO-MESSAGE.
                NEXT.
            END.
            LEAVE.
        END.

        IF AVAIL b-item-frac AND b-item-frac.fraciona = NO 
                             AND ( b-item-frac.nr-linha = 6  OR
                                   b-item-frac.nr-linha = 23 OR
                                   b-item-frac.nr-linha = 24 OR 
                                   b-item-frac.nr-linha = 33 OR
                                   b-item-frac.nr-linha = 34) 
        
                                THEN DO:
            ASSIGN b-item-frac.fraciona = YES
                   l-fraciona           = YES.
        END.
        
        IF l-pedido-prp = YES THEN DO:
            ASSIGN c-cod-depos   = "PRP"
                   c-cod-localiz = "SEPARACAO_PRP".
        END.
        ELSE DO:
            ASSIGN c-cod-depos   = CAPS(IF AVAIL item-uni-estab THEN item-uni-estab.deposito-pad ELSE item.deposito-pad)
                   c-cod-localiz = "RESERVA_ORDEM".
        END.
        
        IF NOT CAN-FIND(FIRST saldo-estoq WHERE saldo-estoq.cod-estabel = b-ord-prod.cod-estabel
                                            AND saldo-estoq.it-codigo   = ord-prod.it-codigo
                                            AND saldo-estoq.cod-depos   = c-cod-depos
                                            AND saldo-estoq.cod-localiz = c-cod-localiz
                                            AND saldo-estoq.qtidade-atu >= tt-rep-prod.qt-reporte) THEN DO:
                                            
            FOR FIRST saldo-estoq WHERE saldo-estoq.cod-estabel = b-ord-prod.cod-estabel
                                    AND saldo-estoq.it-codigo   = ord-prod.it-codigo
                                    AND (saldo-estoq.cod-localiz = "" OR saldo-estoq.cod-localiz = " " OR saldo-estoq.cod-localiz = ?)
                                    AND saldo-estoq.qtidade-atu >= tt-rep-prod.qt-reporte
                                    AND saldo-estoq.cod-depos <> "CQ"
                                    AND (l-pedido-filial = NO OR saldo-estoq.cod-depos <> "PRP")
                                    AND (l-pedido-prp = YES OR saldo-estoq.cod-depos <> "PRP") NO-LOCK:
                                    
                ASSIGN c-cod-depos   = CAPS(saldo-estoq.cod-depos)
                       c-cod-localiz = CAPS(saldo-estoq.cod-localiz).
            END.
        END.
        
        create ttReqOrd.
        assign ttReqOrd.dt-saida           = TODAY
               ttReqOrd.it-codigo          = ord-prod.it-codigo
               ttReqOrd.cod-depos          = CAPS(c-cod-depos)
               ttReqOrd.lote-serie         = ""
               ttReqOrd.cod-localiz        = CAPS(c-cod-localiz)
               ttReqOrd.tipo-trans         = 1
               ttReqOrd.nr-ord-produ       = b-ord-prod.nr-ord-prod
               ttReqOrd.item-pai           = b-ord-prod.it-codigo
               ttReqOrd.cod-estabel        = b-ord-prod.cod-estabel
               ttReqOrd.log-requisitado    = ?
               ttReqOrd.alternativo-de     = CAPS(c-cod-depos) + "|" + CAPS(c-cod-localiz)
               ttReqOrd.cod-refer          = ""
               ttReqOrd.qtd-requisitd-lote = tt-rep-prod.qt-reporte
               ttReqOrd.qt-requis          = tt-rep-prod.qt-reporte
               ttReqOrd.qt-aloc            = tt-rep-prod.qt-reporte
               ttReqOrd.qt-aloc-lote       = tt-rep-prod.qt-reporte.

        /* ALOCAÄ«O EXATA ANTES DA REQUISIÄ«O */
        RUN esp/esce1003.p ("aloca",
                            ttReqOrd.nr-ord-produ,
                            ttReqOrd.item-pai,
                            ttReqOrd.it-codigo,
                            ttReqOrd.cod-refer,
                            ttReqOrd.cod-depos,
                            ttReqOrd.cod-localiz,
                            ttReqOrd.lote-serie,
                            ttReqOrd.qt-requis).
               
        run pi-requisita-manual in h-cpapi012(input table ttParam,
                                              input table ttReqOrd,
                                              input table ttReqAltern,
                                              input-output table tt-erro).
                                              
        IF CAN-FIND(first tt-erro) THEN DO:
            RUN pi-finalizar IN h-acomp.
            FOR EACH tt-erro:
                RUN esp/ut-msgs.p (INPUT 1,                             
                                   INPUT 0,                                 
                                   INPUT "Erro Requisiá∆o OP Pai: " + string(tt-erro.cd-erro) + " - " + tt-erro.mensagem). 
            END.
            UNDO, RETURN "NOK".
        END.
        
        create tt-requis.
        assign tt-requis.cod-versao-integracao  = 001
               tt-requis.tipo-trans             = ttReqOrd.tipo-trans
               tt-requis.nr-ord-prod            = ttReqOrd.nr-ord-produ
               tt-requis.procura-saldos         = TRUE
               tt-requis.carrega-reservas       = TRUE
               tt-requis.prog-seg               = "ESFT4004":U
               tt-requis.nro-docto              = STRING(ttReqOrd.nr-ord-produ) 
               tt-requis.serie-docto            = "".
               
        run pi-processa-requis in h-cpapi012(input table tt-requis,
                                             input-output table tt-erro,
                                             input yes).
        
        IF CAN-FIND(first tt-erro) THEN DO:
            RUN pi-finalizar IN h-acomp.
            FOR EACH tt-erro:
                RUN esp/ut-msgs.p (INPUT 1,                             
                                   INPUT 0,                                 
                                   INPUT "Erro Requisiá∆o OP Pai: " + string(tt-erro.cd-erro) + " - " + tt-erro.mensagem).
            END.
            UNDO, RETURN "NOK".
        END.
        
        IF l-fraciona AND AVAIL b-item-frac THEN DO:
            ASSIGN b-item-frac.fraciona = NO.
        END.

    END.

END.

RELEASE b-item-frac.

if valid-handle(h-cpapi012) then
    delete procedure h-cpapi012.

RUN pi-finalizar IN h-acomp.

RETURN "OK".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-selecionar-documento C-Win 
PROCEDURE pi-selecionar-documento :
/*
 * Procedure: pi-selecionar-documento
 */
 
    DEFINE VARIABLE procname AS CHARACTER NO-UNDO.
    DEFINE VARIABLE OKpressed AS LOGICAL INITIAL TRUE.

    SYSTEM-DIALOG GET-FILE procname
        TITLE      "Selecione o arquivo..."
        FILTERS    "Selecao de Arquivos (*.*)" "*.*",
                   "Todos os Arquivos (*.*)"     "*.*"

        USE-FILENAME
        UPDATE OKpressed.
    
    IF procname <> ""  THEN
       DO:
           ASSIGN c-arquivo-upload = procname.
       END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-traz-inv C-Win 
PROCEDURE pi-traz-inv :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    DEF BUFFER b-inventario FOR inventario.
    
    ASSIGN c-cod-barra   = INPUT FRAME f-inventario fi-cod-barras.
    RUN pi-leitura-codigo-barra-it. 
    IF RETURN-VALUE = "NOK" THEN
        RETURN NO-APPLY.
    
    FIND FIRST mgcad.localizacao WHERE
               localizacao.cod-depos   = INPUT FRAME f-inventario fi-inv-dep   AND
               localizacao.cod-localiz = INPUT FRAME f-inventario fi-inv-local NO-LOCK NO-ERROR.
    IF INPUT FRAME f-inventario fi-inv-local <> "" AND 
       NOT AVAIL localizacao                       THEN DO:
    
        message "Localizaá∆o Inv†lida" view-as alert-box.
    
        ASSIGN fi-inv-local:SCREEN-VALUE IN FRAME f-inventario = "".
        APPLY "entry":U TO fi-inv-local IN FRAME f-inventario.
        RETURN NO-APPLY.
    
    END.
   
    if INPUT FRAME f-inventario fi-inv-sel = 4 then do:

        message "Localizaá∆o Bloqueada" view-as alert-box.
    
        ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-inventario = "".
        APPLY "entry":U TO fi-cod-barras IN FRAME f-inventario.
        RETURN NO-APPLY.
    
    end.

    if c-it-codigo = "" then do:
    
        ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-inventario = "".
        APPLY "entry":U TO fi-cod-barras IN FRAME f-inventario.
        RETURN NO-APPLY.
    
    end.
     
    find item no-lock where item.it-codigo = c-it-codigo no-error.
    if not avail item then do:
    
        message "***   Item n∆o Cadastrado " c-it-codigo "   ***" view-as alert-box.
        
        ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-inventario = "".
        APPLY "entry":U TO fi-cod-barras IN FRAME f-inventario.
        RETURN NO-APPLY.
    
    end.
    
    if item.cod-obsoleto <> 1 then do:
    
        message "***   Item Obsoleto " c-it-codigo "   ***" SKIP 
                "Comunicar L°der" view-as alert-box.
        
        ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-inventario = "".
        APPLY "entry":U TO fi-cod-barras IN FRAME f-inventario.
        RETURN NO-APPLY.

    end.

    if INPUT FRAME f-inventario fi-inv-loc = "" then do:
                              
        message "***  Precisa digitar a Localizaá∆o  ***" view-as alert-box.
        
        ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-inventario = "".
        APPLY "entry":U TO fi-inv-loc IN FRAME f-inventario.
        RETURN NO-APPLY.
    
    end.
     
    if INPUT FRAME f-inventario fi-inv-estab = "" then do:
    
        message "***  Precisa digitar o Estabelecimento  ***" view-as alert-box.
        
        ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-inventario = "".
        APPLY "entry":U TO fi-inv-estab IN FRAME f-inventario.
        RETURN NO-APPLY.
    
    end.
     
    find estabelec where 
         estabelec.cod-estabel = INPUT FRAME f-inventario fi-inv-estab NO-LOCK no-error.
        
    if not avail estabelec then do:
    
        message "***  Estabelecimento n∆o Cadastrado  ***" view-as alert-box.
        
        ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-inventario = "".
        APPLY "entry":U TO fi-inv-estab IN FRAME f-inventario.
        RETURN NO-APPLY.
    
    end.
 
    ASSIGN fi-inv-item:SCREEN-VALUE IN FRAME f-inventario = c-it-codigo.
           fi-inv-qde:SCREEN-VALUE IN FRAME f-inventario  = string(d-quantidade).

    assign fi-inv-dep:SCREEN-VALUE IN FRAME f-inventario = item.deposito-pad
           fi-inv-usuar:SCREEN-VALUE IN FRAME f-inventario = c-seg-usuario.
    
    FIND FIRST inventario WHERE
               inventario.it-codigo = c-it-codigo                           and
               inventario.cod-estab = INPUT FRAME f-inventario fi-inv-estab and
               inventario.dt-saldo  = INPUT FRAME f-inventario fi-inv-dt    and
               inventario.cod-depos = INPUT FRAME f-inventario fi-inv-dep   and
               inventario.cod-local = INPUT FRAME f-inventario fi-inv-local NO-LOCK no-error.
  
    IF NOT AVAIL inventario THEN DO:

        /*assign v-ficha = 0.
        
        for each inventario 
           where inventario.dt-saldo = INPUT FRAME f-inventario fi-inv-dt:
         
          if inventario.nr-ficha > v-ficha then 
              assign v-ficha = inventario.nr-ficha.
           
        end.*/
        
        FIND LAST b-inventario USE-INDEX nr-ficha WHERE
                  b-inventario.dt-saldo = INPUT FRAME f-inventario fi-inv-dt NO-LOCK NO-ERROR.
        ASSIGN v-ficha = IF AVAIL b-inventario THEN b-inventario.nr-ficha + 1 ELSE 1.
        
        create inventario.
        assign inventario.nr-ficha            = v-ficha
               inventario.dt-saldo            = INPUT FRAME f-inventario fi-inv-dt 
               inventario.cod-estab           = INPUT FRAME f-inventario fi-inv-estab
               inventario.it-codigo           = INPUT FRAME f-inventario fi-inv-item 
               inventario.cod-depos           = INPUT FRAME f-inventario fi-inv-dep
               inventario.cod-localiz         = INPUT FRAME f-inventario fi-inv-local 
               inventario.lote                = ""
               inventario.val-apurado[1]      = INPUT FRAME f-inventario fi-inv-qde
               inventario.cod-confte-contag-1 = c-seg-usuario 
               inventario.situacao            = 2.
    
        assign v-saldo = 0.
        
        for each saldo-estoq
           where saldo-estoq.cod-estabel = INPUT FRAME f-inventario fi-inv-estab AND
                 saldo-estoq.it-codigo   = INPUT FRAME f-inventario fi-inv-item  AND
                 saldo-estoq.cod-depos   = INPUT FRAME f-inventario fi-inv-dep   /*AND
                 saldo-estoq.cod-local   = INPUT FRAME f-inventario fi-inv-local*/ NO-LOCK:

            assign v-saldo = v-saldo + saldo-estoq.qtidade-atu.
                       
        end.
              
        assign inventario.valor-contab = v-saldo.
                   
        create es-inventario.  
        assign es-inventario.nr-ficha       = v-ficha
               es-inventario.dt-saldo       = INPUT FRAME f-inventario fi-inv-dt
               es-inventario.it-codigo      = INPUT FRAME f-inventario fi-inv-item
               es-inventario.cod-localiz    = INPUT FRAME f-inventario fi-inv-loc     
               es-inventario.qde-apurada[1] = INPUT FRAME f-inventario fi-inv-qde     
               es-inventario.usuario[1]     = c-seg-usuario
               es-inventario.analise        = "Sim".
       
        create es-inv-etiq.
        assign es-inv-etiq.etiqueta    = i-id-etiqueta
               es-inv-etiq.dt-saldo    = INPUT FRAME f-inventario fi-inv-dt
               es-inv-etiq.contagem    = INPUT FRAME f-inventario fi-inv-sel
               es-inv-etiq.cod-localiz = INPUT FRAME f-inventario fi-inv-loc
               es-inv-etiq.nr-ficha    = inventario.nr-ficha.
               
        message "*** Criado Ficha e Contagem Registrada ***   " 
        INPUT FRAME f-inventario fi-inv-item 
        INPUT FRAME f-inventario fi-inv-ficha 
        i-id-etiqueta 
        INPUT FRAME f-inventario fi-inv-dt view-as alert-box.
     
        ASSIGN fi-inv-item :SCREEN-VALUE IN FRAME f-inventario = c-it-codigo
               fi-inv-dep  :SCREEN-VALUE IN FRAME f-inventario = inventario.cod-depos
               fi-inv-lot  :SCREEN-VALUE IN FRAME f-inventario = inventario.lot
               fi-inv-ficha:SCREEN-VALUE IN FRAME f-inventario = string(inventario.nr-ficha, ">>>,>>9")
               fi-inv-qde  :SCREEN-VALUE IN FRAME f-inventario = string(d-quantidade)
               fi-inv-usuar:screen-value in frame f-inventario = c-seg-usuario.

        ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-inventario = "".
        APPLY "entry":U TO fi-cod-barras IN FRAME f-inventario.
        RETURN NO-APPLY.
          
    END.
    ELSE DO:

        /*
        if INPUT FRAME f-inventario fi-inv-sel = 2 and
           inventario.val-apurado[1] = ? then do:
        
           message "Falta digitar a 1.a contagem" view-as alert-box.
           APPLY "entry":U TO fi-cod-barras IN FRAME f-inventario.
           return 'ADM-ERROR'.
        
        end.
        
        if INPUT FRAME f-inventario fi-inv-sel = 3 and
           inventario.val-apurado[2] = ? then do:
        
           message "Falta digitar a 2.a contagem" view-as alert-box.
           APPLY "entry":U TO fi-cod-barras IN FRAME f-inventario.
           return 'ADM-ERROR'.
        
        end.
        */
        
        FIND FIRST es-inv-etiq WHERE
                   es-inv-etiq.contagem = INPUT FRAME f-inventario fi-inv-sel    AND 
                   es-inv-etiq.nr-ficha = inventario.nr-ficha                    AND 
                   es-inv-etiq.dt-saldo = INPUT FRAME f-inventario fi-inv-dt     AND
                   //es-inv-etiq.cod-localiz = INPUT FRAME f-inventario fi-inv-loc AND
                   es-inv-etiq.etiqueta = i-id-etiqueta                          NO-ERROR.
        if avail es-inv-etiq THEN DO:

            message "Etiqueta j† digitada " SKIP "Data: " es-inv-etiq.dt-saldo SKIP "Contagem: " es-inv-etiq.contagem SKIP "Ficha: " es-inv-etiq.nr-ficha SKIP "Etiqueta: " es-inv-etiq.etiqueta view-as alert-box.
            
            ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-inventario = "".
            APPLY "entry":U TO fi-cod-barras IN FRAME f-inventario.
            RETURN NO-APPLY.
    
        end.
        else do:

            /*
            FIND FIRST es-inventario WHERE
                       es-inventario.dt-saldo    = INPUT FRAME f-inventario fi-inv-dt  AND 
                       es-inventario.nr-ficha    = inventario.nr-ficha                 AND 
                      (es-inventario.usuario[1] = c-seg-usuario                        OR
                       es-inventario.usuario[2] = c-seg-usuario                        OR
                       es-inventario.usuario[3] = c-seg-usuario)                       AND
                       es-inventario.contagem  <> INPUT FRAME f-inventario fi-inv-sel NO-LOCK NO-ERROR.
            IF AVAIL es-inventario THEN DO:

                message "Usu†rio n∆o pode ler a mesma Localizaá∆o!" view-as alert-box.
                
                ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-inventario = "".
                APPLY "entry":U TO fi-cod-barras IN FRAME f-inventario.
                RETURN NO-APPLY.

            END.
            */

            FIND FIRST es-inv-etiq WHERE
                       es-inv-etiq.nr-ficha     = inventario.nr-ficha                 AND 
                       es-inv-etiq.dt-saldo     = INPUT FRAME f-inventario fi-inv-dt  AND
                       es-inv-etiq.etiqueta     = i-id-etiqueta                       AND
                       es-inv-etiq.cod-localiz <> INPUT FRAME f-inventario fi-inv-loc NO-ERROR.
            if avail es-inv-etiq THEN DO:

                message "Etiqueta j† digita em uma Localizaá∆o Diferente" view-as alert-box.
                
                ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-inventario = "".
                APPLY "entry":U TO fi-cod-barras IN FRAME f-inventario.
                RETURN NO-APPLY.
        
            end.
        
           create es-inv-etiq.
           assign es-inv-etiq.etiqueta    = i-id-etiqueta
                  es-inv-etiq.dt-saldo    = INPUT FRAME f-inventario fi-inv-dt
                  es-inv-etiq.contagem    = INPUT FRAME f-inventario fi-inv-sel
                  es-inv-etiq.cod-localiz = INPUT FRAME f-inventario fi-inv-loc
                  es-inv-etiq.nr-ficha    = inventario.nr-ficha.
               
        end.
            
        ASSIGN fi-inv-item :SCREEN-VALUE IN FRAME f-inventario = c-it-codigo
               fi-inv-dep  :SCREEN-VALUE IN FRAME f-inventario = inventario.cod-depos
               fi-inv-lot  :SCREEN-VALUE IN FRAME f-inventario = inventario.lot
               fi-inv-ficha:SCREEN-VALUE IN FRAME f-inventario = string(inventario.nr-ficha, ">>>,>>9")
               fi-inv-qde  :SCREEN-VALUE IN FRAME f-inventario = string(d-quantidade)
               fi-inv-usuar:screen-value in frame f-inventario = c-seg-usuario.
      
        run pi-grava-inv.

        ASSIGN fi-cod-barras:SCREEN-VALUE IN FRAME f-inventario = "".
        APPLY "entry":U TO fi-cod-barras IN FRAME f-inventario.
        RETURN NO-APPLY.
          
    end.

    RELEASE es-inv-etiq.
    RELEASE es-inventario.
    RELEASE inventario.

end.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-upload-documento C-Win 
PROCEDURE pi-upload-documento :
/*--
  **  Procedure...: pi-updload-documento
  --*/

  DEFINE VARIABLE c_nameArchiveUpload AS CHARACTER NO-UNDO.
  DEFINE VARIABLE c_sourceFileName    AS CHARACTER NO-UNDO.
  DEFINE VARIABLE c_copyFileName      AS CHARACTER NO-UNDO.
  
  RUN pi-selecionar-documento.
  
  IF c-arquivo-upload = "" THEN 
     RETURN NO-APPLY.

  c-arquivo-upload    = REPLACE(c-arquivo-upload,"/","\").
  c_nameArchiveUpload = SUBSTRING(c-arquivo-upload,R-INDEX(c-arquivo-upload,"\") + 1,LENGTH(c-arquivo-upload)).

  c_sourceFileName    = c-arquivo-upload.
  c_copyFileName      = p-dir-geracao + c_nameArchiveUpload.

  FIND FIRST tt-documento WHERE 
             tt-documento.documento = c_nameArchiveUpload NO-LOCK NO-ERROR.

  IF AVAIL tt-documento THEN DO:

      MESSAGE "J† existe um arquivo com esse nome!" SKIP 
              "Deseja substiu°-lo ?"                VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO UPDATE l-substituir AS LOGICAL.

      IF NOT l-substituir THEN RETURN NO-APPLY.
      ELSE  DO:  
          OS-COPY VALUE ( p-dir-geracao + tt-documento.documento ) VALUE ( p-dir-geracao + "Backup\" + tt-documento.documento ).
      END.

  END.

  OS-COPY VALUE(c_sourceFileName) VALUE(c_copyFileName).
  
  MESSAGE "Arquivo " IF l-substituir THEN "substitu°do" 
                     ELSE                 "adicionado" " com sucesso!" VIEW-AS ALERT-BOX INFO BUTTONS OK.

  /*** OpenQuery ***/
  RUN  pi-buscar-documento.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-valida-foto-emb C-Win 
PROCEDURE pi-valida-foto-emb :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR l-foto-emb AS LOG  NO-UNDO.
DEF VAR arquivo    AS CHAR NO-UNDO.

ASSIGN p-nome-abrev    = es-ped-item-fat.nome-abrev
       p-nr-pedcli     = es-ped-item-fat.nr-pedcli
       p-nr-seq-embarq = STRING(es-pre-embarque-fat.nr-seq-embarq).

{esp/esft4002-emb.i}

INPUT FROM OS-DIR(p-dir-geracao) NO-ATTR-LIST.

REPEAT :

  IMPORT arquivo.

  IF arquivo BEGINS '.' THEN
      NEXT.

  ASSIGN l-foto-emb = YES.

END.

IF l-foto-emb = NO THEN
    RETURN "NOK".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-verifica-fracao C-Win 
PROCEDURE pi-verifica-fracao :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR d-qtde-lida AS DEC NO-UNDO.

IF STRING(d-quantidade) MATCHES "*,*" THEN DO:

    FOR EACH es-rep-prod WHERE 
             es-rep-prod.nr-ord-prod = i-nr-ord-prod NO-LOCK:

        d-qtde-lida = d-qtde-lida +  es-rep-prod.qt-reporte.

    END.
    
    IF d-qtde-lida + d-quantidade = ord-prod.qt-ordem THEN DO:
    
        FOR EACH es-rep-prod WHERE 
                 es-rep-prod.nr-ord-prod = i-nr-ord-prod EXCLUSIVE-LOCK:
                            
            DELETE es-rep-prod.
            
        END.

        ASSIGN d-quantidade = d-qtde-lida + d-quantidade.
        RETURN "OK".

    END.

    CREATE es-rep-prod.
    ASSIGN es-rep-prod.nr-ord-prod = i-nr-ord-prod
           es-rep-prod.it-codigo   = c-it-codigo
           es-rep-prod.id-etiqueta = i-id-etiqueta
           es-rep-prod.qt-reporte  = d-quantidade
           es-rep-prod.usuario     = INPUT FRAME f-reporte-fabrica fi-cod-operador
           es-rep-prod.data        = TODAY
           es-rep-prod.hora        = STRING(TIME,"HH:MM")
           es-rep-prod.log-1       = YES.

    RETURN "FRACAO".

END.

RETURN "OK".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE piMudaSitAlocacao C-Win 
PROCEDURE piMudaSitAlocacao :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER p-nome-abrev    AS CHAR NO-UNDO.
DEF INPUT PARAMETER p-nr-pedcli     AS CHAR NO-UNDO.

DEF VAR l-nao-alocado      AS LOG NO-UNDO.
DEF VAR l-alocado-par      AS LOG NO-UNDO.
DEF VAR l-alocado-tot      AS LOG NO-UNDO.

DEF BUFFER b-ped-venda FOR ped-venda.
DEF BUFFER b-ped-item  FOR ped-item.

FIND b-ped-venda EXCLUSIVE-LOCK 
     WHERE b-ped-venda.nome-abrev = p-nome-abrev 
       AND b-ped-venda.nr-pedcli  = p-nr-pedcli   NO-ERROR.
IF AVAIL b-ped-venda THEN DO:

   ASSIGN l-nao-alocado = NO
          l-alocado-par = NO  
          l-alocado-tot = NO. 

   FOR EACH b-ped-item NO-LOCK OF b-ped-venda:
       CASE b-ped-item.cod-sit-pre:
           WHEN 1 THEN ASSIGN l-nao-alocado = YES.
           WHEN 2 THEN ASSIGN l-alocado-par = YES.
           WHEN 3 THEN ASSIGN l-alocado-tot = YES.
       END CASE.
   END.
   IF l-nao-alocado = NO AND 
      l-alocado-par = NO AND 
      l-alocado-tot = YES THEN
      ASSIGN b-ped-venda.cod-sit-pre = 3
             b-ped-venda.dsp-pre-fat = YES.

   IF (l-nao-alocado = YES OR 
       l-nao-alocado = NO) AND 
       l-alocado-par = YES AND 
       l-alocado-tot = NO THEN
      ASSIGN b-ped-venda.cod-sit-pre = 2
             b-ped-venda.dsp-pre-fat = YES.

   IF l-nao-alocado = YES AND 
      l-alocado-par = NO  AND 
      l-alocado-tot = NO  THEN
      ASSIGN b-ped-venda.cod-sit-pre = 1.

   IF l-nao-alocado = YES  AND 
      l-alocado-par = YES  AND 
      l-alocado-tot = YES  THEN
      ASSIGN b-ped-venda.cod-sit-pre = 2
             b-ped-venda.dsp-pre-fat = YES.

END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

