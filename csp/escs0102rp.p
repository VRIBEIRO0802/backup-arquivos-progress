/*
Autor: Insti - Carlos Daniel
Data:  03/01/2023
*/
/* ***************************  Definitions  ************************** */
&SCOPED-DEFINE pagesize             50
&SCOPED-DEFINE program_name         ESCS0102
&SCOPED-DEFINE program_definition   ""
&SCOPED-DEFINE program_version      1.00.00.000

{include/i-prgvrs.i {&program_name} {&program_version} }

{csp/{&program_name}tt.i}
{method/dbotterr.i} /* RowErrors */

define temp-table tt-erro no-undo
    field linha         as int
    field it-codigo     as char
    field cod-estabel   as char
    field desc-erro     as char.
    
DEFINE TEMP-TABLE tt-item-uni-estab NO-UNDO LIKE item-uni-estab
    FIELD r-rowid AS ROWID
    .

DEFINE TEMP-TABLE tt-item-uni-estab-bo NO-UNDO LIKE tt-item-uni-estab
    .
    
DEFINE TEMP-TABLE tt-item-uni-estab-importa NO-UNDO
    FIELD cod-estabel  AS CHAR
    FIELD it-codigo    AS CHAR
    field desc-item    AS CHAR
    field un           AS CHAR
    field data-base    AS CHAR
    field preco-base   AS CHAR
    field data-ult-ent AS CHAR
    field preco-ul-ent AS CHAR
    field data-ult-rep AS CHAR
    field preco-repos  AS CHAR
    field data-pr-fisc AS CHAR
    field preco-fiscal AS CHAR
    FIELD linha        AS INT.

DEFINE TEMP-TABLE tt-item-uni-estab-importado NO-UNDO
    FIELD cod-estabel  LIKE item-uni-estab.cod-estabel
    FIELD it-codigo    LIKE item-uni-estab.it-codigo
    field desc-item    like item.desc-item
    field un           like item.un
    field data-base    like item-uni-estab.data-base               
    field preco-base   like item-uni-estab.preco-base              
    field data-ult-ent like item-uni-estab.data-ult-ent 
    field preco-ul-ent like item-uni-estab.preco-ul-ent
    field data-ult-rep like item-uni-estab.data-ult-rep
    field preco-repos  like item-uni-estab.preco-repos
    field data-pr-fisc like item-uni-estab.data-pr-fisc
    field preco-fiscal like item-uni-estab.preco-fiscal.

/*Parameters Definitions*/
DEFINE INPUT PARAMETER raw-param AS RAW NO-UNDO .
DEFINE INPUT PARAMETER TABLE FOR tt-raw-digita .

CREATE tt-param.
RAW-TRANSFER raw-param TO tt-param.

FOR EACH tt-raw-digita:

    create tt-digita.
    RAW-TRANSFER tt-raw-digita.raw-digita to tt-digita.

END.

/* FOR EACH tt-digita: */
/*    */
/*     MESSAGE tt-digita.it-codigo skip */
/*             tt-digita.cod-estabel skip */
/*             tt-digita.data-base skip */
/*             tt-digita.preco-base */
/*             view-as alert-box. */
/*    */
/* END. */

/*Stream Definitions*/
{include/i-rpvar.i}
{include/i-rpout.i &STREAM="stream str-rp"}

/*Cabecario e Rodape Padrao*/
{include/i-rpcab.i &STREAM="str-rp"}

/*FIND empresa NO-LOCK WHERE empresa.ep-codigo = tt-param.empresa .*/
ASSIGN c-programa = "{&program_name}RPD"
    c-versao = "{&program_version}"
    /*c-empresa = IF AVAIL empresa THEN (STRING(empresa.ep-codigo) + " - " + empresa.razao-social) ELSE ""*/
    c-sistema = ""
    c-titulo-relat = {&program_definition}
    .

VIEW STREAM str-rp FRAME f-cabec.
VIEW STREAM str-rp FRAME f-rodape.

/* ***************************  MAIN BLOCK  ************************** */
DEF VAR h-acomp AS HANDLE NO-UNDO.
DEFINE VARIABLE v-c-arquivo AS CHARACTER NO-UNDO.

RUN utp/ut-acomp.p PERSISTENT SET h-acomp.
RUN pi-inicializar IN h-acomp (INPUT 'Executando {&program_name} - {&program_version}') .
RUN pi-acompanhar IN h-acomp (INPUT 'Processando...') .

