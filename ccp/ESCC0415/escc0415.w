&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
*/
&Scoped-define WINDOW-NAME C-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS C-Win 
/********************************************************************************
** Copyright DATASUL S.A. (1997)
** Todos os Direitos Reservados.
**
** Este fonte e de propriedade exclusiva da DATASUL, sua reproducao
** parcial ou total por qualquer meio, so podera ser feita mediante
** autorizacao expressa.
*******************************************************************************/
{include/i-prgvrs.i CC0415 2.00.00.037 } /*** 010037 ***/



&IF "{&EMSFND_VERSION}" >= "1.00" &THEN
{include/i-license-manager.i cc0415 MCC}
&ENDIF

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
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* Create an unnamed pool to store all the widgets created 
     by this procedure. This is a good default which assures
     that this procedure's triggers and internal procedures 
     will execute in this procedure's storage, and that proper
     cleanup will occur on deletion of the procedure. */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* Preprocessadores do Template de Relat¢rio                            */
/* Obs: Retirar o valor do preprocessador  para as p†ginas que n∆o existirem  */

&GLOBAL-DEFINE PGSEL f-pg-sel
&GLOBAL-DEFINE PGCLA f-pg-cla
&GLOBAL-DEFINE PGPAR f-pg-par
&GLOBAL-DEFINE PGDIG
&GLOBAL-DEFINE PGIMP f-pg-imp

/* Include Com as Vari†veis Globais */
{utp/ut-glob.i}

{cdp/cdcfgmat.i}

/* Parameters Definitions ---                                           */

/* Temporary Table Definitions ---                                      */

/* Definiá∆o tt-param, tt-digita e tt-raw-digita */
{ccp/escc0415.i}

define buffer b-tt-digita for tt-digita.

/* Transfer Definitions */

def var raw-param        as raw no-undo.

/* Local Variable Definitions ---                                       */

def var l-ok               as logical no-undo.
def var c-arq-digita       as char    no-undo.
def var c-terminal         as char    no-undo.

def var c-lista-classific-1 as char no-undo.
def var c-lista-classific-2 as char no-undo.
def var c-lista-classific-3 as char no-undo.

DEFINE VARIABLE c-lista-1 AS CHARACTER NO-UNDO.
DEFINE VARIABLE c-lista-2 AS CHARACTER NO-UNDO.
DEFINE VARIABLE c-lista-3 AS CHARACTER NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window
&Scoped-define DB-AWARE no

/* Name of designated FRAME-NAME and/or first browse and/or first query */
&Scoped-define FRAME-NAME f-pg-cla

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS cb-classif-1 cb-classif-2 cb-classif-3 
&Scoped-Define DISPLAYED-OBJECTS cb-classif-1 cb-classif-2 cb-classif-3 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR C-Win AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE VARIABLE cb-classif-1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "1a Classificaá∆o" 
     VIEW-AS COMBO-BOX INNER-LINES 2
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 16 BY 1 NO-UNDO.

DEFINE VARIABLE cb-classif-2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "2a Classificaá∆o" 
     VIEW-AS COMBO-BOX INNER-LINES 12
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 32.29 BY 1 NO-UNDO.

DEFINE VARIABLE cb-classif-3 AS CHARACTER FORMAT "X(256)":U 
     LABEL "3a Classificaá∆o" 
     VIEW-AS COMBO-BOX INNER-LINES 8
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 41.86 BY 1 NO-UNDO.

DEFINE BUTTON bt-arquivo 
     IMAGE-UP FILE "image~\im-sea":U
     IMAGE-INSENSITIVE FILE "image~\ii-sea":U
     LABEL "" 
     SIZE 4 BY 1.

DEFINE BUTTON bt-config-impr 
     IMAGE-UP FILE "image~\im-cfprt":U
     LABEL "" 
     SIZE 4 BY 1.

DEFINE VARIABLE c-arquivo AS CHARACTER 
     VIEW-AS EDITOR MAX-CHARS 256
     SIZE 40 BY .88
     BGCOLOR 15  NO-UNDO.

DEFINE VARIABLE text-destino AS CHARACTER FORMAT "X(256)":U INITIAL " Destino" 
      VIEW-AS TEXT 
     SIZE 9.14 BY .63 NO-UNDO.

DEFINE VARIABLE text-modo AS CHARACTER FORMAT "X(256)":U INITIAL "Execuá∆o" 
      VIEW-AS TEXT 
     SIZE 10.86 BY .63 NO-UNDO.

DEFINE VARIABLE text-opcao AS CHARACTER FORMAT "X(23)":U INITIAL "ParÉmetros de Impress∆o" 
      VIEW-AS TEXT 
     SIZE 25.14 BY .67 NO-UNDO.

DEFINE VARIABLE rs-destino AS INTEGER INITIAL 2 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "Impressora", 1,
"Arquivo", 2,
"Terminal", 3,
"Planilha", 4
     SIZE 41.72 BY 1.08 NO-UNDO.

DEFINE VARIABLE rs-execucao AS INTEGER INITIAL 1 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "On-Line", 1,
"Batch", 2
     SIZE 27.72 BY .92 NO-UNDO.

DEFINE RECTANGLE RECT-13
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 46.29 BY 1.71.

DEFINE RECTANGLE RECT-7
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 46.29 BY 2.92.

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 46.29 BY 1.71.

DEFINE VARIABLE tg-param AS LOGICAL INITIAL yes 
     LABEL "&Imprimir parÉmetros" 
     VIEW-AS TOGGLE-BOX
     SIZE 24.29 BY .83 NO-UNDO.

DEFINE BUTTON bt-comp 
     LABEL "Compradores" 
     SIZE 15 BY 1.13.

DEFINE BUTTON bt-dep 
     LABEL "Dep¢sitos" 
     SIZE 15 BY 1.13.

DEFINE BUTTON bt-forn 
     LABEL "Fornecedores" 
     SIZE 15 BY 1.13.

DEFINE VARIABLE c-desc-moeda AS CHARACTER FORMAT "X(12)":U 
     VIEW-AS FILL-IN 
     SIZE 21 BY .88 NO-UNDO.

DEFINE VARIABLE da-conv AS DATE FORMAT "99/99/9999":U 
     LABEL "Data de Convers∆o" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1 NO-UNDO.

DEFINE VARIABLE i-moeda AS INTEGER FORMAT ">9":U INITIAL 0 
     LABEL "Moeda" 
     VIEW-AS FILL-IN 
     SIZE 5 BY .88 NO-UNDO.

DEFINE VARIABLE text-ordem AS CHARACTER FORMAT "X(256)":U INITIAL "Ordens" 
      VIEW-AS TEXT 
     SIZE 8.14 BY .63 NO-UNDO.

DEFINE VARIABLE txt-orig AS CHARACTER FORMAT "X(256)":U INITIAL "Origem" 
      VIEW-AS TEXT 
     SIZE 8 BY .67 NO-UNDO.

DEFINE VARIABLE txt-orig-2 AS CHARACTER FORMAT "X(256)":U INITIAL "Saldos" 
      VIEW-AS TEXT 
     SIZE 8 BY .67 NO-UNDO.

DEFINE VARIABLE rs-conv AS INTEGER INITIAL 1 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "Cotaá∆o", 1,
"Atual", 2
     SIZE 26 BY .92 NO-UNDO.

DEFINE RECTANGLE RECT-14
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 41 BY 3.42.

DEFINE RECTANGLE rt-ordem
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 29 BY 5.92.

DEFINE RECTANGLE rt-origem
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 29 BY 3.33.

DEFINE RECTANGLE rt-origem-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 24.43 BY 3.17.

DEFINE VARIABLE l-confir AS LOGICAL INITIAL yes 
     LABEL "Confirmadas" 
     VIEW-AS TOGGLE-BOX
     SIZE 22 BY .88 NO-UNDO.

DEFINE VARIABLE l-cotada AS LOGICAL INITIAL yes 
     LABEL "Cotadas" 
     VIEW-AS TOGGLE-BOX
     SIZE 22 BY .88 NO-UNDO.

DEFINE VARIABLE l-dep AS LOGICAL INITIAL yes 
     LABEL "Dependente" 
     VIEW-AS TOGGLE-BOX
     SIZE 15 BY .83 NO-UNDO.

DEFINE VARIABLE l-elimin AS LOGICAL INITIAL no 
     LABEL "Eliminadas" 
     VIEW-AS TOGGLE-BOX
     SIZE 22 BY .88 NO-UNDO.

