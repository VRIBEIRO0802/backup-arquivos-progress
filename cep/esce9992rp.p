/*------------------------------------------------------------------------------
  Programa:      esce9992rp.p
  Autor:         Vitor Ribeiro
  Data:          Outubro/2026
  Objetivo:      Relacao de Consumo de EPIs (deposito SEG) em Excel.
                 Lista as entregas de EPI do periodo (epi_func) Por Funcionario
                 ou Por Centro de Custo, preenchendo o modelo
                 cep/ESCE9992-funcionario.xlsx ou cep/ESCE9992-ccusto.xlsx.
                 Chamado pelo esce9992.w (DDK w-relat) via raw-param.
------------------------------------------------------------------------------*/

/* =========================================================================
   CABECALHO DDK: Recepcao de Parametros da Tela (.w) em formato RAW
   ========================================================================= */
DEFINE TEMP-TABLE tt-raw-digita NO-UNDO
    FIELD raw-digita AS RAW.

DEFINE INPUT PARAMETER p-raw-param AS RAW NO-UNDO.
DEFINE INPUT PARAMETER TABLE FOR tt-raw-digita.

/* Mesma estrutura do tt-param do esce9992.w (obrigatorio para o RAW-TRANSFER) */
DEFINE TEMP-TABLE tt-param NO-UNDO
    FIELD destino          AS INTEGER
    FIELD arquivo          AS CHARACTER FORMAT "x(35)"
    FIELD usuario          AS CHARACTER FORMAT "x(12)"
    FIELD data-exec        AS DATE
    FIELD hora-exec        AS INTEGER
    FIELD classifica       AS INTEGER
    FIELD desc-classifica  AS CHARACTER FORMAT "x(40)"
    FIELD modelo-rtf       AS CHARACTER FORMAT "x(35)"
    FIELD l-habilitaRtf    AS LOGICAL
    FIELD dt-inicio        AS DATE
    FIELD dt-fim           AS DATE
    FIELD tipo-rel         AS INTEGER. /* 1 = Por Funcionario, 2 = Por Centro de Custo */

CREATE tt-param.
RAW-TRANSFER p-raw-param TO tt-param.

/* =========================================================================
   SESSAO 1: DEFINICOES
   ========================================================================= */
DEFINE VARIABLE c-depos-epi        AS CHARACTER NO-UNDO INITIAL "SEG".
DEFINE VARIABLE i-lin-ini          AS INTEGER   NO-UNDO INITIAL 7. /* 1a linha de dados dos modelos */
DEFINE VARIABLE c-arq-modelo       AS CHARACTER NO-UNDO.
DEFINE VARIABLE c-col-fim          AS CHARACTER NO-UNDO. /* ultima coluna da tabela no modelo        */
DEFINE VARIABLE c-col-info         AS CHARACTER NO-UNDO. /* coluna dos valores de Data/Hora/Periodo  */
DEFINE VARIABLE c-caminho-template AS CHARACTER NO-UNDO.
DEFINE VARIABLE c-caminho-final    AS CHARACTER NO-UNDO.

DEFINE VARIABLE c-it-codigo        AS CHARACTER NO-UNDO.
DEFINE VARIABLE c-desc-item        AS CHARACTER NO-UNDO.
DEFINE VARIABLE c-un               AS CHARACTER NO-UNDO.
DEFINE VARIABLE l-epi-seg          AS LOGICAL   NO-UNDO.
DEFINE VARIABLE c-nome-func        AS CHARACTER NO-UNDO.
DEFINE VARIABLE c-unid-lotac       AS CHARACTER NO-UNDO.
DEFINE VARIABLE c-cargo            AS CHARACTER NO-UNDO.
DEFINE VARIABLE c-cod-ccusto       AS CHARACTER NO-UNDO.
DEFINE VARIABLE c-ccusto           AS CHARACTER NO-UNDO.
DEFINE VARIABLE d-vl-unit          AS DECIMAL   NO-UNDO.
DEFINE VARIABLE d-valor            AS DECIMAL   NO-UNDO.
DEFINE VARIABLE i-linha            AS INTEGER   NO-UNDO.
DEFINE VARIABLE i-lin-fim          AS INTEGER   NO-UNDO.
DEFINE VARIABLE i-total            AS INTEGER   NO-UNDO.
DEFINE VARIABLE h-acomp            AS HANDLE    NO-UNDO.