empty temp-table tt-item-uni-estab-importa.
empty temp-table tt-item-uni-estab-importado.

IF tt-param.itp-tipo = 1 THEN DO:

    RUN piExporta.
    
END.
ELSE DO:

    IF NOT CAN-FIND(FIRST tt-digita) THEN DO:
    
        RUN piImporta.
        
    END.
    else do:
    
        for each tt-digita no-lock:
                
            FIND FIRST estabelec
                 where estabelec.cod-estabel = tt-digita.cod-estabel no-lock no-error.
                 
             if not avail estabelec then do:
             
                 create tt-erro.
                 assign tt-erro.it-codigo    = tt-digita.it-codigo
                        tt-erro.cod-estabel  = tt-digita.cod-estabel
                        tt-erro.linha        = 0
                        tt-erro.desc-erro    = "Estabelecimento n∆o foi localizado no Datasul ~ tt-digita".     
                        
                 NEXT.
                           
             END.          
            
            FIND FIRST item
                 where item.it-codigo = tt-digita.it-codigo no-lock no-error.
                 
             if not avail item then do:
                          
                 create tt-erro.
                 assign tt-erro.it-codigo    = tt-digita.it-codigo
                        tt-erro.cod-estabel  = tt-digita.cod-estabel
                        tt-erro.linha        = 0                        
                        tt-erro.desc-erro    = "Item n∆o foi localizado no CD0204 ~ tt-digita".  
                        
                 NEXT.
                              
            END.  
            
            FIND FIRST item-uni-estab
                 where item-uni-estab.it-codigo     = item.it-codigo
                   and item-uni-estab.cod-estabel   = estabelec.cod-estabel no-lock no-error.
                   
            if not avail item-uni-estab then do:
                    
                create tt-erro.
                assign tt-erro.it-codigo    = tt-digita.it-codigo
                       tt-erro.cod-estabel  = tt-digita.cod-estabel
                       tt-erro.linha        = 0
                       tt-erro.desc-erro    = "Relacionamento Item x Estabelec n∆o foi localizado no Dastasul ~ tt-digita".  
                       
                NEXT.
                             
            END.                  
             
            //CRIA REGISTRO PRA IR NA BO
            create tt-item-uni-estab.
            buffer-copy item-uni-estab to tt-item-uni-estab
            assign tt-item-uni-estab.cod-estabel    = tt-digita.cod-estabel 
                   tt-item-uni-estab.it-codigo      = tt-digita.it-codigo  
                   tt-item-uni-estab.data-base      = date(tt-digita.data-base)
                   tt-item-uni-estab.preco-base     = dec(tt-digita.preco-base)
                   tt-item-uni-estab.data-ult-ent   = date(tt-digita.data-ult-ent)
                   tt-item-uni-estab.preco-ul-ent   = dec(tt-digita.preco-ul-ent)
                   tt-item-uni-estab.data-ult-rep   = date(tt-digita.data-ult-rep)
                   tt-item-uni-estab.preco-repos    = dec(tt-digita.preco-repos)
                   tt-item-uni-estab.data-pr-fisc   = date(tt-digita.data-pr-fisc)
                   tt-item-uni-estab.preco-fiscal   = dec(tt-digita.preco-fiscal) no-error.
                     
            IF ERROR-STATUS:ERROR THEN DO:
            
                create tt-erro.
                assign tt-erro.it-codigo    = tt-digita.it-codigo
                       tt-erro.cod-estabel  = tt-digita.cod-estabel
                       tt-erro.linha        = 0
                       tt-erro.desc-erro    = "Ocorreram erros na importaá∆o da tt-digita, verifique os valores digitados".                 
                       
                next.       
            
            END.
                    
        END.
    
    end.
    
    run pi-executa.
    
    if can-find(first tt-erro)      THEN DO:
    
        OUTPUT TO VALUE(SESSION:TEMP-DIRECTORY + "item-uni-estab_erro.csv") CONVERT TARGET "ISO8859-1".
        
        PUT UNFORMATTED
            "Estab.;Item;Linha;Erro"
            SKIP.    
        
        FOR EACH tt-erro:
        
            export delimiter ";" tt-erro.
        
        END.    
        
        OUTPUT CLOSE.    
        
        OS-COMMAND NO-WAIT VALUE(SESSION:TEMP-DIRECTORY + "item-uni-estab_erro.csv") NO-ERROR.
    
    END.     
    
    if can-find(first tt-item-uni-estab-importado)     THEN DO:
    
        OUTPUT TO VALUE(SESSION:TEMP-DIRECTORY + "item-uni-estab_importados.csv") CONVERT TARGET "ISO8859-1".
        
        PUT UNFORMATTED
            "Estab.;Item;Descriá∆o;UM;Data Base;Preáo Base;Data Ultima Entrada;Preáo Ult Ent;Data Ultima Reposicao;Preáo Reposiá∆o;Data Preáo Fiscal;Preáo Fiscal"
            SKIP.
    
        FOR EACH tt-item-uni-estab-importado,
            FIRST item where item.it-codigo = tt-item-uni-estab-importado.it-codigo NO-LOCK:
    
            export delimiter ";"
                "'" + tt-item-uni-estab-importado.cod-estabel 
                "'" + tt-item-uni-estab-importado.it-codigo   
                item.desc-item                              
                item.un                          
                tt-item-uni-estab-importado.data-base
                tt-item-uni-estab-importado.preco-base
                tt-item-uni-estab-importado.data-ult-ent
                tt-item-uni-estab-importado.preco-ul-ent
                tt-item-uni-estab-importado.data-ult-rep
                tt-item-uni-estab-importado.preco-repos
                tt-item-uni-estab-importado.data-pr-fisc
                tt-item-uni-estab-importado.preco-fiscal.                         
                    
        END.
        OUTPUT CLOSE.
        OS-COMMAND NO-WAIT VALUE(SESSION:TEMP-DIRECTORY + "item-uni-estab_importados.csv") NO-ERROR.
        
    END.
    
