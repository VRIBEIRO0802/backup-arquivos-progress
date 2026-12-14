/********************************************************************************
** Copyright DATASUL S.A. (1997)
** Todos os Direitos Reservados.
**
** Este fonte e de propriedade exclusiva da DATASUL, sua reproducao
** parcial ou total por qualquer meio, so podera ser feita mediante
** autorizacao expressa.
*******************************************************************************/
{include/i-prgvrs.i CC0415B 2.00.00.012 } /*** "010012" ***/

&IF "{&EMSFND_VERSION}" >= "1.00" &THEN
    {include/i-license-manager.i cc0415b MCC}
&ENDIF

/******************************************************************************
**  Programa: cc0415b.p
**  Data....: Fevereiro de 2001
**  Objetivo: ImpressÆo das Ordens de Compra sem Classifica‡Æo por estabelecimento
**  VersÆo..: 1.00.000 - Anderson Luiz Luchini - log337
******************************************************************************/
DEFINE BUFFER empresa for mgcad.empresa.

{cdp/cdcfgmat.i}
{ccp/escc0415.i}  /* Defini‡Æo tt-param tt-digita e tt-raw-digita */
{ccp/escc0415.i2} /* Defini‡Æo de vari veis e form's */
{cep/ce1234.i}  /* Valida‡Æo Decimais */
{include/pi-edit.i}


FOR FIRST param-global NO-LOCK: END.
ASSIGN cod-empresa = param-global.empresa-prin WHEN AVAIL param-global.

RUN prgint/utb/utb743za.py PERSISTENT SET h_api_cta_ctbl.
RUN prgint/utb/utb742za.py PERSISTENT SET h_api_ccusto.

define shared stream str-rp.
def input param raw-param as raw no-undo.
def input param table for tt-impr-ordem.
create tt-param.
raw-transfer raw-param to tt-param.
view stream str-rp frame f-ordem-parc.
    
if tt-param.i-classifica2 = 1 then do:
    /*aaa &IF "{&FNC_MULTI_IDIOMA}" = "Yes" and '{&bf_mat_versao_ems}' >= '2.06' &THEN */
         {utp/ut-liter.i "Total_Ordem_do_Fornecedor"  * }
         ASSIGN lb-aux1 = TRIM(RETURN-VALUE).
         {utp/ut-liter.i "Total_Saldo_do_Fornecedor"  * }
         ASSIGN lb-aux2 = TRIM(RETURN-VALUE).
    /*aaa &ELSE 
         ASSIGN lb-aux1 = "Total Ordem do Fornecedor"
                lb-aux2 = "Total Saldo do Fornecedor".
    &ENDIF*/
    ASSIGN c-desc-labeltot-clas2   = "         " + lb-aux1 + ":"     /* Total Ordem do Fornecedor */ 
           c-desc-labelsaldo-clas2 = "         " + lb-aux2 + ":".    /* Total Saldo do Fornecedor */
   run classificaGerNomeAbrev.
end.
else if tt-param.i-classifica2 = 2 then do:
    /*aaa &IF "{&FNC_MULTI_IDIOMA}" = "Yes" and '{&bf_mat_versao_ems}' >= '2.06' &THEN */
         {utp/ut-liter.i "Total_Ordem_do_Fornecedor"  * }
         ASSIGN lb-aux1 = TRIM(RETURN-VALUE).
         {utp/ut-liter.i "Total_Saldo_do_Fornecedor"  * }
         ASSIGN lb-aux2 = TRIM(RETURN-VALUE).
    /*aaa
    &ELSE
         ASSIGN lb-aux1 = "Total Ordem do Fornecedor"
                lb-aux2 = "Total Saldo do Fornecedor".
    &ENDIF*/
   assign c-desc-labeltot-clas2   = "         " + lb-aux1 + ":"      /* Total Ordem do Fornecedor */
          c-desc-labelsaldo-clas2 = "         " + lb-aux2 + ":".     /* Total Saldo do Fornecedor */
   run classificaGerEmitente.
end.
else if tt-param.i-classifica2 = 3 then do:
    /*aaa &IF "{&FNC_MULTI_IDIOMA}" = "Yes" and '{&bf_mat_versao_ems}' >= '2.06' &THEN */
         {utp/ut-liter.i "Total Ordem do Grupo do Fornecedor"  * }
         ASSIGN lb-aux1 = TRIM(RETURN-VALUE).
         {utp/ut-liter.i "Total Saldo do Grupo do Fornecedor"  * }
         ASSIGN lb-aux2 = TRIM(RETURN-VALUE).
    /*aaa
    &ELSE
         ASSIGN lb-aux1 = "Total Ordem do Grupo do Fornecedor"
                lb-aux2 = "Total Saldo do Grupo do Fornecedor".
    &ENDIF*/
    assign c-desc-labeltot-clas2   = lb-aux1 + ":"                   /* Total Ordem do Grupo do Fornecedor */
           c-desc-labelsaldo-clas2 = lb-aux2 + ":".                  /* Total Saldo do Grupo do Fornecedor */
   run classificaGerGrFornec.
end.
else if tt-param.i-classifica2 = 4 then do:
    /*aaa &IF "{&FNC_MULTI_IDIOMA}" = "Yes" and '{&bf_mat_versao_ems}' >= '2.06' &THEN */
         {utp/ut-liter.i "Total Ordem do Grupo de Estoque"  * }
         ASSIGN lb-aux1 = TRIM(RETURN-VALUE).
         {utp/ut-liter.i "Total Saldo do Grupo de Estoque"  * }
         ASSIGN lb-aux2 = TRIM(RETURN-VALUE).
    /*aaaa
    &ELSE
         ASSIGN lb-aux1 = "Total Ordem do Grupo de Estoque"
                lb-aux2 = "Total Saldo do Grupo de Estoque".
    &ENDIF*/
    assign c-desc-labeltot-clas2   = "   " + lb-aux1 + ":"           /* Total Ordem do Grupo de Estoque */
           c-desc-labelsaldo-clas2 = "   " + lb-aux2 + ":".          /* Total Saldo do Grupo de Estoque */
   run classificaGerGeCodigo.