DEFINE VARIABLE chExcel            AS COM-HANDLE NO-UNDO.
DEFINE VARIABLE chWorkbook         AS COM-HANDLE NO-UNDO.
DEFINE VARIABLE chWorksheet        AS COM-HANDLE NO-UNDO.
DEFINE VARIABLE chRange            AS COM-HANDLE NO-UNDO.

/* Cache dos EPIs: item de estoque vinculado e se ele pertence ao deposito SEG */
DEFINE TEMP-TABLE tt-epi NO-UNDO
    FIELD cdn-empresa      AS CHARACTER
    FIELD cod-epi          AS CHARACTER
    FIELD it-codigo        AS CHARACTER
    FIELD desc-item        AS CHARACTER
    FIELD un               AS CHARACTER
    FIELD l-seg            AS LOGICAL
    INDEX idx-epi IS PRIMARY UNIQUE cdn-empresa cod-epi.

/* Cache do custo unitario do item: por dia (baixa da entrega) e por mes */
DEFINE TEMP-TABLE tt-custo-dia NO-UNDO
    FIELD it-codigo        AS CHARACTER
    FIELD dt-movto         AS DATE
    FIELD vl-unit          AS DECIMAL
    INDEX idx-custo IS PRIMARY UNIQUE it-codigo dt-movto.

DEFINE TEMP-TABLE tt-custo-mes NO-UNDO
    FIELD it-codigo        AS CHARACTER
    FIELD ano              AS INTEGER
    FIELD mes              AS INTEGER
    FIELD vl-unit          AS DECIMAL
    INDEX idx-custo IS PRIMARY UNIQUE it-codigo ano mes.

/* Linhas do relatorio Por Funcionario (uma por entrega) */
DEFINE TEMP-TABLE tt-func NO-UNDO
    FIELD dt-entrega       AS DATE
    FIELD cod-epi          AS CHARACTER
    FIELD desc-item        AS CHARACTER
    FIELD nome-func        AS CHARACTER
    FIELD matricula        LIKE funcionario.cdn_funcionario
    FIELD unid-lotac       AS CHARACTER
    FIELD cargo            AS CHARACTER
    FIELD un               AS CHARACTER
    FIELD quantidade       AS DECIMAL
    FIELD valor            AS DECIMAL
    INDEX idx-ordem dt-entrega nome-func cod-epi.

/* Linhas do relatorio Por Centro de Custo (agrupado por data + centro de custo + EPI) */
DEFINE TEMP-TABLE tt-ccusto NO-UNDO
    FIELD dt-entrega       AS DATE
    FIELD ccusto           AS CHARACTER
    FIELD cod-epi          AS CHARACTER
    FIELD desc-item        AS CHARACTER
    FIELD un               AS CHARACTER
    FIELD quantidade       AS DECIMAL
    FIELD valor            AS DECIMAL
    INDEX idx-chave IS PRIMARY UNIQUE dt-entrega ccusto cod-epi.

RUN utp/ut-acomp.p PERSISTENT SET h-acomp NO-ERROR.
IF VALID-HANDLE(h-acomp) THEN DO:
    RUN pi-inicializar IN h-acomp (INPUT "Processando").
    RUN pi-seta-titulo IN h-acomp (INPUT "Lendo entregas de EPI...").
END.

/* =========================================================================
   SESSAO 2: LEITURA DAS ENTREGAS DE EPI DO PERIODO
   ========================================================================= */