END.

/*FIM*/
{include/i-rpclo.i &STREAM="stream str-rp"}

RUN pi-finalizar IN h-acomp.

RETURN "OK":U .

PROCEDURE piExporta:

    if tt-param.cnm-arquivo = "" THEN
        ASSIGN v-c-arquivo = SESSION:TEMP-DIRECTORY + "exporta_item-uni-estab.csv".
    ELSE
        assign v-c-arquivo = tt-param.cnm-arquivo + "/exporta_item-uni-estab.csv".

    RUN pi-acompanhar IN h-acomp (INPUT 'Extraindo Itens x Estabelecimento...') .
    
    OUTPUT TO VALUE(v-c-arquivo) CONVERT TARGET "ISO8859-1".
        
    PUT UNFORMATTED
        "Estab.;Item;Descriá∆o;UN;Data Base;Preáo Base;Data Ultima Entrada;Preáo Ult Ent;Data Ultima Reposicao;Preáo Reposiá∆o;Data Preáo Fiscal;Preáo Fiscal"
        SKIP.
        
    if can-find(first tt-digita) then do:
        
        for each tt-digita no-lock:
        
            for each item-uni-estab no-lock
               where item-uni-estab.it-codigo   = tt-digita.it-codigo
                 and item-uni-estab.cod-estabel = tt-digita.cod-estabel,
               first item WHERE item.it-codigo  = item-uni-estab.it-codigo no-lock:
                
                RUN pi-acompanhar IN h-acomp (INPUT "Item/Estab " + item-uni-estab.it-codigo + "/" + item-uni-estab.cod-estabel) .
     
                EXPORT DELIMITER ";"
                     "'" + trim(item-uni-estab.cod-estabel)          
                     "'" + trim(item-uni-estab.it-codigo)
                     trim(item.desc-item)                          
                     item.un                                
                     item-uni-estab.data-base               
                     item-uni-estab.preco-base              
                     item-uni-estab.data-ult-ent 
                     item-uni-estab.preco-ul-ent
                     item-uni-estab.data-ult-rep
                     item-uni-estab.preco-repos
                     item-uni-estab.data-pr-fisc
                     item-uni-estab.preco-fiscal.  
                                      
            END.        
        
        END.    
    
    END.
    ELSE DO:
    
        FOR EACH  item-uni-estab NO-LOCK
            WHERE item-uni-estab.it-codigo   >= tt-param.it-codigo-ini
            AND   item-uni-estab.it-codigo   <= tt-param.it-codigo-fim
            AND   item-uni-estab.cod-estabel >= tt-param.cod-estabel-ini
            AND   item-uni-estab.cod-estabel <= tt-param.cod-estabel-fim,
            FIRST item NO-LOCK
            WHERE item.it-codigo    = item-uni-estab.it-codigo
            AND   item.fm-codigo   >= tt-param.fm-codigo-ini
            AND   item.fm-codigo   <= tt-param.fm-codigo-fim
            AND   item.cod-refer   >= tt-param.cod-refer-ini
            and   item.cod-refer   <= tt-param.cod-refer-fim
            and   item.fm-cod-com  >= tt-param.fm-cod-com-ini
            and   item.fm-cod-com  <= tt-param.fm-cod-com-fim        
            and   item.cod-unid-negoc >= tt-param.cod-unid-negoc-ini
            and   item.cod-unid-negoc <= tt-param.cod-unid-negoc-fim
            AND   item.ge-codigo   >= tt-param.ge-codigo-ini
            AND   item.ge-codigo   <= tt-param.ge-codigo-fim:
    
            RUN pi-acompanhar IN h-acomp (INPUT "Item/Estab " + item-uni-estab.it-codigo + "/" + item-uni-estab.cod-estabel) .
    
            EXPORT DELIMITER ";"
                "'" + trim(item-uni-estab.cod-estabel)          
                "'" + trim(item-uni-estab.it-codigo)
                trim(item.desc-item)                          
                item.un                                
                item-uni-estab.data-base               
                item-uni-estab.preco-base              
                item-uni-estab.data-ult-ent 
                item-uni-estab.preco-ul-ent
                item-uni-estab.data-ult-rep
                item-uni-estab.preco-repos
                item-uni-estab.data-pr-fisc
                item-uni-estab.preco-fiscal.
        END.        
    
    END.
    
    OUTPUT CLOSE.
    
    DISP STREAM str-rp
        "Relat¢rio gerado " + v-c-arquivo FORMAT "X(60)".
    
    OS-COMMAND NO-WAIT VALUE(v-c-arquivo) NO-ERROR.

    RETURN "OK".
    
