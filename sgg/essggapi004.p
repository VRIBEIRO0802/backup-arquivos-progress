
{prghur/stp/st0760ctt.i}
{utp/ut-glob.i}
{btb/btb008za.i0}
{btb/btb923za.i}

DEFINE TEMP-TABLE tt-erro NO-UNDO
    FIELD i-sequen AS INTEGER
    FIELD cd-erro  AS INTEGER
    FIELD mensagem AS CHARACTER FORMAT "x(255)".

DEFINE INPUT  PARAMETER TABLE FOR tt-epi-func.
DEFINE INPUT  PARAMETER p_movimento       AS INTEGER   NO-UNDO. /* 1-Entrada 2-Saida */
DEFINE INPUT  PARAMETER p_qtd_entreg_epi  LIKE epi_func.qtd_entreg_epi NO-UNDO.
DEFINE INPUT  PARAMETER p_programa        AS CHARACTER NO-UNDO.
DEFINE OUTPUT PARAMETER p-log-sucesso     AS LOGICAL   NO-UNDO INITIAL NO.
DEFINE OUTPUT PARAMETER p-des-erro        AS CHARACTER NO-UNDO.

DEFINE TEMP-TABLE tt-depos-pdr NO-UNDO
    FIELD cdn-empresa LIKE epi_func.cdn_empresa
    FIELD cod-depos   AS CHARACTER FORMAT "x(3)".

DEFINE VARIABLE v-usuario              AS CHARACTER NO-UNDO.
DEFINE VARIABLE v-cod-estabel-magnus   AS CHARACTER NO-UNDO.
DEFINE VARIABLE v_sub_conta            LIKE funcionario.cod_rh_ccusto NO-UNDO.

PROCEDURE pi-carrega-depos-padrao:

    CREATE tt-depos-pdr.
    ASSIGN tt-depos-pdr.cdn-empresa = "139"
           tt-depos-pdr.cod-depos   = "SEG".  
END PROCEDURE.

PROCEDURE pi-resolve-deposito:
    DEFINE INPUT  PARAMETER p-cdn-empresa LIKE epi_func.cdn_empresa NO-UNDO.
    DEFINE OUTPUT PARAMETER p-cod-depos   AS CHARACTER NO-UNDO.

    FIND FIRST tt-depos-pdr WHERE tt-depos-pdr.cdn-empresa = p-cdn-empresa NO-ERROR.
    IF AVAILABLE tt-depos-pdr THEN
        p-cod-depos = tt-depos-pdr.cod-depos.
    ELSE
        p-cod-depos = "SEG".

END PROCEDURE.