DEFINE VARIABLE l-emcota AS LOGICAL INITIAL yes 
     LABEL "Em Cotaá∆o" 
     VIEW-AS TOGGLE-BOX
     SIZE 22 BY .88 NO-UNDO.

DEFINE VARIABLE l-indep AS LOGICAL INITIAL yes 
     LABEL "Independente" 
     VIEW-AS TOGGLE-BOX
     SIZE 16 BY .83 NO-UNDO.

DEFINE VARIABLE l-manual AS LOGICAL INITIAL yes 
     LABEL "Manual" 
     VIEW-AS TOGGLE-BOX
     SIZE 11.57 BY .83 NO-UNDO.

DEFINE VARIABLE l-naocot AS LOGICAL INITIAL yes 
     LABEL "N∆o Confirmadas" 
     VIEW-AS TOGGLE-BOX
     SIZE 22 BY .88 NO-UNDO.

DEFINE VARIABLE l-narrativa-item AS LOGICAL INITIAL no 
     LABEL "Narrativa do Item da Ordem de Compra" 
     VIEW-AS TOGGLE-BOX
     SIZE 39.86 BY .88 NO-UNDO.

DEFINE VARIABLE l-narrativa-ordem AS LOGICAL INITIAL no 
     LABEL "Narrativa da Ordem de Compra" 
     VIEW-AS TOGGLE-BOX
     SIZE 32.86 BY .88 NO-UNDO.

DEFINE VARIABLE l-pend-parc AS LOGICAL INITIAL yes 
     LABEL "Pendentes Parcial" 
     VIEW-AS TOGGLE-BOX
     SIZE 20.72 BY .83 NO-UNDO.

DEFINE VARIABLE l-pend-tot AS LOGICAL INITIAL yes 
     LABEL "Pendentes Total" 
     VIEW-AS TOGGLE-BOX
     SIZE 19.72 BY .83 NO-UNDO.

DEFINE VARIABLE l-saldo-zero AS LOGICAL INITIAL no 
     LABEL "Saldo Zero" 
     VIEW-AS TOGGLE-BOX
     SIZE 16.29 BY .83 NO-UNDO.

DEFINE VARIABLE l-termin AS LOGICAL INITIAL no 
     LABEL "Recebidas" 
     VIEW-AS TOGGLE-BOX
     SIZE 22 BY .88 NO-UNDO.

DEFINE VARIABLE tg-desconsidera-cn AS LOGICAL INITIAL no 
     LABEL "Desconsidera Contratos" 
     VIEW-AS TOGGLE-BOX
     SIZE 24.57 BY .83 NO-UNDO.

DEFINE VARIABLE tg-impr-mat-uneg AS LOGICAL INITIAL no 
     LABEL "Imprime Matriz de Unidade de Neg¢cio" 
     VIEW-AS TOGGLE-BOX
     SIZE 39 BY .83 NO-UNDO.

DEFINE BUTTON bt-mais 
     LABEL "Mais..." 
     SIZE 10.57 BY 1.

DEFINE VARIABLE c-descricao-f AS CHARACTER FORMAT "x(18)" INITIAL "ZZZZZZZZZZZZZZZZZZ" 
     VIEW-AS FILL-IN 
     SIZE 19 BY .88.

DEFINE VARIABLE c-descricao-i AS CHARACTER FORMAT "X(18)":U 
     LABEL "Descriá∆o" 
     VIEW-AS FILL-IN 
     SIZE 19 BY .88 NO-UNDO.

DEFINE VARIABLE c-estabelec-f AS CHARACTER FORMAT "x(5)" INITIAL "ZZZZZ" 
     VIEW-AS FILL-IN 
     SIZE 11 BY .88 NO-UNDO.

DEFINE VARIABLE c-estabelec-i LIKE estabelec.cod-estabel
     VIEW-AS FILL-IN 
     SIZE 11 BY .88 NO-UNDO.

DEFINE VARIABLE c-familia-f AS CHARACTER FORMAT "x(8)" INITIAL "ZZZZZZZZ" 
     VIEW-AS FILL-IN 
     SIZE 12 BY .88.

DEFINE VARIABLE c-familia-f-2 AS CHARACTER FORMAT "x(8)" INITIAL "ZZZZZZZZ" 
     VIEW-AS FILL-IN 
     SIZE 12 BY .88.

DEFINE VARIABLE c-familia-i AS CHARACTER FORMAT "x(8)" 
     LABEL "Fam°lia 1":R9 
     VIEW-AS FILL-IN 
     SIZE 12.43 BY .88.

DEFINE VARIABLE c-familia-i-2 AS CHARACTER FORMAT "x(8)" 
     LABEL "Fam°lia 2":R9 
     VIEW-AS FILL-IN 
     SIZE 12.43 BY .88.

DEFINE VARIABLE c-item-f AS CHARACTER FORMAT "x(16)" INITIAL "ZZZZZZZZZZZZZZZZ" 
     VIEW-AS FILL-IN 
     SIZE 17 BY .88.

DEFINE VARIABLE c-item-i AS CHARACTER FORMAT "x(16)" 
     LABEL "Item":R5 
     VIEW-AS FILL-IN 
     SIZE 17.43 BY .88.

DEFINE VARIABLE c-nome-abrev-f AS CHARACTER FORMAT "X(12)" INITIAL "ZZZZZZZZZZZZ" 
     VIEW-AS FILL-IN 
     SIZE 17 BY .88.

DEFINE VARIABLE c-nome-abrev-i AS CHARACTER FORMAT "X(12)" 
     LABEL "Nome Abrev Fornec":R17 
     VIEW-AS FILL-IN 
     SIZE 16.43 BY .88.

DEFINE VARIABLE fi-unid-neg-f AS CHARACTER FORMAT "X(3)" INITIAL "ZZZ" 
     VIEW-AS FILL-IN 
     SIZE 5 BY .88 NO-UNDO.

DEFINE VARIABLE fi-unid-neg-i AS CHARACTER FORMAT "X(3)" 
     LABEL "Unidade de Neg¢cio":R18 
     VIEW-AS FILL-IN 
     SIZE 5 BY .88 NO-UNDO.

DEFINE VARIABLE i-fornec-f AS INTEGER FORMAT ">>>>>>>>9" INITIAL 999999999 
     VIEW-AS FILL-IN 
     SIZE 12 BY .88.

DEFINE VARIABLE i-fornec-i AS INTEGER FORMAT ">>>>>>>>9" INITIAL 0 
     LABEL "C¢digo Fornecedor":R17 
     VIEW-AS FILL-IN 
     SIZE 11.43 BY .88.

DEFINE VARIABLE i-grupo-f AS INTEGER FORMAT ">9" INITIAL 99 
     VIEW-AS FILL-IN 
     SIZE 4 BY .88.

DEFINE VARIABLE i-grupo-fornec-f AS INTEGER FORMAT ">9" INITIAL 99 
     VIEW-AS FILL-IN 
     SIZE 4 BY .88.

DEFINE VARIABLE i-grupo-fornec-i AS INTEGER FORMAT ">9" INITIAL 0 
     LABEL "Grupo Fornecedor":R16 
     VIEW-AS FILL-IN 
     SIZE 4 BY .88.

DEFINE VARIABLE i-grupo-i AS INTEGER FORMAT ">9" INITIAL 0 
     LABEL "Grupo de Estoque":R16 
     VIEW-AS FILL-IN 
     SIZE 4 BY .88.

DEFINE IMAGE IMAGE-137
     FILENAME "image~\im-fir":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-138
     FILENAME "image~\im-las":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-141
     FILENAME "image~\im-fir":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-142
     FILENAME "image~\im-las":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-39
     FILENAME "image~\im-fir":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-40
     FILENAME "image~\im-las":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-77
     FILENAME "image~\im-fir":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-78
     FILENAME "image~\im-las":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-79
     FILENAME "image~\im-fir":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-80
     FILENAME "image~\im-las":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-81
     FILENAME "image~\im-fir":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-82
     FILENAME "image~\im-las":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-83
     FILENAME "image~\im-fir":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-84
     FILENAME "image~\im-las":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-85
     FILENAME "image~\im-fir":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-86
     FILENAME "image~\im-las":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-87
     FILENAME "image~\im-fir":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-88
     FILENAME "image~\im-las":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-89
     FILENAME "image~\im-fir":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-90
     FILENAME "image~\im-las":U
     SIZE 3 BY .88.

DEFINE BUTTON bt-volta 
     LABEL "Volta..." 
     SIZE 10.57 BY 1.