END PROCEDURE.

PROCEDURE piImporta:

    DEFINE VARIABLE i-linha      AS INTEGER     NO-UNDO.
    DEFINE VARIABLE h-boin684va  AS HANDLE      NO-UNDO.

    RUN pi-acompanhar IN h-acomp (INPUT 'Importando dados Parametros Itens x Estabelecimento...') .
    
    INPUT FROM VALUE(tt-param.cnm-arquivo) CONVERT TARGET "ISO8859-1".
    
       ASSIGN i-linha    = 0.
       
       REPEAT:
       
           ASSIGN i-linha = i-linha + 1.
   
           RUN pi-acompanhar IN h-acomp (INPUT 'Importando: Linha ' + STRING(i-linha)) .    
       
           CREATE tt-item-uni-estab-importa.
           IMPORT DELIMITER ";" 
               tt-item-uni-estab-importa.cod-estabel 
               tt-item-uni-estab-importa.it-codigo  
               tt-item-uni-estab-importa.desc-item                              
               tt-item-uni-estab-importa.un 
               tt-item-uni-estab-importa.data-base
               tt-item-uni-estab-importa.preco-base
               tt-item-uni-estab-importa.data-ult-ent
               tt-item-uni-estab-importa.preco-ul-ent
               tt-item-uni-estab-importa.data-ult-rep
               tt-item-uni-estab-importa.preco-repos
               tt-item-uni-estab-importa.data-pr-fisc
               tt-item-uni-estab-importa.preco-fiscal.   
               
           assign tt-item-uni-estab-importa.linha = i-linha.
              
       END.
    
    INPUT CLOSE.
   
    empty temp-table tt-erro.
    empty temp-table tt-item-uni-estab.
    
    // FAZ VALIDAÄÂES 
    FOR EACH tt-item-uni-estab-importa
       where tt-item-uni-estab-importa.it-codigo <> "" :
       
       // pular a linha de subtitulo 
       if tt-item-uni-estab-importa.it-codigo = 'Item' then
           next.
       
       assign tt-item-uni-estab-importa.it-codigo   = replace(tt-item-uni-estab-importa.it-codigo,"'","")
              tt-item-uni-estab-importa.cod-estabel = replace(tt-item-uni-estab-importa.cod-estabel,"'","").
              
       FIND FIRST estabelec
            where estabelec.cod-estabel = trim(tt-item-uni-estab-importa.cod-estabel) no-lock no-error.
            
        if not avail estabelec then do:
        
            create tt-erro.
            assign tt-erro.it-codigo    = tt-item-uni-estab-importa.it-codigo
                   tt-erro.cod-estabel  = tt-item-uni-estab-importa.cod-estabel
                   tt-erro.linha        = tt-item-uni-estab-importa.linha
                   tt-erro.desc-erro    = "Estabelecimento n∆o foi localizado no Datasul".     
                   
            NEXT.
                      
        END.          
       
       FIND FIRST item
            where item.it-codigo = trim(tt-item-uni-estab-importa.it-codigo) no-lock no-error.
            
        if not avail item then do:
                
            create tt-erro.
            assign tt-erro.it-codigo    = tt-item-uni-estab-importa.it-codigo
                   tt-erro.cod-estabel  = tt-item-uni-estab-importa.cod-estabel
                   tt-erro.linha        = tt-item-uni-estab-importa.linha
                   tt-erro.desc-erro    = "Item n∆o foi localizado no CD0204".  
                   
            NEXT.
                         
        END.     
        
        FIND FIRST item-uni-estab
             where item-uni-estab.it-codigo     = item.it-codigo
               and item-uni-estab.cod-estabel   = estabelec.cod-estabel no-lock no-error.
               
        if not avail item-uni-estab then do:
                
            create tt-erro.
            assign tt-erro.it-codigo    = tt-item-uni-estab-importa.it-codigo
                   tt-erro.cod-estabel  = tt-item-uni-estab-importa.cod-estabel
                   tt-erro.linha        = tt-item-uni-estab-importa.linha
                   tt-erro.desc-erro    = "Relacionamento Item x Estabelec n∆o foi localizado no Dastasul.".  
                   
            NEXT.
                         
        END.                    
        
        //CRIA REGISTRO PRA IR NA BO
        create tt-item-uni-estab.
        buffer-copy item-uni-estab to tt-item-uni-estab
        assign tt-item-uni-estab.cod-estabel    = tt-item-uni-estab-importa.cod-estabel 
               tt-item-uni-estab.it-codigo      = tt-item-uni-estab-importa.it-codigo  
               tt-item-uni-estab.data-base      = date(tt-item-uni-estab-importa.data-base)
               tt-item-uni-estab.preco-base     = dec(tt-item-uni-estab-importa.preco-base)
               tt-item-uni-estab.data-ult-ent   = date(tt-item-uni-estab-importa.data-ult-ent)
               tt-item-uni-estab.preco-ul-ent   = dec(tt-item-uni-estab-importa.preco-ul-ent)
               tt-item-uni-estab.data-ult-rep   = date(tt-item-uni-estab-importa.data-ult-rep)
               tt-item-uni-estab.preco-repos    = dec(tt-item-uni-estab-importa.preco-repos)
               tt-item-uni-estab.data-pr-fisc   = date(tt-item-uni-estab-importa.data-pr-fisc)
               tt-item-uni-estab.preco-fiscal   = dec(tt-item-uni-estab-importa.preco-fiscal) no-error.
               
        IF ERROR-STATUS:ERROR THEN DO:
        
            create tt-erro.
            assign tt-erro.it-codigo    = tt-item-uni-estab-importa.it-codigo
                   tt-erro.cod-estabel  = tt-item-uni-estab-importa.cod-estabel
                   tt-erro.linha        = tt-item-uni-estab-importa.linha
                   tt-erro.desc-erro    = "Ocorreram erros na importaá∆o desta linha, verifique os valores digitados".                 
                   
            next.       
        
        END.
                                   
    END.
    
    return "ok".
    
