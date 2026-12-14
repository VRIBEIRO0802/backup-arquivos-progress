/*******************************************************************************
**
**  Include: CC0415E1.I - Imprime as Ordens de Compra com classifica‡Æo 
**  por estabelecimento - planilha excel
**
*******************************************************************************/
FOR EACH tt-impr-ordem 
    BREAK BY tt-impr-ordem.cod-estabel
            {&by1} {&clas1}
            {&clas2}
            {&clas3}
            {&clas4}
            {&clas5}
            {&clas6}                     
            {&byprevisao} {&clasprevisao}
          BY tt-impr-ordem.numero-ordem
          BY tt-impr-ordem.parcela:

    /* Limpa as vari veis. */
    IF  FIRST-OF(tt-impr-ordem.numero-ordem)
    AND FIRST-OF(tt-impr-ordem.parcela) THEN
        ASSIGN l-totaliza-parcela = YES
               de-tot-ordem       = 0
               de-saldo-ordem     = 0
               de-total-ordem     = 0.

    RUN imprimeOrdens.

    RUN imprimeParcelas.

    /* A tt-impr-ordem ‚ gerada por parcela, assim cada linha do relat¢rio **
    ** corresponder  a uma parcela. S¢ deve mostrar os totais da ordem na  **
    ** £ltima parcela da ordem, caso contr rio duplicaria os campos.       */
    IF  LAST-OF(tt-impr-ordem.numero-ordem)
    AND LAST-OF(tt-impr-ordem.parcela) THEN
        ASSIGN l-imprime = YES.
    ELSE
        ASSIGN l-imprime = NO.

    /* Indica quando deve totalizar as parcelas da ordem. */
    IF LAST-OF(tt-impr-ordem.numero-ordem) THEN
        ASSIGN l-totaliza-ordem = YES.
    ELSE
        ASSIGN l-totaliza-ordem = NO.

    RUN totalizaOrdem (INPUT l-totaliza-ordem,
                       INPUT l-imprime).

    /* UN MAT Consultas e Relat¢rios */
    &IF '{&bf_mat_versao_ems}' >= '2.062' &THEN
        RUN imprimeMatrizRateioUneg (INPUT l-imprime).
    &ENDIF
    
   /* IF tt-param.i-classifica2 <> 12 THEN DO:
        IF LAST-OF({&clas1}) THEN
            ASSIGN l-totaliza2 = YES.
        ELSE
            ASSIGN l-totaliza2 = NO.

        RUN totaliza2Classificacao (INPUT l-totaliza2). /* Imprime */
    END.

    IF LAST-OF(tt-impr-ordem.cod-estabel) THEN
        ASSIGN l-totaliza-estab = YES.
    ELSE
        ASSIGN l-totaliza-estab = NO.

    RUN totalizaEstabelecimento (INPUT l-totaliza-estab).
    
    IF LAST(tt-impr-ordem.numero-ordem) THEN
        ASSIGN l-totaliza-geral = YES.
    ELSE
        ASSIGN l-totaliza-geral = NO.

    RUN totalizaGeral (INPUT l-totaliza-geral).*/
    
END.