DEFINE VARIABLE c-comprador-f AS CHARACTER FORMAT "X(12)" INITIAL "ZZZZZZZZZZZZ" 
     VIEW-AS FILL-IN 
     SIZE 17 BY .88.

DEFINE VARIABLE c-comprador-f-2 AS CHARACTER FORMAT "X(12)" INITIAL "ZZZZZZZZZZZZ" 
     VIEW-AS FILL-IN 
     SIZE 17 BY .88.

DEFINE VARIABLE c-comprador-i AS CHARACTER FORMAT "X(12)" 
     LABEL "Comprador 1":R11 
     VIEW-AS FILL-IN 
     SIZE 16.43 BY .88.

DEFINE VARIABLE c-comprador-i-2 AS CHARACTER FORMAT "X(12)" 
     LABEL "Comprador 2":R11 
     VIEW-AS FILL-IN 
     SIZE 16.43 BY .88.

DEFINE VARIABLE c-custo-f AS CHARACTER FORMAT "X(11)" INITIAL "ZZZZZZZZZZZ" 
     VIEW-AS FILL-IN 
     SIZE 11.43 BY .88.

DEFINE VARIABLE c-custo-i AS CHARACTER FORMAT "X(11)" 
     LABEL "Centro Custo":R13 
     VIEW-AS FILL-IN 
     SIZE 11.43 BY .88.

DEFINE VARIABLE c-depos-f AS CHARACTER FORMAT "X(3)" INITIAL "ZZZ" 
     VIEW-AS FILL-IN 
     SIZE 5 BY .88.

DEFINE VARIABLE c-depos-i AS CHARACTER FORMAT "X(3)" 
     LABEL "Dep¢sito":R11 
     VIEW-AS FILL-IN 
     SIZE 5 BY .88.

DEFINE VARIABLE c-requis-f AS CHARACTER FORMAT "X(12)" INITIAL "ZZZZZZZZZZZZ" 
     VIEW-AS FILL-IN 
     SIZE 17 BY .88.

DEFINE VARIABLE c-requis-i AS CHARACTER FORMAT "X(12)" 
     LABEL "Requisitante":R15 
     VIEW-AS FILL-IN 
     SIZE 16.43 BY .88.

DEFINE VARIABLE da-emissao-f AS DATE FORMAT "99/99/9999" INITIAL 12/31/9999 
     VIEW-AS FILL-IN 
     SIZE 12.86 BY .88.

DEFINE VARIABLE da-emissao-i AS DATE FORMAT "99/99/9999" INITIAL &IF "{&ems_dbtype}":U = "MSS":U &THEN 01/01/1800 &ELSE 01/01/001  &ENDIF 
     LABEL "Data Emiss∆o":R12 
     VIEW-AS FILL-IN 
     SIZE 12.86 BY .88.

DEFINE VARIABLE da-entrega-f AS DATE FORMAT "99/99/9999" INITIAL 12/31/9999 
     VIEW-AS FILL-IN 
     SIZE 12.86 BY .88.

DEFINE VARIABLE da-entrega-i AS DATE FORMAT "99/99/9999" INITIAL &IF "{&ems_dbtype}":U = "MSS":U &THEN 01/01/1800 &ELSE 01/01/001  &ENDIF 
     LABEL "Data Entrega":R18 
     VIEW-AS FILL-IN 
     SIZE 12.86 BY .88.

DEFINE VARIABLE da-pedido-f AS DATE FORMAT "99/99/9999" INITIAL 12/31/9999 
     VIEW-AS FILL-IN 
     SIZE 12.86 BY .88.

DEFINE VARIABLE da-pedido-i AS DATE FORMAT "99/99/9999" INITIAL &IF "{&ems_dbtype}":U = "MSS":U &THEN 01/01/1800 &ELSE 01/01/001  &ENDIF 
     LABEL "Data Pedido":R11 
     VIEW-AS FILL-IN 
     SIZE 12.86 BY .88.

DEFINE VARIABLE i-nr-processo-f AS INTEGER FORMAT ">>>,>>9" INITIAL 999999 
     VIEW-AS FILL-IN 
     SIZE 9.43 BY .88.

DEFINE VARIABLE i-nr-processo-i AS INTEGER FORMAT ">>>,>>9" INITIAL 0 
     LABEL "Processo de Compra":R22 
     VIEW-AS FILL-IN 
     SIZE 9 BY .88.

DEFINE VARIABLE i-numero-f AS INTEGER FORMAT "zzzzz9":U INITIAL 999999 
     VIEW-AS FILL-IN 
     SIZE 9 BY .88 NO-UNDO.

DEFINE VARIABLE i-numero-i AS INTEGER FORMAT "zzzzz9":U INITIAL 0 
     LABEL "N£mero da Ordem" 
     VIEW-AS FILL-IN 
     SIZE 9 BY .88 NO-UNDO.

DEFINE VARIABLE i-sequencia-f AS INTEGER FORMAT ">9":U INITIAL 99 
     VIEW-AS FILL-IN 
     SIZE 4 BY .88 NO-UNDO.

DEFINE VARIABLE i-sequencia-i AS INTEGER FORMAT ">9":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 4 BY .88 NO-UNDO.

DEFINE IMAGE IMAGE-105
     FILENAME "image~\im-las":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-108
     FILENAME "image~\im-fir":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-110
     FILENAME "image~\im-fir":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-115
     FILENAME "image~\im-las":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-116
     FILENAME "image~\im-fir":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-118
     FILENAME "image~\im-las":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-119
     FILENAME "image~\im-fir":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-120
     FILENAME "image~\im-las":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-123
     FILENAME "image~\im-fir":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-124
     FILENAME "image~\im-las":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-125
     FILENAME "image~\im-fir":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-126
     FILENAME "image~\im-las":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-128
     FILENAME "image~\im-fir":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-129
     FILENAME "image~\im-fir":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-130
     FILENAME "image~\im-las":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-134
     FILENAME "image~\im-las":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-135
     FILENAME "image~\im-las":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-136
     FILENAME "image~\im-fir":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-139
     FILENAME "image~\im-fir":U
     SIZE 3 BY .88.

DEFINE IMAGE IMAGE-140
     FILENAME "image~\im-las":U
     SIZE 3 BY .88.

DEFINE BUTTON bt-ajuda 
     LABEL "Ajuda" 
     SIZE 10 BY 1.

DEFINE BUTTON bt-cancelar AUTO-END-KEY 
     LABEL "Fechar" 
     SIZE 10 BY 1.

DEFINE BUTTON bt-executar 
     LABEL "Executar" 
     SIZE 10 BY 1.

DEFINE IMAGE im-pg-cla
     FILENAME "image~\im-fldup":U
     SIZE 15.72 BY 1.21.

DEFINE IMAGE im-pg-imp
     FILENAME "image~\im-fldup":U
     SIZE 15.72 BY 1.21.

DEFINE IMAGE im-pg-par
     FILENAME "image~\im-fldup":U
     SIZE 15.72 BY 1.21.

DEFINE IMAGE im-pg-sel
     FILENAME "image~\im-fldup":U
     SIZE 15.72 BY 1.21.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE    
     SIZE 79 BY 1.42
     BGCOLOR 7 .

DEFINE RECTANGLE RECT-11
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 9.86 BY .96.

DEFINE RECTANGLE RECT-6
     EDGE-PIXELS 0    
     SIZE 78.72 BY .13
     BGCOLOR 7 .

DEFINE RECTANGLE rt-folder
     EDGE-PIXELS 1 GRAPHIC-EDGE  NO-FILL   
     SIZE 79 BY 11.38
     FGCOLOR 0 .

DEFINE RECTANGLE rt-folder-left
     EDGE-PIXELS 0    
     SIZE .43 BY 11.21
     BGCOLOR 15 .

DEFINE RECTANGLE rt-folder-right
     EDGE-PIXELS 0    
     SIZE .43 BY 11.17
     BGCOLOR 7 .

DEFINE RECTANGLE rt-folder-top
     EDGE-PIXELS 0    
     SIZE 78.72 BY .13
     BGCOLOR 15 .


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME f-relat
     bt-executar AT ROW 14.5 COL 3 HELP
          "Dispara a execuá∆o do relat¢rio"
     bt-cancelar AT ROW 14.5 COL 14 HELP
          "Fechar"
     bt-ajuda AT ROW 14.5 COL 70 HELP
          "Ajuda"
     im-pg-cla AT ROW 1.5 COL 17.86
     RECT-11 AT ROW 8 COL 38
     im-pg-sel AT ROW 1.5 COL 2.14
     im-pg-imp AT ROW 1.5 COL 49.29
     RECT-6 AT ROW 13.88 COL 2.14
     rt-folder-left AT ROW 2.54 COL 2.14
     im-pg-par AT ROW 1.5 COL 33.57
     rt-folder AT ROW 2.5 COL 2
     RECT-1 AT ROW 14.25 COL 2
     rt-folder-top AT ROW 2.54 COL 2.14
     rt-folder-right AT ROW 2.67 COL 80.43
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 81 BY 14.83.