end.
else if tt-param.i-classifica2 = 5 then do:
    /*aaa &IF "{&FNC_MULTI_IDIOMA}" = "Yes" and '{&bf_mat_versao_ems}' >= '2.06' &THEN */
         {utp/ut-liter.i "Total Ordem da Fam¡lia"  * }
         ASSIGN lb-aux1 = TRIM(RETURN-VALUE).
         {utp/ut-liter.i "Total Saldo da Fam¡lia"  * }
         ASSIGN lb-aux2 = TRIM(RETURN-VALUE).
    /*aaa
    &ELSE
         ASSIGN lb-aux1 = "Total Ordem da Fam¡lia"
                lb-aux2 = "Total Saldo da Fam¡lia".
    &ENDIF*/
    assign c-desc-labeltot-clas2   = "            " + lb-aux1 + ":"  /* Total Ordem da Fam¡lia */
           c-desc-labelsaldo-clas2 = "            " + lb-aux2 + ":". /* Total Saldo da Fam¡lia */
   run classificaGerFamilia.
end.
else if tt-param.i-classifica2 = 6 then do:
    /*aaa &IF "{&FNC_MULTI_IDIOMA}" = "Yes" and '{&bf_mat_versao_ems}' >= '2.06' &THEN */
         {utp/ut-liter.i "Total Ordem do Comprador"  * }
         ASSIGN lb-aux1 = TRIM(RETURN-VALUE).
         {utp/ut-liter.i "Total Saldo do Comprador"  * }
         ASSIGN lb-aux2 = TRIM(RETURN-VALUE).
    /*aaa
    &ELSE
         ASSIGN lb-aux1 = "Total Ordem do Comprador"
                lb-aux2 = "Total Saldo do Comprador".
    &ENDIF*/
    assign c-desc-labeltot-clas2   = "          " + lb-aux1 + ":"    /* Total Ordem do Comprador */
           c-desc-labelsaldo-clas2 = "          " + lb-aux2 + ":".   /* Total Saldo do Comprador */
   run classificaGerComprador.
end.
else if tt-param.i-classifica2 = 7 then do:
    /*aaa &IF "{&FNC_MULTI_IDIOMA}" = "Yes" and '{&bf_mat_versao_ems}' >= '2.06' &THEN */
         {utp/ut-liter.i "Total Ordem do Comprador"  * }
         ASSIGN lb-aux1 = TRIM(RETURN-VALUE).
         {utp/ut-liter.i "Total Saldo do Comprador"  * }
         ASSIGN lb-aux2 = TRIM(RETURN-VALUE).
    /*aaa
    &ELSE
         ASSIGN lb-aux1 = "Total Ordem do Comprador"
                lb-aux2 = "Total Saldo do Comprador".
    &ENDIF*/
    assign c-desc-labeltot-clas2   = "          " + lb-aux1 + ":"    /* Total Ordem do Comprador */
           c-desc-labelsaldo-clas2 = "          " + lb-aux2 + ":".   /* Total Saldo do Comprador */
   run classificaGerCompNomePedido.
end.
else if tt-param.i-classifica2 = 8 then do:
    /*aaa &IF "{&FNC_MULTI_IDIOMA}" = "Yes" and '{&bf_mat_versao_ems}' >= '2.06' &THEN */
         {utp/ut-liter.i "Total Ordem do Requisitante"  * }
         ASSIGN lb-aux1 = TRIM(RETURN-VALUE).
         {utp/ut-liter.i "Total Saldo do Requisitante"  * }
         ASSIGN lb-aux2 = TRIM(RETURN-VALUE).
    /*&ELSE
         ASSIGN lb-aux1 = "Total Ordem do Requisitante"
                lb-aux2 = "Total Saldo do Requisitante".
    &ENDIF*/
    assign c-desc-labeltot-clas2   = "       " + lb-aux1 + ":"       /* Total Ordem do Requisitante */
           c-desc-labelsaldo-clas2 = "       " + lb-aux2 + ":".      /* Total Saldo do Requisitante */
   run classificaGerRequisitante.
end.
else if tt-param.i-classifica2 = 9 then do:
    /*aaa &IF "{&FNC_MULTI_IDIOMA}" = "Yes" and '{&bf_mat_versao_ems}' >= '2.06' &THEN */
         {utp/ut-liter.i "Total Ordem do Processo"  * }
         ASSIGN lb-aux1 = TRIM(RETURN-VALUE).
         {utp/ut-liter.i "Total Saldo do Processo"  * }
         ASSIGN lb-aux2 = TRIM(RETURN-VALUE).
    /*aaa
    &ELSE
         ASSIGN lb-aux1 = "Total Ordem do Processo"
                lb-aux2 = "Total Saldo do Processo".
    &ENDIF*/
    ASSIGN c-desc-labeltot-clas2   = "           " + lb-aux1 + ":"   /* Total Ordem do Processo */
           c-desc-labelsaldo-clas2 = "           " + lb-aux2 + ":".  /* Total Saldo do Processo */
    RUN classificaGerProcesso.
end.
else if tt-param.i-classifica2 = 10 then do:
    /*aaa &IF "{&FNC_MULTI_IDIOMA}" = "Yes" and '{&bf_mat_versao_ems}' >= '2.06' &THEN */
         {utp/ut-liter.i "Total Ordem do Dep¢sito"  * }
         ASSIGN lb-aux1 = TRIM(RETURN-VALUE).
         {utp/ut-liter.i "Total Saldo do Dep¢sito"  * }
         ASSIGN lb-aux2 = TRIM(RETURN-VALUE).
    /*aaa
    &ELSE
         ASSIGN lb-aux1 = "Total Ordem do Dep¢sito"
                lb-aux2 = "Total Saldo do Dep¢sito".
    &ENDIF*/
    ASSIGN c-desc-labeltot-clas2   = "           " + lb-aux1 + ":"   /* Total Ordem do Dep¢sito */
           c-desc-labelsaldo-clas2 = "           " + lb-aux2 + ":".  /* Total Saldo do Dep¢sito */
    RUN classificaGerDeposito.
