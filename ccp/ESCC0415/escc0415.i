/***************************************************************************
**
**     Define Vari†veis e Tabelas Tempor†rias Comuns
**
***************************************************************************/

/* Definiá∆o tt-param tt-digita e tt-raw-digita */
define temp-table tt-param
    field destino          as integer
    field arquivo          as char
    field usuario          as char
    field data-exec        as date
    field hora-exec        as integer
    field i-classifica1    as integer
    field i-classifica2    as integer
    field i-classifica3    as integer
    field c-desc-classifica1 as char
    field c-desc-classifica2 as char
    field c-desc-classifica3 as char
    field c-estabelec-i    as char
    field c-estabelec-f    as char
    field c-familia1-i     as char
    field c-familia1-f     as char
    field c-familia2-i     as char
    field c-familia2-f     as char 
    field i-grupo-estoq-i  as integer FORMAT ">9" LABEL "Grupo Estoque Inicial"
    field i-grupo-estoq-f  as integer FORMAT ">9" LABEL "Grupo Estoque Final"
    field c-item-i         as char format "x(16)"
    field c-item-f         as char format "x(16)"
    field c-descricao-i    as char format "x(18)"
    field c-descricao-f    as char format "x(18)"
    field i-grupo-fornec-i as integer FORMAT ">9" LABEL "Grupo Fornecedor Inicial"
    field i-grupo-fornec-f as integer FORMAT ">9" LABEL "Grupo Fornecedor Final"
    field i-fornec-i       as INTEGER FORMAT "999999999" LABEL "Emitente Inicial"
    field i-fornec-f       as INTEGER FORMAT "999999999" LABEL "Emitente Final"
    field c-nome-abrev-i   as char format "x(12)"
    field c-nome-abrev-f   as char format "x(12)"
    /* UN MAT Consultas e Relat¢rios */
    &if '{&bf_mat_versao_ems}' >= '2.062' &then
    field c-unid-neg-i     as char
    field c-unid-neg-f     as char
    &endif
    field c-comprador1-i   as char format "x(12)"
    field c-comprador1-f   as char format "x(12)"
    field c-comprador2-i   as char format "x(12)"
    field c-comprador2-f   as char format "x(12)"
    field i-nr-processo-i  as integer label "Processo Inicial"
    field i-nr-processo-f  as integer label "Processo Final"
    field c-requis-i       as char format "x(12)"
    field c-requis-f       as char format "x(12)"
    field c-depos-i        as char
    field c-depos-f        as char
    field c-custo-i        as char
    field c-custo-f        as char  
    field i-sequencia-i    as integer
    field i-sequencia-f    as integer
    field da-emissao-i     as date    format 99/99/9999 label "Data Emiss∆o Inicial"
    field da-emissao-f     as date    format 99/99/9999 label "Data Emiss∆o Final"
    field da-pedido-i      as date    format 99/99/9999 label "Data Pedido Inicial"
    field da-pedido-f      as date    format 99/99/9999 label "Data Pedido Final"
    field da-entrega-i     as date    format 99/99/9999 label "Data Previs∆o Entrega Inicial"
    field da-entrega-f     as date    format 99/99/9999 label "Data Previs∆o Entrega Final"
    field l-naocot         as logical
    field l-confir         as logical
    field l-emcota         as logical
    field l-cotada         as logical
    field l-termin         as logical
    field l-elimin         as logical
    field l-nar-ordem      as logical
    field l-nar-item       as logical
    /* UN MAT Consultas e Relat¢rios */
    &if '{&bf_mat_versao_ems}' >= '2.062' &then
    field l-impr-mat-uneg  as logical
    &endif
    field i-conversao      as integer
    field l-manual         as log
    field l-dep            as log
    field l-indep          as log
    field l-zero           as log
    field l-total          as log
    field l-parcial        as log  
    field i-ordem-i        as integer format "99999999" label "Ordem Inicial"
    field i-ordem-f        as integer format "99999999" label "Ordem Final"
    field c-destino        as char
    field c-desc-moeda     as CHAR FORMAT "x(15)"
    field i-moeda          as INTEGER FORMAT ">9" label "Moeda"
    field c-conversao      as char
    field da-conv          as date format 99/99/9999 label "Data Convers∆o"
    FIELD l-desconsidera-cn AS LOGICAL
    field l-imprime-param  as logical.

DEFINE TEMP-TABLE tt-digita
       FIELD indicador      AS CHAR FORMAT "X(15)"
       FIELD conteudo       AS CHAR FORMAT "X(12)"
       FIELD descricao      AS CHAR FORMAT "X(40)". 

def temp-table tt-raw-digita
    field raw-digita as raw.