FOR EACH epi_func NO-LOCK
    WHERE epi_func.dat_entreg_epi >= tt-param.dt-inicio
      AND epi_func.dat_entreg_epi <= tt-param.dt-fim:

    /* So entram os EPIs cujo item de estoque esta cadastrado no deposito SEG */
    RUN pi-busca-epi (INPUT  epi_func.cdn_empresa,
                      INPUT  epi_func.cod_epi,
                      OUTPUT c-it-codigo,
                      OUTPUT c-desc-item,
                      OUTPUT c-un,
                      OUTPUT l-epi-seg).
    IF NOT l-epi-seg THEN NEXT.

    FIND FIRST funcionario OF epi_func NO-LOCK NO-ERROR.
    IF NOT AVAILABLE funcionario THEN NEXT.

    IF VALID-HANDLE(h-acomp) THEN
        RUN pi-acompanhar IN h-acomp (INPUT STRING(epi_func.dat_entreg_epi, "99/99/9999") + " - EPI " + epi_func.cod_epi).

    /* Valor = quantidade entregue x custo unitario do item na data da entrega */
    RUN pi-custo-unitario (INPUT c-it-codigo, INPUT epi_func.dat_entreg_epi, OUTPUT d-vl-unit).
    ASSIGN d-valor = ROUND(epi_func.qtd_entreg_epi * d-vl-unit, 2).

    IF tt-param.tipo-rel = 1 THEN DO:

        FIND FIRST rh_pessoa_fisic OF funcionario NO-LOCK NO-ERROR.
        ASSIGN c-nome-func = UPPER(IF AVAILABLE rh_pessoa_fisic THEN rh_pessoa_fisic.nom_pessoa_fisic
                                                                ELSE funcionario.nom_pessoa_fisic).

        /* Unidade de lotacao atual do funcionario */
        FIND FIRST unid_lotac NO-LOCK
             WHERE unid_lotac.cod_unid_lotac = funcionario.cod_unid_lotac NO-ERROR.
        ASSIGN c-unid-lotac = TRIM(funcionario.cod_unid_lotac)
                            + (IF AVAILABLE unid_lotac THEN " - " + UPPER(unid_lotac.des_unid_lotac) ELSE "").

        /* Cargo basico atual do funcionario */
        FIND FIRST cargo_basic NO-LOCK
             WHERE cargo_basic.cdn_cargo_basic = funcionario.cdn_cargo_basic NO-ERROR.
        ASSIGN c-cargo = STRING(funcionario.cdn_cargo_basic)
                       + (IF AVAILABLE cargo_basic THEN " - " + UPPER(cargo_basic.des_cargo_basic) ELSE "").

        CREATE tt-func.
        ASSIGN tt-func.dt-entrega = epi_func.dat_entreg_epi
               tt-func.cod-epi    = epi_func.cod_epi
               tt-func.desc-item  = c-desc-item
               tt-func.nome-func  = c-nome-func
               tt-func.matricula  = funcionario.cdn_funcionario
               tt-func.unid-lotac = c-unid-lotac
               tt-func.cargo      = c-cargo
               tt-func.un         = c-un
               tt-func.quantidade = epi_func.qtd_entreg_epi
               tt-func.valor      = d-valor.
    END.
    ELSE DO:

        /* Centro de custo do funcionario vigente na data da entrega (mesma regra do consumoDeEpi.p) */
        FIND FIRST func_ccusto OF funcionario NO-LOCK
             WHERE func_ccusto.dat_inic_lotac_func <= epi_func.dat_entreg_epi
               AND func_ccusto.dat_fim_lotac_func  >= epi_func.dat_entreg_epi NO-ERROR.
        ASSIGN c-cod-ccusto = TRIM(IF AVAILABLE func_ccusto THEN func_ccusto.cod_rh_ccusto
                                                            ELSE funcionario.cod_rh_ccusto).

        FIND FIRST rh_ccusto NO-LOCK
             WHERE rh_ccusto.cdn_empresa   = funcionario.cdn_empresa
               AND rh_ccusto.cod_rh_ccusto = c-cod-ccusto NO-ERROR.

        IF c-cod-ccusto = "" OR c-cod-ccusto = ? THEN
            ASSIGN c-ccusto = "SEM CENTRO DE CUSTO".
        ELSE
            ASSIGN c-ccusto = c-cod-ccusto
                            + (IF AVAILABLE rh_ccusto THEN " - " + UPPER(rh_ccusto.des_rh_ccusto) ELSE "").

        FIND FIRST tt-ccusto
             WHERE tt-ccusto.dt-entrega = epi_func.dat_entreg_epi
               AND tt-ccusto.ccusto     = c-ccusto
               AND tt-ccusto.cod-epi    = epi_func.cod_epi NO-ERROR.
        IF NOT AVAILABLE tt-ccusto THEN DO:
            CREATE tt-ccusto.
            ASSIGN tt-ccusto.dt-entrega = epi_func.dat_entreg_epi
                   tt-ccusto.ccusto     = c-ccusto
                   tt-ccusto.cod-epi    = epi_func.cod_epi
                   tt-ccusto.desc-item  = c-desc-item
                   tt-ccusto.un         = c-un.
        END.
        ASSIGN tt-ccusto.quantidade = tt-ccusto.quantidade + epi_func.qtd_entreg_epi
               tt-ccusto.valor      = tt-ccusto.valor      + d-valor.
    END.
