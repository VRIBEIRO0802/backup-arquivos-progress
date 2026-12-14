/*------------------------------------------------------------------------------
  Programa:      esst0101rp.p
  Autor:         Vitor Ribeiro
  Data:          Outubro/2026
  Objetivo:      Relatorio - Relacao de Consumo de EPIs em Excel.
                 Por Funcionario: lista cada entrega de EPI do periodo.
                 Por Centro de Custo: soma, para cada centro de custo, a
                 quantidade e o valor de cada EPI entregue no periodo, com um
                 total geral no fim.
                 Preenche o modelo stp/ESST0101-funcionario.xlsx ou
                 stp/ESST0101-ccusto.xlsx.
------------------------------------------------------------------------------*/

DEFINE TEMP-TABLE tt-raw-digita NO-UNDO
    FIELD raw-digita AS RAW.

DEFINE INPUT PARAMETER p-raw-param AS RAW NO-UNDO.
DEFINE INPUT PARAMETER TABLE FOR tt-raw-digita.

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

DEFINE VARIABLE c-depos-epi        AS CHARACTER  NO-UNDO INITIAL "SEG".
DEFINE VARIABLE c-arq-modelo       AS CHARACTER  NO-UNDO.
DEFINE VARIABLE c-caminho-template AS CHARACTER  NO-UNDO.
DEFINE VARIABLE c-caminho-final    AS CHARACTER  NO-UNDO.
DEFINE VARIABLE c-it-codigo        AS CHARACTER  NO-UNDO.
DEFINE VARIABLE c-desc-item        AS CHARACTER  NO-UNDO.
DEFINE VARIABLE c-un               AS CHARACTER  NO-UNDO.
DEFINE VARIABLE l-epi-seg          AS LOGICAL    NO-UNDO.
DEFINE VARIABLE c-nome-func        AS CHARACTER  NO-UNDO.
DEFINE VARIABLE c-unid-lotac       AS CHARACTER  NO-UNDO.
DEFINE VARIABLE c-cargo            AS CHARACTER  NO-UNDO.
DEFINE VARIABLE c-cod-ccusto       AS CHARACTER  NO-UNDO.
DEFINE VARIABLE c-ccusto           AS CHARACTER  NO-UNDO.
DEFINE VARIABLE d-vl-unit          AS DECIMAL    NO-UNDO.
DEFINE VARIABLE d-valor            AS DECIMAL    NO-UNDO.
DEFINE VARIABLE l-qtd-decimal      AS LOGICAL    NO-UNDO. 
DEFINE VARIABLE i-linha            AS INTEGER    NO-UNDO.
DEFINE VARIABLE i-lin-ini          AS INTEGER    NO-UNDO. 
DEFINE VARIABLE i-lin-fim          AS INTEGER    NO-UNDO. 
DEFINE VARIABLE i-total            AS INTEGER    NO-UNDO. 
DEFINE VARIABLE i-gravadas         AS INTEGER    NO-UNDO.
DEFINE VARIABLE i-col              AS INTEGER    NO-UNDO.
DEFINE VARIABLE d-largura          AS DECIMAL    NO-UNDO.
DEFINE VARIABLE h-acomp            AS HANDLE     NO-UNDO.
DEFINE VARIABLE i-lin-cab          AS INTEGER    NO-UNDO. 
DEFINE VARIABLE i-col-ult          AS INTEGER    NO-UNDO. 
DEFINE VARIABLE i-col-data         AS INTEGER    NO-UNDO.
DEFINE VARIABLE i-col-epi          AS INTEGER    NO-UNDO.
DEFINE VARIABLE i-col-desc         AS INTEGER    NO-UNDO.
DEFINE VARIABLE i-col-un           AS INTEGER    NO-UNDO.
DEFINE VARIABLE i-col-qtd          AS INTEGER    NO-UNDO.
DEFINE VARIABLE i-col-valor        AS INTEGER    NO-UNDO.
DEFINE VARIABLE i-col-nome         AS INTEGER    NO-UNDO.
DEFINE VARIABLE i-col-matric       AS INTEGER    NO-UNDO.
DEFINE VARIABLE i-col-lotac        AS INTEGER    NO-UNDO.
DEFINE VARIABLE i-col-cargo        AS INTEGER    NO-UNDO.
DEFINE VARIABLE i-col-ccusto       AS INTEGER    NO-UNDO.
DEFINE VARIABLE i-lin-rot-data     AS INTEGER    NO-UNDO. 
DEFINE VARIABLE i-col-rot-data     AS INTEGER    NO-UNDO.
DEFINE VARIABLE i-lin-rot-hora     AS INTEGER    NO-UNDO.
DEFINE VARIABLE i-col-rot-hora     AS INTEGER    NO-UNDO.
DEFINE VARIABLE i-lin-rot-per      AS INTEGER    NO-UNDO.
DEFINE VARIABLE i-col-rot-per      AS INTEGER    NO-UNDO.
DEFINE VARIABLE chExcel            AS COM-HANDLE NO-UNDO.
DEFINE VARIABLE chWorkbook         AS COM-HANDLE NO-UNDO.
DEFINE VARIABLE chWorksheet        AS COM-HANDLE NO-UNDO.
DEFINE VARIABLE chRange            AS COM-HANDLE NO-UNDO.

