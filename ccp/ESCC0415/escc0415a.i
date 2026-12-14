/*******************************************************************************
**
**  Include: CC0415A.i - Imprime as Ordens de Compra com classifica‡Æo 
**  por estabelecimento
**
*******************************************************************************/
for each tt-impr-ordem 
      break by tt-impr-ordem.cod-estabel
            {&by1} {&clas1}
            {&clas2}
            {&clas3}
            {&clas4}
            {&clas5}
            {&clas6}                     
            {&byprevisao} {&clasprevisao}
            BY tt-impr-ordem.numero-ordem
            BY tt-impr-ordem.parcela :
    IF FIRST-OF(tt-impr-ordem.cod-estabel) THEN DO: 
        IF LINE-COUNTER(str-rp) > 5 THEN
           PAGE STREAM str-rp.
        DISP STREAM str-rp
             tt-impr-ordem.cod-estabel
             tt-impr-ordem.desc-estab
             WITH FRAME f-estabel. 
        VIEW STREAM str-rp FRAME f-ordem-parc.
    END.
    IF tt-param.i-classifica3 <> 1 AND tt-param.i-classifica3 <> 4 then do:
        IF FIRST-OF({&clasprevisao}) THEN DO:
             IF LINE-COUNTER(str-rp) > 53 THEN DO:
                  PAGE STREAM str-rp.
                  DISP STREAM str-rp
                       tt-impr-ordem.cod-estabel
                       tt-impr-ordem.desc-estab
                       WITH FRAME f-estabel.
                  VIEW STREAM str-rp FRAME f-ordem-parc.
             END.
             DISP STREAM str-rp 
                  tt-impr-ordem.data-entrega 
                  WITH FRAME f-data.
        END.
    END.

    IF FIRST-OF(tt-impr-ordem.numero-ordem) THEN DO:
        run imprimeordens.
    END.

    RUN imprimeParcelas.

    IF LAST-OF(tt-impr-ordem.numero-ordem) THEN DO:
       run totalizaOrdem.
       /* UN MAT Consultas e Relat¢rios */
       &if '{&bf_mat_versao_ems}' >= '2.062' &then
        run imprimeMatrizRateioUneg.
       &endif
    END.

    if tt-param.i-classifica2 <> 12 then do:
        if last-of({&clas1}) then do:
            run totaliza2Classificacao.
        end.
    end.

    if last-of(tt-impr-ordem.cod-estabel) then do:
        run totalizaEstabelecimento.
    end.

    if last(tt-impr-ordem.numero-ordem) then do:
        run totalizaGeral.
    end.

end.