DEFINE FRAME f-pg-sel
     c-estabelec-i AT ROW 1 COL 25 COLON-ALIGNED HELP
          ""
     c-estabelec-f AT ROW 1 COL 51 COLON-ALIGNED NO-LABEL
     c-familia-i AT ROW 1.92 COL 25 COLON-ALIGNED
     c-familia-f AT ROW 1.92 COL 51 COLON-ALIGNED NO-LABEL
     c-familia-i-2 AT ROW 2.83 COL 25 COLON-ALIGNED
     c-familia-f-2 AT ROW 2.83 COL 51 COLON-ALIGNED NO-LABEL
     i-grupo-i AT ROW 3.75 COL 25 COLON-ALIGNED
     i-grupo-f AT ROW 3.75 COL 51 COLON-ALIGNED NO-LABEL
     c-item-i AT ROW 4.67 COL 25 COLON-ALIGNED
     c-item-f AT ROW 4.67 COL 51 COLON-ALIGNED NO-LABEL
     c-descricao-i AT ROW 5.63 COL 25 COLON-ALIGNED
     c-descricao-f AT ROW 5.63 COL 51 COLON-ALIGNED NO-LABEL
     i-grupo-fornec-i AT ROW 6.54 COL 25 COLON-ALIGNED
     i-grupo-fornec-f AT ROW 6.54 COL 51 COLON-ALIGNED NO-LABEL
     i-fornec-i AT ROW 7.5 COL 25 COLON-ALIGNED
     i-fornec-f AT ROW 7.5 COL 53.14 NO-LABEL
     c-nome-abrev-i AT ROW 8.5 COL 25 COLON-ALIGNED
     c-nome-abrev-f AT ROW 8.5 COL 51 COLON-ALIGNED NO-LABEL
     fi-unid-neg-i AT ROW 9.5 COL 25 COLON-ALIGNED HELP
          "C¢digo Unidade Neg¢cio"
     fi-unid-neg-f AT ROW 9.5 COL 51 COLON-ALIGNED HELP
          "C¢digo Unidade Neg¢cio" NO-LABEL
     bt-mais AT ROW 10.58 COL 51
     IMAGE-87 AT ROW 7.5 COL 46
     IMAGE-83 AT ROW 5.63 COL 46
     IMAGE-89 AT ROW 8.5 COL 46
     IMAGE-85 AT ROW 6.54 COL 46
     IMAGE-138 AT ROW 2.83 COL 50
     IMAGE-39 AT ROW 1 COL 46
     IMAGE-86 AT ROW 6.54 COL 50
     IMAGE-79 AT ROW 3.75 COL 46
     IMAGE-78 AT ROW 1.92 COL 50
     IMAGE-90 AT ROW 8.5 COL 50
     IMAGE-40 AT ROW 1 COL 50
     IMAGE-80 AT ROW 3.75 COL 50
     IMAGE-84 AT ROW 5.63 COL 49.86
     IMAGE-82 AT ROW 4.67 COL 50
     IMAGE-88 AT ROW 7.5 COL 50
     IMAGE-77 AT ROW 1.92 COL 46
     IMAGE-137 AT ROW 2.83 COL 46
     IMAGE-81 AT ROW 4.67 COL 46
     IMAGE-141 AT ROW 9.5 COL 46
     IMAGE-142 AT ROW 9.5 COL 50
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 3 ROW 3
         SIZE 76.14 BY 10.75.

DEFINE FRAME f-pg-par
     l-naocot AT ROW 1.58 COL 5
     l-emcota AT ROW 2.46 COL 5
     l-cotada AT ROW 3.42 COL 5
     l-confir AT ROW 4.38 COL 5
     l-termin AT ROW 5.33 COL 5
     l-elimin AT ROW 6.29 COL 5
     l-manual AT ROW 8.17 COL 5
     l-dep AT ROW 9.08 COL 4.86
     l-indep AT ROW 10.08 COL 4.72
     i-moeda AT ROW 1.58 COL 42.72 COLON-ALIGNED
     c-desc-moeda AT ROW 1.58 COL 47.72 COLON-ALIGNED NO-LABEL
     rs-conv AT ROW 2.58 COL 47 NO-LABEL
     da-conv AT ROW 3.54 COL 67.72 RIGHT-ALIGNED
     l-narrativa-ordem AT ROW 4.88 COL 34.43
     l-narrativa-item AT ROW 5.67 COL 34.43
     tg-impr-mat-uneg AT ROW 6.5 COL 34.43
     tg-desconsidera-cn AT ROW 7.29 COL 34.43
     l-saldo-zero AT ROW 8.79 COL 35.29
     l-pend-tot AT ROW 9.63 COL 35.29
     l-pend-parc AT ROW 10.5 COL 35.29
     bt-forn AT ROW 7.75 COL 59.29
     bt-comp AT ROW 9.04 COL 59.14
     bt-dep AT ROW 10.33 COL 59.29
     text-ordem AT ROW 1 COL 1.86 COLON-ALIGNED NO-LABEL
     txt-orig AT ROW 7.38 COL 2 COLON-ALIGNED NO-LABEL
     txt-orig-2 AT ROW 8.08 COL 32.29 COLON-ALIGNED NO-LABEL
     "Data Cotaá∆o:" VIEW-AS TEXT
          SIZE 13 BY .67 AT ROW 2.71 COL 33.86
     "Convers∆o" VIEW-AS TEXT
          SIZE 11 BY .67 AT ROW 1 COL 34
     rt-ordem AT ROW 1.33 COL 3
     rt-origem-2 AT ROW 8.33 COL 33.29
     rt-origem AT ROW 7.67 COL 3
     RECT-14 AT ROW 1.33 COL 33
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 3 ROW 3
         SIZE 76 BY 10.58.

DEFINE FRAME f-pg-imp
     rs-destino AT ROW 2.38 COL 3.29 HELP
          "Destino de Impress∆o do Relat¢rio" NO-LABEL
     bt-arquivo AT ROW 3.58 COL 43.29 HELP
          "Escolha do nome do arquivo"
     bt-config-impr AT ROW 3.58 COL 43.29 HELP
          "Configuraá∆o da impressora"
     c-arquivo AT ROW 3.63 COL 3.29 HELP
          "Nome do arquivo de destino do relat¢rio" NO-LABEL
     rs-execucao AT ROW 5.75 COL 3 HELP
          "Modo de Execuá∆o" NO-LABEL
     tg-param AT ROW 7.92 COL 4.72
     text-destino AT ROW 1.63 COL 3.86 NO-LABEL
     text-modo AT ROW 5 COL 1.29 COLON-ALIGNED NO-LABEL
     text-opcao AT ROW 7.13 COL 1.43 COLON-ALIGNED NO-LABEL
     RECT-9 AT ROW 5.29 COL 2.14
     RECT-7 AT ROW 1.92 COL 2.14
     RECT-13 AT ROW 7.46 COL 2.29
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 3 ROW 3
         SIZE 76.14 BY 10.58.

DEFINE FRAME f-pg-cla
     cb-classif-1 AT ROW 2.04 COL 22.57 COLON-ALIGNED
     cb-classif-2 AT ROW 3.33 COL 22.57 COLON-ALIGNED
     cb-classif-3 AT ROW 4.67 COL 22.43 COLON-ALIGNED
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 3 ROW 3
         SIZE 76 BY 10.58.