PROCEDURE pi-cria-movimento:

    DEFINE VARIABLE v-cod-depos    AS CHARACTER NO-UNDO.
    DEFINE VARIABLE v-cod-unid-neg LIKE funcionario.cod_unid_negoc NO-UNDO.

    RUN pi-carrega-depos-padrao.

    FIND FIRST tt-epi-func NO-ERROR.
    IF NOT AVAILABLE tt-epi-func THEN DO:
        ASSIGN p-log-sucesso = NO
               p-des-erro    = "tt-epi-func vazia - nada a integrar".
        RETURN.
    END.

    RUN pi-resolve-deposito (INPUT tt-epi-func.cdn_empresa, OUTPUT v-cod-depos).
    IF v-cod-depos = "???" OR v-cod-depos = "" THEN DO:
        ASSIGN p-log-sucesso = NO
               p-des-erro    = "Deposito padrao nao configurado para a empresa " +
                                tt-epi-func.cdn_empresa +
                                " (ver pi-carrega-depos-padrao em essggapi004.p)".
        RETURN.
    END.

    v-usuario = USERID("dictdb") NO-ERROR.
    IF v-usuario = "" OR v-usuario = ? THEN
        v-usuario = "ESSGGAPI".

    FIND FIRST rh_estab NO-LOCK
         WHERE rh_estab.cdn_empresa = tt-epi-func.cdn_empresa
           AND rh_estab.cdn_estab   = tt-epi-func.cdn_estab NO-ERROR.
    IF NOT AVAILABLE rh_estab THEN DO:
        ASSIGN p-log-sucesso = NO
               p-des-erro    = "Estabelecimento (rh_estab) nao encontrado para empresa/estab do funcionario".
        RETURN.
    END.
    v-cod-estabel-magnus = rh_estab.cod_estab_magnus.

    EMPTY TEMP-TABLE tt-movto.
    EMPTY TEMP-TABLE tt-erro.

    CREATE tt-movto.
    ASSIGN tt-movto.cod-versao-integracao = 1
           tt-movto.cod-prog-orig         = p_programa
           tt-movto.dt-trans              = IF tt-epi-func.dat_devol_epi = ? THEN tt-epi-func.dat_entreg_epi
                                                                              ELSE tt-epi-func.dat_devol_epi
           tt-movto.dt-vali-lote          = IF tt-epi-func.dat_devol_epi = ? THEN tt-epi-func.dat_entreg_epi
                                                                              ELSE tt-epi-func.dat_devol_epi
           tt-movto.serie-docto           = ""
           tt-movto.cod-depos             = v-cod-depos
           tt-movto.cod-estabel           = v-cod-estabel-magnus
           tt-movto.cod-refer             = ""
           tt-movto.cod-localiz           = ""
           tt-movto.lote                  = ""
           tt-movto.quantidade            = p_qtd_entreg_epi
           tt-movto.un                    = tt-epi-func.cod_unid_med_epi
           tt-movto.tipo-trans            = p_movimento
           tt-movto.esp-docto             = (IF p_movimento = 1 THEN 5 ELSE 28)
           tt-movto.usuario               = v-usuario
           tt-movto.tipo-valor            = 2. /* valorizado */

    FIND FIRST eqpto_protec_indual NO-LOCK
         WHERE eqpto_protec_indual.cdn_empresa = tt-epi-func.cdn_empresa
           AND eqpto_protec_indual.cod_epi     = tt-epi-func.cod_epi NO-ERROR.
    IF AVAILABLE eqpto_protec_indual THEN DO:

        IF eqpto_protec_indual.log_livre_2 THEN DO:
            FIND FIRST funcionario OF tt-epi-func NO-LOCK NO-ERROR.
            IF AVAILABLE funcionario THEN
                v_sub_conta = TRIM(funcionario.cod_rh_ccusto).
        END.
        ELSE
            v_sub_conta = TRIM(STRING(SUBSTRING(eqpto_protec_indual.cod_livre_1, 25, 08) +
                                       SUBSTRING(eqpto_protec_indual.cod_livre_1, 56, 12))).

        ASSIGN tt-movto.conta-contabil = TRIM(STRING(SUBSTRING(eqpto_protec_indual.cod_livre_1, 17, 08) +
                                                       SUBSTRING(eqpto_protec_indual.cod_livre_1, 44, 12))) + v_sub_conta
               tt-movto.ct-codigo      = TRIM(STRING(SUBSTRING(eqpto_protec_indual.cod_livre_1, 17, 08) +
                                                       SUBSTRING(eqpto_protec_indual.cod_livre_1, 44, 12)))
               tt-movto.nro-docto      = eqpto_protec_indual.cod_epi
               tt-movto.sc-codigo      = v_sub_conta
               tt-movto.it-codigo      = SUBSTRING(eqpto_protec_indual.cod_livre_1, 01, 16).

        IF SUBSTRING(eqpto_protec_indual.cod_livre_1, 68, 1) = "S" THEN DO:
            FIND FIRST funcionario OF tt-epi-func NO-LOCK NO-ERROR.
            IF AVAILABLE funcionario THEN
                v-cod-unid-neg = funcionario.cod_unid_negoc.
        END.
        ELSE
            v-cod-unid-neg = SUBSTRING(eqpto_protec_indual.cod_livre_1, 69, 3).
    END.

    RUN hbapi/hbapi01un360.p PERSISTENT SET h_api_verifintegr.
    RUN pi_versaointegr IN h_api_verifintegr (OUTPUT v_idi_produt_dtsul,
                                               OUTPUT v_des_idi_produt,
                                               OUTPUT v_idi_vers_produt_integr,
                                               OUTPUT v_des_idi_vers_integr).
    DELETE PROCEDURE h_api_verifintegr.

    FIND FIRST param_medic_segur NO-LOCK
         WHERE param_medic_segur.cdn_empresa = tt-epi-func.cdn_empresa NO-ERROR.

    IF v_idi_vers_produt_integr <> 4 /* ERP Datasul + HCM Datasul */ THEN DO:

        IF AVAILABLE param_medic_segur AND
           SUBSTRING(param_medic_segur.cod_livre_4, 169, 1) = '2' THEN DO:

            FOR EACH tt-movto NO-LOCK:
                BUFFER-COPY tt-movto TO tt-movto206.
            END.
            ASSIGN c-servidor = "RPC_INT2".

            {btb/btb008za.i1 cep/ceapi001.p yes c-servidor}
            IF RETURN-VALUE <> "OK" THEN
                ASSIGN p-des-erro = "Falha ao conectar RPC_INT2: " + RETURN-VALUE.
            ELSE DO:
                {btb/btb008za.i2 cep/ceapi001.p "INPUT-OUTPUT TABLE tt-movto206,
                                                 input-output table tt-erro,
                                                 input yes"}.
                IF RETURN-VALUE <> "OK" THEN
                    ASSIGN p-des-erro = "Falha ao executar cep/ceapi001.p via RPC: " + RETURN-VALUE.
                ELSE DO:
                    {btb/btb008za.i3}
                    IF RETURN-VALUE <> "OK" THEN
                        ASSIGN p-des-erro = "Falha ao finalizar RPC_INT2: " + RETURN-VALUE.
                END.
            END.
        END.
        ELSE DO:
            ASSIGN c-servidor = "RPC_INT2".

            {btb/btb008za.i1 cep/ceapi001.p yes c-servidor}
            IF RETURN-VALUE <> "OK" THEN
                ASSIGN p-des-erro = "Falha ao conectar RPC_INT2: " + RETURN-VALUE.
            ELSE DO:
                {btb/btb008za.i2 cep/ceapi001.p "INPUT-OUTPUT TABLE tt-movto,
                                                 input-output table tt-erro,
                                                 input yes"}.
                IF RETURN-VALUE <> "OK" THEN
                    ASSIGN p-des-erro = "Falha ao executar cep/ceapi001.p via RPC: " + RETURN-VALUE.
                ELSE DO:
                    {btb/btb008za.i3}
                    IF RETURN-VALUE <> "OK" THEN
                        ASSIGN p-des-erro = "Falha ao finalizar RPC_INT2: " + RETURN-VALUE.
                END.
            END.
        END.
    END.
    ELSE DO:

        EMPTY TEMP-TABLE tt-movto-aux.

        FOR EACH tt-movto:
            CREATE tt-movto-aux.
            BUFFER-COPY tt-movto TO tt-movto-aux.
            ASSIGN tt-movto-aux.cod-unid-negoc = v-cod-unid-neg.
        END.
        EMPTY TEMP-TABLE tt-movto.

        RUN cep/ceapi001k.p PERSISTENT SET h-ceapi001k.
        RUN pi-execute IN h-ceapi001k (INPUT-OUTPUT TABLE tt-movto-aux,
                                        INPUT-OUTPUT TABLE tt-erro,
                                        INPUT YES).
        DELETE PROCEDURE h-ceapi001k.
        h-ceapi001k = ?.
    END.

    FIND FIRST tt-erro NO-LOCK NO-ERROR.
    IF AVAILABLE tt-erro THEN DO:
        ASSIGN p-log-sucesso = NO.
        IF p-des-erro = "" OR p-des-erro = ? THEN
            p-des-erro = tt-erro.mensagem.
    END.
    ELSE DO:
        FOR EACH tt-epi-func NO-LOCK,
            FIRST epi_func EXCLUSIVE-LOCK OF tt-epi-func:
            IF p_movimento = 2 THEN
                epi_func.log_livre_1 = YES.
            ELSE IF p_movimento = 1 THEN
                epi_func.log_livre_2 = YES.
        END.
        ASSIGN p-log-sucesso = YES
               p-des-erro    = "".
    END.

END PROCEDURE.

RUN pi-cria-movimento.