end.
else if tt-param.i-classifica2 = 11 then do:
   /*aaa &IF "{&FNC_MULTI_IDIOMA}" = "Yes" and '{&bf_mat_versao_ems}' >= '2.06' &THEN */
        {utp/ut-liter.i "Total Ordem do Centro de Custo"  * }
        ASSIGN lb-aux1 = TRIM(RETURN-VALUE).
        {utp/ut-liter.i "Total Saldo do Centro de Custo"  * }
        ASSIGN lb-aux2 = TRIM(RETURN-VALUE).
   /*aaa
   &ELSE
        ASSIGN lb-aux1 = "Total Ordem do Centro de Custo"
               lb-aux2 = "Total Saldo do Centro de Custo".
   &ENDIF*/
    ASSIGN c-desc-labeltot-clas2   = "    " + lb-aux1 + ":"           /* Total Ordem do Centro de Custo */
           c-desc-labelsaldo-clas2 = "    " + lb-aux2 + ":".          /* Total Saldo do Centro de Custo */
    RUN classificaGerCCusto.      
end.
else if tt-param.i-classifica2 = 12 then do:
    run classificaGerNenhum.
end.                                   

procedure classificaGerNomeAbrev:
     if tt-param.i-classifica3 = 1 then
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
     else if tt-param.i-classifica3 = 2 then
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.nome-abrev" &clas4="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}       
     else if tt-param.i-classifica3 = 3 then
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.nome-abrev" &clas4="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}       
     else if tt-param.i-classifica3 = 4 then
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.nome-abrev" &clas4="by tt-impr-ordem.data-emissao"  &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}       
     else if tt-param.i-classifica3 = 5 then
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.nome-abrev" &clas4="by tt-impr-ordem.it-codigo" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
     else if tt-param.i-classifica3 = 6 then
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.nome-abrev" &clas4="by tt-impr-ordem.desc-item" &clas5="by tt-impr-ordem.it-codigo" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
     else if tt-param.i-classifica3 = 7 then                            
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.nome-abrev" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.it-codigo" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}       
     else if tt-param.i-classifica3 = 8 then       
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.nome-abrev" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}       
end. 
procedure classificaGerEmitente: 
     if tt-param.i-classifica3 = 1 then
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.cod-emitente" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}                                                                         
     else if tt-param.i-classifica3 = 2 then                                                                                                                                                              
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.cod-emitente" &clas4="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}                                    
     else if tt-param.i-classifica3 = 3 then                                                                                                                                                              
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.cod-emitente" &clas4="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}                                    
     else if tt-param.i-classifica3 = 4 then                                                                                                                                                              
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.cod-emitente" &clas4="by tt-impr-ordem.data-emissao"  &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}                                 
     else if tt-param.i-classifica3 = 5 then                                                                                                                                                              
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.cod-emitente" &clas4="by tt-impr-ordem.it-codigo" &clas5="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }                                           
     else if tt-param.i-classifica3 = 6 then                                                                                                                                                              
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.cod-emitente" &clas4="by tt-impr-ordem.desc-item" &clas5="by tt-impr-ordem.it-codigo"  &clas6="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }       
     else if tt-param.i-classifica3 = 7 then                                                                                                                                                              
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.cod-emitente" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}                                    
     else if tt-param.i-classifica3 = 8 then                                                                                                                                                              
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.cod-emitente" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}        
end.
procedure classificaGerGrFornec:
     if tt-param.i-classifica3 = 1 then
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.cod-gr-forn" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}                                                                                                               
     else if tt-param.i-classifica3 = 2 then                                                                                                                                                                                                   
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.cod-gr-forn" &clas4="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}                                                                          
     else if tt-param.i-classifica3 = 3 then                                                                                                                                                                                                   
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.cod-gr-forn" &clas4="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}                                                                          
     else if tt-param.i-classifica3 = 4 then                                                                                                                                                                                                   
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.cod-gr-forn" &clas4="by tt-impr-ordem.data-emissao"  &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}                                                                       
     else if tt-param.i-classifica3 = 5 then                                                                                                                                                                                                   
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.cod-gr-forn" &clas4="by tt-impr-ordem.it-codigo" &clas5="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }                                            
     else if tt-param.i-classifica3 = 6 then                                                                                                                                                                                                   
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.cod-gr-forn" &clas4="by tt-impr-ordem.desc-item" &clas5="by tt-impr-ordem.it-codigo"  &clas6="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }       
     else if tt-param.i-classifica3 = 7 then                                                                                                                                                                                                   
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.cod-gr-forn" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}                                                                          
     else if tt-param.i-classifica3 = 8 then                                                                                                                                                                                                   
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.cod-gr-forn" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}                                              
end.
procedure classificaGerGeCodigo:
     if tt-param.i-classifica3 = 1 then
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.ge-codigo" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}                                                                                                               
     else if tt-param.i-classifica3 = 2 then                                                                                                                                                                                                 
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.ge-codigo" &clas4="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}                                                                          
     else if tt-param.i-classifica3 = 3 then                                                                                                                                                                                                 
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.ge-codigo" &clas4="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}                                                                          
     else if tt-param.i-classifica3 = 4 then                                                                                                                                                                                                 
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.ge-codigo" &clas4="by tt-impr-ordem.data-emissao"  &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}                                                                       
     else if tt-param.i-classifica3 = 5 then                                                                                                                                                                                                 
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.ge-codigo" &clas4="by tt-impr-ordem.it-codigo" &clas5="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }                                            
     else if tt-param.i-classifica3 = 6 then                                                                                                                                                                                                 
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.ge-codigo" &clas4="by tt-impr-ordem.desc-item" &clas5="by tt-impr-ordem.it-codigo"  &clas6="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }       
     else if tt-param.i-classifica3 = 7 then                                                                                                                                                                                                 
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.ge-codigo" &clas4="by tt-impr-ordem.fm-codigo"  &byprevisao="by" &clas5="by tt-impr-ordem.it-codigo" &clasprevisao="tt-impr-ordem.data-entrega"}                                                                          
     else if tt-param.i-classifica3 = 8 then                                                                                                                                                                                                 
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.ge-codigo" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}                                              
end.
procedure classificaGerFamilia:
     if tt-param.i-classifica3 = 1 then
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.fm-codigo" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}                                                                                                               
     else if tt-param.i-classifica3 = 2 then                                                                                                                                                                                                 
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.fm-codigo" &clas4="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}                                                                          
     else if tt-param.i-classifica3 = 3 then                                                                                                                                                                                                 
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.fm-codigo" &clas4="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}                                                                          
     else if tt-param.i-classifica3 = 4 then                                                                                                                                                                                                 
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.fm-codigo" &clas4="by tt-impr-ordem.data-emissao"  &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}                                                                       
     else if tt-param.i-classifica3 = 5 then                                                                                                                                                                                                 
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.fm-codigo" &clas4="by tt-impr-ordem.it-codigo" &clas5="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }                                            
     else if tt-param.i-classifica3 = 6 then                                                                                                                                                                                                 
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.fm-codigo" &clas4="by tt-impr-ordem.desc-item" &clas5="by tt-impr-ordem.it-codigo"  &clas6="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }       
     else if tt-param.i-classifica3 = 7 then                                                                                                                                                                                                 
       {ccp/escc0415b.i    &by1="by" &clas1="tt-impr-ordem.fm-codigo" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.it-codigo"  &byprevisao="BY" &clasprevisao="tt-impr-ordem.data-entrega"}                                                                          
     else if tt-param.i-classifica3 = 8 then                                                                                                                                                                                                 
       {ccp/escc0415b.i    &by1="by" &clas1="tt-impr-ordem.fm-codigo" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}                                      
end.
procedure classificaGerComprador:
     if tt-param.i-classifica3 = 1 then
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}                                                                                                               
     else if tt-param.i-classifica3 = 2 then                                                                                                                                                                                                    
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas4="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}                                                                          
     else if tt-param.i-classifica3 = 3 then                                                                                                                                                                                                    
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas4="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}                                                                          
     else if tt-param.i-classifica3 = 4 then                                                                                                                                                                                                    
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas4="by tt-impr-ordem.data-emissao"  &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}                                                                       
     else if tt-param.i-classifica3 = 5 then                                                                                                                                                                                                    
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas4="by tt-impr-ordem.it-codigo" &clas5="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }                                            
     else if tt-param.i-classifica3 = 6 then                                                                                                                                                                                                    
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas4="by tt-impr-ordem.desc-item" &clas5="by tt-impr-ordem.it-codigo"  &clas6="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }       
     else if tt-param.i-classifica3 = 7 then                                                                                                                                                                                                    
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}                                                                          
     else if tt-param.i-classifica3 = 8 then                                                                                                                                                                                                    
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}                                              
end.
procedure classificaGerCompNomePedido:
     if tt-param.i-classifica3 = 1 then
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas2="by tt-impr-ordem.nome-abrev" &clas3="by tt-impr-ordem.num-pedido" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}                                                                                                               
     else if tt-param.i-classifica3 = 2 then                                                                                                                                                                                                                                                                              
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas2="by tt-impr-ordem.nome-abrev" &clas3="by tt-impr-ordem.num-pedido" &clas4="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}                                                                          
     else if tt-param.i-classifica3 = 3 then                                                                                                                                                                                                                                                                              
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas2="by tt-impr-ordem.nome-abrev" &clas3="by tt-impr-ordem.num-pedido" &clas4="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}                                                                          
     else if tt-param.i-classifica3 = 4 then                                                                                                                                                                                                                                                                              
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas2="by tt-impr-ordem.nome-abrev" &clas3="by tt-impr-ordem.num-pedido" &clas4="by tt-impr-ordem.data-emissao"  &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}                                                                       
     else if tt-param.i-classifica3 = 5 then                                                                                                                                                                                                                                                                              
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas2="by tt-impr-ordem.nome-abrev" &clas3="by tt-impr-ordem.num-pedido" &clas4="by tt-impr-ordem.it-codigo" &clas5="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }                                     
     else if tt-param.i-classifica3 = 6 then                                                                                                                                                                                                                                                                              
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas2="by tt-impr-ordem.nome-abrev" &clas3="by tt-impr-ordem.num-pedido" &clas4="by tt-impr-ordem.desc-item" &clas5="by tt-impr-ordem.it-codigo"  &clas6="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }
     else if tt-param.i-classifica3 = 7 then                                                                                                                                                                                                                                                                              
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas2="by tt-impr-ordem.nome-abrev" &clas3="by tt-impr-ordem.num-pedido" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}                                                                          
     else if tt-param.i-classifica3 = 8 then                                                                                                                                                                                                                                                                              
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.cod-comprado" &clas2="by tt-impr-ordem.nome-abrev" &clas3="by tt-impr-ordem.num-pedido" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}                                               
end.
procedure classificaGerRequisitante:
     if tt-param.i-classifica3 = 1 then
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.requisitante" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}                                                                                                               
     else if tt-param.i-classifica3 = 2 then                                                                                                                                                                                                    
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.requisitante" &clas4="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}                                                                          
     else if tt-param.i-classifica3 = 3 then                                                                                                                                                                                                    
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.requisitante" &clas4="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}                                                                          
     else if tt-param.i-classifica3 = 4 then                                                                                                                                                                                                    
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.requisitante" &clas4="by tt-impr-ordem.data-emissao"  &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}                                                                       
     else if tt-param.i-classifica3 = 5 then                                                                                                                                                                                                    
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.requisitante" &clas4="by tt-impr-ordem.it-codigo" &clas5="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }                                            
     else if tt-param.i-classifica3 = 6 then                                                                                                                                                                                                    
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.requisitante" &clas4="by tt-impr-ordem.desc-item" &clas5="by tt-impr-ordem.it-codigo"  &clas6="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }       
     else if tt-param.i-classifica3 = 7 then                                                                                                                                                                                                    
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.requisitante" &clas4="by tt-impr-ordem.fm-codigo"  &clas5="by tt-impr-ordem.it-codigo" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}                                                                          
     else if tt-param.i-classifica3 = 8 then                                                                                                                                                                                                    
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.requisitante" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}                                              
end.
procedure classificaGerProcesso:
     if tt-param.i-classifica3 = 1 then
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.nr-processo" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}                                                                                                               
     else if tt-param.i-classifica3 = 2 then                                                                                                                                                                                                   
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.nr-processo" &clas4="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}                                                                          
     else if tt-param.i-classifica3 = 3 then                                                                                                                                                                                                   
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.nr-processo" &clas4="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}                                                                          
     else if tt-param.i-classifica3 = 4 then                                                                                                                                                                                                   
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.nr-processo" &clas4="by tt-impr-ordem.data-emissao"  &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}                                                                       
     else if tt-param.i-classifica3 = 5 then                                                                                                                                                                                                   
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.nr-processo" &clas4="by tt-impr-ordem.it-codigo" &clas5="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }                                            
     else if tt-param.i-classifica3 = 6 then                                                                                                                                                                                                   
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.nr-processo" &clas4="by tt-impr-ordem.desc-item" &clas5="by tt-impr-ordem.it-codigo"  &clas6="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }       
     else if tt-param.i-classifica3 = 7 then                                                                                                                                                                                                   
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.nr-processo" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}                                                                          
     else if tt-param.i-classifica3 = 8 then                                                                                                                                                                                                   
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.nr-processo" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}                                              
end.
procedure classificaGerDeposito:
     if tt-param.i-classifica3 = 1 then
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.dep-almoxar" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}                                                                                                               
     else if tt-param.i-classifica3 = 2 then                                                                                                                                                                                                   
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.dep-almoxar" &clas4="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}                                                                          
     else if tt-param.i-classifica3 = 3 then                                                                                                                                                                                                   
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.dep-almoxar" &clas4="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}                                                                          
     else if tt-param.i-classifica3 = 4 then                                                                                                                                                                                                   
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.dep-almoxar" &clas4="by tt-impr-ordem.data-emissao"  &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}                                                                       
     else if tt-param.i-classifica3 = 5 then                                                                                                                                                                                                   
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.dep-almoxar" &clas4="by tt-impr-ordem.it-codigo" &clas5="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }                                            
     else if tt-param.i-classifica3 = 6 then                                                                                                                                                                                                   
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.dep-almoxar" &clas4="by tt-impr-ordem.desc-item" &clas5="by tt-impr-ordem.it-codigo"  &clas6="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }       
     else if tt-param.i-classifica3 = 7 then                                                                                                                                                                                                   
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.dep-almoxar" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}                                                                          
     else if tt-param.i-classifica3 = 8 then                                                                                                                                                                                                   
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.dep-almoxar" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}                                              
end.
procedure classificaGerCCusto:
     if tt-param.i-classifica3 = 1 then
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.sc-codigo" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}                                                                                                               
     else if tt-param.i-classifica3 = 2 then                                                                                                                                                                                                 
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.sc-codigo" &clas4="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}                                                                          
     else if tt-param.i-classifica3 = 3 then                                                                                                                                                                                                 
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.sc-codigo" &clas4="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}                                                                          
     else if tt-param.i-classifica3 = 4 then                                                                                                                                                                                                 
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.sc-codigo" &clas4="by tt-impr-ordem.data-emissao"  &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}                                                                       
     else if tt-param.i-classifica3 = 5 then                                                                                                                                                                                                 
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.sc-codigo" &clas4="by tt-impr-ordem.it-codigo" &clas5="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }                                            
     else if tt-param.i-classifica3 = 6 then                                                                                                                                                                                                 
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.sc-codigo" &clas4="by tt-impr-ordem.desc-item" &clas5="by tt-impr-ordem.it-codigo"  &clas6="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }       
     else if tt-param.i-classifica3 = 7 then                                                                                                                                                                                                 
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.sc-codigo" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}                                                                          
     else if tt-param.i-classifica3 = 8 then                                                                                                                                                                                                 
       {ccp/escc0415b.i  &by1="by" &clas1="tt-impr-ordem.sc-codigo" &clas4="by tt-impr-ordem.fm-codigo" &clas5="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}                                              
end.
procedure classificaGerNenhum:
     if tt-param.i-classifica3 = 1 then
       {ccp/escc0415b.i &by1="by" &clas1="tt-impr-ordem.numero-ordem" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}
     else if tt-param.i-classifica3 = 2 then
       {ccp/escc0415b.i &by1="by" &clas1="tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}       
     else if tt-param.i-classifica3 = 3 then
       {ccp/escc0415b.i &by1="by" &clas1="tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}       
     else if tt-param.i-classifica3 = 4 then
       {ccp/escc0415b.i &by1="by" &clas1="tt-impr-ordem.data-emissao" &byprevisao="by" &clasprevisao="tt-impr-ordem.numero-ordem"}       
     else if tt-param.i-classifica3 = 5 then
       {ccp/escc0415b.i &by1="by" &clas1="tt-impr-ordem.it-codigo" &clas4="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }       
     else if tt-param.i-classifica3 = 6 then
       {ccp/escc0415b.i &by1="by" &clas1="tt-impr-ordem.desc-item" &clas4="by tt-impr-ordem.it-codigo" &clas5="by tt-impr-ordem.nome-abrev" &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega" }       
     else if tt-param.i-classifica3 = 7 then                            
       {ccp/escc0415b.i &by1="by" &clas1="tt-impr-ordem.fm-codigo" &clas4="by tt-impr-ordem.it-codigo" &clas5="by tt-impr-ordem.it-codigo"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}       
     else if tt-param.i-classifica3 = 8 then       
       {ccp/escc0415b.i &by1="by" &clas1="tt-impr-ordem.fm-codigo" &clas4="by tt-impr-ordem.desc-item"  &byprevisao="by" &clasprevisao="tt-impr-ordem.data-entrega"}         
end.  

procedure imprimeOrdens:
    /*aaa &IF "{&FNC_MULTI_IDIOMA}" = "Yes" and '{&bf_mat_versao_ems}' >= '2.06' &THEN */
        run utp/ut-liter.p (input tt-impr-ordem.c-natureza, input "", input "").
        ASSIGN c-traducao-natureza = TRIM(RETURN-VALUE).
        run utp/ut-liter.p (input tt-impr-ordem.c-situacao, input "", input "").
        ASSIGN c-traducao-situacao = TRIM(RETURN-VALUE). 
    /* &ENDIF */

    ASSIGN c-ct-codigo = tt-impr-ordem.ct-codigo.
    ASSIGN c-sc-codigo = tt-impr-ordem.sc-codigo.

    RUN pi-contas (INPUT-OUTPUT c-ct-codigo,
                   INPUT-OUTPUT c-ct-desc,
                   INPUT-OUTPUT c-sc-codigo,
                   INPUT-OUTPUT c-sc-desc,
                   INPUT tt-impr-ordem.data-emissao).

    ASSIGN tt-impr-ordem.ct-codigo = c-ct-codigo.
    ASSIGN tt-impr-ordem.sc-codigo = c-sc-codigo.

    disp stream str-rp
         tt-impr-ordem.it-codigo      
         tt-impr-ordem.desc-item      
         tt-impr-ordem.un             
         tt-impr-ordem.fm-codigo      
         tt-impr-ordem.numero-ordem   
         tt-impr-ordem.num-pedido     
         c-traducao-natureza
         c-traducao-situacao
         tt-impr-ordem.origem         
         tt-impr-ordem.data-emissao   
         tt-impr-ordem.dep-almoxar
         tt-impr-ordem.ge-codigo      
         tt-impr-ordem.cod-estabel
         tt-impr-ordem.end-entrega    
         tt-impr-ordem.op-codigo      
         tt-impr-ordem.cod-cond-pag   
         tt-impr-ordem.cod-unid-negoc
         /* tt-param.c-desc-moeda @ c-desc-moeda */
         tt-impr-ordem.mo-codigo @ c-desc-moeda
         tt-impr-ordem.requisitante   
         tt-impr-ordem.cod-comprado   
         tt-impr-ordem.cod-emitente FORMAT ">>>>>>>>9"
         tt-impr-ordem.nome-abrev     
         tt-impr-ordem.cod-gr-forn
         tt-impr-ordem.nr-processo    
         tt-impr-ordem.nr-contrato
         tt-impr-ordem.ct-codigo
         c-ct-desc
         tt-impr-ordem.sc-codigo
         c-sc-desc
         with frame f-ordem.

        if tt-param.l-nar-ordem then do:
            run pi-print-editor (input tt-impr-ordem.narrativa, input 60).
            /*aaa &IF "{&FNC_MULTI_IDIOMA}" = "Yes" and '{&bf_mat_versao_ems}' >= '2.06' &THEN */
                {utp/ut-liter.i "Narrativa da Ordem"  * }
                ASSIGN lb-aux1 = TRIM(RETURN-VALUE).
                PUT STREAM str-rp "---------------------" + lb-aux1 + "---------------------" AT 40.
            /*aaa
            &ELSE
                PUT STREAM str-rp "---------------------" at 40
                    "Narrativa da Ordem"
                    "---------------------".
            &ENDIF*/

            for each tt-editor with stream-io frame f-nar-ordem:
                disp stream str-rp tt-editor.conteudo with stream-io frame f-nar-ordem.
                down stream str-rp with stream-io frame f-nar-ordem.
            end. 
        end.

        if tt-param.l-nar-item /* AND tt-impr-ordem.narrativa-item <> ""*/ then do:
            /*
            run pi-print-editor (input tt-impr-ordem.narrativa-item, input 60).
            */
            /*aaa &IF "{&FNC_MULTI_IDIOMA}" = "Yes" and '{&bf_mat_versao_ems}' >= '2.06' &THEN */
                {utp/ut-liter.i "Narrativa do Item"  * }
                ASSIGN lb-aux1 = TRIM(RETURN-VALUE).
                put stream str-rp "---------------------" + lb-aux1 + "----------------------" at 40.
            /*aaaa
            &ELSE
                put stream str-rp "---------------------" at 40
                    "Narrativa do Item"
                    "----------------------".
            &ENDIF*/
            /*
            for each tt-editor with stream-io frame f-narrativa:
                disp stream str-rp tt-editor.conteudo with stream-io frame f-narrativa.
                down stream str-rp with stream-io frame f-narativa.
            end. 
            */
            disp stream str-rp tt-impr-ordem.narrativa-item with stream-io frame f-narrativa2.
        end.
end procedure.

/* UN MAT Consultas e Relat¢rios */
procedure imprimeMatrizRateioUneg:
    &if '{&bf_mat_versao_ems}' >= '2.062' &then
        if tt-param.l-impr-mat-uneg then do:
            if can-find (first unid-neg-ordem 
                         where unid-neg-ordem.numero-ordem   = tt-impr-ordem.numero-ordem) THEN DO:
                &IF "{&FNC_MULTI_IDIOMA}" = "Yes" and '{&bf_mat_versao_ems}' >= '2.06' &THEN
                    {utp/ut-liter.i "Matriz de Unidade de Neg¢cio"  * }
                    ASSIGN lb-aux1 = TRIM(RETURN-VALUE).
                    /* Inicio -- Projeto Internacional */
                    DEFINE VARIABLE c-lbl-liter-uneg AS CHARACTER FORMAT "X(6)" NO-UNDO.
                    {utp/ut-liter.i "UNeg" *}
                    ASSIGN c-lbl-liter-uneg = TRIM(RETURN-VALUE).
                    DEFINE VARIABLE c-lbl-liter-descricao AS CHARACTER FORMAT "X(11)" NO-UNDO.
                    {utp/ut-liter.i "Descri‡Æo" *}
                    ASSIGN c-lbl-liter-descricao = TRIM(RETURN-VALUE).
                    DEFINE VARIABLE c-lbl-liter-rateio AS CHARACTER FORMAT "X(10)" NO-UNDO.
                    {utp/ut-liter.i "%_Rateio" *}
                    ASSIGN c-lbl-liter-rateio = TRIM(RETURN-VALUE).
                    put stream str-rp "------------ " + lb-aux1 + " -----------------------" at 17
                                      c-lbl-liter-uneg                        at 17 
                                      c-lbl-liter-descricao                   at 23 
                                      c-lbl-liter-rateio                    at 74 
                                      "-----------------------------------------------------------------" at 17.
                &ELSE
                    /* Inicio -- Projeto Internacional */
                    DO:
                    DEFINE VARIABLE c-lbl-liter-matriz-de-unidade-de-negocio AS CHARACTER FORMAT "X(67)" NO-UNDO.
                    {utp/ut-liter.i "Matriz_de_Unidade_de_Neg¢cio" *}
                    ASSIGN c-lbl-liter-matriz-de-unidade-de-negocio = TRIM(RETURN-VALUE).
                    DEFINE VARIABLE c-lbl-liter-uneg-2 AS CHARACTER FORMAT "X(6)" NO-UNDO.
                    {utp/ut-liter.i "UNeg" *}
                    ASSIGN c-lbl-liter-uneg-2 = TRIM(RETURN-VALUE).
                    DEFINE VARIABLE c-lbl-liter-descricao-2 AS CHARACTER FORMAT "X(11)" NO-UNDO.
                    {utp/ut-liter.i "Descri‡Æo" *}
                    ASSIGN c-lbl-liter-descricao-2 = TRIM(RETURN-VALUE).
                    DEFINE VARIABLE c-lbl-liter-rateio-2 AS CHARACTER FORMAT "X(10)" NO-UNDO.
                    {utp/ut-liter.i "%_Rateio" *}
                    ASSIGN c-lbl-liter-rateio-2 = TRIM(RETURN-VALUE).
                    put stream str-rp "------------ " + c-lbl-liter-matriz-de-unidade-de-negocio + " -----------------------" at 17
                                      c-lbl-liter-uneg-2                        at 17 
                                      c-lbl-liter-descricao-2                   at 23 
                                      c-lbl-liter-rateio-2                    at 74 
                                      "-----------------------------------------------------------------" at 17.

                    END. 
                &ENDIF
            END.

            for each unid-neg-ordem 
               where unid-neg-ordem.numero-ordem   = tt-impr-ordem.numero-ordem
                 no-lock.

                find first unid-negoc 
                     where unid-negoc.cod-unid-negoc = unid-neg-ordem.cod_unid_negoc 
                     no-lock no-error.

                disp stream str-rp 
                     unid-neg-ordem.cod_unid_negoc
                     unid-negoc.des-unid-negoc    when avail unid-negoc 
                     unid-neg-ordem.perc-unid-neg with stream-io frame f-matriz-rat-uneg. 
                down stream str-rp with stream-io frame f-matriz-rat-uneg.
           end.
           put stream str-rp skip(1).
       end.
    &endif
end procedure.


PROCEDURE imprimeParcelas:

    assign i-ano = int(year(today))
           i-mes = int(month(today))
           i-dia = int(day(today))
           de-quant-saldo = tt-impr-ordem.quant-saldo
           de-quantidade = tt-impr-ordem.quantidade.

    if  de-quant-saldo < 0 then
        assign de-quant-saldo = 0.

    if de-quantidade < 0 then
       assign de-quantidade = 0.

    if  not tt-impr-ordem.codigo-ipi then
        assign c-ipi = "N".
    else
        assign c-ipi = "I".

    assign de-valor-ipi = 0.
    if l-preco-bruto = no then
       assign de-valor-ipi  = fn_ajust_dec(((tt-impr-ordem.preco-unit
                              * tt-impr-ordem.aliquota-ipi)
                              / (100 + tt-impr-ordem.aliquota-ipi)),tt-impr-ordem.mo-codigo).
    else if tt-impr-ordem.perc-descto > 0 then do:
            assign de-preco-orig = (tt-impr-ordem.preco-unit * 100)
                                   / (100 - tt-impr-ordem.perc-descto).
            assign de-valor-ipi  = fn_ajust_dec(((de-preco-orig
                                   * tt-impr-ordem.aliquota-ipi)
                                   / (100 + tt-impr-ordem.aliquota-ipi)),tt-impr-ordem.mo-codigo).
         end.
    assign de-preco-unit  = tt-impr-ordem.preco-unit - de-valor-ipi
           de-valor-ipi-aux = de-valor-ipi
           de-preco-merc  = de-quant-saldo * de-preco-unit
           de-valor-ipi   = de-quant-saldo * de-valor-ipi
           de-preco-total = de-preco-merc  + de-valor-ipi.

    if  tt-impr-ordem.mo-codigo <> tt-param.i-moeda then do:
        if tt-param.i-conversao = 1 then DO:
            find first cotacao-item 
                where cotacao-item.numero-ordem = tt-impr-ordem.numero-ordem
                and   cotacao-item.cot-aprovada
                no-lock no-error.
            IF AVAIL cotacao-item THEN
               ASSIGN da-data = cotacao-item.data-cotacao.
        END.
        ELSE ASSIGN da-data = tt-param.da-conv.

        IF (tt-param.i-conversao = 1 AND AVAIL cotacao-item) OR tt-param.i-conversao = 2 then DO:
            run cdp/cd0812.p (input  tt-impr-ordem.mo-codigo,
                              input  tt-param.i-moeda,
                              input  de-preco-unit,
                              input  da-data,
                              output de-preco-unit).
            if  de-preco-unit = ? then assign de-preco-unit = 0.

            run cdp/cd0812.p (input  tt-impr-ordem.mo-codigo,
                              input  tt-param.i-moeda,
                              input  de-preco-merc,
                              input  da-data,
                              output de-preco-merc).
            if  de-preco-merc = ? then assign de-preco-merc = 0.

            run cdp/cd0812.p (input  tt-impr-ordem.mo-codigo,
                              input  tt-param.i-moeda,
                              input  de-preco-total,
                              input  da-data,
                              output de-preco-total).
            if  de-preco-total = ? then assign de-preco-total = 0.

            run cdp/cd0812.p (input  tt-impr-ordem.mo-codigo,
                              input  tt-param.i-moeda,
                              input  de-valor-ipi,
                              input  da-data,
                              output de-valor-ipi).
            if  de-valor-ipi = ? then assign de-valor-ipi = 0.
        END.
    end.

    assign de-preco-total = fn_ajust_dec(de-preco-total,tt-param.i-moeda).

    assign de-tot-ordem = de-tot-ordem + ((de-quantidade * de-preco-unit)
                                       + (de-quantidade * de-valor-ipi))
    .
    &if "{&FNC_MULTI_IDIOMA}" = "Yes" and '{&bf_mat_versao_ems}' >= '2.06' &then
        DEFINE VARIABLE cAuxTraducao001 AS CHARACTER NO-UNDO.
        ASSIGN cAuxTraducao001 = {ininc/i02in274.i 04 tt-impr-ordem.situacao}.
        run utp/ut-liter.p (INPUT REPLACE(TRIM(cAuxTraducao001)," ","_"),
                            INPUT "",
                            INPUT "").
        ASSIGN c-sit-prazo    = RETURN-VALUE.
    &else
        ASSIGN c-sit-prazo    = {ininc/i02in274.i 04 tt-impr-ordem.situacao}.
    &endif


    IF tt-impr-ordem.situacao = 4 OR tt-impr-ordem.situacao = 6 THEN DO:
       IF tt-impr-ordem.situacao = 4 THEN
           ASSIGN de-quant-saldo = 0.

       ASSIGN de-saldo-ordem = de-saldo-ordem + ((de-quant-saldo * de-preco-unit)
                               + (de-quant-saldo * de-valor-ipi)).
    END.
    ELSE 
       ASSIGN de-saldo-ordem = de-saldo-ordem     + de-preco-total.

    ASSIGN de-total-ordem = de-total-ordem + tt-impr-ordem.quantidade
           de-saldo-ordem = fn_ajust_dec(de-saldo-ordem,tt-param.i-moeda)
           de-total-ordem = fn_ajust_dec(de-total-ordem,tt-param.i-moeda).

    &IF "{&FNC_MULTI_IDIOMA}" = "Yes" and '{&bf_mat_versao_ems}' >= '2.06' &THEN
        run utp/ut-liter.p (input c-sit-prazo, input "", input "").
        ASSIGN c-sit-prazo = TRIM(RETURN-VALUE). 
    &ENDIF

    disp  stream str-rp
         tt-impr-ordem.parcela 
         de-quantidade  
         de-quant-saldo
         tt-impr-ordem.quant-receb
         de-preco-unit @ tt-impr-ordem.preco-unit
         de-preco-merc 
         tt-impr-ordem.aliquota-ipi
         c-ipi
         de-valor-ipi
         de-preco-total 
         tt-impr-ordem.data-entrega
         c-sit-prazo
         with stream-io frame f-parcela.
    down stream str-rp with stream-io frame f-parcela.
END.

procedure totalizaOrdem:
    assign de-tot-ordem     = fn_ajust_dec((de-preco-unit * de-total-ordem),tt-param.i-moeda)
           de-tot-geral     = de-tot-geral     + de-tot-ordem
           de-tot-estabel   = de-tot-estabel   + de-tot-ordem
           de-tot-clas2     = de-tot-clas2     + de-tot-ordem
           de-saldo-geral   = de-saldo-geral   + de-saldo-ordem    
           de-saldo-estabel = de-saldo-estabel + de-saldo-ordem
           de-saldo-clas2   = de-saldo-clas2   + de-saldo-ordem .
   disp stream str-rp 
        de-saldo-ordem format ">>>>,>>>,>>>,>>9.99"
        de-tot-ordem format ">>>>,>>>,>>>,>>9.99"
        with frame f-tot-ordem.
   assign de-tot-ordem   = 0
          de-saldo-ordem = 0
          de-total-ordem = 0.
end.

procedure totaliza2Classificacao:
   disp stream str-rp 
        c-desc-labelsaldo-clas2 de-saldo-clas2 format ">>>>,>>>,>>>,>>9.99"
        c-desc-labeltot-clas2 de-tot-clas2 format ">>>>,>>>,>>>,>>9.99"
        with frame f-tot-clas2.
   assign de-tot-clas2   = 0
          de-saldo-clas2 = 0.
end.

procedure totalizaGeral:
   disp stream str-rp 
        de-saldo-geral format ">>>>,>>>,>>>,>>9.99"
        de-tot-geral format ">>>>,>>>,>>>,>>9.99"
        with frame f-tot-geral.
   assign de-tot-geral   = 0
          de-saldo-geral = 0.
end.


delete object h_api_cta_ctbl.
delete object h_api_ccusto.