DEFINE FRAME f-pg-sel2
     c-comprador-i AT ROW 1.08 COL 25 COLON-ALIGNED
     c-comprador-f AT ROW 1.08 COL 51 COLON-ALIGNED NO-LABEL
     c-comprador-i-2 AT ROW 2 COL 25 COLON-ALIGNED
     c-comprador-f-2 AT ROW 2 COL 51 COLON-ALIGNED NO-LABEL
     i-nr-processo-i AT ROW 2.92 COL 25 COLON-ALIGNED
     i-nr-processo-f AT ROW 2.96 COL 51 COLON-ALIGNED NO-LABEL
     c-requis-i AT ROW 3.88 COL 25 COLON-ALIGNED
     c-requis-f AT ROW 3.92 COL 51 COLON-ALIGNED NO-LABEL
     i-numero-i AT ROW 4.79 COL 25 COLON-ALIGNED
     i-sequencia-i AT ROW 4.79 COL 34.29 COLON-ALIGNED NO-LABEL
     i-numero-f AT ROW 4.79 COL 51 COLON-ALIGNED NO-LABEL
     i-sequencia-f AT ROW 4.79 COL 60.43 COLON-ALIGNED NO-LABEL
     da-emissao-i AT ROW 5.75 COL 25 COLON-ALIGNED
     da-emissao-f AT ROW 5.75 COL 51 COLON-ALIGNED NO-LABEL
     da-pedido-i AT ROW 6.75 COL 25 COLON-ALIGNED
     da-pedido-f AT ROW 6.75 COL 51 COLON-ALIGNED NO-LABEL
     da-entrega-i AT ROW 7.71 COL 25 COLON-ALIGNED
     da-entrega-f AT ROW 7.75 COL 51 COLON-ALIGNED NO-LABEL
     c-depos-i AT ROW 8.67 COL 25 COLON-ALIGNED
     c-depos-f AT ROW 8.71 COL 51 COLON-ALIGNED NO-LABEL
     c-custo-i AT ROW 9.63 COL 25 COLON-ALIGNED
     c-custo-f AT ROW 9.63 COL 51 COLON-ALIGNED NO-LABEL
     bt-volta AT ROW 10.58 COL 51
     IMAGE-105 AT ROW 3.96 COL 50
     IMAGE-108 AT ROW 1.08 COL 46
     IMAGE-119 AT ROW 6.83 COL 46
     IMAGE-128 AT ROW 5.83 COL 46
     IMAGE-110 AT ROW 7.79 COL 46
     IMAGE-120 AT ROW 6.83 COL 50
     IMAGE-115 AT ROW 1.08 COL 50
     IMAGE-140 AT ROW 2 COL 50
     IMAGE-126 AT ROW 4.88 COL 50
     IMAGE-129 AT ROW 8.75 COL 46
     IMAGE-123 AT ROW 4.88 COL 46
     IMAGE-124 AT ROW 5.83 COL 50
     IMAGE-130 AT ROW 8.75 COL 50
     IMAGE-135 AT ROW 3 COL 50
     IMAGE-136 AT ROW 2 COL 46
     IMAGE-125 AT ROW 3.96 COL 46
     IMAGE-118 AT ROW 7.79 COL 50
     IMAGE-139 AT ROW 9.67 COL 46
     IMAGE-134 AT ROW 9.67 COL 50
     IMAGE-116 AT ROW 3 COL 46
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 3 ROW 3
         SIZE 76.43 BY 10.75
         FONT 1.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Window
   Allow: Basic,Browse,DB-Fields,Window,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW C-Win ASSIGN
         HIDDEN             = YES
         TITLE              = "Listagem das Ordens de Compra"
         HEIGHT             = 15
         WIDTH              = 81.57
         MAX-HEIGHT         = 25
         MAX-WIDTH          = 114.29
         VIRTUAL-HEIGHT     = 25
         VIRTUAL-WIDTH      = 114.29
         RESIZE             = yes
         SCROLL-BARS        = no
         STATUS-AREA        = yes
         BGCOLOR            = ?
         FGCOLOR            = ?
         KEEP-FRAME-Z-ORDER = yes
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _INCLUDED-LIB C-Win 
/* ************************* Included-Libraries *********************** */

{src/adm/method/containr.i}

