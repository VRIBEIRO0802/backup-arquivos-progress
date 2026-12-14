/********************************************************************************
** Copyright DATASUL S.A. (1997)
** Todos os Direitos Reservados.
**
** Este fonte e de propriedade exclusiva da DATASUL, sua reproducao
** parcial ou total por qualquer meio, so podera ser feita mediante
** autorizacao expressa.
*******************************************************************************/
{include/i-prgvrs.i CC0415RP 2.00.00.044 } /*** 010044 ***/

&IF "{&EMSFND_VERSION}" >= "1.00" &THEN
    {include/i-license-manager.i cc0415rp MCC}
&ENDIF

define buffer empresa for mgcad.empresa.

{include/i_fnctrad.i}
/******************************************************************************
**  Programa: cc0415rp.p
**  Data....: Dezembro de 2000
**  Objetivo: Relat¢rio de Ordem de Compra
**  VersÆo..: 1.00.000 - Anderson Luiz Luchini - log337
******************************************************************************/
{cdp/cdcfgmat.i}
{include/boerrtab.i} /* - Definicao tt-bo-erro */

{ccp/escc0415.i}  /* Defini‡Æo tt-param tt-digita e tt-raw-digita */
{ccp/escc0415.i2} /* Defini‡Æo de vari veis e form's */
{cep/ce1234.i}  /* Valida‡Æo Decimais */

/* {include/pi-edit.i} /* Procedure pi-print-editor */ */

def input param raw-param as raw no-undo.
def input param table for tt-raw-digita.

{include/i-rpvar.i}

/*************************** Definicao de Variaveis **************************/
def var c-teste as char no-undo.
def var c-mensagem      as char      format "x(2000)" no-undo.
def var c-diretorio-arquivo as char  format "x(2000)" no-undo.
def var c-error-msg     as char      format "x(2000)" no-undo.
def var i-contador      as integer   no-undo.  
def var i-seq-erro      as integer   no-undo.

def stream temp-stream.

/*****************************************************************************/

{utp/ut-liter.i SELE€ÇO * R}
assign c-selecao = trim(return-value).

{utp/ut-liter.i CLASSIFICA€ÇO * R}
assign c-classifica = trim(return-value).

{utp/ut-liter.i PAR¶METROS * R}
assign c-parametro = trim(return-value).

{utp/ut-liter.i IMPRESSÇO * R}
assign c-impressao = trim(return-value).

create tt-param.
raw-transfer raw-param to tt-param.

IF tt-param.destino = 4 THEN DO: /* Planilha */
    
    RUN utp/ut-acomp.p PERSISTENT SET h-acomp.
    {utp/ut-liter.i Relat¢rio_de_Ordem_de_Compra *}
    RUN pi-inicializar IN h-acomp (INPUT RETURN-VALUE).

    RUN ccp/escc0415e.p(INPUT raw-param, 
                      INPUT TABLE tt-raw-digita).

    RUN pi-finalizar IN h-acomp.