END.

/* =========================================================================
   SESSAO 3: GERACAO DA PLANILHA A PARTIR DO MODELO
   ========================================================================= */
IF tt-param.tipo-rel = 1 THEN DO:
    FOR EACH tt-func:
        i-total = i-total + 1.
    END.
    ASSIGN c-arq-modelo    = "ESCE9992-funcionario.xlsx"
           c-col-fim       = "J"
           c-col-info      = "J"
           c-caminho-final = SESSION:TEMP-DIR + "Consumo_EPI_Funcionario_".
END.
ELSE DO:
    FOR EACH tt-ccusto:
        i-total = i-total + 1.
    END.
    ASSIGN c-arq-modelo    = "ESCE9992-ccusto.xlsx"
           c-col-fim       = "G"
           c-col-info      = "G"
           c-caminho-final = SESSION:TEMP-DIR + "Consumo_EPI_CCusto_".
END.

ASSIGN c-caminho-final = c-caminho-final
                       + STRING(YEAR(TODAY), "9999") + STRING(MONTH(TODAY), "99") + STRING(DAY(TODAY), "99")
                       + "_" + REPLACE(STRING(TIME, "HH:MM:SS"), ":", "") + ".xlsx"
       i-lin-fim       = i-lin-ini + i-total - 1.

IF i-total = 0 THEN DO:
    RUN pi-finaliza-acomp.
    MESSAGE "Nenhuma entrega de EPI do deposito " + c-depos-epi + " foi encontrada no periodo informado."
        VIEW-AS ALERT-BOX INFORMATION TITLE "Consumo de EPIs".
    RETURN.
END.

ASSIGN c-caminho-template = SEARCH("cep/" + c-arq-modelo).
IF c-caminho-template = ? THEN DO:
    RUN pi-finaliza-acomp.
    MESSAGE "O arquivo modelo (" + c-arq-modelo + ") nao foi encontrado." VIEW-AS ALERT-BOX ERROR TITLE "Erro".
    RETURN.
END.

IF VALID-HANDLE(h-acomp) THEN
    RUN pi-seta-titulo IN h-acomp (INPUT "Gerando planilha...").

CREATE "Excel.Application" chExcel NO-ERROR.
IF NOT VALID-HANDLE(chExcel) THEN DO:
    RUN pi-finaliza-acomp.
    MESSAGE "Erro ao iniciar o Excel." VIEW-AS ALERT-BOX ERROR TITLE "Erro".
    RETURN.
END.

chExcel:Visible = FALSE.
chExcel:DisplayAlerts = FALSE.

chWorkbook = chExcel:Workbooks:Open(c-caminho-template) NO-ERROR.
IF NOT VALID-HANDLE(chWorkbook) THEN DO:
    RUN pi-finaliza-acomp.
    MESSAGE "Erro ao abrir o modelo." VIEW-AS ALERT-BOX ERROR TITLE "Erro".
    chExcel:Quit() NO-ERROR.
    RELEASE OBJECT chExcel NO-ERROR.
    RETURN.
END.

/* Aceleracao e Bloqueio de Recalculo (DEVE SER FEITO APOS ABRIR O MODELO) */
chExcel:ScreenUpdating = FALSE.
chExcel:Calculation = -4135.

chWorksheet = chWorkbook:Sheets:Item(1).

/* Cabecalho: Data, Hora e Periodo (linhas 2, 3 e 4 do modelo) */
chWorksheet:Range(c-col-info + "2"):Value = "'" + STRING(TODAY, "99/99/9999").
chWorksheet:Range(c-col-info + "2"):HorizontalAlignment = -4131.
chWorksheet:Range(c-col-info + "3"):Value = "'" + STRING(TIME, "HH:MM").
chWorksheet:Range(c-col-info + "3"):HorizontalAlignment = -4131.
IF tt-param.dt-inicio = DATE(1, 1, 1111) AND tt-param.dt-fim = DATE(1, 1, 9999) THEN chWorksheet:Range(c-col-info + "4"):Value = "Tudo".
ELSE chWorksheet:Range(c-col-info + "4"):Value = STRING(tt-param.dt-inicio, "99/99/9999") + " a " + STRING(tt-param.dt-fim, "99/99/9999").
chWorksheet:Range(c-col-info + "4"):HorizontalAlignment = -4131.