DEFINE TEMP-TABLE tt-epi NO-UNDO
    FIELD cdn-empresa      AS CHARACTER
    FIELD cod-epi          AS CHARACTER
    FIELD it-codigo        AS CHARACTER
    FIELD desc-item        AS CHARACTER
    FIELD un               AS CHARACTER
    FIELD l-seg            AS LOGICAL
    INDEX idx-epi IS PRIMARY UNIQUE cdn-empresa cod-epi.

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

DEFINE TEMP-TABLE tt-ccusto NO-UNDO
    FIELD ccusto           AS CHARACTER
    FIELD cod-epi          AS CHARACTER
    FIELD desc-item        AS CHARACTER
    FIELD un               AS CHARACTER
    FIELD quantidade       AS DECIMAL
    FIELD valor            AS DECIMAL
    INDEX idx-chave IS PRIMARY UNIQUE ccusto cod-epi.

FUNCTION fn-col RETURNS CHARACTER (INPUT p-col AS INTEGER):
    IF p-col <= 26 THEN
        RETURN CHR(64 + p-col).
    RETURN CHR(64 + TRUNCATE((p-col - 1) / 26, 0)) + CHR(65 + ((p-col - 1) MODULO 26)).
END FUNCTION.

FUNCTION fn-texto RETURNS CHARACTER (INPUT p-lin AS INTEGER, INPUT p-col AS INTEGER):
    DEFINE VARIABLE c-txt AS CHARACTER NO-UNDO.
    ASSIGN c-txt = chWorksheet:Cells(p-lin, p-col):Text NO-ERROR.
    IF c-txt = ? THEN
        RETURN "".
    RETURN UPPER(TRIM(REPLACE(c-txt, ":", ""))).
END FUNCTION.

RUN utp/ut-acomp.p PERSISTENT SET h-acomp NO-ERROR.
IF VALID-HANDLE(h-acomp) THEN DO:
    RUN pi-inicializar IN h-acomp (INPUT "Processando").
    RUN pi-seta-titulo IN h-acomp (INPUT "Lendo entregas de EPI...").
END.

FOR EACH epi_func NO-LOCK
    WHERE epi_func.dat_entreg_epi >= tt-param.dt-inicio
      AND epi_func.dat_entreg_epi <= tt-param.dt-fim:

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

    RUN pi-custo-unitario (INPUT c-it-codigo, INPUT epi_func.dat_entreg_epi, OUTPUT d-vl-unit).
    ASSIGN d-valor = ROUND(epi_func.qtd_entreg_epi * d-vl-unit, 2).

    IF epi_func.qtd_entreg_epi <> TRUNCATE(epi_func.qtd_entreg_epi, 0) THEN
        ASSIGN l-qtd-decimal = YES.

    IF tt-param.tipo-rel = 1 THEN DO:

        FIND FIRST rh_pessoa_fisic OF funcionario NO-LOCK NO-ERROR.
        ASSIGN c-nome-func = UPPER(IF AVAILABLE rh_pessoa_fisic THEN rh_pessoa_fisic.nom_pessoa_fisic
                                                                ELSE funcionario.nom_pessoa_fisic).

        FIND FIRST unid_lotac NO-LOCK
             WHERE unid_lotac.cod_unid_lotac = funcionario.cod_unid_lotac NO-ERROR.
        ASSIGN c-unid-lotac = TRIM(funcionario.cod_unid_lotac)
                            + (IF AVAILABLE unid_lotac THEN " - " + UPPER(unid_lotac.des_unid_lotac) ELSE "").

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
             WHERE tt-ccusto.ccusto  = c-ccusto
               AND tt-ccusto.cod-epi = epi_func.cod_epi NO-ERROR.
        IF NOT AVAILABLE tt-ccusto THEN DO:
            CREATE tt-ccusto.
            ASSIGN tt-ccusto.ccusto    = c-ccusto
                   tt-ccusto.cod-epi   = epi_func.cod_epi
                   tt-ccusto.desc-item = c-desc-item
                   tt-ccusto.un        = c-un.
        END.
        ASSIGN tt-ccusto.quantidade = tt-ccusto.quantidade + epi_func.qtd_entreg_epi
               tt-ccusto.valor      = tt-ccusto.valor      + d-valor.
    END.