END PROCEDURE.

PROCEDURE pi-executa:    

    DEFINE VARIABLE h-boin684    AS HANDLE      NO-UNDO.
    DEFINE VARIABLE rGOTO        AS ROWID       NO-UNDO.

    if not can-find(first tt-item-uni-estab) then
        return.

    TRA1:
    DO TRANSACTION ON ERROR UNDO TRA1, LEAVE TRA1
                    ON STOP UNDO TRA1, LEAVE TRA1:
                    
        IF NOT VALID-HANDLE(h-boin684) THEN
            RUN inbo/boin684.p PERSISTENT SET h-boin684.                    
            
        run openQueryStatic in h-boin684(input "Main":U) no-error.       
  
        FOR EACH tt-item-uni-estab,
            FIRST item NO-LOCK
            WHERE item.it-codigo = tt-item-uni-estab.it-codigo:                       
            
            RUN pi-acompanhar IN h-acomp (INPUT 'Gravando Itens x Estabelecimento: ' + tt-item-uni-estab.it-codigo + "/" + tt-item-uni-estab.cod-estabel) .            
            
            run gotoKey in h-boin684(input tt-item-uni-estab.it-codigo, 
                                     input tt-item-uni-estab.cod-estabel).
                                
            run getRowid in h-boin684(output rGOTO).
                
            EMPTY TEMP-TABLE tt-item-uni-estab-bo.
              
            RUN emptyRowErrors IN h-boin684.
  
            CREATE tt-item-uni-estab-bo.
            BUFFER-COPY tt-item-uni-estab TO tt-item-uni-estab-bo
            assign tt-item-uni-estab-bo.r-rowid = rGOTO.
            