{include/w-relat.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME




/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW C-Win
  VISIBLE,,RUN-PERSISTENT                                               */
/* REPARENT FRAME */
ASSIGN FRAME f-pg-cla:FRAME = FRAME f-relat:HANDLE
       FRAME f-pg-imp:FRAME = FRAME f-relat:HANDLE
       FRAME f-pg-par:FRAME = FRAME f-relat:HANDLE
       FRAME f-pg-sel:FRAME = FRAME f-relat:HANDLE
       FRAME f-pg-sel2:FRAME = FRAME f-relat:HANDLE.

/* SETTINGS FOR FRAME f-pg-cla
   FRAME-NAME                                                           */
/* SETTINGS FOR FRAME f-pg-imp
                                                                        */
/* SETTINGS FOR FILL-IN text-destino IN FRAME f-pg-imp
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
ASSIGN 
       text-destino:PRIVATE-DATA IN FRAME f-pg-imp     = 
                "Destino".

/* SETTINGS FOR FILL-IN text-modo IN FRAME f-pg-imp
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       text-modo:PRIVATE-DATA IN FRAME f-pg-imp     = 
                "Execuá∆o".

/* SETTINGS FOR FRAME f-pg-par
   Custom                                                               */
/* SETTINGS FOR FILL-IN c-desc-moeda IN FRAME f-pg-par
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN da-conv IN FRAME f-pg-par
   NO-ENABLE ALIGN-R                                                    */
/* SETTINGS FOR FILL-IN text-ordem IN FRAME f-pg-par
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       text-ordem:PRIVATE-DATA IN FRAME f-pg-par     = 
                "Ordens".

ASSIGN 
       tg-impr-mat-uneg:HIDDEN IN FRAME f-pg-par           = TRUE.

/* SETTINGS FOR FILL-IN txt-orig IN FRAME f-pg-par
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       txt-orig:PRIVATE-DATA IN FRAME f-pg-par     = 
                "Origem".

/* SETTINGS FOR FILL-IN txt-orig-2 IN FRAME f-pg-par
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       txt-orig-2:PRIVATE-DATA IN FRAME f-pg-par     = 
                "Saldos".

/* SETTINGS FOR FRAME f-pg-sel
                                                                        */
/* SETTINGS FOR FILL-IN c-estabelec-i IN FRAME f-pg-sel
   LIKE = mgadm.estabelec.cod-estabel EXP-SIZE                          */
ASSIGN 
       fi-unid-neg-f:HIDDEN IN FRAME f-pg-sel           = TRUE.

ASSIGN 
       fi-unid-neg-i:HIDDEN IN FRAME f-pg-sel           = TRUE.

/* SETTINGS FOR FILL-IN i-fornec-f IN FRAME f-pg-sel
   ALIGN-L                                                              */
/* SETTINGS FOR FRAME f-pg-sel2
                                                                        */
/* SETTINGS FOR FRAME f-relat
                                                                        */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME f-relat
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-6 IN FRAME f-relat
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE rt-folder IN FRAME f-relat
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE rt-folder-left IN FRAME f-relat
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE rt-folder-right IN FRAME f-relat
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE rt-folder-top IN FRAME f-relat
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(C-Win)
THEN C-Win:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME C-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL C-Win C-Win
ON END-ERROR OF C-Win /* Listagem das Ordens de Compra */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL C-Win C-Win
ON WINDOW-CLOSE OF C-Win /* Listagem das Ordens de Compra */
DO:
  /* This event will close the window and terminate the procedure.  */
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-relat
&Scoped-define SELF-NAME bt-ajuda
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-ajuda C-Win
ON CHOOSE OF bt-ajuda IN FRAME f-relat /* Ajuda */
DO:
   {include/ajuda.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-pg-imp
&Scoped-define SELF-NAME bt-arquivo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-arquivo C-Win
ON CHOOSE OF bt-arquivo IN FRAME f-pg-imp
DO:
    {include/i-rparq.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-relat
&Scoped-define SELF-NAME bt-cancelar
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-cancelar C-Win
ON CHOOSE OF bt-cancelar IN FRAME f-relat /* Fechar */
DO:
   apply "close" to this-procedure.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-pg-par
&Scoped-define SELF-NAME bt-comp
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-comp C-Win
ON CHOOSE OF bt-comp IN FRAME f-pg-par /* Compradores */
DO:
  run ccp/escc0415dig.w (input-output table tt-digita,
                       input "Comprador":U).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-pg-imp
&Scoped-define SELF-NAME bt-config-impr
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-config-impr C-Win
ON CHOOSE OF bt-config-impr IN FRAME f-pg-imp
DO:
   {include/i-rpimp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-pg-par
&Scoped-define SELF-NAME bt-dep
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-dep C-Win
ON CHOOSE OF bt-dep IN FRAME f-pg-par /* Dep¢sitos */
DO:
    run ccp/escc0415dig.w (input-output table tt-digita,
                         input "Deposito":U).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-relat
&Scoped-define SELF-NAME bt-executar
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-executar C-Win
ON CHOOSE OF bt-executar IN FRAME f-relat /* Executar */
DO:
   do  on error undo, return no-apply:
       run pi-executar.
   end.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-pg-par
&Scoped-define SELF-NAME bt-forn
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-forn C-Win
ON CHOOSE OF bt-forn IN FRAME f-pg-par /* Fornecedores */
DO:
  run ccp/escc0415dig.w (input-output table tt-digita,
                       input "Fornecedor":U).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-pg-sel
&Scoped-define SELF-NAME bt-mais
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-mais C-Win
ON CHOOSE OF bt-mais IN FRAME f-pg-sel /* Mais... */
DO:

  hide frame f-pg-sel.
  view frame f-pg-sel2.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-pg-sel2
&Scoped-define SELF-NAME bt-volta
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bt-volta C-Win
ON CHOOSE OF bt-volta IN FRAME f-pg-sel2 /* Volta... */
DO:
  hide frame f-pg-sel2.
  view frame f-pg-sel.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-pg-par
&Scoped-define SELF-NAME i-moeda
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL i-moeda C-Win
ON F5 OF i-moeda IN FRAME f-pg-par /* Moeda */
DO:
    {include/zoomvar.i &prog-zoom="adzoom/z01ad178.w"
                       &campo=i-moeda
                       &campozoom=mo-codigo}

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL i-moeda C-Win
ON LEAVE OF i-moeda IN FRAME f-pg-par /* Moeda */
DO:
   {include/leave.i &tabela=moeda
                     &atributo-ref=descricao
                     &variavel-ref=c-desc-moeda
                     &where="moeda.mo-codigo = input frame f-pg-par i-moeda"}
    find moeda
        where moeda.mo-codigo = input frame f-pg-par i-moeda no-lock no-error.
    if  not avail moeda then do:
        {utp/ut-liter.i Moeda * r}
        run utp/ut-msgs.p (input "show", input 56, input trim(return-value)).
        apply 'mouse-select-click' to im-pg-par in frame f-relat.
        apply 'entry'              to i-moeda   in frame f-pg-par.
        return no-apply.
    end.

    assign i-moeda = input frame {&frame-name} i-moeda.
    do with frame {&frame-name}:
       {utp/ut-liter.i Corrente * R}.
       assign c-desc-moeda = return-value. 

       find first moeda where 
          moeda.mo-codigo = i-moeda no-lock no-error. 

       if avail moeda
       then do:
          assign c-desc-moeda = moeda.descricao. 
       end. 

       disp c-desc-moeda.  
    end. 

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL i-moeda C-Win
ON MOUSE-SELECT-DBLCLICK OF i-moeda IN FRAME f-pg-par /* Moeda */
DO:
    apply 'F5' to self.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-relat
&Scoped-define SELF-NAME im-pg-cla
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL im-pg-cla C-Win
ON MOUSE-SELECT-CLICK OF im-pg-cla IN FRAME f-relat
DO:
    run pi-troca-pagina.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME im-pg-imp
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL im-pg-imp C-Win
ON MOUSE-SELECT-CLICK OF im-pg-imp IN FRAME f-relat
DO:
    run pi-troca-pagina.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME im-pg-par
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL im-pg-par C-Win
ON MOUSE-SELECT-CLICK OF im-pg-par IN FRAME f-relat
DO:
    run pi-troca-pagina.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME im-pg-sel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL im-pg-sel C-Win
ON MOUSE-SELECT-CLICK OF im-pg-sel IN FRAME f-relat
DO:
    run pi-troca-pagina.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-pg-par
&Scoped-define SELF-NAME rs-conv
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rs-conv C-Win
ON VALUE-CHANGED OF rs-conv IN FRAME f-pg-par
DO:

  if input frame {&frame-name} rs-conv = 1 then do:
     assign da-conv:screen-value in frame f-pg-par = "".
     assign da-conv:sensitive in frame {&frame-name} = no. 
  end.
  else do:
     assign da-conv:sensitive in frame {&frame-name} = yes.
     assign da-conv:screen-value in frame f-pg-par = string(today). 
  end.   



END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-pg-imp
&Scoped-define SELF-NAME rs-destino
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rs-destino C-Win
ON VALUE-CHANGED OF rs-destino IN FRAME f-pg-imp
DO:
do  with frame f-pg-imp:
    case self:screen-value:
        when "1" then do:
            assign c-arquivo:sensitive    = no
                   bt-arquivo:visible     = no
                   bt-config-impr:visible = yes.
        end.
        when "2" then do:
            assign c-arquivo:sensitive     = yes
                   bt-arquivo:visible      = yes
                   bt-config-impr:visible  = no.
        end.
        when "3" then do:
            assign c-arquivo:sensitive     = no
                   bt-arquivo:visible      = no
                   bt-config-impr:visible  = no.
        end.
    end case.
end.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME rs-execucao
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rs-execucao C-Win
ON VALUE-CHANGED OF rs-execucao IN FRAME f-pg-imp
DO:
   {include/i-rprse.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME f-pg-cla
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK C-Win 


/* ***************************  Main Block  *************************** */

  /*{utp/ut-liter.i Per°odo * L}.   
 *   assign c-ano-per:label in frame {&frame-name} = return-value.*/

  /* Set CURRENT-WINDOW: this will parent dialog-boxes and frames.        */
ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}.

{utp/ut9000.i "CC0415" "2.00.00.029"}

/* inicializaá‰es do template de relat¢rio */
{include/i-rpini.i}

/* The CLOSE event can be used from inside or outside the procedure to  */
/* terminate it.                                                        */
ON CLOSE OF THIS-PROCEDURE 
   RUN disable_UI.

{include/i-rplbl.i}

/* Best default for GUI applications is...                              */
PAUSE 0 BEFORE-HIDE.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO  ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
    ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
        
    RUN LOCAL-initialize.

    RUN enable_UI.

    {include/i-rpmbl.i im-pg-sel}

view frame f-pg-sel.

if  i-moeda:load-mouse-pointer ("image~\lupa.cur") in frame f-pg-par then.

    IF  NOT THIS-PROCEDURE:PERSISTENT THEN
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
  ENABLE im-pg-cla RECT-11 im-pg-sel im-pg-imp im-pg-par bt-executar 
         bt-cancelar bt-ajuda 
      WITH FRAME f-relat IN WINDOW C-Win.
  {&OPEN-BROWSERS-IN-QUERY-f-relat}
  DISPLAY cb-classif-1 cb-classif-2 cb-classif-3 
      WITH FRAME f-pg-cla IN WINDOW C-Win.
  ENABLE cb-classif-1 cb-classif-2 cb-classif-3 
      WITH FRAME f-pg-cla IN WINDOW C-Win.
  {&OPEN-BROWSERS-IN-QUERY-f-pg-cla}
  DISPLAY rs-destino c-arquivo rs-execucao tg-param text-opcao 
      WITH FRAME f-pg-imp IN WINDOW C-Win.
  ENABLE RECT-9 RECT-7 RECT-13 rs-destino bt-arquivo bt-config-impr c-arquivo 
         rs-execucao tg-param text-opcao 
      WITH FRAME f-pg-imp IN WINDOW C-Win.
  {&OPEN-BROWSERS-IN-QUERY-f-pg-imp}
  DISPLAY l-naocot l-emcota l-cotada l-confir l-termin l-elimin l-manual l-dep 
          l-indep i-moeda c-desc-moeda rs-conv da-conv l-narrativa-ordem 
          l-narrativa-item tg-impr-mat-uneg tg-desconsidera-cn l-saldo-zero 
          l-pend-tot l-pend-parc 
      WITH FRAME f-pg-par IN WINDOW C-Win.
  ENABLE l-naocot l-emcota l-cotada l-confir l-termin l-elimin l-manual l-dep 
         l-indep i-moeda rs-conv l-narrativa-ordem l-narrativa-item 
         tg-impr-mat-uneg tg-desconsidera-cn l-saldo-zero l-pend-tot 
         l-pend-parc bt-forn bt-comp bt-dep rt-ordem rt-origem-2 rt-origem 
         RECT-14 
      WITH FRAME f-pg-par IN WINDOW C-Win.
  {&OPEN-BROWSERS-IN-QUERY-f-pg-par}
  DISPLAY c-estabelec-i c-estabelec-f c-familia-i c-familia-f c-familia-i-2 
          c-familia-f-2 i-grupo-i i-grupo-f c-item-i c-item-f c-descricao-i 
          c-descricao-f i-grupo-fornec-i i-grupo-fornec-f i-fornec-i i-fornec-f 
          c-nome-abrev-i c-nome-abrev-f fi-unid-neg-i fi-unid-neg-f 
      WITH FRAME f-pg-sel IN WINDOW C-Win.
  ENABLE c-estabelec-i c-estabelec-f IMAGE-87 IMAGE-83 IMAGE-89 IMAGE-85 
         IMAGE-138 IMAGE-39 IMAGE-86 IMAGE-79 IMAGE-78 IMAGE-90 IMAGE-40 
         IMAGE-80 IMAGE-84 IMAGE-82 IMAGE-88 IMAGE-77 IMAGE-137 IMAGE-81 
         IMAGE-141 IMAGE-142 c-familia-i c-familia-f c-familia-i-2 
         c-familia-f-2 i-grupo-i i-grupo-f c-item-i c-item-f c-descricao-i 
         c-descricao-f i-grupo-fornec-i i-grupo-fornec-f i-fornec-i i-fornec-f 
         c-nome-abrev-i c-nome-abrev-f fi-unid-neg-i fi-unid-neg-f bt-mais 
      WITH FRAME f-pg-sel IN WINDOW C-Win.
  {&OPEN-BROWSERS-IN-QUERY-f-pg-sel}
  DISPLAY c-comprador-i c-comprador-f c-comprador-i-2 c-comprador-f-2 
          i-nr-processo-i i-nr-processo-f c-requis-i c-requis-f i-numero-i 
          i-sequencia-i i-numero-f i-sequencia-f da-emissao-i da-emissao-f 
          da-pedido-i da-pedido-f da-entrega-i da-entrega-f c-depos-i c-depos-f 
          c-custo-i c-custo-f 
      WITH FRAME f-pg-sel2 IN WINDOW C-Win.
  ENABLE c-comprador-i c-comprador-f IMAGE-105 IMAGE-108 IMAGE-119 IMAGE-128 
         IMAGE-110 IMAGE-120 IMAGE-115 IMAGE-140 IMAGE-126 IMAGE-129 IMAGE-123 
         IMAGE-124 IMAGE-130 IMAGE-135 IMAGE-136 IMAGE-125 IMAGE-118 IMAGE-139 
         IMAGE-134 IMAGE-116 c-comprador-i-2 c-comprador-f-2 i-nr-processo-i 
         i-nr-processo-f c-requis-i c-requis-f i-numero-i i-sequencia-i 
         i-numero-f i-sequencia-f da-emissao-i da-emissao-f da-pedido-i 
         da-pedido-f da-entrega-i da-entrega-f c-depos-i c-depos-f c-custo-i 
         c-custo-f bt-volta 
      WITH FRAME f-pg-sel2 IN WINDOW C-Win.
  {&OPEN-BROWSERS-IN-QUERY-f-pg-sel2}
  VIEW C-Win.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE local-exit C-Win 
PROCEDURE local-exit :
/* -----------------------------------------------------------
  Purpose:  Starts an "exit" by APPLYing CLOSE event, which starts "destroy".
  Parameters:  <none>
  Notes:    If activated, should APPLY CLOSE, *not* dispatch adm-exit.   
-------------------------------------------------------------*/
   APPLY "CLOSE":U TO THIS-PROCEDURE.

   RETURN.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE local-initialize C-Win 
PROCEDURE local-initialize :
/*------------------------------------------------------------------------------
  Purpose:     Override standard ADM method
  Notes:       
------------------------------------------------------------------------------*/
    
    /* Code placed here will execute PRIOR to standard behavior. */
    ASSIGN c-lista-classific-1 = "Geral,Estabelecimento"
           c-lista-classific-2 = "Nome Abreviado Fornecedor,Fornecedor,Grupo Fornecedor,Grupo Estoque,Fam°lia,Comprador,Comprador/Nome Abreviado/Pedido,Requisitante,Processo,Dep¢sito,Centro Custo,Nenhum"
           c-lista-classific-3 = "Ordem,Item/Previs∆o/Ordem,Descriá∆o Item/Previs∆o/Ordem,Data Emiss∆o/Ordem,Item/Nome Abreviado/Previs∆o,Descricao Item/Item/Nome Abreviado/Previs∆o,Fam°lia/Item/Previs∆o,Fam°lia/Descriá∆o Item/Previs∆o/Ordem"
           c-lista-1           = c-lista-classific-1
           c-lista-2           = c-lista-classific-2
           c-lista-3           = c-lista-classific-3.
           
    
    &IF "{&FNC_MULTI_IDIOMA}" = "Yes" &THEN
        RUN utp/ut-lstit.p (INPUT-OUTPUT c-lista-classific-1).
        ASSIGN cb-classif-1:LIST-ITEM-PAIRS IN FRAME f-pg-cla = IF c-lista-classific-1 = "" THEN "," ELSE c-lista-classific-1.
        IF  c-lista-classific-1 <> "" OR
            c-lista-classific-1 <> "," THEN
            ASSIGN cb-classif-1:SCREEN-VALUE IN FRAME f-pg-cla = ENTRY(2, cb-classif-1:LIST-ITEM-PAIRS IN FRAME f-pg-cla).

        RUN utp/ut-lstit.p (INPUT-OUTPUT c-lista-classific-2).
        ASSIGN cb-classif-2:LIST-ITEM-PAIRS IN FRAME f-pg-cla  = IF c-lista-classific-2 = "" THEN "," ELSE c-lista-classific-2.
        IF  c-lista-classific-2 <> "" OR
            c-lista-classific-2 <> "," THEN
            ASSIGN cb-classif-2:SCREEN-VALUE IN FRAME f-pg-cla = ENTRY(2, cb-classif-2:LIST-ITEM-PAIRS IN FRAME f-pg-cla).

        RUN utp/ut-lstit.p (INPUT-OUTPUT c-lista-classific-3).
        ASSIGN cb-classif-3:LIST-ITEM-PAIRS IN FRAME f-pg-cla  = IF c-lista-classific-3 = "" THEN "," ELSE c-lista-classific-3.
        IF  c-lista-classific-3 <> "" OR
            c-lista-classific-3 <> "," THEN
            ASSIGN cb-classif-3:SCREEN-VALUE IN FRAME f-pg-cla = ENTRY(2,cb-classif-3:LIST-ITEM-PAIRS IN FRAME f-pg-cla).
    &ELSE
        ASSIGN cb-classif-1:LIST-ITEMS IN FRAME f-pg-cla = c-lista-classific-1
               cb-classif-2:LIST-ITEMS IN FRAME f-pg-cla = c-lista-classific-2
               cb-classif-3:LIST-ITEMS IN FRAME f-pg-cla = c-lista-classific-3

               cb-classif-1:SCREEN-VALUE IN FRAME f-pg-cla = ENTRY(1,c-lista-classific-1)
               cb-classif-2:SCREEN-VALUE IN FRAME f-pg-cla = ENTRY(1,c-lista-classific-2)
               cb-classif-3:SCREEN-VALUE IN FRAME f-pg-cla = ENTRY(1,c-lista-classific-3).
    &ENDIF

    &IF "{&bf_mat_versao_ems}":U >= "2.062":U &THEN
        ASSIGN fi-unid-neg-i:HIDDEN    IN FRAME f-pg-sel = NO
               fi-unid-neg-f:HIDDEN    IN FRAME f-pg-sel = NO
               image-141:HIDDEN        IN FRAME f-pg-sel = NO
               image-142:HIDDEN        IN FRAME f-pg-sel = NO
               tg-impr-mat-uneg:HIDDEN IN FRAME f-pg-par = NO.
    &ELSE
        ASSIGN fi-unid-neg-i:HIDDEN    IN FRAME f-pg-sel = YES
               fi-unid-neg-f:HIDDEN    IN FRAME f-pg-sel = YES
               image-141:HIDDEN        IN FRAME f-pg-sel = YES
               image-142:HIDDEN        IN FRAME f-pg-sel = YES
               tg-impr-mat-uneg:HIDDEN IN FRAME f-pg-par = YES.
    &ENDIF

/*    &IF "{&mguni_version}" >= "2.071" &THEN
    ASSIGN c-estabelec-i = "ZZZZZ".                
    &ELSE
    ASSIGN c-estabelec-i = "ZZZ". 
    &ENDIF*/

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-executar C-Win 
PROCEDURE pi-executar :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

do  on error undo, return error
    on stop  undo, return error:     

    {include/i-rpexa.i}

    if  input frame f-pg-imp rs-destino = 2 then do:
        run utp/ut-vlarq.p (input input frame f-pg-imp c-arquivo).
        if  return-value = "nok" then do:
            run utp/ut-msgs.p (input "show", input 73, input "").
            apply 'mouse-select-click' to im-pg-imp in frame f-relat.
            apply 'entry' to c-arquivo in frame f-pg-imp.
            return error.
        end.
    end.


    /* Coloque aqui as validaá‰es das outras p†ginas, lembrando que elas
       devem apresentar uma mensagem de erro cadastrada, posicionar na p†gina 
       com problemas e colocar o focus no campo com problemas             */    

    create tt-param.
    assign tt-param.destino          = input frame f-pg-imp rs-destino 
           tt-param.usuario          = c-seg-usuario
           tt-param.data-exec        = today
           tt-param.hora-exec        = time
           tt-param.i-classifica1    = LOOKUP(input frame f-pg-cla cb-classif-1,c-lista-1)
           tt-param.i-classifica2    = LOOKUP(input frame f-pg-cla cb-classif-2,c-lista-2)
           tt-param.i-classifica3    = LOOKUP(input frame f-pg-cla cb-classif-3,c-lista-3)
           tt-param.c-desc-classifica1 = input frame f-pg-cla cb-classif-1
           tt-param.c-desc-classifica2 = input frame f-pg-cla cb-classif-2
           tt-param.c-desc-classifica3 = input frame f-pg-cla cb-classif-3
           tt-param.c-estabelec-i    = input frame f-pg-sel c-estabelec-i
           tt-param.c-estabelec-f    = input frame f-pg-sel c-estabelec-f
           tt-param.c-familia1-i     = input frame f-pg-sel c-familia-i
           tt-param.c-familia1-f     = input frame f-pg-sel c-familia-f
           tt-param.c-familia2-i     = input frame f-pg-sel c-familia-i-2
           tt-param.c-familia2-f     = input frame f-pg-sel c-familia-f-2
           tt-param.i-grupo-estoq-i  = input frame f-pg-sel i-grupo-i
           tt-param.i-grupo-estoq-f  = input frame f-pg-sel i-grupo-f
           tt-param.c-item-i         = input frame f-pg-sel c-item-i
           tt-param.c-item-f         = input frame f-pg-sel c-item-f
           tt-param.c-descricao-i    = input frame f-pg-sel c-descricao-i
           tt-param.c-descricao-f    = input frame f-pg-sel c-descricao-f
           tt-param.i-grupo-fornec-i = input frame f-pg-sel i-grupo-fornec-i
           tt-param.i-grupo-fornec-f = input frame f-pg-sel i-grupo-fornec-f
           tt-param.i-fornec-i       = input frame f-pg-sel i-fornec-i
           tt-param.i-fornec-f       = input frame f-pg-sel i-fornec-f
           tt-param.c-nome-abrev-i   = input frame f-pg-sel c-nome-abrev-i
           tt-param.c-nome-abrev-f   = input frame f-pg-sel c-nome-abrev-f
           &if '{&bf_mat_versao_ems}' >= '2.062' &then
           tt-param.c-unid-neg-i     = input frame f-pg-sel fi-unid-neg-i
           tt-param.c-unid-neg-f     = input frame f-pg-sel fi-unid-neg-f
           &endif
           tt-param.c-comprador1-i   = input frame f-pg-sel2 c-comprador-i
           tt-param.c-comprador1-f   = input frame f-pg-sel2 c-comprador-f
           tt-param.c-comprador2-i   = input frame f-pg-sel2 c-comprador-i-2
           tt-param.c-comprador2-f   = input frame f-pg-sel2 c-comprador-f-2
           tt-param.c-depos-i        = input frame f-pg-sel2 c-depos-i
           tt-param.c-depos-f        = input frame f-pg-sel2 c-depos-f
           tt-param.c-custo-i        = input frame f-pg-sel2 c-custo-i
           tt-param.c-custo-f        = input frame f-pg-sel2 c-custo-f
           tt-param.i-nr-processo-i  = input frame f-pg-sel2 i-nr-processo-i
           tt-param.i-nr-processo-f  = input frame f-pg-sel2 i-nr-processo-f
           tt-param.c-requis-i       = input frame f-pg-sel2 c-requis-i
           tt-param.c-requis-f       = input frame f-pg-sel2 c-requis-f
           tt-param.i-ordem-i        = input frame f-pg-sel2 i-numero-i
           tt-param.i-ordem-f        = input frame f-pg-sel2 i-numero-f
           tt-param.i-sequencia-i    = input frame f-pg-sel2 i-sequencia-i
           tt-param.i-sequencia-f    = input frame f-pg-sel2 i-sequencia-f
           tt-param.da-emissao-i     = input frame f-pg-sel2 da-emissao-i
           tt-param.da-emissao-f     = input frame f-pg-sel2 da-emissao-f
           tt-param.da-pedido-i      = input frame f-pg-sel2 da-pedido-i
           tt-param.da-pedido-f      = input frame f-pg-sel2 da-pedido-f
           tt-param.da-entrega-i     = input frame f-pg-sel2 da-entrega-i
           tt-param.da-entrega-f     = input frame f-pg-sel2 da-entrega-f
           tt-param.l-naocot         = input frame f-pg-par l-naocot
           tt-param.l-confir         = input frame f-pg-par l-confir
           tt-param.l-emcota         = input frame f-pg-par l-emcota
           tt-param.l-cotada         = input frame f-pg-par l-cotada
           tt-param.l-termin         = input frame f-pg-par l-termin
           tt-param.l-elimin         = input frame f-pg-par l-elimin
           tt-param.l-nar-ordem      = input frame f-pg-par l-narrativa-ordem
           tt-param.l-nar-item       = input frame f-pg-par l-narrativa-item
           &if '{&bf_mat_versao_ems}' >= '2.062' &then
           tt-param.l-impr-mat-uneg  = input frame f-pg-par tg-impr-mat-uneg
           &endif
           tt-param.l-manual         = input frame f-pg-par l-manual
           tt-param.l-dep            = input frame f-pg-par l-dep
           tt-param.l-indep          = input frame f-pg-par l-indep
           tt-param.l-zero           = input frame f-pg-par l-saldo-zero
           tt-param.l-total          = input frame f-pg-par l-pend-tot
           tt-param.l-parcial        = input frame f-pg-par l-pend-parc
           tt-param.i-ordem-i        = input frame f-pg-sel2 i-numero-i * 100
                                     + input frame f-pg-sel2 i-sequencia-i
           tt-param.i-ordem-f        = input frame f-pg-sel2 i-numero-f * 100
                                     + input frame f-pg-sel2 i-sequencia-f
           tt-param.c-destino        = entry((tt-param.destino - 1) * 2 + 1,
                                              rs-destino:radio-buttons in frame f-pg-imp)
           tt-param.c-desc-moeda     = input frame f-pg-par c-desc-moeda
           tt-param.i-moeda          = input frame f-pg-par i-moeda
           tt-param.da-conv          = input frame f-pg-par da-conv
           tt-param.i-conversao      = input frame f-pg-par rs-conv
           tt-param.c-conversao      = IF tt-param.i-conversao = 1 THEN "Cotaá∆o" ELSE "Atual"
           tt-param.l-desconsidera-cn = INPUT FRAME f-pg-par tg-desconsidera-cn
           tt-param.l-imprime-param  = input frame f-pg-imp tg-param.

    if  tt-param.destino = 1 then
        assign tt-param.arquivo = "".
    else
    if  tt-param.destino = 2 
    or  tt-param.destino = 4 then 
        assign tt-param.arquivo = input frame f-pg-imp c-arquivo.
    else
        assign tt-param.arquivo = session:temp-directory + c-programa-mg97 + ".tmp".

    &SCOPED-DEFINE PGDIG f-pg-dig
    {include/i-rpexb.i}
    if  session:set-wait-state("general") then.
    {include/i-rprun.i ccp/escc0415rp.p}
    {include/i-rpexc.i}
    if  session:set-wait-state("") then.
    {include/i-rptrm.i}
    &SCOPED-DEFINE PGDIG
end.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE pi-troca-pagina C-Win 
PROCEDURE pi-troca-pagina :
/*------------------------------------------------------------------------------
  Purpose: Gerencia a Troca de P†gina (folder)   
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
hide frame f-pg-sel2.
{include/i-rptrp.i}

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE state-changed C-Win 
PROCEDURE state-changed :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
  DEFINE INPUT PARAMETER p-issuer-hdl AS HANDLE NO-UNDO.
  DEFINE INPUT PARAMETER p-state AS CHARACTER NO-UNDO.

  run pi-trata-state (p-issuer-hdl, p-state).

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