END.

IF tt-param.tipo-rel = 1 THEN DO:
    FOR EACH tt-func:
        i-total = i-total + 1.
    END.
    ASSIGN c-arq-modelo    = "ESST0101-funcionario.xlsx"
           c-caminho-final = SESSION:TEMP-DIR + "Relatorio-EPIs-Funcionarios.xlsx".
END.
ELSE DO:
    FOR EACH tt-ccusto:
        i-total = i-total + 1.
    END.
    ASSIGN c-arq-modelo    = "ESST0101-ccusto.xlsx"
           c-caminho-final = SESSION:TEMP-DIR + "Relatorio-EPIs-CCusto.xlsx".
END.

IF i-total = 0 THEN DO:
    RUN pi-finaliza-acomp.
    MESSAGE "Nenhuma entrega de EPI do deposito " + c-depos-epi + " foi encontrada no periodo informado."
        VIEW-AS ALERT-BOX INFORMATION TITLE "Consumo de EPIs".
    RETURN.
END.

ASSIGN c-caminho-template = SEARCH("stp/" + c-arq-modelo).
IF c-caminho-template = ? THEN
    ASSIGN c-caminho-template = SEARCH(c-arq-modelo).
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

chWorksheet = chWorkbook:Sheets:Item(1).

RUN pi-le-layout.

IF i-lin-cab = 0 OR i-col-epi = 0 OR i-col-qtd = 0 THEN DO:
    RUN pi-finaliza-acomp.
    MESSAGE "O modelo " + c-arq-modelo + " precisa ter a linha de cabecalho com as colunas EPI e QTD."
        VIEW-AS ALERT-BOX ERROR TITLE "Erro".
    chWorkbook:Close(FALSE) NO-ERROR.
    chExcel:Quit() NO-ERROR.
    RELEASE OBJECT chWorksheet NO-ERROR.
    RELEASE OBJECT chWorkbook NO-ERROR.
    RELEASE OBJECT chExcel NO-ERROR.
    RETURN.
END.

ASSIGN i-lin-ini = i-lin-cab + 1
       i-lin-fim = (IF tt-param.tipo-rel = 1 THEN i-lin-ini + i-total - 1
                                             ELSE i-lin-ini + i-total).

chExcel:ScreenUpdating = FALSE.
chExcel:Calculation = -4135.

IF i-col-rot-data > 0 THEN DO:
    chWorksheet:Cells(i-lin-rot-data, i-col-rot-data + 1):Value = "'" + STRING(TODAY, "99/99/9999").
    chWorksheet:Cells(i-lin-rot-data, i-col-rot-data + 1):HorizontalAlignment = -4131.
END.
IF i-col-rot-hora > 0 THEN DO:
    chWorksheet:Cells(i-lin-rot-hora, i-col-rot-hora + 1):Value = "'" + STRING(TIME, "HH:MM").
    chWorksheet:Cells(i-lin-rot-hora, i-col-rot-hora + 1):HorizontalAlignment = -4131.
END.
IF i-col-rot-per > 0 THEN DO:
    IF tt-param.dt-inicio = DATE(1, 1, 1111) AND tt-param.dt-fim = DATE(1, 1, 9999) THEN
        chWorksheet:Cells(i-lin-rot-per, i-col-rot-per + 1):Value = "Tudo".
    ELSE
        chWorksheet:Cells(i-lin-rot-per, i-col-rot-per + 1):Value = STRING(tt-param.dt-inicio, "99/99/9999") + " a " + STRING(tt-param.dt-fim, "99/99/9999").
    chWorksheet:Cells(i-lin-rot-per, i-col-rot-per + 1):HorizontalAlignment = -4131.