ASSIGN i-linha = i-lin-ini.

IF tt-param.tipo-rel = 1 THEN DO:

    /* Colunas de texto formatadas antes de preencher, para o Excel nao converter */
    /* codigos em numero (perderia os zeros a esquerda do codigo do EPI)          */
    chWorksheet:Range("B" + STRING(i-lin-ini) + ":D" + STRING(i-lin-fim)):NumberFormat = "@".
    chWorksheet:Range("F" + STRING(i-lin-ini) + ":H" + STRING(i-lin-fim)):NumberFormat = "@".

    FOR EACH tt-func USE-INDEX idx-ordem:
        chWorksheet:Range("A" + STRING(i-linha)):Value = tt-func.dt-entrega.
        chWorksheet:Range("B" + STRING(i-linha)):Value = tt-func.cod-epi.
        chWorksheet:Range("C" + STRING(i-linha)):Value = tt-func.desc-item.
        chWorksheet:Range("D" + STRING(i-linha)):Value = tt-func.nome-func.
        chWorksheet:Range("E" + STRING(i-linha)):Value = tt-func.matricula.
        chWorksheet:Range("F" + STRING(i-linha)):Value = tt-func.unid-lotac.
        chWorksheet:Range("G" + STRING(i-linha)):Value = tt-func.cargo.
        chWorksheet:Range("H" + STRING(i-linha)):Value = tt-func.un.
        chWorksheet:Range("I" + STRING(i-linha)):Value = tt-func.quantidade.
        chWorksheet:Range("J" + STRING(i-linha)):Value = tt-func.valor.

        RUN pi-acomp-planilha.
        i-linha = i-linha + 1.
    END.

    chWorksheet:Range("E" + STRING(i-lin-ini) + ":E" + STRING(i-lin-fim)):NumberFormat = "0".
    chWorksheet:Range("I" + STRING(i-lin-ini) + ":I" + STRING(i-lin-fim)):NumberFormatLocal = "#.##0,00".
    chWorksheet:Range("J" + STRING(i-lin-ini) + ":J" + STRING(i-lin-fim)):NumberFormatLocal = "R$ #.##0,00".
END.
ELSE DO:

    chWorksheet:Range("B" + STRING(i-lin-ini) + ":E" + STRING(i-lin-fim)):NumberFormat = "@".

    FOR EACH tt-ccusto USE-INDEX idx-chave:
        chWorksheet:Range("A" + STRING(i-linha)):Value = tt-ccusto.dt-entrega.
        chWorksheet:Range("B" + STRING(i-linha)):Value = tt-ccusto.cod-epi.
        chWorksheet:Range("C" + STRING(i-linha)):Value = tt-ccusto.desc-item.
        chWorksheet:Range("D" + STRING(i-linha)):Value = tt-ccusto.ccusto.
        chWorksheet:Range("E" + STRING(i-linha)):Value = tt-ccusto.un.
        chWorksheet:Range("F" + STRING(i-linha)):Value = tt-ccusto.quantidade.
        chWorksheet:Range("G" + STRING(i-linha)):Value = tt-ccusto.valor.

        RUN pi-acomp-planilha.
        i-linha = i-linha + 1.
    END.

    chWorksheet:Range("F" + STRING(i-lin-ini) + ":F" + STRING(i-lin-fim)):NumberFormatLocal = "#.##0,00".
    chWorksheet:Range("G" + STRING(i-lin-ini) + ":G" + STRING(i-lin-fim)):NumberFormatLocal = "R$ #.##0,00".
END.

chWorksheet:Range("A" + STRING(i-lin-ini) + ":A" + STRING(i-lin-fim)):NumberFormatLocal = "dd/mm/aaaa".

chRange = chWorksheet:Range("A" + STRING(i-lin-ini) + ":" + c-col-fim + STRING(i-lin-fim)).
chRange:Borders:LineStyle = 1.
chRange:HorizontalAlignment = -4108.

/* Textos longos (descricao, nome, lotacao, cargo, centro de custo) alinhados a esquerda */
IF tt-param.tipo-rel = 1 THEN DO:
    chWorksheet:Range("C" + STRING(i-lin-ini) + ":D" + STRING(i-lin-fim)):HorizontalAlignment = -4131.
    chWorksheet:Range("F" + STRING(i-lin-ini) + ":G" + STRING(i-lin-fim)):HorizontalAlignment = -4131.