END. 
ELSE DO:

    find first tt-param no-lock no-error.
    find first moeda where moeda.mo-codigo = tt-param.i-moeda no-lock no-error.
    if avail moeda then assign tt-param.c-desc-moeda = moeda.descricao.
    
    raw-transfer tt-param to raw-param.
    
    {utp/ut-liter.i Destino * L}
    assign c-destino:label in frame f-parametros = trim(return-value).
    &if "{&FNC_MULTI_IDIOMA}" = "Yes" AND '{&bf_mat_versao_ems}' >= '2.06' &then
        DEFINE VARIABLE cAuxTraducao001 AS CHARACTER NO-UNDO.
        ASSIGN cAuxTraducao001 = {varinc/var00002.i 04 tt-param.destino}.
        run utp/ut-liter.p (INPUT REPLACE(TRIM(cAuxTraducao001)," ","_"),
                            INPUT "",
                            INPUT "").
        ASSIGN  c-destino  = RETURN-VALUE.
    &else
        ASSIGN c-destino  = {varinc/var00002.i 04 tt-param.destino}.
    &endif
    
    for each tt-raw-digita:
        create tt-digita.
        raw-transfer tt-raw-digita.raw-digita to tt-digita.
    end.
    
    assign l-fornecedor = can-find(first tt-digita where tt-digita.indicador = "fornecedor")
           l-comprador  = can-find(first tt-digita where tt-digita.indicador = "comprador").
           l-deposito   = can-find(first tt-digita where tt-digita.indicador = "deposito").
    
    run utp/ut-acomp.p persistent set h-acomp.
    {utp/ut-liter.i Relat¢rio_de_Ordem_de_Compra *}
    run pi-inicializar in h-acomp (input  Return-value ).
    
    find first param-global no-lock no-error.
    find usuar_mestre no-lock where 
         usuar_mestre.cod_usuario = tt-param.usuario no-error.
    
    if avail param-global then do:
       find first empresa
            where empresa.ep-codigo = param-global.empresa-prin no-lock no-error.
    end.
    
    ASSIGN c-empresa      =  if avail empresa then empresa.razao-social else ""
           c-titulo-relat = "Listagem de Ordens de Compra" 
           c-sistema      = "COMPRAS".
    
    &if "{&FNC_MULTI_IDIOMA}" = "Yes" AND '{&bf_mat_versao_ems}' >= '2.06'&then
        {utp/ut-liter.i Listagem_de_Ordens_de_Compra *}
        ASSIGN c-titulo-relat = RETURN-VALUE.
        {utp/ut-liter.i COMPRAS *}
        ASSIGN c-sistema = RETURN-VALUE.
    &endif
    
    {include/i-rpcab.i  &STREAM="str-rp"}
    
    &if "{&FNC_MULTI_IDIOMA}" = "Yes" AND '{&bf_mat_versao_ems}' >= '2.06' &then
        RUN utp/ut-trfrrp.p (INPUT FRAME f-cabec:HANDLE).
        RUN utp/ut-trfrrp.p (INPUT FRAME f-cabper:HANDLE).
        RUN utp/ut-trfrrp.p (INPUT FRAME f-rodape:HANDLE).
    &endif
    
    
    ASSIGN c-desc-classifica = tt-param.c-desc-classifica1 + " - " + tt-param.c-desc-classifica2 + " - " + tt-param.c-desc-classifica3.
    
    {include/i-rpout.i &STREAM="stream str-rp"}
    
    {ccp/escc0415.i1} /*carrega temp-table com ordens a serem impressas*/
    
    view stream str-rp frame f-cabec.
    view stream str-rp frame f-rodape.
    
    if tt-param.i-classifica1 = 2 then   /* classifica por estabelecimento*/
        RUN ccp/escc0415a.p (INPUT  raw-param,
                           INPUT  table tt-impr-ordem).
    else if tt-param.i-classifica1 = 1 then   /* nÆo classifica por estabelecimento*/
        RUN ccp/escc0415b.p (INPUT  raw-param,
                           INPUT  table tt-impr-ordem).
    
    ASSIGN c-comprador2-f = IF c-comprador2-f = "" THEN "ZZZZZZZZZZZZ" ELSE c-comprador2-f 
           c-familia2-f = IF c-familia2-f = "" THEN "ZZZZZZZZZZZZ" ELSE c-familia2-f.
    
    if tt-param.l-imprime-param then do:
        disp stream str-rp
                 c-parametro
                 tt-param.l-naocot tt-param.l-zero   
                 tt-param.l-confir tt-param.l-total  
                 tt-param.l-emcota tt-param.l-parcial
                 tt-param.l-cotada
                 tt-param.l-termin 
                 tt-param.l-elimin
                 tt-param.l-manual
                 tt-param.l-dep
                 tt-param.l-indep
                 tt-param.l-nar-item
                 &if '{&bf_mat_versao_ems}' >= '2.062' &then /* UN MAT Consultas e Relat¢rios */
                 tt-param.l-impr-mat-uneg
                 &endif
                 tt-param.l-desconsidera-cn
                 tt-param.l-nar-ordem
                 tt-param.i-moeda tt-param.c-desc-moeda
                 tt-param.c-conversao
                 tt-param.da-conv 
                 c-selecao                  
                 tt-param.c-estabelec-i     
                 tt-param.c-estabelec-f     
                 tt-param.c-familia1-i      
                 tt-param.c-familia1-f      
                 tt-param.c-familia2-i      
                 tt-param.c-familia2-f      
                 tt-param.i-grupo-estoq-i   
                 tt-param.i-grupo-estoq-f   
                 tt-param.c-item-i          
                 tt-param.c-item-f          
                 tt-param.c-descricao-i     
                 tt-param.c-descricao-f     
                 tt-param.i-grupo-fornec-i  
                 tt-param.i-grupo-fornec-f  
                 tt-param.i-fornec-i        
                 tt-param.i-fornec-f        
                 tt-param.c-nome-abrev-i    
                 tt-param.c-nome-abrev-f
                 &if '{&bf_mat_versao_ems}' >= '2.062' &then /* UN MAT Consultas e Relat¢rios */
                 tt-param.c-unid-neg-i
                 tt-param.c-unid-neg-f
                 &endif
                 tt-param.c-comprador1-i    
                 tt-param.c-comprador1-f    
                 tt-param.c-comprador2-i    
                 tt-param.c-comprador2-f    
                 tt-param.i-nr-processo-i   
                 tt-param.i-nr-processo-f   
                 tt-param.c-requis-i        
                 tt-param.c-requis-f        
                 tt-param.i-ordem-i         
                 tt-param.i-ordem-f         
                 tt-param.da-emissao-i      
                 tt-param.da-emissao-f      
                 tt-param.da-pedido-i       
                 tt-param.da-pedido-f       
                 tt-param.da-entrega-i      
                 tt-param.da-entrega-f      
                 tt-param.c-depos-i         
                 tt-param.c-depos-f         
                 tt-param.c-custo-i         
                 tt-param.c-custo-f 
                 c-classifica
                 c-desc-classifica 
                 c-impressao
                 c-destino 
                 tt-param.arquivo
                 tt-param.usuario  
                 with frame f-parametros.
    
    
        if l-fornecedor or l-comprador OR l-deposito then do:
            /* Inicio -- Projeto Internacional */
            DEFINE VARIABLE c-lbl-liter-digitacao AS CHARACTER FORMAT "X(11)" NO-UNDO.
            {utp/ut-liter.i "DIGITA€ÇO" *}
            ASSIGN c-lbl-liter-digitacao = TRIM(RETURN-VALUE).
            put stream str-rp c-lbl-liter-digitacao  at 04 skip(1).   
            if l-fornecedor then
               for each tt-digita where tt-digita.indicador = "fornecedor":
                  disp stream str-rp tt-digita.conteudo
                       tt-digita.descricao with frame f-dig-fornec.
                       down with frame f-dig-fornec.
               end.
            put stream str-rp skip(1). 
            if l-comprador then
               for each tt-digita where tt-digita.indicador = "comprador":
                  disp stream str-rp tt-digita.conteudo
                       tt-digita.descricao with frame f-dig-comp.
                       down with frame f-dig-comp.
               end. 
            put stream str-rp skip(1).
            if l-deposito then
               for each tt-digita where tt-digita.indicador = "deposito":
                  disp stream str-rp tt-digita.conteudo
                       tt-digita.descricao with frame f-dig-depos.
                       down with frame f-dig-depos.
               end.
        end.
    end.
    
    {include/i-rpclo.i  &STREAM="stream str-rp"}

    run pi-finalizar in h-acomp.

END.

return "ok".