END.

chRange = chWorksheet:Range("A" + STRING(i-lin-ini) + ":" + fn-col(i-col-ult) + STRING(i-lin-fim)).
chRange:Borders:LineStyle = 1.
chRange:HorizontalAlignment = -4108.

RUN pi-formata-coluna (INPUT i-col-data,   INPUT "dd/mm/aaaa",  INPUT 0).
RUN pi-formata-coluna (INPUT i-col-epi,    INPUT "@",           INPUT 0).
RUN pi-formata-coluna (INPUT i-col-desc,   INPUT "@",           INPUT -4131).
RUN pi-formata-coluna (INPUT i-col-un,     INPUT "@",           INPUT 0).
RUN pi-formata-coluna (INPUT i-col-qtd,    INPUT (IF l-qtd-decimal THEN "#.##0,00" ELSE "#.##0"), INPUT 0).
RUN pi-formata-coluna (INPUT i-col-valor,  INPUT "R$ #.##0,00", INPUT 0).
RUN pi-formata-coluna (INPUT i-col-nome,   INPUT "@",           INPUT -4131).
RUN pi-formata-coluna (INPUT i-col-matric, INPUT "0",           INPUT 0).
RUN pi-formata-coluna (INPUT i-col-lotac,  INPUT "@",           INPUT -4131).
RUN pi-formata-coluna (INPUT i-col-cargo,  INPUT "@",           INPUT -4131).
RUN pi-formata-coluna (INPUT i-col-ccusto, INPUT "@",           INPUT -4131).

ASSIGN i-linha = i-lin-ini.

IF tt-param.tipo-rel = 1 THEN DO:

    FOR EACH tt-func USE-INDEX idx-ordem:
        IF i-col-data   > 0 THEN chWorksheet:Cells(i-linha, i-col-data):Value   = tt-func.dt-entrega.
        IF i-col-desc   > 0 THEN chWorksheet:Cells(i-linha, i-col-desc):Value   = tt-func.desc-item.
        IF i-col-un     > 0 THEN chWorksheet:Cells(i-linha, i-col-un):Value     = tt-func.un.
        IF i-col-valor  > 0 THEN chWorksheet:Cells(i-linha, i-col-valor):Value  = tt-func.valor.
        IF i-col-nome   > 0 THEN chWorksheet:Cells(i-linha, i-col-nome):Value   = tt-func.nome-func.
        IF i-col-matric > 0 THEN chWorksheet:Cells(i-linha, i-col-matric):Value = tt-func.matricula.
        IF i-col-lotac  > 0 THEN chWorksheet:Cells(i-linha, i-col-lotac):Value  = tt-func.unid-lotac.
        IF i-col-cargo  > 0 THEN chWorksheet:Cells(i-linha, i-col-cargo):Value  = tt-func.cargo.
        chWorksheet:Cells(i-linha, i-col-qtd):Value = tt-func.quantidade.
        RUN pi-grava-epi (INPUT tt-func.cod-epi).

        RUN pi-acomp-planilha.
        i-linha = i-linha + 1.
    END.
END.
ELSE DO:

    FOR EACH tt-ccusto
        BY tt-ccusto.ccusto
        BY tt-ccusto.cod-epi:

        IF i-col-desc   > 0 THEN chWorksheet:Cells(i-linha, i-col-desc):Value   = tt-ccusto.desc-item.
        IF i-col-un     > 0 THEN chWorksheet:Cells(i-linha, i-col-un):Value     = tt-ccusto.un.
        IF i-col-valor  > 0 THEN chWorksheet:Cells(i-linha, i-col-valor):Value  = tt-ccusto.valor.
        IF i-col-ccusto > 0 THEN chWorksheet:Cells(i-linha, i-col-ccusto):Value = tt-ccusto.ccusto.
        chWorksheet:Cells(i-linha, i-col-qtd):Value = tt-ccusto.quantidade.
        RUN pi-grava-epi (INPUT tt-ccusto.cod-epi).

        RUN pi-acomp-planilha.
        i-linha = i-linha + 1.
    END.

    RUN pi-total-geral.