END.
ELSE
    chWorksheet:Range("C" + STRING(i-lin-ini) + ":D" + STRING(i-lin-fim)):HorizontalAlignment = -4131.

chWorksheet:Columns("A:" + c-col-fim):AutoFit().

chExcel:Calculation = -4105.
chExcel:ScreenUpdating = TRUE.

RUN pi-finaliza-acomp.

chWorkbook:SaveAs(c-caminho-final, 51,,,,,,,,) NO-ERROR.
IF ERROR-STATUS:ERROR THEN
    MESSAGE "Nao foi possivel salvar o arquivo em:" SKIP c-caminho-final SKIP(1)
            "A planilha sera aberta para que voce possa salvar manualmente."
        VIEW-AS ALERT-BOX WARNING TITLE "Atencao".
ELSE
    MESSAGE "Arquivo salvo com sucesso em:" SKIP c-caminho-final VIEW-AS ALERT-BOX INFORMATION.

chExcel:Visible = TRUE.
chWorksheet:Activate().
chExcel:ActiveWindow:FreezePanes = FALSE.
chWorksheet:Range("A" + STRING(i-lin-ini)):Select().
chExcel:ActiveWindow:FreezePanes = TRUE.

RELEASE OBJECT chRange NO-ERROR.
RELEASE OBJECT chWorksheet NO-ERROR.
RELEASE OBJECT chWorkbook NO-ERROR.
RELEASE OBJECT chExcel NO-ERROR.

/* =========================================================================
   PROCEDURES INTERNAS
   ========================================================================= */
PROCEDURE pi-busca-epi :
/*------------------------------------------------------------------------------
  Localiza o item de estoque do EPI e verifica se ele esta cadastrado no
  deposito SEG (cache por empresa + EPI).
  O item vinculado ao EPI segue a regra da integracao EPI x Estoque do HCM
  (prghur/stp/st0760c.w, replicada no sgg/essggapi004.p): posicoes 1 a 16 do
  eqpto_protec_indual.cod_livre_1. Se estiver em branco, ou o item nao existir,
  usa o proprio codigo do EPI como item (regra do consumoDeEpi.p).
  "Cadastrado no deposito SEG" = deposito padrao do item e SEG ou o item possui
  registro de saldo (saldo-estoq) no deposito SEG.
------------------------------------------------------------------------------*/
    DEFINE INPUT  PARAMETER p-cdn-empresa AS CHARACTER NO-UNDO.
    DEFINE INPUT  PARAMETER p-cod-epi     AS CHARACTER NO-UNDO.
    DEFINE OUTPUT PARAMETER p-it-codigo   AS CHARACTER NO-UNDO.
    DEFINE OUTPUT PARAMETER p-desc-item   AS CHARACTER NO-UNDO.
    DEFINE OUTPUT PARAMETER p-un          AS CHARACTER NO-UNDO.
    DEFINE OUTPUT PARAMETER p-l-seg       AS LOGICAL   NO-UNDO.

    DEFINE VARIABLE c-item-integr AS CHARACTER NO-UNDO.

    DEFINE BUFFER b-tt-epi FOR tt-epi.
    DEFINE BUFFER b-item   FOR item.

    FIND FIRST b-tt-epi
         WHERE b-tt-epi.cdn-empresa = p-cdn-empresa
           AND b-tt-epi.cod-epi     = p-cod-epi NO-ERROR.
    IF NOT AVAILABLE b-tt-epi THEN DO:

        FIND FIRST eqpto_protec_indual NO-LOCK
             WHERE eqpto_protec_indual.cdn_empresa = p-cdn-empresa
               AND eqpto_protec_indual.cod_epi     = p-cod-epi NO-ERROR.
        IF AVAILABLE eqpto_protec_indual THEN
            ASSIGN c-item-integr = TRIM(SUBSTRING(eqpto_protec_indual.cod_livre_1, 1, 16)).

        IF c-item-integr <> "" AND c-item-integr <> ? THEN
            FIND FIRST b-item NO-LOCK WHERE b-item.it-codigo = c-item-integr NO-ERROR.
        IF NOT AVAILABLE b-item THEN
            FIND FIRST b-item NO-LOCK WHERE b-item.it-codigo = p-cod-epi NO-ERROR.

        CREATE b-tt-epi.
        ASSIGN b-tt-epi.cdn-empresa = p-cdn-empresa
               b-tt-epi.cod-epi     = p-cod-epi
               b-tt-epi.l-seg       = NO.

        IF AVAILABLE b-item THEN
            ASSIGN b-tt-epi.it-codigo = b-item.it-codigo
                   b-tt-epi.desc-item = b-item.desc-item
                   b-tt-epi.un        = b-item.un
                   b-tt-epi.l-seg     = (b-item.deposito-pad = c-depos-epi OR
                                         CAN-FIND(FIRST saldo-estoq
                                                  WHERE saldo-estoq.it-codigo = b-item.it-codigo
                                                    AND saldo-estoq.cod-depos = c-depos-epi)).
    END.

    ASSIGN p-it-codigo = b-tt-epi.it-codigo
           p-desc-item = b-tt-epi.desc-item
           p-un        = b-tt-epi.un
           p-l-seg     = b-tt-epi.l-seg.