/*             message "tt-item-uni-estab-bo " tt-item-uni-estab-bo.preco-base skip */
/*                  tt-item-uni-estab-bo.preco-ul-ent skip */
/*                  tt-item-uni-estab-bo.preco-fisc view-as alert-box. */
              
            RUN setRecord IN h-boin684 (INPUT TABLE tt-item-uni-estab-bo).  
  
            RUN updateRecord in h-boin684.
            
            RUN validateRecord IN h-boin684 (INPUT "Update":U).
            
/*             MESSAGE RETURN-VALUE VIEW-AS ALERT-BOX. */
  
            IF RETURN-VALUE = "NOK":U THEN DO:
            
/*                 MESSAGE "DEU ERRO" view-as alert-box. */
            
                RUN getRowErrors IN h-boin684 (OUTPUT TABLE RowErrors).

                FOR EACH RowErrors:
                
                    create tt-erro.
                    assign tt-erro.it-codigo    = tt-item-uni-estab.it-codigo
                           tt-erro.cod-estabel  = tt-item-uni-estab.cod-estabel
                           tt-erro.linha        = ?
                           tt-erro.desc-erro    = "Ocorreram erros na atualizaá∆o via BO! Erro cod: " + string(RowErrors.ErrorNumber) + " Desc: " + RowErrors.ErrorDescription.                                                                      
                END.
                
                NEXT.
                
            END.
            ELSE DO:
  
                FIND FIRST item-uni-estab NO-LOCK
                     WHERE item-uni-estab.it-codigo   = tt-item-uni-estab-bo.it-codigo
                       AND item-uni-estab.cod-estabel = tt-item-uni-estab-bo.cod-estabel NO-ERROR.
  
                IF AVAIL item-uni-estab THEN DO:
  
                    CREATE tt-item-uni-estab-importado.
                    ASSIGN tt-item-uni-estab-importado.it-codigo    = item-uni-estab.it-codigo
                           tt-item-uni-estab-importado.cod-estabel  = item-uni-estab.cod-estabel
                           tt-item-uni-estab-importado.desc-item    = item.desc-item
                           tt-item-uni-estab-importado.un           = item.un
                           tt-item-uni-estab-importado.data-base    = item-uni-estab.data-base
                           tt-item-uni-estab-importado.preco-base   = item-uni-estab.preco-base
                           tt-item-uni-estab-importado.data-ult-ent = item-uni-estab.data-ult-ent
                           tt-item-uni-estab-importado.preco-ul-ent = item-uni-estab.preco-ul-ent
                           tt-item-uni-estab-importado.data-ult-rep = item-uni-estab.data-ult-rep
                           tt-item-uni-estab-importado.preco-repos  = item-uni-estab.preco-repos
                           tt-item-uni-estab-importado.data-pr-fisc = item-uni-estab.data-pr-fisc
                           tt-item-uni-estab-importado.preco-fiscal = item-uni-estab.preco-fiscal.
  
                END.
                
            END.
                        
        END.
        
        if valid-handle(h-boin684) then do:
        
            DELETE PROCEDURE h-boin684.
            assign h-boin684 = ?.
        
        END.
                
    END. // BLOCO TRANS
      
    RETURN "OK".
    
END PROCEDURE.