END.

chExcel:Calculation = -4105.

DO i-col = 3 TO i-col-ult:
    ASSIGN d-largura = chWorksheet:Columns(i-col):ColumnWidth.
    chWorksheet:Columns(i-col):AutoFit().
    IF chWorksheet:Columns(i-col):ColumnWidth < d-largura THEN
        chWorksheet:Columns(i-col):ColumnWidth = d-largura.
END.

chExcel:ScreenUpdating = TRUE.

RUN pi-finaliza-acomp.

chWorkbook:SaveAs(c-caminho-final, 51,,,,,,,,) NO-ERROR.
IF ERROR-STATUS:ERROR THEN
    MESSAGE "Nao foi possivel salvar o arquivo em:" SKIP c-caminho-final SKIP(1)
            "Verifique se um relatorio anterior com o mesmo nome esta aberto no Excel." SKIP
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

PROCEDURE pi-busca-epi :
/*--------------------------------------------------------------------------------------
  Localiza o item de estoque do EPI e verifica se ele esta cadastrado no deposito SEG
--------------------------------------------------------------------------------------*/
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
                                                    AND saldo-estoq.cod-depos = c-depos-epi NO-LOCK)).
    END.

    ASSIGN p-it-codigo = b-tt-epi.it-codigo
           p-desc-item = b-tt-epi.desc-item
           p-un        = b-tt-epi.un
           p-l-seg     = b-tt-epi.l-seg.

END PROCEDURE.

PROCEDURE pi-custo-unitario :
/*------------------------------------------------------------------------------
  Custo unitario do item na data da entrega do EPI.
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
  Custo unitario do item no mes da entrega:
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

PROCEDURE pi-le-layout :

    DEFINE VARIABLE c-txt AS CHARACTER NO-UNDO.
    DEFINE VARIABLE i-l   AS INTEGER   NO-UNDO.
    DEFINE VARIABLE i-c   AS INTEGER   NO-UNDO.

    BLOCO-CAB:
    DO i-l = 1 TO 30:
        DO i-c = 1 TO 30:
            IF fn-texto(i-l, i-c) = "EPI" THEN DO:
                ASSIGN i-lin-cab = i-l.
                LEAVE BLOCO-CAB.
            END.
        END.
    END.
    IF i-lin-cab = 0 THEN RETURN.

    DO i-c = 1 TO 40:
        ASSIGN c-txt = fn-texto(i-lin-cab, i-c).
        IF c-txt = "" THEN NEXT.
        ASSIGN i-col-ult = i-c.

        IF c-txt BEGINS "DESCRI" THEN
            ASSIGN i-col-desc = i-c.
        ELSE IF INDEX(c-txt, "EPI") > 0 THEN
            ASSIGN i-col-epi = i-c.
        ELSE IF c-txt = "UN" OR INDEX(c-txt, "MEDIDA") > 0 THEN
            ASSIGN i-col-un = i-c.
        ELSE IF c-txt BEGINS "QTD" OR c-txt BEGINS "QUANT" THEN
            ASSIGN i-col-qtd = i-c.
        ELSE IF c-txt BEGINS "VALOR" OR c-txt BEGINS "VL" THEN
            ASSIGN i-col-valor = i-c.
        ELSE IF c-txt BEGINS "CENTRO" OR c-txt BEGINS "C.C" OR c-txt BEGINS "CCUSTO" THEN
            ASSIGN i-col-ccusto = i-c.
        ELSE IF c-txt BEGINS "FUNCION" OR c-txt BEGINS "NOME" THEN
            ASSIGN i-col-nome = i-c.
        ELSE IF c-txt BEGINS "MATR" THEN
            ASSIGN i-col-matric = i-c.
        ELSE IF INDEX(c-txt, "LOTA") > 0 THEN
            ASSIGN i-col-lotac = i-c.
        ELSE IF c-txt BEGINS "CARGO" THEN
            ASSIGN i-col-cargo = i-c.
        ELSE IF c-txt BEGINS "DT" OR c-txt BEGINS "DATA" THEN
            ASSIGN i-col-data = i-c.
    END.

    IF tt-param.tipo-rel = 2 THEN
        ASSIGN i-col-data = 0.

    DO i-l = 1 TO i-lin-cab - 1:
        DO i-c = 1 TO i-col-ult:
            ASSIGN c-txt = fn-texto(i-l, i-c).
            IF c-txt = "" THEN NEXT.
            IF c-txt BEGINS "DATA" AND i-col-rot-data = 0 THEN
                ASSIGN i-lin-rot-data = i-l
                       i-col-rot-data = i-c.
            ELSE IF c-txt BEGINS "HORA" AND i-col-rot-hora = 0 THEN
                ASSIGN i-lin-rot-hora = i-l
                       i-col-rot-hora = i-c.
            ELSE IF c-txt BEGINS "PER" AND i-col-rot-per = 0 THEN
                ASSIGN i-lin-rot-per = i-l
                       i-col-rot-per = i-c.
        END.
    END.

END PROCEDURE.

PROCEDURE pi-formata-coluna :
/*------------------------------------------------------------------------------
  Formato e alinhamento de uma coluna da area de dados.
------------------------------------------------------------------------------*/
    DEFINE INPUT PARAMETER p-col     AS INTEGER   NO-UNDO.
    DEFINE INPUT PARAMETER p-formato AS CHARACTER NO-UNDO.
    DEFINE INPUT PARAMETER p-alinha  AS INTEGER   NO-UNDO.

    DEFINE VARIABLE chColuna AS COM-HANDLE NO-UNDO.

    IF p-col = 0 THEN RETURN.

    chColuna = chWorksheet:Range(fn-col(p-col) + STRING(i-lin-ini) + ":" + fn-col(p-col) + STRING(i-lin-fim)).
    chColuna:NumberFormatLocal = p-formato.
    IF p-alinha <> 0 THEN
        chColuna:HorizontalAlignment = p-alinha.

    RELEASE OBJECT chColuna NO-ERROR.