END PROCEDURE.

PROCEDURE pi-custo-unitario :
/*------------------------------------------------------------------------------
  Custo unitario do item na data da entrega do EPI (cache por item + dia).
  Cada entrega integrada com o estoque gera uma requisicao (REQ, esp-docto 28)
  de saida no deposito SEG na data da entrega (prghur/stp/st0760c.w), entao o
  custo vem dessas baixas do dia: valor-mat-m + valor-mob-m + valor-ggf-m.
  Sem baixa valorizada no dia, busca o custo do mes (pi-custo-mes).
------------------------------------------------------------------------------*/
    DEFINE INPUT  PARAMETER p-it-codigo AS CHARACTER NO-UNDO.
    DEFINE INPUT  PARAMETER p-data      AS DATE      NO-UNDO.
    DEFINE OUTPUT PARAMETER p-vl-unit   AS DECIMAL   NO-UNDO.

    DEFINE VARIABLE d-qtd AS DECIMAL NO-UNDO.
    DEFINE VARIABLE d-vl  AS DECIMAL NO-UNDO.

    DEFINE BUFFER b-movto-estoq FOR movto-estoq.
    DEFINE BUFFER b-tt-custo    FOR tt-custo-dia.

    FIND FIRST b-tt-custo
         WHERE b-tt-custo.it-codigo = p-it-codigo
           AND b-tt-custo.dt-movto  = p-data NO-ERROR.
    IF AVAILABLE b-tt-custo THEN DO:
        ASSIGN p-vl-unit = b-tt-custo.vl-unit.
        RETURN.
    END.

    FOR EACH b-movto-estoq NO-LOCK
        WHERE b-movto-estoq.it-codigo  = p-it-codigo
          AND b-movto-estoq.dt-trans   = p-data
          AND b-movto-estoq.cod-depos  = c-depos-epi
          AND b-movto-estoq.esp-docto  = 28
          AND b-movto-estoq.tipo-trans = 2:
        ASSIGN d-qtd = d-qtd + b-movto-estoq.quantidade
               d-vl  = d-vl  + b-movto-estoq.valor-mat-m[1] + b-movto-estoq.valor-mob-m[1] + b-movto-estoq.valor-ggf-m[1].
    END.

    IF d-qtd > 0 AND d-vl > 0 THEN
        ASSIGN p-vl-unit = d-vl / d-qtd.
    ELSE
        RUN pi-custo-mes (INPUT p-it-codigo, INPUT p-data, OUTPUT p-vl-unit).

    CREATE b-tt-custo.
    ASSIGN b-tt-custo.it-codigo = p-it-codigo
           b-tt-custo.dt-movto  = p-data
           b-tt-custo.vl-unit   = p-vl-unit.

END PROCEDURE.

PROCEDURE pi-custo-mes :
/*------------------------------------------------------------------------------
  Custo unitario do item no mes da entrega (cache por item + mes):
  1) Custo medio das saidas valorizadas do item no mes;
  2) Se o medio do mes ainda nao foi calculado (saidas sem valor), usa o ultimo
     movimento valorizado do item nos 12 meses anteriores ao fim do mes.
------------------------------------------------------------------------------*/
    DEFINE INPUT  PARAMETER p-it-codigo AS CHARACTER NO-UNDO.
    DEFINE INPUT  PARAMETER p-data      AS DATE      NO-UNDO.
    DEFINE OUTPUT PARAMETER p-vl-unit   AS DECIMAL   NO-UNDO.

    DEFINE VARIABLE d-qtd     AS DECIMAL NO-UNDO.
    DEFINE VARIABLE d-vl      AS DECIMAL NO-UNDO.
    DEFINE VARIABLE d-vl-mov  AS DECIMAL NO-UNDO.
    DEFINE VARIABLE d-ini-mes AS DATE    NO-UNDO.
    DEFINE VARIABLE d-fim-mes AS DATE    NO-UNDO.

    DEFINE BUFFER b-movto-estoq FOR movto-estoq.
    DEFINE BUFFER b-tt-custo    FOR tt-custo-mes.

    FIND FIRST b-tt-custo
         WHERE b-tt-custo.it-codigo = p-it-codigo
           AND b-tt-custo.ano       = YEAR(p-data)
           AND b-tt-custo.mes       = MONTH(p-data) NO-ERROR.
    IF AVAILABLE b-tt-custo THEN DO:
        ASSIGN p-vl-unit = b-tt-custo.vl-unit.
        RETURN.
    END.

    ASSIGN d-ini-mes = DATE(MONTH(p-data), 1, YEAR(p-data))
           d-fim-mes = ADD-INTERVAL(d-ini-mes, 1, "months") - 1.

    FOR EACH b-movto-estoq NO-LOCK
        WHERE b-movto-estoq.it-codigo  = p-it-codigo
          AND b-movto-estoq.dt-trans  >= d-ini-mes
          AND b-movto-estoq.dt-trans  <= d-fim-mes
          AND b-movto-estoq.tipo-trans = 2:
        ASSIGN d-vl-mov = b-movto-estoq.valor-mat-m[1] + b-movto-estoq.valor-mob-m[1] + b-movto-estoq.valor-ggf-m[1].
        IF b-movto-estoq.quantidade <= 0 OR d-vl-mov <= 0 THEN NEXT.
        ASSIGN d-qtd = d-qtd + b-movto-estoq.quantidade
               d-vl  = d-vl  + d-vl-mov.
    END.

    IF d-qtd <= 0 OR d-vl <= 0 THEN DO:
        ASSIGN d-qtd = 0
               d-vl  = 0.
        FOR EACH b-movto-estoq NO-LOCK
            WHERE b-movto-estoq.it-codigo = p-it-codigo
              AND b-movto-estoq.dt-trans >= d-fim-mes - 365
              AND b-movto-estoq.dt-trans <= d-fim-mes
            BY b-movto-estoq.dt-trans DESCENDING:
            ASSIGN d-vl-mov = b-movto-estoq.valor-mat-m[1] + b-movto-estoq.valor-mob-m[1] + b-movto-estoq.valor-ggf-m[1].
            IF b-movto-estoq.quantidade <= 0 OR d-vl-mov <= 0 THEN NEXT.
            ASSIGN d-qtd = b-movto-estoq.quantidade
                   d-vl  = d-vl-mov.
            LEAVE.
        END.
    END.

    IF d-qtd > 0 AND d-vl > 0 THEN
        ASSIGN p-vl-unit = d-vl / d-qtd.

    CREATE b-tt-custo.
    ASSIGN b-tt-custo.it-codigo = p-it-codigo
           b-tt-custo.ano       = YEAR(p-data)
           b-tt-custo.mes       = MONTH(p-data)
           b-tt-custo.vl-unit   = p-vl-unit.

END PROCEDURE.

PROCEDURE pi-acomp-planilha :
    IF VALID-HANDLE(h-acomp) AND (i-linha - i-lin-ini) MODULO 50 = 0 THEN
        RUN pi-acompanhar IN h-acomp (INPUT "Gravando linha " + STRING(i-linha - i-lin-ini + 1) + " de " + STRING(i-total)).
END PROCEDURE.

PROCEDURE pi-finaliza-acomp :
    IF VALID-HANDLE(h-acomp) THEN DO:
        RUN pi-finalizar IN h-acomp.
        IF VALID-HANDLE(h-acomp) THEN DELETE PROCEDURE h-acomp NO-ERROR.
    END.
END PROCEDURE.