END PROCEDURE.

PROCEDURE pi-grava-epi :

    DEFINE INPUT PARAMETER p-cod-epi AS CHARACTER NO-UNDO.

    chWorksheet:Cells(i-linha, i-col-epi):Value = p-cod-epi.
    ASSIGN chWorksheet:Cells(i-linha, i-col-epi):Errors:Item(3):Ignore = TRUE NO-ERROR.

END PROCEDURE.

PROCEDURE pi-total-geral :

    DEFINE VARIABLE i-col-rotulo AS INTEGER    NO-UNDO.
    DEFINE VARIABLE chLinha      AS COM-HANDLE NO-UNDO.

    ASSIGN i-col-rotulo = (IF i-col-desc > 0 THEN i-col-desc ELSE MAXIMUM(1, i-col-qtd - 1)).

    chWorksheet:Cells(i-linha, i-col-rotulo):Value = "TOTAL GERAL".
    chWorksheet:Cells(i-linha, i-col-rotulo):HorizontalAlignment = -4152.
    chWorksheet:Cells(i-linha, i-col-qtd):Formula = "=SUBTOTAL(9," + fn-col(i-col-qtd) + STRING(i-lin-ini) + ":" + fn-col(i-col-qtd) + STRING(i-linha - 1) + ")".
    IF i-col-valor > 0 THEN
        chWorksheet:Cells(i-linha, i-col-valor):Formula = "=SUBTOTAL(9," + fn-col(i-col-valor) + STRING(i-lin-ini) + ":" + fn-col(i-col-valor) + STRING(i-linha - 1) + ")".

    chLinha = chWorksheet:Range("A" + STRING(i-linha) + ":" + fn-col(i-col-ult) + STRING(i-linha)).
    chLinha:Font:Bold = TRUE.
    RELEASE OBJECT chLinha NO-ERROR.

END PROCEDURE.

PROCEDURE pi-acomp-planilha :
    i-gravadas = i-gravadas + 1.
    IF VALID-HANDLE(h-acomp) AND (i-gravadas = 1 OR i-gravadas MODULO 50 = 0) THEN
        RUN pi-acompanhar IN h-acomp (INPUT "Gravando linha " + STRING(i-gravadas) + " de " + STRING(i-total)).
END PROCEDURE.

PROCEDURE pi-finaliza-acomp :
    IF VALID-HANDLE(h-acomp) THEN DO:
        RUN pi-finalizar IN h-acomp.
        IF VALID-HANDLE(h-acomp) THEN DELETE PROCEDURE h-acomp NO-ERROR.
    END.
END PROCEDURE.
