/* =========================================================
   api_pedidos_sequenciadosrp.p
   Regras de Negocio do relatorio Pedidos Sequenciados
   Projeto: Logistica CASP | Progress OpenEdge 12.8

   Junta em uma unica listagem:
     1) Cabecalho do pedido, igual ESPD0609 (espd0609rp.p)
     2) BOX / % / Cubagem / Peso Bruto / Situacao Embarque,
        igual ESFT9989 (esft9989rp.p -> AcompanhamentoPlanejadorp.p)
     3) Indicador de Saldo Disponivel, calculado de forma RECURSIVA:
        os pedidos sao percorridos em ordem de dt-entrega (mais antiga
        primeiro) e cada item faltante (mesmo criterio da ESFT4006,
        esft4006rp.p bloco i-relatorio = 1) consome de um "pool" de
        saldo-estoque por item+estabelecimento que vai sendo debitado
        a medida que os pedidos anteriores (mais prioritarios) o
        consomem. Um pedido so fica "Sim" se TODOS os seus itens
        faltantes couberem no saldo ainda disponivel naquele momento;
        se ficar "Nao", o saldo NAO e debitado (fica livre para o
        proximo pedido que eventualmente consiga ser atendido por
        completo).
   ========================================================= */

{include/api_pedidos_sequenciados.i}

/* -------------------------------------------------------------------
   Pool de saldo em estoque (por item + estabelecimento), debitado
   a medida que os pedidos vao sendo processados em ordem.
   Pedidos de determinados tp-pedido ("revenda" - ver pi-usa-deposito-prp)
   podem consumir do deposito PRP E do normal, somados; os demais pedidos
   NUNCA podem tocar no PRP - so' o normal conta pra eles. Por isso o
   saldo e' mantido em DOIS pools separados (usa-prp = registro
   "cod-depos = PRP" / NO = registro "cod-depos <> PRP"); quem decide
   quais pools usar e como debitar e' pi-verifica-saldo/pi-debita-pool,
   nao esta temp-table. --------------------------------------------- */
DEFINE TEMP-TABLE tt-saldo-pool NO-UNDO
    FIELD it-codigo    LIKE saldo-estoq.it-codigo
    FIELD cod-estab    LIKE saldo-estoq.cod-estab
    FIELD usa-prp      AS LOGICAL
    FIELD saldo-livre  AS DECIMAL
    INDEX idx-item IS PRIMARY UNIQUE it-codigo cod-estab usa-prp.

/* Itens faltantes do pedido corrente (recalculada a cada pedido) */
DEFINE TEMP-TABLE tt-falta-item NO-UNDO
    FIELD it-codigo    AS CHARACTER
    FIELD quant-saldo  AS DECIMAL
    INDEX idx-item IS PRIMARY UNIQUE it-codigo.

/* Detalhe de TODOS os itens/componentes examinados do pedido corrente
   (atendidos e faltando), pra alimentar tt_item na saida. Populada
   junto com tt-falta-item em pi-monta-faltas; o saldo-disp e'
   preenchido por pi-verifica-saldo (mesmo momento em que o saldo e'
   consultado pra decidir Sim/Nao do pedido). Os campos de OP
   (nr-ord-prod-pai em diante) so' sao usados por
   pi-listar-origem-atendimento (endpoint separado) - pi-listar nao
   mexe neles. */
DEFINE TEMP-TABLE tt-item-detalhe NO-UNDO
    FIELD it-codigo       AS CHARACTER
    FIELD desc-item       AS CHARACTER
    FIELD qt-falta        AS DECIMAL
    /* saldo-disp = valor usado na decisao Sim/Nao (PRP-only pra pedido
       PRP, normal-only pros demais). saldo-disp-total = normal + PRP
       somados, so' informativo ("Saldo Total Disponivel" na tela).
       saldo-disp-prp = so' o PRP, mostrado como coluna extra apenas
       quando o pedido e' do tipo que usa PRP. */
    FIELD saldo-disp      AS DECIMAL
    FIELD saldo-disp-total AS DECIMAL
    FIELD saldo-disp-prp   AS DECIMAL
    /* OP da qual este item e' componente reservado, quando ja
       conhecida no momento do registro (pi-monta-faltas) - so' um
       valor copiado do buffer ja aberto no chamador, SEM custo de
       consulta. 0 = item sem OP nenhuma pro pedido (precisa procurar,
       o que so' pi-listar-origem-atendimento faz). */
    FIELD nr-ord-prod-pai AS INTEGER
    FIELD origem-atendim  AS CHARACTER
    FIELD nr-ord-prod     AS INTEGER
    FIELD estado-ordem    AS CHARACTER
    FIELD grupo-maquina   AS CHARACTER
    /* Tempos da operacao atual (oper-ord.tempo-prepar/tempo-homem/
       tempo-maquin) - mesmo registro de onde vem grupo-maquina. */
    FIELD tempo-preparacao AS DECIMAL
    FIELD tempo-homem      AS DECIMAL
    FIELD tempo-maquina    AS DECIMAL
    /* Preenchidos por pi-resolve-origem-item quando o item, ALEM de ter
       (ou nao) OP propria, tambem esta reservado como componente de
       uma OP de outro item (item pai) do mesmo pedido. */
    FIELD nr-ord-prod-componente AS INTEGER
    FIELD it-codigo-pai          AS CHARACTER
    FIELD desc-item-pai          AS CHARACTER
    INDEX idx-item IS PRIMARY UNIQUE it-codigo.

/* Pool de OPs "Iniciadas" (estado 6) sem vinculo com nenhum pedido -
   candidatas ao 3o criterio de atendimento. Carregado uma unica vez
   em pi-listar-origem-atendimento com qtd-disponivel = qt-ordem (a
   quantidade planejada inteira da OP) e vai sendo DEBITADO a medida
   que os pedidos, na MESMA ordem de prioridade do relatorio
   principal, consomem capacidade das OPs livres do mesmo item - mesma
   ideia recursiva do tt-saldo-pool, so' que por OP em vez de estoque
   (uma OP com sobra continua disponivel pro proximo pedido; se a
   falta de um item precisar de mais de uma OP livre pra fechar,
   consome varias em sequencia - a mais antiga primeiro, por dt-inicio
   (nr-ord-prod so' como desempate) - e devolve o numero
   da PRIMEIRA usada). */
DEFINE TEMP-TABLE tt-op-pool-livre NO-UNDO
    FIELD it-codigo      AS CHARACTER
    FIELD nr-ord-prod    AS INTEGER
    FIELD dt-inicio      AS DATE
    FIELD qtd-disponivel AS DECIMAL
    INDEX idx-item it-codigo nr-ord-prod.

DEFINE TEMP-TABLE tt-pedido-processado NO-UNDO
    FIELD nr-pedido AS INTEGER
    INDEX idx-ped IS PRIMARY UNIQUE nr-pedido.

/* -- Temp-tables auxiliares de pi-relacao-faltas ---------------------
   (Progress nao permite DEFINE TEMP-TABLE dentro de uma internal
   procedure - por isso ficam aqui no escopo do arquivo, junto das
   outras temp-tables auxiliares, e sao EMPTY TEMP-TABLE'd no inicio
   da procedure a cada chamada.) */

/* Mesma estrutura da tt-item-falta original (esft4006rp.p) - renomeada
   com sufixo -f so' pra nao colidir com nomes de variavel/campo usados
   nos outros blocos deste arquivo. */
DEFINE TEMP-TABLE tt-item-falta-f NO-UNDO
    FIELD nome-abrev    LIKE ped-item.nome-abrev
    FIELD nr-pedcli     LIKE ped-item.nr-pedcli
    FIELD nr-sequencia  LIKE ped-item.nr-sequencia
    FIELD it-codigo     LIKE ped-item.it-codigo
    FIELD desc-item     AS CHARACTER
    FIELD qt-separada   AS DECIMAL
    FIELD quant-orig    AS DECIMAL
    FIELD quant-saldo   AS DECIMAL
    FIELD perc-falta    AS DECIMAL
    FIELD peso          AS DECIMAL
    FIELD no-ab-reppri  LIKE ped-venda.no-ab-reppri
    FIELD nome-emit     AS CHARACTER
    FIELD c-situacao    AS CHARACTER
    FIELD qt-ordem      LIKE ord-prod.qt-ordem
    FIELD item-pai      AS CHARACTER
    FIELD desc-item-pai AS CHARACTER
    FIELD un            LIKE ITEM.un
    FIELD nr-ord-prod   LIKE ord-prod.nr-ord-prod
    FIELD dt-entrega    AS DATE
    FIELD cod-estab     AS CHARACTER
    FIELD saldo-estoq   AS DECIMAL.

/* Mesma "cascata" de locais de estoque da ESFT4006 (tt-dist) */
DEFINE TEMP-TABLE tt-dist-f NO-UNDO
    FIELD i-seq             AS INTEGER
    FIELD c-local           AS CHARACTER
    FIELD qt-disponivel     AS DECIMAL
    FIELD c-observacao-dist AS CHARACTER.

/* Lista de linhas de producao validas pra considerar que um item
   "tem Ordem de Producao" - vem do mesmo parametro de sistema que a
   ESFT9989 usa (es-integracao-param-atrib id=26/linha_valida), NAO
   e' fixa. Carregada uma vez em pi-listar. */
DEFINE VARIABLE c-linhas-validas AS CHARACTER NO-UNDO.

/* -- Temp-tables auxiliares do calculo de BOX (porte da ESFT9989) ---- */
DEFINE TEMP-TABLE tt-ordprod-custo LIKE ord-prod
    FIELD id-item-pai AS INTEGER
    INDEX ch-item-pai id-item-pai ASCENDING.

DEFINE TEMP-TABLE tt-infor-item-box NO-UNDO
    FIELD nr-pedcli          LIKE ped-item.nr-pedcli
    FIELD nome-abrev         LIKE ped-item.nome-abrev
    FIELD nr-sequencia       LIKE ped-item.nr-sequencia
    FIELD nr-ord-prod        LIKE ord-prod.nr-ord-prod
    FIELD it-codigo          LIKE ITEM.it-codigo
    FIELD qt-ordem           LIKE ord-prod.qt-ordem
    FIELD custo-total        AS DECIMAL
    FIELD custo-tot-atendido AS DECIMAL
    FIELD qtd-atendida       AS DECIMAL
    INDEX idx-op nr-ord-prod.

DEFINE TEMP-TABLE tt-componente-box NO-UNDO
    FIELD nr-ord-prod    LIKE ord-prod.nr-ord-prod
    FIELD cod-componente LIKE ITEM.it-codigo
    FIELD qtd-reserva    AS DECIMAL
    FIELD custo-reserva  AS DECIMAL
    FIELD qtd-atendida   AS DECIMAL
    FIELD custo-atendido AS DECIMAL
    FIELD vl-medio       AS DECIMAL.

/* Cache do preco medio (item-uni-estab) por estabelecimento+item.
   Diferente de es-preco-base-it (que e' especifico de cada OP/pedido
   e por isso NAO pode ser cacheado), item-uni-estab so depende de
   (cod-estabel, it-codigo, TODAY) - o mesmo item repete em varios
   pedidos/componentes ao longo do relatorio, entao vale a pena
   consultar uma vez so e reaproveitar (mesma logica de tt-saldo-pool). */
DEFINE TEMP-TABLE tt-preco-item NO-UNDO
    FIELD cod-estabel LIKE item-uni-estab.cod-estabel
    FIELD it-codigo   LIKE item-uni-estab.it-codigo
    FIELD achou       AS LOGICAL
    FIELD preco-base  AS DECIMAL
    INDEX idx-item IS PRIMARY UNIQUE cod-estabel it-codigo.

DEFINE VARIABLE i-qtd-itens AS INTEGER NO-UNDO INITIAL 0.

PROCEDURE pi-listar:
    DEFINE OUTPUT PARAMETER TABLE FOR tt_linha.
    DEFINE OUTPUT PARAMETER TABLE FOR tt_item.
    DEFINE OUTPUT PARAMETER TABLE FOR tt_retorno.

    DEFINE VARIABLE c-situacao-ped   AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-unid-neg       AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-representante  AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-nome-emitente  AS CHARACTER NO-UNDO.

    DEFINE VARIABLE d-valor-aberto   AS DECIMAL NO-UNDO.
    DEFINE VARIABLE d-valor-box      AS DECIMAL NO-UNDO.
    DEFINE VARIABLE d-cubagem-ped    AS DECIMAL NO-UNDO.
    DEFINE VARIABLE d-peso-bruto-ped AS DECIMAL NO-UNDO.
    DEFINE VARIABLE c-sit-embarque   AS CHARACTER NO-UNDO.

    DEFINE VARIABLE l-saldo-ok       AS LOGICAL NO-UNDO.
    DEFINE VARIABLE l-tem-falta      AS LOGICAL NO-UNDO.
    DEFINE VARIABLE c-saldo-disp     AS CHARACTER NO-UNDO.
    DEFINE VARIABLE i-aba-destino    AS INTEGER NO-UNDO.
    DEFINE VARIABLE l-usa-prp        AS LOGICAL NO-UNDO.

    EMPTY TEMP-TABLE tt_linha.
    EMPTY TEMP-TABLE tt_item.
    EMPTY TEMP-TABLE tt_retorno.
    EMPTY TEMP-TABLE tt-saldo-pool.
    EMPTY TEMP-TABLE tt-preco-item.

    c-linhas-validas = "".
    FIND FIRST es-integracao-param-atrib NO-LOCK
        WHERE es-integracao-param-atrib.id             = 26
          AND es-integracao-param-atrib.chave-atributo = "linha_valida" NO-ERROR.
    IF AVAILABLE es-integracao-param-atrib THEN
        c-linhas-validas = es-integracao-param-atrib.valor.

    /* Percorre os pedidos em ordem de data de entrega (mais antiga
       primeiro) - e essa ordem que define quem "disputa" o saldo de
       estoque primeiro, conforme prioridade validada com os usuarios
       (a data que importa pra fila de atendimento e a de entrega, nao
       a de implantacao).

       Filtro de cod-sit-ped baseado nos parametros PADRAO da tela
       ESPD0609 (ver espd0609rp.p linhas 297-323), que e' a tela de
       referencia usada pelos usuarios pra conferir este relatorio -
       com UMA excecao proposital: cod-sit-ped = 3 (Atendido
       Totalmente) nao e' listado aqui, mesmo a ESPD0609 trazendo por
       padrao, porque um pedido 100% atendido nao tem mais nada a
       sequenciar/atender neste relatorio. cod-sit-ped = 4 (Pendente)
       usa a MESMA regra da ESPD0609: so' conta como "Atd Parc" (e
       entra) se ped-venda.vl-liq-abe > 0; senao e' "Pendente"
       (aguardando avaliacao/liberacao de credito) e fica de fora.

       cod-sit-aval (avaliacao de credito) tambem precisa ser
       filtrado: a ESPD0609 (linhas 288-290 de espd0609rp.p) so' traz
       o pedido se cod-sit-aval for EXATAMENTE 1 a 5 (Nao Avaliado /
       Avaliado / Aprovado / Nao Aprovado / Pendente) - com as 5
       caixinhas da aba Parametros marcadas (padrao), isso equivale a
       exigir cod-sit-aval entre 1 e 5. Pedido com cod-sit-aval fora
       dessa faixa (nulo/outro) NUNCA aparece la'.

       ped-venda.completo tambem precisa ser filtrado: a ESPD0609
       (linhas 267-270 de espd0609rp.p) tem o radio "Completo / Nao
       Completo / Ambos" na aba Parametros, com "Completo" selecionado
       por padrao - o que so' deixa passar ped-venda.completo = TRUE.
       Sem este filtro, pedidos com completo = FALSE apareciam aqui
       mas nunca na ESPD0609 (foi a causa real dos pedidos "a mais"
       identificados comparando com o export da ESPD0609 - a suspeita
       de cod-sit-aval sozinha nao explicava tudo). */
    FOR EACH ped-venda NO-LOCK
       WHERE ped-venda.cod-sit-ped <> ?
         AND ped-venda.cod-sit-ped <> 3   /* Atendido totalmente */
         AND ped-venda.cod-sit-ped <> 5   /* Suspenso            */
         AND ped-venda.cod-sit-ped <> 6   /* Cancelado           */
         AND (ped-venda.cod-sit-ped <> 4 OR ped-venda.vl-liq-abe > 0) /* Pendente */
         AND ped-venda.cod-sit-aval >= 1
         AND ped-venda.cod-sit-aval <= 5
         AND ped-venda.completo = YES /* "Completo" - padrao da ESPD0609 */
       BY ped-venda.dt-entrega
       BY ped-venda.nr-pedido:

        /* -----------------------------------------------------------
           1) Cabecalho (ESPD0609) - situacao do pedido usa a MESMA
              regra simples da tela ESFT9989 (nao a classificacao mais
              detalhada da ESPD0609), para bater com o que o usuario
              compara na tela de origem.
           ----------------------------------------------------------- */
        c-situacao-ped = IF ped-venda.cod-sit-ped = 1 THEN "Aberto" ELSE "Atd Parc".

        RUN pi-unidade-negocio (INPUT ped-venda.tp-pedido, OUTPUT c-unid-neg, OUTPUT i-aba-destino).
        IF i-aba-destino = 0 THEN NEXT. /* mesmo criterio de tipo de pedido da ESFT9989 */

        c-representante = ped-venda.no-ab-reppri.

        c-nome-emitente = "".
        FIND FIRST emitente WHERE emitente.cod-emitente = ped-venda.cod-emitente NO-LOCK NO-ERROR.
        IF AVAILABLE emitente THEN c-nome-emitente = emitente.nome-emit.

        /* -----------------------------------------------------------
           2) BOX / % / Cubagem / Peso Bruto / Situacao Embarque
              (porte da ESFT9989)
           ----------------------------------------------------------- */
        RUN pi-calcula-box (INPUT i-aba-destino,
                             OUTPUT d-valor-aberto,
                             OUTPUT d-valor-box,
                             OUTPUT d-cubagem-ped,
                             OUTPUT d-peso-bruto-ped).

        IF d-valor-aberto = 0 THEN NEXT. /* nada em aberto, mesmo filtro da ESFT9989 */

        /* -----------------------------------------------------------
           Igual a ESFT9989 (tt-planilha indexada por nr-pedido): se
           ja existir uma linha para este nr-pedido (mais de um
           registro de ped-venda com o mesmo numero de pedido), SOMA
           os valores em vez de criar uma linha nova - evita
           divergencia de peso/cubagem/BOX contra a tela de origem.
           ----------------------------------------------------------- */
        FIND FIRST tt_linha WHERE tt_linha.nr_pedido = ped-venda.nr-pedido NO-ERROR.

        IF AVAILABLE tt_linha THEN DO:
            ASSIGN
                tt_linha.vl_liq_abe = tt_linha.vl_liq_abe + d-valor-aberto
                tt_linha.valor_box  = tt_linha.valor_box  + d-valor-box
                tt_linha.cubagem    = tt_linha.cubagem    + d-cubagem-ped
                tt_linha.peso_bruto = tt_linha.peso_bruto + d-peso-bruto-ped
                tt_linha.vl_tot_ped = tt_linha.vl_tot_ped + ped-venda.vl-tot-ped.
        END.
        ELSE DO:
            /* -------------------------------------------------------
               3) Itens faltantes (ESFT4006) + consumo recursivo do
                  saldo - so roda na primeira ocorrencia do pedido.
               ------------------------------------------------------- */
            RUN pi-monta-faltas (INPUT ped-venda.nr-pedido, OUTPUT l-tem-falta).

            RUN pi-usa-deposito-prp (INPUT ped-venda.tp-pedido, OUTPUT l-usa-prp).

            IF NOT l-tem-falta THEN
                c-saldo-disp = "Sem Falta".
            ELSE DO:
                RUN pi-verifica-saldo (INPUT ped-venda.cod-estabel, INPUT ped-venda.tp-pedido, OUTPUT l-saldo-ok).
                c-saldo-disp = IF l-saldo-ok THEN "Sim" ELSE "Nao".
            END.

            /* ---------------------------------------------------------
               4) Grava a linha de saida
               --------------------------------------------------------- */
            CREATE tt_linha.
            ASSIGN
                tt_linha.nr_pedido         = ped-venda.nr-pedido
                tt_linha.nr_pedcli         = ped-venda.nr-pedcli
                tt_linha.cod_emitente      = ped-venda.cod-emitente
                tt_linha.nome_abrev        = ped-venda.nome-abrev
                tt_linha.nome_emitente     = c-nome-emitente
                tt_linha.representante     = c-representante
                tt_linha.cod_estabel       = ped-venda.cod-estabel
                tt_linha.dt_implant        = ped-venda.dt-implant
                tt_linha.dt_entorig        = ped-venda.dt-entorig
                tt_linha.dt_entrega        = ped-venda.dt-entrega
                tt_linha.tp_pedido         = ped-venda.tp-pedido
                tt_linha.unidade_negocio   = c-unid-neg
                tt_linha.cod_priori        = ped-venda.cod-priori
                tt_linha.vl_tot_ped        = ped-venda.vl-tot-ped
                tt_linha.vl_liq_abe        = d-valor-aberto
                tt_linha.situacao_pedido   = c-situacao-ped
                tt_linha.valor_box         = d-valor-box
                tt_linha.cubagem           = d-cubagem-ped
                tt_linha.peso_bruto        = d-peso-bruto-ped
                tt_linha.saldo_disponivel  = c-saldo-disp.

            /* -----------------------------------------------------------
               Detalhe por item (atendidos + faltando com saldo), pra
               tela mostrar quando o usuario clicar no pedido.
               ----------------------------------------------------------- */
            FOR EACH tt-item-detalhe NO-LOCK:
                CREATE tt_item.
                ASSIGN
                    tt_item.nr_pedido      = ped-venda.nr-pedido
                    tt_item.it_codigo      = tt-item-detalhe.it-codigo
                    tt_item.desc_item      = tt-item-detalhe.desc-item
                    tt_item.situacao_item  = IF tt-item-detalhe.qt-falta > 0 THEN "Faltando" ELSE "Atendido"
                    tt_item.qt_falta       = IF tt-item-detalhe.qt-falta > 0 THEN tt-item-detalhe.qt-falta ELSE 0
                    tt_item.saldo_disponivel_item = IF tt-item-detalhe.qt-falta > 0 THEN tt-item-detalhe.saldo-disp-total ELSE ?
                    tt_item.saldo_disponivel_prp  = IF tt-item-detalhe.qt-falta > 0 AND l-usa-prp
                                                     THEN tt-item-detalhe.saldo-disp-prp ELSE ?
                    tt_item.saldo_disponivel_decisao = IF tt-item-detalhe.qt-falta > 0 THEN tt-item-detalhe.saldo-disp ELSE ?.
            END.

            i-qtd-itens = i-qtd-itens + 1.
        END.

        /* situacao embarque e % BOX dependem do total acumulado do
           pedido, entao sao recalculados no final (ver abaixo). */
        c-sit-embarque = IF (tt_linha.vl_liq_abe > 0 AND (tt_linha.valor_box / tt_linha.vl_liq_abe) >= 1)
                          THEN "Disponivel para embarque" ELSE "Em processo".
        ASSIGN
            tt_linha.situacao_embarque = c-sit-embarque
            tt_linha.perc_box          = IF tt_linha.vl_liq_abe > 0 THEN ROUND((tt_linha.valor_box / tt_linha.vl_liq_abe) * 100, 2) ELSE 0.
    END.

    /* Arredonda no final, ja com os valores totalizados por pedido */
    FOR EACH tt_linha:
        IF tt_linha.valor_box > tt_linha.vl_liq_abe THEN tt_linha.valor_box = tt_linha.vl_liq_abe.
        ASSIGN
            tt_linha.valor_box  = ROUND(tt_linha.valor_box, 2)
            tt_linha.cubagem    = ROUND(tt_linha.cubagem, 2)
            tt_linha.peso_bruto = ROUND(tt_linha.peso_bruto, 2)
            tt_linha.perc_box   = IF tt_linha.vl_liq_abe > 0 THEN ROUND((tt_linha.valor_box / tt_linha.vl_liq_abe) * 100, 2) ELSE 0.
    END.

    CREATE tt_retorno.
    ASSIGN
        tt_retorno.cod_erro  = 0
        tt_retorno.desc_erro = "OK"
        tt_retorno.qtd_itens = i-qtd-itens.

END PROCEDURE.


/* =============================================================
   pi-unidade-negocio
   Classificacao de tipo de pedido em Unidade de Negocio + Aba
   (1 = Equipamentos, 2 = Pecas de Reposicao), identica a rotina de
   roteamento da ESFT9989 atual (esft9989rp.p). p-unid-neg = "" e
   p-aba = 0 para tipos fora do escopo do relatorio.
   ============================================================= */
PROCEDURE pi-unidade-negocio:
    DEFINE INPUT  PARAMETER p-tp-pedido AS CHARACTER NO-UNDO.
    DEFINE OUTPUT PARAMETER p-unid-neg  AS CHARACTER NO-UNDO.
    DEFINE OUTPUT PARAMETER p-aba       AS INTEGER   NO-UNDO.

    ASSIGN p-unid-neg = ""
           p-aba      = 0.

    CASE TRIM(p-tp-pedido):
        /* ABA 1 - EQUIPAMENTOS */
        WHEN "30" OR WHEN "31" OR WHEN "11" OR WHEN "12" OR WHEN "14" OR WHEN "15" OR
        WHEN "18" OR WHEN "32" OR WHEN "33" OR WHEN "34" OR WHEN "36" OR WHEN "50" OR
        WHEN "51" OR WHEN "52" OR WHEN "54"
            THEN ASSIGN p-unid-neg = "PROTEINA ANIMAL" p-aba = 1.
        WHEN "13" OR WHEN "35" OR WHEN "53"
            THEN ASSIGN p-unid-neg = "ARMAZENAGEM"     p-aba = 1.
        WHEN "49"
            THEN ASSIGN p-unid-neg = "ATIVO"           p-aba = 1.

        /* ABA 2 - PECAS DE REPOSICAO */
        WHEN "01" OR WHEN "02" OR WHEN "03" OR WHEN "04" OR WHEN "05" OR WHEN "42" OR
        WHEN "43" OR WHEN "44" OR WHEN "45" OR WHEN "46"
            THEN ASSIGN p-unid-neg = "PECAS DE REPOSICAO" p-aba = 2.
        WHEN "60" OR WHEN "61" OR WHEN "62" OR WHEN "63" OR WHEN "65" OR WHEN "82" OR
        WHEN "83" OR WHEN "84" OR WHEN "86" OR WHEN "70" OR WHEN "71" OR WHEN "72" OR
        WHEN "73" OR WHEN "75" OR WHEN "90" OR WHEN "91" OR WHEN "92" OR WHEN "94"
            THEN ASSIGN p-unid-neg = "PROTEINA ANIMAL"    p-aba = 2.
        WHEN "64" OR WHEN "85" OR WHEN "74" OR WHEN "93"
            THEN ASSIGN p-unid-neg = "ARMAZENAGEM"        p-aba = 2.
        WHEN "87" OR WHEN "88"
            THEN ASSIGN p-unid-neg = "BONIFICACAO"        p-aba = 2.
        WHEN "20" OR WHEN "24" OR WHEN "21" OR WHEN "22" OR WHEN "23"
            THEN ASSIGN p-unid-neg = "POS-VENDA"          p-aba = 2.
        WHEN "25" OR WHEN "26" OR WHEN "27" OR WHEN "28" OR WHEN "29"
            THEN ASSIGN p-unid-neg = "ENGENHARIA"         p-aba = 2.
        WHEN "55" OR WHEN "56" OR WHEN "57" OR WHEN "58" OR WHEN "59"
            THEN ASSIGN p-unid-neg = "TRANSFERENCIA FILIAL - GO" p-aba = 2.
    END CASE.
END PROCEDURE.


/* =============================================================
   pi-calcula-box
   Porte FIEL da logica de calculo de BOX/Cubagem/Peso da versao
   ATUAL da ESFT9989 (esft9989rp.p, recebida do usuario) - restrito
   a UM pedido especifico (usa o buffer ped-venda ja aberto no
   FOR EACH de pi-listar).
   ============================================================= */
PROCEDURE pi-calcula-box:
    DEFINE INPUT  PARAMETER p-aba-destino  AS INTEGER NO-UNDO.
    DEFINE OUTPUT PARAMETER p-valor-aberto AS DECIMAL NO-UNDO.
    DEFINE OUTPUT PARAMETER p-valor-box    AS DECIMAL NO-UNDO.
    DEFINE OUTPUT PARAMETER p-cubagem      AS DECIMAL NO-UNDO.
    DEFINE OUTPUT PARAMETER p-peso-bruto   AS DECIMAL NO-UNDO.

    DEFINE VARIABLE d-qt-separada AS DECIMAL NO-UNDO.
    DEFINE VARIABLE d-qt-disp-fat AS DECIMAL NO-UNDO.
    DEFINE VARIABLE d-vl-disp-fat AS DECIMAL NO-UNDO.
    DEFINE VARIABLE l-tem-op      AS LOGICAL NO-UNDO.
    DEFINE VARIABLE c-ord-prod    AS CHARACTER NO-UNDO.

    ASSIGN p-valor-aberto = 0
           p-valor-box    = 0
           p-cubagem      = 0
           p-peso-bruto   = 0.

    /* -----------------------------------------------------------
       Cubagem / Peso - direto por pedido (nome-abrev + nr-pedcli),
       sem passar por sequencia/item. So embalagens ainda "abertas"
       (situacao < 3) contam como pendente.
       ----------------------------------------------------------- */
    FOR EACH es-ped-item-embal
        FIELDS (nome-abrev nr-pedcli situacao nr-ord-produ comprimento largura altura peso-bru)
        NO-LOCK
       WHERE es-ped-item-embal.nome-abrev = ped-venda.nome-abrev
         AND es-ped-item-embal.nr-pedcli  = ped-venda.nr-pedcli
         AND es-ped-item-embal.situacao   < 3:

        IF es-ped-item-embal.comprimento <> ? AND es-ped-item-embal.largura <> ? AND es-ped-item-embal.altura <> ? THEN
            p-cubagem = p-cubagem +
                ((es-ped-item-embal.comprimento / 1000) *
                 (es-ped-item-embal.largura    / 1000) *
                 (es-ped-item-embal.altura      / 1000)).

        IF es-ped-item-embal.peso-bru <> ? THEN
            p-peso-bruto = p-peso-bruto + es-ped-item-embal.peso-bru.
    END.

    /* -----------------------------------------------------------
       Valor em Aberto / BOX - por ped-item.
       ----------------------------------------------------------- */
    FOR EACH ped-item
        FIELDS (nome-abrev nr-pedcli nr-sequencia it-codigo cod-sit-item dt-canseq
                vl-liq-abe qt-atendida qt-pedida qt-devolvida vl-preuni)
        OF ped-venda
        WHERE ped-item.cod-sit-item <= 2
          AND ped-item.dt-canseq    = ? NO-LOCK:

        ASSIGN d-qt-separada = 0
               l-tem-op      = NO
               c-ord-prod    = "".

        /* Popula tt-infor-item-box (custo/qtd-atendida por OP) - a
           decisao de "tem OP valida ou nao" NAO usa a saida desta
           chamada, e sim o laco abaixo com c-linhas-validas (igual
           a ESFT9989: dois criterios de linha diferentes coexistem
           no original - hardcoded aqui dentro, dinamico la fora). */
        RUN pi-calcula-qtde-reporte (INPUT ped-item.nome-abrev,
                                      INPUT ped-item.nr-pedcli,
                                      INPUT ped-item.nr-sequencia,
                                      INPUT ped-item.it-codigo,
                                      OUTPUT d-qt-separada,
                                      OUTPUT l-tem-op).

        d-qt-separada = 0.
        FOR EACH ord-prod
            NO-LOCK
           WHERE ord-prod.nome-abrev   = ped-item.nome-abrev
             AND ord-prod.nr-pedido    = ped-item.nr-pedcli
             AND ord-prod.nr-sequencia = ped-item.nr-sequencia:

            IF c-linhas-validas <> "" AND NOT CAN-DO(c-linhas-validas, STRING(ord-prod.nr-linha)) THEN NEXT.

            c-ord-prod = "X".
            IF ord-prod.it-codigo = ped-item.it-codigo THEN DO:
                FIND FIRST tt-infor-item-box
                    WHERE tt-infor-item-box.nr-ord-prod = ord-prod.nr-ord-prod NO-ERROR.
                IF AVAILABLE tt-infor-item-box THEN d-qt-separada = tt-infor-item-box.qtd-atendida.
            END.
        END.

        /* Regra especifica para Pecas de Reposicao (aba 2): usa o
           valor liquido do pedido (Preco Unitario * Saldo) em vez do
           valor total (vl-liq-abe), que inclui impostos - identico a
           ESFT9989 atual (esft9989rp.p, linhas 219-229). */
        IF p-aba-destino = 2 THEN
            p-valor-aberto = p-valor-aberto +
                (ped-item.vl-preuni * (ped-item.qt-pedida - ped-item.qt-atendida + ped-item.qt-devolvida)).
        ELSE DO:
            IF ped-item.vl-liq-abe <> ? THEN
                p-valor-aberto = p-valor-aberto + ped-item.vl-liq-abe.
        END.

        IF c-ord-prod = "" THEN DO:
            d-qt-separada = 0.
            FOR EACH es-ped-item-separ
                FIELDS (nome-abrev nr-pedcli nr-sequencia it-codigo qt-separada)
                NO-LOCK
               WHERE es-ped-item-separ.nome-abrev   = ped-item.nome-abrev
                 AND es-ped-item-separ.nr-pedcli    = ped-item.nr-pedcli
                 AND es-ped-item-separ.nr-sequencia = ped-item.nr-sequencia
                 AND es-ped-item-separ.it-codigo    = ped-item.it-codigo:
                d-qt-separada = d-qt-separada + es-ped-item-separ.qt-separada.
            END.
        END.

        d-qt-disp-fat = ROUND(d-qt-separada - ped-item.qt-atendida, 4).
        IF d-qt-disp-fat < 0 THEN d-qt-disp-fat = 0.
        d-vl-disp-fat = ped-item.vl-preuni * d-qt-disp-fat.
        p-valor-box = p-valor-box + d-vl-disp-fat.
    END.

    IF p-valor-box > p-valor-aberto THEN p-valor-box = p-valor-aberto.
END PROCEDURE.


/* =============================================================
   pi-calcula-qtde-reporte
   Porte da rotina de mesmo nome da ESFT9989: calcula a
   quantidade "disponivel para faturar" de um item do pedido a
   partir do percentual de atendimento (por custo) dos
   componentes reservados na Ordem de Producao.
   ============================================================= */
PROCEDURE pi-calcula-qtde-reporte:
    DEFINE INPUT  PARAMETER p-nome-abrev   LIKE ped-item.nome-abrev   NO-UNDO.
    DEFINE INPUT  PARAMETER p-nr-pedcli    LIKE ped-item.nr-pedcli    NO-UNDO.
    DEFINE INPUT  PARAMETER p-nr-sequencia LIKE ped-item.nr-sequencia NO-UNDO.
    DEFINE INPUT  PARAMETER p-it-codigo    LIKE ped-item.it-codigo    NO-UNDO.
    DEFINE OUTPUT PARAMETER p-qt-atendida  AS DECIMAL NO-UNDO.
    DEFINE OUTPUT PARAMETER p-tem-op       AS LOGICAL NO-UNDO.

    DEFINE VARIABLE l-achou-preco AS LOGICAL NO-UNDO.
    DEFINE VARIABLE d-preco-cache AS DECIMAL NO-UNDO.

    EMPTY TEMP-TABLE tt-ordprod-custo.
    EMPTY TEMP-TABLE tt-infor-item-box.
    EMPTY TEMP-TABLE tt-componente-box.

    ASSIGN p-qt-atendida = 0
           p-tem-op      = NO.

    FOR EACH ord-prod
        NO-LOCK
       WHERE ord-prod.nome-abrev   = p-nome-abrev
         AND ord-prod.nr-pedido    = p-nr-pedcli
         AND ord-prod.nr-sequencia = p-nr-sequencia
         AND (ord-prod.nr-linha = 33 OR ord-prod.nr-linha = 34 OR
              ord-prod.nr-linha = 24 OR ord-prod.nr-linha = 23 OR
              ord-prod.nr-linha = 6):

        p-tem-op = YES.
        CREATE tt-ordprod-custo.
        BUFFER-COPY ord-prod TO tt-ordprod-custo.
        IF ord-prod.it-codigo = p-it-codigo THEN tt-ordprod-custo.id-item-pai = 1.
    END.

    IF NOT p-tem-op THEN RETURN.

    FOR EACH tt-ordprod-custo USE-INDEX ch-item-pai NO-LOCK:

        CREATE tt-infor-item-box.
        ASSIGN tt-infor-item-box.nr-pedcli    = p-nr-pedcli
               tt-infor-item-box.nome-abrev   = p-nome-abrev
               tt-infor-item-box.nr-sequencia = p-nr-sequencia
               tt-infor-item-box.nr-ord-prod  = tt-ordprod-custo.nr-ord-prod
               tt-infor-item-box.it-codigo    = tt-ordprod-custo.it-codigo
               tt-infor-item-box.qt-ordem     = tt-ordprod-custo.qt-ordem.

        FOR EACH reservas
            FIELDS (nr-ord-produ it-codigo quant-orig quant-atend)
            NO-LOCK
           WHERE reservas.nr-ord-prod = tt-ordprod-custo.nr-ord-prod:

            CREATE tt-componente-box.
            ASSIGN tt-componente-box.nr-ord-prod    = tt-ordprod-custo.nr-ord-prod
                   tt-componente-box.cod-componente = reservas.it-codigo.

            FIND FIRST es-preco-base-it NO-LOCK
               WHERE es-preco-base-it.nome-abrev  = tt-ordprod-custo.nome-abrev
                 AND es-preco-base-it.nr-pedcli   = tt-ordprod-custo.nr-pedido
                 AND es-preco-base-it.nr-sequencia = tt-ordprod-custo.nr-sequencia
                 AND es-preco-base-it.nr-ord-prod  = tt-ordprod-custo.nr-ord-prod
                 AND es-preco-base-it.it-codigo    = reservas.it-codigo
                 AND es-preco-base-it.preco-base   > 0 NO-ERROR.
            IF AVAILABLE es-preco-base-it THEN
                tt-componente-box.vl-medio = es-preco-base-it.preco-base.
            ELSE DO:
                RUN pi-preco-item-uni-estab (INPUT tt-ordprod-custo.cod-estabel,
                                              INPUT tt-componente-box.cod-componente,
                                              OUTPUT l-achou-preco,
                                              OUTPUT d-preco-cache).
                IF l-achou-preco THEN
                    tt-componente-box.vl-medio = d-preco-cache.
            END.

            ASSIGN tt-componente-box.custo-reserva  = reservas.quant-orig  * tt-componente-box.vl-medio
                   tt-componente-box.custo-atendido = reservas.quant-atend * tt-componente-box.vl-medio.

            ASSIGN tt-infor-item-box.custo-total        = tt-infor-item-box.custo-total        + tt-componente-box.custo-reserva
                   tt-infor-item-box.custo-tot-atendido  = tt-infor-item-box.custo-tot-atendido  + tt-componente-box.custo-atendido.
        END.

        IF tt-infor-item-box.custo-total > 0 THEN
            tt-infor-item-box.qtd-atendida =
                (tt-infor-item-box.custo-tot-atendido / tt-infor-item-box.custo-total) * tt-ordprod-custo.qt-ordem.

        IF tt-ordprod-custo.id-item-pai = 1 THEN
            p-qt-atendida = tt-infor-item-box.qtd-atendida.
    END.
END PROCEDURE.


/* =============================================================
   pi-preco-item-uni-estab
   Cache de item-uni-estab por (cod-estabel, it-codigo) - mesmo
   resultado sempre que consultado de novo dentro da mesma execucao
   (a busca so depende de TODAY, que nao muda durante o relatorio),
   entao so consulta o banco na primeira vez que o par aparece.
   ============================================================= */
PROCEDURE pi-preco-item-uni-estab:
    DEFINE INPUT  PARAMETER p-cod-estabel AS CHARACTER NO-UNDO.
    DEFINE INPUT  PARAMETER p-it-codigo   AS CHARACTER NO-UNDO.
    DEFINE OUTPUT PARAMETER p-achou       AS LOGICAL   NO-UNDO.
    DEFINE OUTPUT PARAMETER p-preco       AS DECIMAL   NO-UNDO.

    FIND FIRST tt-preco-item
        WHERE tt-preco-item.cod-estabel = p-cod-estabel
          AND tt-preco-item.it-codigo   = p-it-codigo NO-ERROR.

    IF NOT AVAILABLE tt-preco-item THEN DO:
        CREATE tt-preco-item.
        ASSIGN tt-preco-item.cod-estabel = p-cod-estabel
               tt-preco-item.it-codigo   = p-it-codigo
               tt-preco-item.achou       = NO
               tt-preco-item.preco-base  = 0.

        FIND FIRST item-uni-estab NO-LOCK
           WHERE item-uni-estab.cod-estabel = p-cod-estabel
             AND item-uni-estab.it-codigo    = p-it-codigo
             AND item-uni-estab.data-base    >= TODAY - 180
             AND item-uni-estab.preco-base    > 0 NO-ERROR.
        IF AVAILABLE item-uni-estab THEN
            ASSIGN tt-preco-item.achou      = YES
                   tt-preco-item.preco-base = item-uni-estab.preco-base.
    END.

    ASSIGN p-achou = tt-preco-item.achou
           p-preco = tt-preco-item.preco-base.
END PROCEDURE.


/* =============================================================
   pi-monta-faltas
   Mesmo criterio de "item faltante" da ESFT4006 (bloco
   i-relatorio = 1 de esft4006rp.p), restrito a UM pedido:
   item sem Ordem de Producao nas linhas 6/23/24/33/34 (falta o
   proprio item), ou, quando existe OP, componentes reservados
   (reservas) que ainda nao foram atendidos.
   Popula tt-falta-item (it-codigo, quant-saldo) so com saldo > 0.
   ============================================================= */
PROCEDURE pi-monta-faltas:
    DEFINE INPUT  PARAMETER p-nr-pedido AS INTEGER NO-UNDO.
    DEFINE OUTPUT PARAMETER p-tem-falta AS LOGICAL NO-UNDO.

    DEFINE VARIABLE d-quant-orig AS DECIMAL NO-UNDO.
    DEFINE VARIABLE d-qt-separada AS DECIMAL NO-UNDO.
    DEFINE VARIABLE d-quant-saldo AS DECIMAL NO-UNDO.
    DEFINE VARIABLE d-quant-aloc-ordem AS DECIMAL NO-UNDO.
    DEFINE VARIABLE c-desc-item   AS CHARACTER NO-UNDO.

    DEFINE BUFFER b-item-desc FOR item.

    EMPTY TEMP-TABLE tt-falta-item.
    EMPTY TEMP-TABLE tt-item-detalhe.
    p-tem-falta = NO.

    FOR EACH ped-item
        FIELDS (nome-abrev nr-pedcli nr-sequencia it-codigo qt-pedida)
        OF ped-venda NO-LOCK,
        FIRST es-ped-item-fat OF ped-item NO-LOCK:

        IF NOT CAN-FIND(FIRST ord-prod
                        WHERE ord-prod.nome-abrev   = ped-item.nome-abrev
                          AND ord-prod.nr-pedido    = ped-item.nr-pedcli
                          AND ord-prod.nr-sequencia = ped-item.nr-sequencia
                          AND (ord-prod.nr-linha = 33 OR ord-prod.nr-linha = 34 OR
                               ord-prod.nr-linha = 24 OR ord-prod.nr-linha = 23 OR
                               ord-prod.nr-linha = 6)) THEN DO:

            d-quant-orig  = ped-item.qt-pedida.
            d-qt-separada = 0.
            FOR EACH es-ped-item-separ
                FIELDS (nome-abrev nr-pedcli nr-sequencia it-codigo qt-separada)
                NO-LOCK
               WHERE es-ped-item-separ.nome-abrev   = ped-item.nome-abrev
                 AND es-ped-item-separ.nr-pedcli    = ped-item.nr-pedcli
                 AND es-ped-item-separ.nr-sequencia = ped-item.nr-sequencia
                 AND es-ped-item-separ.it-codigo    = ped-item.it-codigo:
                d-qt-separada = d-qt-separada + es-ped-item-separ.qt-separada.
            END.

            d-quant-saldo = d-quant-orig - d-qt-separada.

            c-desc-item = "".
            FIND FIRST b-item-desc
                WHERE b-item-desc.it-codigo = ped-item.it-codigo NO-LOCK NO-ERROR.
            IF AVAILABLE b-item-desc THEN c-desc-item = b-item-desc.desc-item.
            RUN pi-registra-item-detalhe (INPUT ped-item.it-codigo, INPUT c-desc-item, INPUT d-quant-saldo, INPUT 0).

            IF d-quant-saldo > 0 THEN
                RUN pi-acumula-falta (INPUT ped-item.it-codigo, INPUT d-quant-saldo).
        END.
        ELSE DO:
            FOR EACH ord-prod
                NO-LOCK
               WHERE ord-prod.nome-abrev    = ped-item.nome-abrev
                 AND ord-prod.nr-pedido     = ped-item.nr-pedcli
                 AND ord-prod.nr-sequencia  = ped-item.nr-sequencia
                 AND (ord-prod.nr-linha = 33 OR ord-prod.nr-linha = 34 OR
                      ord-prod.nr-linha = 24 OR ord-prod.nr-linha = 23 OR
                      ord-prod.nr-linha = 6),
                EACH reservas
                    FIELDS (nr-ord-produ it-codigo quant-orig quant-atend)
                    OF ord-prod NO-LOCK:

                d-quant-aloc-ordem = 0.
                FOR EACH aloca-reserva
                    FIELDS (nr-ord-prod it-codigo quant-aloc)
                    WHERE aloca-reserva.nr-ord-prod = ord-prod.nr-ord-prod
                      AND aloca-reserva.it-codigo   = reservas.it-codigo NO-LOCK:
                    d-quant-aloc-ordem = d-quant-aloc-ordem + aloca-reserva.quant-aloc.
                END.

                /* O quant-atend da reserva pode nao refletir ainda o que ja
                   foi fisicamente alocado na OP (aloca-reserva) - sem
                   descontar isso, o item aparece como "Faltando" mesmo
                   ja tendo saldo reservado pra esta mesma ordem. */
                d-quant-saldo = MAXIMUM(0, reservas.quant-orig - reservas.quant-atend - d-quant-aloc-ordem).

                c-desc-item = "".
                FIND FIRST b-item-desc
                    WHERE b-item-desc.it-codigo = reservas.it-codigo NO-LOCK NO-ERROR.
                IF AVAILABLE b-item-desc THEN c-desc-item = b-item-desc.desc-item.
                /* Componente de uma OP que JA existe pra este pedido (a
                   propria ord-prod do laco acima) - so' guarda o numero
                   dela (sem custo, e' o buffer ja aberto aqui); quem
                   decide se ela conta como "1o criterio" e' a
                   pi-listar-origem-atendimento, depois. */
                RUN pi-registra-item-detalhe (INPUT reservas.it-codigo, INPUT c-desc-item, INPUT d-quant-saldo,
                                               INPUT ord-prod.nr-ord-prod).

                IF d-quant-saldo > 0 THEN
                    RUN pi-acumula-falta (INPUT reservas.it-codigo, INPUT d-quant-saldo).
            END.
        END.
    END.

    p-tem-falta = CAN-FIND(FIRST tt-falta-item).
END PROCEDURE.


/* =============================================================
   pi-registra-item-detalhe
   Acumula (por it-codigo) o quanto falta de cada item/componente
   examinado em pi-monta-faltas - inclusive os que NAO faltam
   (qt-falta fica <= 0), pra podermos mostrar "Atendido" na tela.
   ============================================================= */
PROCEDURE pi-registra-item-detalhe:
    DEFINE INPUT PARAMETER p-it-codigo       AS CHARACTER NO-UNDO.
    DEFINE INPUT PARAMETER p-desc-item       AS CHARACTER NO-UNDO.
    DEFINE INPUT PARAMETER p-qt-falta        AS DECIMAL   NO-UNDO.
    DEFINE INPUT PARAMETER p-nr-ord-prod-pai AS INTEGER   NO-UNDO.

    FIND FIRST tt-item-detalhe WHERE tt-item-detalhe.it-codigo = p-it-codigo NO-ERROR.
    IF NOT AVAILABLE tt-item-detalhe THEN DO:
        CREATE tt-item-detalhe.
        ASSIGN tt-item-detalhe.it-codigo       = p-it-codigo
               tt-item-detalhe.desc-item       = p-desc-item
               tt-item-detalhe.nr-ord-prod-pai = p-nr-ord-prod-pai.
    END.
    tt-item-detalhe.qt-falta = tt-item-detalhe.qt-falta + p-qt-falta.
END PROCEDURE.


/* =============================================================
   pi-resolve-origem-item
   So' chamada por pi-listar-origem-atendimento (nunca por
   pi-listar). Resolve, pro registro CORRENTE de tt-item-detalhe (que
   ja falta - qt-falta > 0), qual dos 3 criterios de atendimento se
   aplica, na ordem:

   1) OP do Pedido - se tt-item-detalhe.nr-ord-prod-pai ja veio
      preenchido (componente de uma OP que pi-monta-faltas ja sabia
      ser do pedido, sem custo), usa direto; senao, procura (agora
      sim, com uma consulta) se existe alguma OP deste it-codigo
      vinculada ao pedido (nome-abrev + nr-pedcli).
   2) Saldo em Estoque - saldo-disp (calculado por pi-verifica-saldo,
      chamada antes desta) cobre a qt-falta.
   3) OP Iniciada Disponivel - soma a qtd-disponivel de UMA OU MAIS
      OPs livres do mesmo item (a mais antiga primeiro, por dt-inicio) ate' cobrir
      a qt-falta; se a soma total nao for suficiente, NAO debita nada
      (deixa a capacidade livre pro proximo pedido que talvez consiga
      fechar sozinho). Se precisar de mais de uma OP, mostra o numero
      da PRIMEIRA usada.
   ============================================================= */
PROCEDURE pi-resolve-origem-item:
    DEFINE INPUT PARAMETER p-nome-abrev AS CHARACTER NO-UNDO.
    DEFINE INPUT PARAMETER p-nr-pedcli  AS CHARACTER NO-UNDO.

    DEFINE VARIABLE c-estado-op       AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-gm-codigo       AS CHARACTER NO-UNDO.
    DEFINE VARIABLE d-tempo-prepar    AS DECIMAL   NO-UNDO.
    DEFINE VARIABLE d-tempo-homem     AS DECIMAL   NO-UNDO.
    DEFINE VARIABLE d-tempo-maquin    AS DECIMAL   NO-UNDO.
    DEFINE VARIABLE d-soma-disponivel AS DECIMAL   NO-UNDO.
    DEFINE VARIABLE d-falta-restante  AS DECIMAL   NO-UNDO.
    DEFINE VARIABLE i-primeira-op     AS INTEGER   NO-UNDO.
    DEFINE VARIABLE l-tem-op          AS LOGICAL   NO-UNDO.

    DEFINE BUFFER b-ord-prod-ped   FOR ord-prod.
    DEFINE BUFFER b-ord-prod-comp  FOR ord-prod.
    DEFINE BUFFER b-item-pai       FOR item.

    l-tem-op = NO.

    /* 1) OP do proprio item, vinculada a este pedido - e' a resposta mais
       direta ("esse item ja esta sendo fabricado"), por isso tem
       prioridade sobre o proximo passo (item usado como componente de
       OUTRO item do mesmo pedido). */
    FIND FIRST b-ord-prod-ped NO-LOCK
        WHERE b-ord-prod-ped.nome-abrev = p-nome-abrev
          AND b-ord-prod-ped.nr-pedido  = p-nr-pedcli
          AND b-ord-prod-ped.it-codigo  = tt-item-detalhe.it-codigo NO-ERROR.
    IF AVAILABLE b-ord-prod-ped THEN DO:
        RUN pi-busca-op-maquina-atual (INPUT b-ord-prod-ped.nr-ord-prod, OUTPUT c-estado-op, OUTPUT c-gm-codigo,
                                        OUTPUT d-tempo-prepar, OUTPUT d-tempo-homem, OUTPUT d-tempo-maquin).
        ASSIGN tt-item-detalhe.nr-ord-prod      = b-ord-prod-ped.nr-ord-prod
               tt-item-detalhe.estado-ordem     = c-estado-op
               tt-item-detalhe.grupo-maquina    = c-gm-codigo
               tt-item-detalhe.tempo-preparacao = d-tempo-prepar
               tt-item-detalhe.tempo-homem      = d-tempo-homem
               tt-item-detalhe.tempo-maquina    = d-tempo-maquin
               tt-item-detalhe.origem-atendim   = "OP do Pedido".
        l-tem-op = YES.
    END.

    /* 2) Item tambem (ou so', se o passo 1 nao achou nada) reservado como
       MATERIA-PRIMA de uma OP de OUTRO item (item pai) deste pedido -
       ja conhecido sem custo desde pi-monta-faltas (nr-ord-prod-pai).
       Guarda essa info SEMPRE que existir, mesmo com OP propria achada
       acima, pra mostrar as duas coisas na tela em vez de esconder uma. */
    IF tt-item-detalhe.nr-ord-prod-pai > 0 THEN DO:
        FIND FIRST b-ord-prod-comp NO-LOCK
            WHERE b-ord-prod-comp.nr-ord-prod = tt-item-detalhe.nr-ord-prod-pai NO-ERROR.
        IF AVAILABLE b-ord-prod-comp THEN DO:
            tt-item-detalhe.nr-ord-prod-componente = b-ord-prod-comp.nr-ord-prod.
            tt-item-detalhe.it-codigo-pai          = b-ord-prod-comp.it-codigo.
            FIND FIRST b-item-pai NO-LOCK
                WHERE b-item-pai.it-codigo = b-ord-prod-comp.it-codigo NO-ERROR.
            IF AVAILABLE b-item-pai THEN
                tt-item-detalhe.desc-item-pai = b-item-pai.desc-item.
        END.

        IF NOT l-tem-op THEN DO:
            RUN pi-busca-op-maquina-atual (INPUT tt-item-detalhe.nr-ord-prod-pai, OUTPUT c-estado-op, OUTPUT c-gm-codigo,
                                            OUTPUT d-tempo-prepar, OUTPUT d-tempo-homem, OUTPUT d-tempo-maquin).
            ASSIGN tt-item-detalhe.nr-ord-prod      = tt-item-detalhe.nr-ord-prod-pai
                   tt-item-detalhe.estado-ordem     = c-estado-op
                   tt-item-detalhe.grupo-maquina    = c-gm-codigo
                   tt-item-detalhe.tempo-preparacao = d-tempo-prepar
                   tt-item-detalhe.tempo-homem      = d-tempo-homem
                   tt-item-detalhe.tempo-maquina    = d-tempo-maquin
                   tt-item-detalhe.origem-atendim   = "OP do Pedido".
            l-tem-op = YES.
        END.
    END.

    IF l-tem-op THEN RETURN.

    IF tt-item-detalhe.saldo-disp >= tt-item-detalhe.qt-falta THEN DO:
        tt-item-detalhe.origem-atendim = "Saldo em Estoque".
        RETURN.
    END.

    /* 1a passada: so' soma quanto tem disponivel no total (sem
       debitar ainda) - se nao fechar a qt-falta, nao mexe no pool. */
    d-soma-disponivel = 0.
    FOR EACH tt-op-pool-livre
        WHERE tt-op-pool-livre.it-codigo      = tt-item-detalhe.it-codigo
          AND tt-op-pool-livre.qtd-disponivel > 0
        NO-LOCK:
        d-soma-disponivel = d-soma-disponivel + tt-op-pool-livre.qtd-disponivel.
    END.

    IF d-soma-disponivel < tt-item-detalhe.qt-falta THEN RETURN.

    /* 2a passada: fecha - consome uma ou mais OPs livres, em ordem de
       nr-ord-prod, ate' cobrir a qt-falta. */
    d-falta-restante = tt-item-detalhe.qt-falta.
    i-primeira-op    = 0.

    FOR EACH tt-op-pool-livre
        WHERE tt-op-pool-livre.it-codigo      = tt-item-detalhe.it-codigo
          AND tt-op-pool-livre.qtd-disponivel > 0
        BY tt-op-pool-livre.dt-inicio
        BY tt-op-pool-livre.nr-ord-prod:

        IF d-falta-restante <= 0 THEN LEAVE.
        IF i-primeira-op = 0 THEN i-primeira-op = tt-op-pool-livre.nr-ord-prod.

        IF tt-op-pool-livre.qtd-disponivel >= d-falta-restante THEN DO:
            tt-op-pool-livre.qtd-disponivel = tt-op-pool-livre.qtd-disponivel - d-falta-restante.
            d-falta-restante = 0.
        END.
        ELSE DO:
            d-falta-restante = d-falta-restante - tt-op-pool-livre.qtd-disponivel.
            tt-op-pool-livre.qtd-disponivel = 0.
        END.
    END.

    RUN pi-busca-op-maquina-atual (INPUT i-primeira-op, OUTPUT c-estado-op, OUTPUT c-gm-codigo,
                                    OUTPUT d-tempo-prepar, OUTPUT d-tempo-homem, OUTPUT d-tempo-maquin).
    ASSIGN tt-item-detalhe.nr-ord-prod      = i-primeira-op
           tt-item-detalhe.estado-ordem     = c-estado-op
           tt-item-detalhe.grupo-maquina    = c-gm-codigo
           tt-item-detalhe.tempo-preparacao = d-tempo-prepar
           tt-item-detalhe.tempo-homem      = d-tempo-homem
           tt-item-detalhe.tempo-maquina    = d-tempo-maquin
           tt-item-detalhe.origem-atendim   = "OP Iniciada Disponivel".
END PROCEDURE.


/* =============================================================
   pi-listar-origem-atendimento
   Endpoint SEPARADO de pi-listar - o front chama este depois de ja
   ter mostrado a listagem principal.
   ============================================================= */
PROCEDURE pi-listar-origem-atendimento:
    DEFINE OUTPUT PARAMETER TABLE FOR tt_origem_item.
    DEFINE OUTPUT PARAMETER TABLE FOR tt_retorno.

    DEFINE VARIABLE c-unid-neg    AS CHARACTER NO-UNDO.
    DEFINE VARIABLE i-aba-destino AS INTEGER   NO-UNDO.
    DEFINE VARIABLE l-tem-falta   AS LOGICAL   NO-UNDO.
    DEFINE VARIABLE l-saldo-ok    AS LOGICAL   NO-UNDO.

    DEFINE BUFFER b-op-livre-carga FOR ord-prod.

    EMPTY TEMP-TABLE tt_origem_item.
    EMPTY TEMP-TABLE tt_retorno.
    EMPTY TEMP-TABLE tt-saldo-pool.
    EMPTY TEMP-TABLE tt-op-pool-livre.
    EMPTY TEMP-TABLE tt-pedido-processado.

    FOR EACH b-op-livre-carga
        NO-LOCK
       WHERE b-op-livre-carga.estado          = 6      /* Iniciada */
         AND TRIM(b-op-livre-carga.nr-pedido) = "":     /* sem vinculo a nenhum pedido */
        CREATE tt-op-pool-livre.
        ASSIGN tt-op-pool-livre.it-codigo      = b-op-livre-carga.it-codigo
               tt-op-pool-livre.nr-ord-prod    = b-op-livre-carga.nr-ord-prod
               tt-op-pool-livre.dt-inicio      = b-op-livre-carga.dt-inicio
               tt-op-pool-livre.qtd-disponivel = b-op-livre-carga.qt-ordem.
    END.

    /* Mesmo filtro de cod-sit-ped/cod-sit-aval/completo de pi-listar
       (ver comentario la') - tem que ser identico, senao este
       endpoint processa um conjunto de pedidos diferente do que a
       listagem principal mostrou. */
    FOR EACH ped-venda NO-LOCK
       WHERE ped-venda.cod-sit-ped <> ?
         AND ped-venda.cod-sit-ped <> 3   /* Atendido totalmente */
         AND ped-venda.cod-sit-ped <> 5   /* Suspenso            */
         AND ped-venda.cod-sit-ped <> 6   /* Cancelado           */
         AND (ped-venda.cod-sit-ped <> 4 OR ped-venda.vl-liq-abe > 0) /* Pendente */
         AND ped-venda.cod-sit-aval >= 1
         AND ped-venda.cod-sit-aval <= 5
         AND ped-venda.completo = YES /* "Completo" - padrao da ESPD0609 */
       BY ped-venda.dt-entrega
       BY ped-venda.nr-pedido:

        RUN pi-unidade-negocio (INPUT ped-venda.tp-pedido, OUTPUT c-unid-neg, OUTPUT i-aba-destino).
        IF i-aba-destino = 0 THEN NEXT.

        IF CAN-FIND(FIRST tt-pedido-processado WHERE tt-pedido-processado.nr-pedido = ped-venda.nr-pedido) THEN NEXT.
        CREATE tt-pedido-processado.
        tt-pedido-processado.nr-pedido = ped-venda.nr-pedido.

        RUN pi-monta-faltas (INPUT ped-venda.nr-pedido, OUTPUT l-tem-falta).
        IF NOT l-tem-falta THEN NEXT.

        RUN pi-verifica-saldo (INPUT ped-venda.cod-estabel, INPUT ped-venda.tp-pedido, OUTPUT l-saldo-ok).

        FOR EACH tt-item-detalhe WHERE tt-item-detalhe.qt-falta > 0:
            RUN pi-resolve-origem-item (INPUT ped-venda.nome-abrev, INPUT ped-venda.nr-pedcli).

            CREATE tt_origem_item.
            ASSIGN tt_origem_item.nr_pedido         = ped-venda.nr-pedido
                   tt_origem_item.it_codigo          = tt-item-detalhe.it-codigo
                   tt_origem_item.origem_atendimento = tt-item-detalhe.origem-atendim
                   tt_origem_item.nr_ord_produ       = tt-item-detalhe.nr-ord-prod
                   tt_origem_item.estado_ordem       = tt-item-detalhe.estado-ordem
                   tt_origem_item.grupo_maquina      = tt-item-detalhe.grupo-maquina
                   tt_origem_item.tempo_preparacao   = tt-item-detalhe.tempo-preparacao
                   tt_origem_item.tempo_homem        = tt-item-detalhe.tempo-homem
                   tt_origem_item.tempo_maquina      = tt-item-detalhe.tempo-maquina
                   tt_origem_item.nr_ord_produ_comp  = tt-item-detalhe.nr-ord-prod-componente
                   tt_origem_item.it_codigo_pai      = tt-item-detalhe.it-codigo-pai
                   tt_origem_item.desc_item_pai      = tt-item-detalhe.desc-item-pai.
        END.
    END.

    CREATE tt_retorno.
    ASSIGN tt_retorno.cod_erro  = 0
           tt_retorno.desc_erro = "OK".
END PROCEDURE.


/* =============================================================
   pi-busca-op-maquina-atual
   Dado o numero de uma Ordem de Producao, retorna a descricao do
   estado da ordem e os dados da operacao "atual": a de menor
   sequencia que ainda NAO foi finalizada (7) nem terminada (8) -
   grupo de maquina e os tempos de Preparacao/Homem/Maquina
   (oper-ord.tempo-prepar/tempo-homem/tempo-maquin) daquela mesma
   operacao. Se todas as operacoes ja estiverem concluidas, cai pra
   ultima operacao (so' pra ter alguma informacao, ordem praticamente
   pronta).
   ============================================================= */
PROCEDURE pi-busca-op-maquina-atual:
    DEFINE INPUT  PARAMETER p-nr-ord-prod    AS INTEGER   NO-UNDO.
    DEFINE OUTPUT PARAMETER p-estado-desc    AS CHARACTER NO-UNDO.
    DEFINE OUTPUT PARAMETER p-gm-codigo      AS CHARACTER NO-UNDO.
    DEFINE OUTPUT PARAMETER p-tempo-prepar   AS DECIMAL   NO-UNDO.
    DEFINE OUTPUT PARAMETER p-tempo-homem    AS DECIMAL   NO-UNDO.
    DEFINE OUTPUT PARAMETER p-tempo-maquin   AS DECIMAL   NO-UNDO.

    DEFINE BUFFER b-ord-prod-est FOR ord-prod.

    ASSIGN p-estado-desc  = ""
           p-gm-codigo    = ""
           p-tempo-prepar = 0
           p-tempo-homem  = 0
           p-tempo-maquin = 0.

    FIND FIRST b-ord-prod-est NO-LOCK
        WHERE b-ord-prod-est.nr-ord-prod = p-nr-ord-prod NO-ERROR.
    IF AVAILABLE b-ord-prod-est THEN
        p-estado-desc = {ininc/i01in271.i 04 b-ord-prod-est.estado}.

    FOR FIRST oper-ord NO-LOCK
        WHERE oper-ord.nr-ord-produ = p-nr-ord-prod
          AND oper-ord.estado       <> 7
          AND oper-ord.estado       <> 8
        BY oper-ord.sequencia:
        ASSIGN p-gm-codigo    = oper-ord.gm-codigo
               p-tempo-prepar = oper-ord.tempo-prepar
               p-tempo-homem  = oper-ord.tempo-homem
               p-tempo-maquin = oper-ord.tempo-maquin.
    END.

    IF p-gm-codigo = "" THEN
        FOR LAST oper-ord NO-LOCK
            WHERE oper-ord.nr-ord-produ = p-nr-ord-prod
            BY oper-ord.sequencia:
            ASSIGN p-gm-codigo    = oper-ord.gm-codigo
                   p-tempo-prepar = oper-ord.tempo-prepar
                   p-tempo-homem  = oper-ord.tempo-homem
                   p-tempo-maquin = oper-ord.tempo-maquin.
        END.
END PROCEDURE.


PROCEDURE pi-acumula-falta:
    DEFINE INPUT PARAMETER p-it-codigo   AS CHARACTER NO-UNDO.
    DEFINE INPUT PARAMETER p-quant-saldo AS DECIMAL   NO-UNDO.

    FIND FIRST tt-falta-item WHERE tt-falta-item.it-codigo = p-it-codigo NO-ERROR.
    IF NOT AVAILABLE tt-falta-item THEN DO:
        CREATE tt-falta-item.
        tt-falta-item.it-codigo = p-it-codigo.
    END.
    tt-falta-item.quant-saldo = tt-falta-item.quant-saldo + p-quant-saldo.
END PROCEDURE.


/* =============================================================
   pi-verifica-saldo
   Confere, sem debitar, se TODOS os itens de tt-falta-item cabem
   no pool de saldo (tt-saldo-pool) para o estabelecimento
   informado. So debita o pool (RECURSIVO entre pedidos) se der
   para atender 100% dos itens faltantes deste pedido.
   ============================================================= */
PROCEDURE pi-verifica-saldo:
    DEFINE INPUT  PARAMETER p-cod-estabel AS CHARACTER NO-UNDO.
    DEFINE INPUT  PARAMETER p-tp-pedido   AS CHARACTER NO-UNDO.
    DEFINE OUTPUT PARAMETER p-atende      AS LOGICAL   NO-UNDO.

    DEFINE VARIABLE d-saldo-normal  AS DECIMAL NO-UNDO.
    DEFINE VARIABLE d-saldo-prp     AS DECIMAL NO-UNDO.
    DEFINE VARIABLE d-saldo-decisao AS DECIMAL NO-UNDO.
    DEFINE VARIABLE l-usa-prp       AS LOGICAL NO-UNDO.

    RUN pi-usa-deposito-prp (INPUT p-tp-pedido, OUTPUT l-usa-prp).

    p-atende = YES.

    FOR EACH tt-falta-item NO-LOCK:
        /* Pedido "revenda" (tp-pedido do grupo PRP) pode consumir dos dois
           depositos SOMADOS - PRP + normal, sem restricao. Os demais
           pedidos NUNCA podem tocar no PRP - so' o normal conta pra eles. */
        RUN pi-saldo-pool (INPUT tt-falta-item.it-codigo, INPUT p-cod-estabel, INPUT NO,  OUTPUT d-saldo-normal).
        RUN pi-saldo-pool (INPUT tt-falta-item.it-codigo, INPUT p-cod-estabel, INPUT YES, OUTPUT d-saldo-prp).
        d-saldo-decisao = IF l-usa-prp THEN d-saldo-normal + d-saldo-prp ELSE d-saldo-normal.

        FIND FIRST tt-item-detalhe WHERE tt-item-detalhe.it-codigo = tt-falta-item.it-codigo NO-ERROR.
        IF AVAILABLE tt-item-detalhe THEN
            ASSIGN tt-item-detalhe.saldo-disp       = d-saldo-decisao
                   tt-item-detalhe.saldo-disp-total  = d-saldo-normal + d-saldo-prp
                   tt-item-detalhe.saldo-disp-prp    = d-saldo-prp.

        IF d-saldo-decisao < tt-falta-item.quant-saldo THEN
            p-atende = NO.
    END.

    IF p-atende THEN DO:
        FOR EACH tt-falta-item NO-LOCK:
            RUN pi-debita-pool (INPUT tt-falta-item.it-codigo, INPUT p-cod-estabel, INPUT l-usa-prp, INPUT tt-falta-item.quant-saldo).
        END.
    END.
END PROCEDURE.


/* =============================================================
   pi-usa-deposito-prp
   Define, a partir do tp-pedido, se o pedido e' "revenda" (tipos
   abaixo) - pode consumir saldo do deposito PRP ALEM do normal - ou
   nao (todos os demais tipos, fora do escopo do relatorio inclusive) -
   nesse caso NUNCA pode consumir saldo do PRP, so' do normal.
   ============================================================= */
PROCEDURE pi-usa-deposito-prp:
    DEFINE INPUT  PARAMETER p-tp-pedido AS CHARACTER NO-UNDO.
    DEFINE OUTPUT PARAMETER p-usa-prp   AS LOGICAL   NO-UNDO.

    p-usa-prp = LOOKUP(TRIM(p-tp-pedido),
        "01,02,03,04,05,20,21,22,23,24,25,26,28,29,42,43,44,45,46,77,87,88") > 0.
END PROCEDURE.


/* =============================================================
   pi-saldo-pool
   Retorna o saldo livre atual do item+estabelecimento (dentro do
   grupo usa-prp/nao-usa-prp do pedido corrente) no pool. Na primeira
   vez que o item e' consultado nesse grupo, calcula o saldo real
   (mesma regra da ESFT4006: saldo-estoq.qtidade-atu - qt-alocada
   - qt-aloc-prod - qt-aloc-ped, somente depositos alocados) e guarda
   no pool; nas proximas chamadas usa o valor ja debitado.
   ============================================================= */
PROCEDURE pi-saldo-pool:
    DEFINE INPUT  PARAMETER p-it-codigo   AS CHARACTER NO-UNDO.
    DEFINE INPUT  PARAMETER p-cod-estabel AS CHARACTER NO-UNDO.
    DEFINE INPUT  PARAMETER p-usa-prp     AS LOGICAL   NO-UNDO.
    DEFINE OUTPUT PARAMETER p-saldo       AS DECIMAL   NO-UNDO.

    DEFINE VARIABLE d-saldo-calc AS DECIMAL NO-UNDO.

    FIND FIRST tt-saldo-pool
        WHERE tt-saldo-pool.it-codigo = p-it-codigo
          AND tt-saldo-pool.cod-estab = p-cod-estabel
          AND tt-saldo-pool.usa-prp   = p-usa-prp NO-ERROR.

    IF NOT AVAILABLE tt-saldo-pool THEN DO:
        d-saldo-calc = 0.
        FOR EACH saldo-estoq
            FIELDS (it-codigo cod-estabel cod-depos cod-localiz
                    qtidade-atu qt-alocada qt-aloc-prod qt-aloc-ped)
            NO-LOCK
           WHERE saldo-estoq.it-codigo   = p-it-codigo
             AND saldo-estoq.cod-estab   = p-cod-estabel
             AND saldo-estoq.cod-depos  <> "CQ"              /* estoque de controle de qualidade nao entra */
             AND (IF p-usa-prp THEN saldo-estoq.cod-depos = "PRP"
                                ELSE saldo-estoq.cod-depos <> "PRP")
             AND saldo-estoq.cod-localiz <> "SEPARACAO_PRP"   /* ja separado pra outro pedido/produto  */
             AND saldo-estoq.cod-localiz <> "RESERVA_ORDEM"   /* ja reservado pra uma ordem de producao */,
            FIRST deposito FIELDS (cod-depos alocado) OF saldo-estoq WHERE deposito.alocado NO-LOCK:
            d-saldo-calc = d-saldo-calc +
                MAXIMUM(0, saldo-estoq.qtidade-atu - saldo-estoq.qt-alocada -
                           saldo-estoq.qt-aloc-prod - saldo-estoq.qt-aloc-ped).
        END.

        CREATE tt-saldo-pool.
        ASSIGN tt-saldo-pool.it-codigo   = p-it-codigo
               tt-saldo-pool.cod-estab   = p-cod-estabel
               tt-saldo-pool.usa-prp     = p-usa-prp
               tt-saldo-pool.saldo-livre = d-saldo-calc.
    END.

    p-saldo = tt-saldo-pool.saldo-livre.
END PROCEDURE.


/* =============================================================
   pi-debita-pool
   Pedido normal (p-usa-prp = NO) so' pode debitar do pool normal, nunca
   do PRP. Pedido revenda (p-usa-prp = YES) pode consumir dos dois
   somados - debita PRIMEIRO do PRP (reserva exclusiva dele) e so' cai
   pro normal (compartilhado com os pedidos que nao podem usar PRP) se
   o PRP nao for suficiente pra cobrir tudo - preserva o normal o
   maximo de tempo possivel pros pedidos que nunca tem outra opcao.
   ============================================================= */
PROCEDURE pi-debita-pool:
    DEFINE INPUT PARAMETER p-it-codigo   AS CHARACTER NO-UNDO.
    DEFINE INPUT PARAMETER p-cod-estabel AS CHARACTER NO-UNDO.
    DEFINE INPUT PARAMETER p-usa-prp     AS LOGICAL   NO-UNDO.
    DEFINE INPUT PARAMETER p-quantidade  AS DECIMAL   NO-UNDO.

    DEFINE VARIABLE d-consumo-prp   AS DECIMAL NO-UNDO.
    DEFINE VARIABLE d-resto-normal  AS DECIMAL NO-UNDO.

    IF NOT p-usa-prp THEN DO:
        FIND FIRST tt-saldo-pool
            WHERE tt-saldo-pool.it-codigo = p-it-codigo
              AND tt-saldo-pool.cod-estab = p-cod-estabel
              AND tt-saldo-pool.usa-prp   = NO NO-ERROR.
        IF AVAILABLE tt-saldo-pool THEN
            tt-saldo-pool.saldo-livre = tt-saldo-pool.saldo-livre - p-quantidade.
        RETURN.
    END.

    d-consumo-prp = 0.
    FIND FIRST tt-saldo-pool
        WHERE tt-saldo-pool.it-codigo = p-it-codigo
          AND tt-saldo-pool.cod-estab = p-cod-estabel
          AND tt-saldo-pool.usa-prp   = YES NO-ERROR.
    IF AVAILABLE tt-saldo-pool THEN DO:
        d-consumo-prp = MINIMUM(tt-saldo-pool.saldo-livre, p-quantidade).
        tt-saldo-pool.saldo-livre = tt-saldo-pool.saldo-livre - d-consumo-prp.
    END.

    d-resto-normal = p-quantidade - d-consumo-prp.
    IF d-resto-normal > 0 THEN DO:
        FIND FIRST tt-saldo-pool
            WHERE tt-saldo-pool.it-codigo = p-it-codigo
              AND tt-saldo-pool.cod-estab = p-cod-estabel
              AND tt-saldo-pool.usa-prp   = NO NO-ERROR.
        IF AVAILABLE tt-saldo-pool THEN
            tt-saldo-pool.saldo-livre = tt-saldo-pool.saldo-livre - d-resto-normal.
    END.
END PROCEDURE.


/* =============================================================
   pi-relacao-faltas
   Porte FIEL da ESFT4006 (esft4006rp.p, bloco i-relatorio = 1 -
   "Relacao de Faltas"), restrito a UM pedido (p-nr-pedido). O
   original gera um Excel (via automacao OLE do Microsoft Excel,
   por isso nunca funcionou no AppServer Linux) com uma aba por
   Ordem de Producao; aqui so' devolvemos os dados ja no formato
   "uma linha por OP" (tt_falta_op) + "uma linha por item/local de
   estoque" (tt_falta_linha) - quem monta o .xlsx e' o front
   (faltasExcel.ts), com a biblioteca xlsx/exceljs (sem depender de
   Office instalado em lugar nenhum).
   ============================================================= */
PROCEDURE pi-relacao-faltas:
    DEFINE INPUT  PARAMETER p-nr-pedido AS INTEGER NO-UNDO.
    DEFINE OUTPUT PARAMETER TABLE FOR tt_falta_op.
    DEFINE OUTPUT PARAMETER TABLE FOR tt_falta_linha.
    DEFINE OUTPUT PARAMETER TABLE FOR tt_retorno.

    DEFINE BUFFER b-ord-prod-f FOR ord-prod.
    DEFINE BUFFER b2-item-f    FOR item.
    DEFINE BUFFER b-item-f     FOR item.

    DEFINE VARIABLE c-observacao  AS CHARACTER NO-UNDO.
    DEFINE VARIABLE v-saldo-loc   AS DECIMAL   NO-UNDO.
    DEFINE VARIABLE v-seq         AS INTEGER   NO-UNDO.
    DEFINE VARIABLE v-last-seq    AS INTEGER   NO-UNDO.
    DEFINE VARIABLE v-qt-pendente AS DECIMAL   NO-UNDO.
    DEFINE VARIABLE v-qt-imprimir AS DECIMAL   NO-UNDO.
    DEFINE VARIABLE v-print-loc   AS CHARACTER NO-UNDO.
    DEFINE VARIABLE v-print-qt    AS DECIMAL   NO-UNDO.
    DEFINE VARIABLE v-print-obs   AS CHARACTER NO-UNDO.

    /* Grava a linha de impressao corrente (v-print-qt/loc/obs) pro
       item corrente do FOR EACH tt-item-falta-f mais abaixo - mesmo
       conteudo da macro &IMPRIME-LINHA da ESFT4006 original, so' que
       gravando na temp-table de saida em vez de celulas do Excel. */
    &SCOPED-DEFINE GRAVA-LINHA-FALTA ~
        CREATE tt_falta_linha. ~
        ASSIGN tt_falta_linha.nr_ord_prod = tt-item-falta-f.nr-ord-prod ~
               tt_falta_linha.it_codigo   = tt-item-falta-f.it-codigo ~
               tt_falta_linha.desc_item   = tt-item-falta-f.desc-item ~
               tt_falta_linha.quantidade  = MAXIMUM(0, v-print-qt) ~
               tt_falta_linha.un          = tt-item-falta-f.un ~
               tt_falta_linha.peso        = MAXIMUM(0, tt-item-falta-f.peso) ~
               tt_falta_linha.perc_falta  = MAXIMUM(0, tt-item-falta-f.perc-falta) ~
               tt_falta_linha.atende      = IF MAXIMUM(0, tt-item-falta-f.saldo-estoq) >= MAXIMUM(0, tt-item-falta-f.quant-saldo) THEN "Sim" ELSE "Nao" ~
               tt_falta_linha.saldo_estoq = MAXIMUM(0, tt-item-falta-f.saldo-estoq) ~
               tt_falta_linha.local       = v-print-loc ~
               tt_falta_linha.observacao  = v-print-obs.

    EMPTY TEMP-TABLE tt_falta_op.
    EMPTY TEMP-TABLE tt_falta_linha.
    EMPTY TEMP-TABLE tt_retorno.
    EMPTY TEMP-TABLE tt-item-falta-f.

    /* Todo o processamento roda dentro deste bloco protegido - se
       algum erro de runtime inesperado acontecer no meio do caminho
       (ex: divisao por zero, registro indisponivel), o ON ERROR/ON
       STOP interrompe o bloco de forma controlada em vez de deixar o
       AppServer abortar a resposta no meio (o que devolve um corpo
       HTTP vazio pro front, e quebra o JSON.parse la' - o problema
       original relatado). tt_retorno e' NO-UNDO, entao o registro
       "OK" criado no fim do bloco so' sobrevive se o bloco chegou
       ate' o fim sem erro; o fallback logo apos o bloco garante que
       a resposta SEMPRE tem algum tt_retorno, mesmo em caso de erro. */
    BLOCO-FALTAS:
    DO ON ERROR UNDO BLOCO-FALTAS, LEAVE BLOCO-FALTAS
       ON STOP  UNDO BLOCO-FALTAS, LEAVE BLOCO-FALTAS:

    /* -----------------------------------------------------------
       1a passada: monta tt-item-falta-f - identico ao 1o FOR EACH
       ped-venda do bloco i-relatorio = 1 da ESFT4006, so' que
       filtrado por nr-pedido em vez de faixa de cliente/pedido.
       ----------------------------------------------------------- */
    FOR EACH ped-venda NO-LOCK
       WHERE ped-venda.nr-pedido   = p-nr-pedido
         AND ped-venda.log-cotacao = NO,
        FIRST emitente WHERE emitente.nome-abrev = ped-venda.nome-abrev NO-LOCK:

        FOR EACH ped-item OF ped-venda NO-LOCK,
            FIRST es-ped-item-fat OF ped-item NO-LOCK,
            FIRST ITEM WHERE ITEM.it-codigo = ped-item.it-codigo NO-LOCK:

            IF NOT CAN-FIND(FIRST ord-prod
                            WHERE ord-prod.nome-abrev   = ped-item.nome-abrev
                              AND ord-prod.nr-pedido    = ped-item.nr-pedcli
                              AND ord-prod.nr-sequencia = ped-item.nr-sequencia
                              AND (ord-prod.nr-linha = 33 OR ord-prod.nr-linha = 34 OR
                                   ord-prod.nr-linha = 24 OR ord-prod.nr-linha = 23 OR
                                   ord-prod.nr-linha = 6)) THEN DO:

                FIND FIRST tt-item-falta-f
                    WHERE tt-item-falta-f.nome-abrev   = ped-item.nome-abrev
                      AND tt-item-falta-f.nr-pedcli    = ped-item.nr-pedcli
                      AND tt-item-falta-f.nr-sequencia = ped-item.nr-sequencia
                      AND tt-item-falta-f.nr-ord-prod  = 0
                      AND tt-item-falta-f.it-codigo    = ped-item.it-codigo NO-ERROR.
                IF NOT AVAILABLE tt-item-falta-f THEN DO:
                    CREATE tt-item-falta-f.
                    ASSIGN tt-item-falta-f.nome-abrev   = ped-item.nome-abrev
                           tt-item-falta-f.nr-pedcli    = ped-item.nr-pedcli
                           tt-item-falta-f.nr-sequencia = ped-item.nr-sequencia
                           tt-item-falta-f.nr-ord-prod  = 0
                           tt-item-falta-f.it-codigo    = ped-item.it-codigo
                           tt-item-falta-f.cod-estab    = ped-venda.cod-estab.
                END.

                ASSIGN tt-item-falta-f.no-ab-reppri = ped-venda.no-ab-reppri
                       tt-item-falta-f.dt-entrega   = ped-item.dt-entrega
                       tt-item-falta-f.nome-emit    = STRING(emitente.cod-emitente) + " - " + emitente.nome-emit
                       tt-item-falta-f.desc-item    = ITEM.desc-item
                       tt-item-falta-f.un           = ITEM.un
                       tt-item-falta-f.quant-orig   = tt-item-falta-f.quant-orig + ped-item.qt-pedida.

                FOR EACH es-ped-item-separ
                    WHERE es-ped-item-separ.nome-abrev   = ped-item.nome-abrev
                      AND es-ped-item-separ.nr-pedcli    = ped-item.nr-pedcli
                      AND es-ped-item-separ.nr-sequencia = ped-item.nr-sequencia
                      AND es-ped-item-separ.it-codigo    = ped-item.it-codigo NO-LOCK:
                    tt-item-falta-f.qt-separada = tt-item-falta-f.qt-separada + es-ped-item-separ.qt-separada.
                END.

                ASSIGN tt-item-falta-f.quant-saldo = tt-item-falta-f.quant-orig - tt-item-falta-f.qt-separada
                       tt-item-falta-f.perc-falta  = IF tt-item-falta-f.quant-orig <> 0
                                                      THEN tt-item-falta-f.quant-saldo / tt-item-falta-f.quant-orig
                                                      ELSE 0
                       tt-item-falta-f.peso        = item.peso-bruto * tt-item-falta-f.quant-saldo.
            END.
            ELSE DO:
                FOR EACH ord-prod
                    WHERE ord-prod.nome-abrev   = ped-item.nome-abrev
                      AND ord-prod.nr-pedido    = ped-item.nr-pedcli
                      AND ord-prod.nr-sequencia = ped-item.nr-sequencia
                      AND (ord-prod.nr-linha = 33 OR ord-prod.nr-linha = 34 OR
                           ord-prod.nr-linha = 24 OR ord-prod.nr-linha = 23 OR
                           ord-prod.nr-linha = 6) NO-LOCK,
                    FIRST b2-item-f WHERE b2-item-f.it-codigo = ord-prod.it-codigo NO-LOCK,
                    EACH reservas OF ord-prod NO-LOCK,
                    FIRST b-item-f WHERE b-item-f.it-codigo = reservas.it-codigo NO-LOCK:

                    FIND FIRST tt-item-falta-f
                        WHERE tt-item-falta-f.nome-abrev   = ped-item.nome-abrev
                          AND tt-item-falta-f.nr-pedcli    = ped-item.nr-pedcli
                          AND tt-item-falta-f.nr-sequencia = ped-item.nr-sequencia
                          AND tt-item-falta-f.nr-ord-prod  = ord-prod.nr-ord-prod
                          AND tt-item-falta-f.it-codigo    = reservas.it-codigo NO-ERROR.
                    IF NOT AVAILABLE tt-item-falta-f THEN DO:
                        CREATE tt-item-falta-f.
                        ASSIGN tt-item-falta-f.nome-abrev   = ped-item.nome-abrev
                               tt-item-falta-f.nr-pedcli    = ped-item.nr-pedcli
                               tt-item-falta-f.nr-sequencia = ped-item.nr-sequencia
                               tt-item-falta-f.nr-ord-prod  = ord-prod.nr-ord-prod
                               tt-item-falta-f.it-codigo    = reservas.it-codigo
                               tt-item-falta-f.cod-estab    = ped-venda.cod-estab.
                    END.

                    ASSIGN tt-item-falta-f.no-ab-reppri  = ped-venda.no-ab-reppri
                           tt-item-falta-f.dt-entrega    = ped-item.dt-entrega
                           tt-item-falta-f.nome-emit     = STRING(emitente.cod-emitente) + " - " + emitente.nome-emit
                           tt-item-falta-f.desc-item     = b-item-f.desc-item
                           tt-item-falta-f.un            = b-item-f.un
                           tt-item-falta-f.quant-orig    = tt-item-falta-f.quant-orig + reservas.quant-orig
                           tt-item-falta-f.qt-separada   = tt-item-falta-f.qt-separada + reservas.quant-atend
                           tt-item-falta-f.qt-ordem      = ord-prod.qt-ordem
                           tt-item-falta-f.c-situacao    = {ininc/i01in271.i 04 ord-prod.estado}
                           tt-item-falta-f.item-pai      = ord-prod.it-codigo
                           tt-item-falta-f.desc-item-pai = b2-item-f.desc-item.

                    ASSIGN tt-item-falta-f.quant-saldo = tt-item-falta-f.quant-orig - tt-item-falta-f.qt-separada
                           tt-item-falta-f.perc-falta  = IF tt-item-falta-f.quant-orig <> 0
                                                          THEN tt-item-falta-f.quant-saldo / tt-item-falta-f.quant-orig
                                                          ELSE 0
                           tt-item-falta-f.peso        = b-item-f.peso-bruto * tt-item-falta-f.quant-saldo.
                END.
            END.
        END.
    END.

    /* -----------------------------------------------------------
       2a passada: para cada item ainda faltando (quant-saldo > 0),
       monta a cascata de locais de estoque e grava as linhas de
       saida - identico ao 2o FOR EACH tt-item-falta da ESFT4006
       (o que gerava o Excel), so' que gravando em tt_falta_op /
       tt_falta_linha em vez de celulas.
       ----------------------------------------------------------- */
    FOR EACH tt-item-falta-f WHERE tt-item-falta-f.quant-saldo > 0 NO-LOCK
        BREAK BY tt-item-falta-f.nr-ord-prod
              BY tt-item-falta-f.it-codigo:

        IF FIRST-OF(tt-item-falta-f.nr-ord-prod) THEN DO:
            CREATE tt_falta_op.
            ASSIGN tt_falta_op.nr_ord_prod   = tt-item-falta-f.nr-ord-prod
                   tt_falta_op.nr_pedcli     = tt-item-falta-f.nr-pedcli
                   tt_falta_op.representante = tt-item-falta-f.no-ab-reppri
                   tt_falta_op.dt_entrega    = tt-item-falta-f.dt-entrega
                   tt_falta_op.nome_emit     = tt-item-falta-f.nome-emit
                   tt_falta_op.situacao      = tt-item-falta-f.c-situacao
                   tt_falta_op.qt_ordem      = tt-item-falta-f.qt-ordem
                   tt_falta_op.item_pai      = tt-item-falta-f.item-pai
                   tt_falta_op.desc_item_pai = tt-item-falta-f.desc-item-pai
                   tt_falta_op.codigo_barra  = IF tt-item-falta-f.nr-ord-prod = 0
                                                THEN STRING(tt-item-falta-f.nr-pedcli)
                                                ELSE STRING(tt-item-falta-f.nr-ord-prod).
        END.

        /* Observacao padrao do item: OP (+ operacao atual, se em
           split) ou Ordem de Compra vinculada - identico as linhas
           532-542 do esft4006rp.p original. */
        ASSIGN c-observacao = "".
        FOR EACH b-ord-prod-f
            WHERE b-ord-prod-f.nome-abrev   = tt-item-falta-f.nome-abrev
              AND b-ord-prod-f.nr-pedido    = tt-item-falta-f.nr-pedcli
              AND b-ord-prod-f.nr-sequencia = tt-item-falta-f.nr-sequencia
              AND b-ord-prod-f.it-codigo    = tt-item-falta-f.it-codigo NO-LOCK:
            ASSIGN c-observacao = "OP" + STRING(b-ord-prod-f.nr-ord-prod).
            FOR FIRST split-operac
                WHERE split-operac.nr-ord-prod     = b-ord-prod-f.nr-ord-prod
                  AND split-operac.ind-estado-split < 5 NO-LOCK,
                FIRST oper-ord OF split-operac NO-LOCK:
                ASSIGN c-observacao = c-observacao + "-" + oper-ord.descricao.
            END.
        END.
        FOR EACH prazo-compra
            WHERE prazo-compra.nome-abrev   = tt-item-falta-f.nome-abrev
              AND prazo-compra.pedido-clien = tt-item-falta-f.nr-pedcli
              AND prazo-compra.nr-sequencia = tt-item-falta-f.nr-sequencia
              AND prazo-compra.it-codigo    = tt-item-falta-f.it-codigo NO-LOCK,
            FIRST ordem-compra OF prazo-compra NO-LOCK,
            FIRST emitente WHERE emitente.cod-emitente = ordem-compra.cod-emitente NO-LOCK:
            ASSIGN c-observacao = "OC" + STRING(prazo-compra.numero-ordem) + "-" + emitente.nome-abrev.
        END.

        EMPTY TEMP-TABLE tt-dist-f.
        ASSIGN v-seq = 0.

        /* 1o: alocacoes previas na OP */
        FOR EACH aloca-reserva
            WHERE aloca-reserva.nr-ord-prod = tt-item-falta-f.nr-ord-prod
              AND aloca-reserva.it-codigo   = tt-item-falta-f.it-codigo NO-LOCK:
            IF aloca-reserva.quant-aloc > 0 THEN DO:
                v-seq = v-seq + 1.
                CREATE tt-dist-f.
                ASSIGN tt-dist-f.i-seq             = v-seq
                       tt-dist-f.c-local           = aloca-reserva.cod-local
                       tt-dist-f.qt-disponivel     = aloca-reserva.quant-aloc
                       tt-dist-f.c-observacao-dist = "Saldo Alocado" + (IF c-observacao <> "" THEN " | " + c-observacao ELSE "").
            END.
        END.

        /* 2o: locais fisicos nomeados */
        FOR EACH saldo-estoq
            WHERE saldo-estoq.it-codigo    = tt-item-falta-f.it-codigo
              AND saldo-estoq.cod-estab    = tt-item-falta-f.cod-estab
              AND saldo-estoq.cod-localiz <> "RESERVA_ORDEM"
              AND saldo-estoq.cod-localiz <> "SEPARACAO_PRP"
              AND saldo-estoq.cod-localiz <> "" NO-LOCK BY saldo-estoq.qtidade-atu DESC:
            v-saldo-loc = saldo-estoq.qtidade-atu - saldo-estoq.qt-alocada - saldo-estoq.qt-aloc-prod - saldo-estoq.qt-aloc-ped.
            IF v-saldo-loc > 0 THEN DO:
                IF NOT CAN-FIND(FIRST tt-dist-f WHERE tt-dist-f.c-local = saldo-estoq.cod-localiz) THEN DO:
                    v-seq = v-seq + 1.
                    CREATE tt-dist-f.
                    ASSIGN tt-dist-f.i-seq             = v-seq
                           tt-dist-f.c-local           = saldo-estoq.cod-localiz
                           tt-dist-f.qt-disponivel     = v-saldo-loc
                           tt-dist-f.c-observacao-dist = c-observacao.
                END.
            END.
        END.

        /* 3o: locais em branco */
        FOR EACH saldo-estoq
            WHERE saldo-estoq.it-codigo = tt-item-falta-f.it-codigo
              AND saldo-estoq.cod-estab = tt-item-falta-f.cod-estab
              AND saldo-estoq.cod-localiz = "" NO-LOCK BY saldo-estoq.qtidade-atu DESC:
            v-saldo-loc = saldo-estoq.qtidade-atu - saldo-estoq.qt-alocada - saldo-estoq.qt-aloc-prod - saldo-estoq.qt-aloc-ped.
            IF v-saldo-loc > 0 THEN DO:
                IF NOT CAN-FIND(FIRST tt-dist-f WHERE tt-dist-f.c-local = saldo-estoq.cod-localiz) THEN DO:
                    v-seq = v-seq + 1.
                    CREATE tt-dist-f.
                    ASSIGN tt-dist-f.i-seq             = v-seq
                           tt-dist-f.c-local           = saldo-estoq.cod-localiz
                           tt-dist-f.qt-disponivel     = v-saldo-loc
                           tt-dist-f.c-observacao-dist = c-observacao.
                END.
            END.
        END.

        /* 4o: locais de sistema (reserva/separacao) */
        FOR EACH saldo-estoq
            WHERE saldo-estoq.it-codigo = tt-item-falta-f.it-codigo
              AND saldo-estoq.cod-estab = tt-item-falta-f.cod-estab
              AND (saldo-estoq.cod-localiz = "RESERVA_ORDEM" OR saldo-estoq.cod-localiz = "SEPARACAO_PRP") NO-LOCK BY saldo-estoq.qtidade-atu DESC:
            v-saldo-loc = saldo-estoq.qtidade-atu - saldo-estoq.qt-alocada - saldo-estoq.qt-aloc-prod - saldo-estoq.qt-aloc-ped.
            IF v-saldo-loc > 0 THEN DO:
                IF NOT CAN-FIND(FIRST tt-dist-f WHERE tt-dist-f.c-local = saldo-estoq.cod-localiz) THEN DO:
                    v-seq = v-seq + 1.
                    CREATE tt-dist-f.
                    ASSIGN tt-dist-f.i-seq             = v-seq
                           tt-dist-f.c-local           = saldo-estoq.cod-localiz
                           tt-dist-f.qt-disponivel     = v-saldo-loc
                           tt-dist-f.c-observacao-dist = c-observacao.
                END.
            END.
        END.

        /* Saldo total consolidado do item (pra decidir "Atende Sim/Nao") */
        ASSIGN tt-item-falta-f.saldo-estoq = 0.
        FOR EACH saldo-estoq
            WHERE saldo-estoq.it-codigo = tt-item-falta-f.it-codigo
              AND saldo-estoq.cod-estab = tt-item-falta-f.cod-estab NO-LOCK,
            FIRST deposito OF saldo-estoq WHERE deposito.alocado NO-LOCK:
            tt-item-falta-f.saldo-estoq = tt-item-falta-f.saldo-estoq +
                MAXIMUM(0, saldo-estoq.qtidade-atu - saldo-estoq.qt-alocada - saldo-estoq.qt-aloc-prod - saldo-estoq.qt-aloc-ped).
        END.
        FOR EACH aloca-reserva
            WHERE aloca-reserva.nr-ord-prod = tt-item-falta-f.nr-ord-prod
              AND aloca-reserva.it-codigo   = tt-item-falta-f.it-codigo NO-LOCK:
            tt-item-falta-f.saldo-estoq = tt-item-falta-f.saldo-estoq + aloca-reserva.quant-aloc.
        END.
        FOR EACH ped-saldo
            WHERE ped-saldo.nome-abrev  = tt-item-falta-f.nome-abrev
              AND ped-saldo.nr-pedcli   = tt-item-falta-f.nr-pedcli
              AND ped-saldo.nr-seq-item = tt-item-falta-f.nr-sequencia
              AND ped-saldo.it-codigo   = tt-item-falta-f.it-codigo NO-LOCK:
            tt-item-falta-f.saldo-estoq = tt-item-falta-f.saldo-estoq + ped-saldo.qt-aloc-ped.
        END.

        ASSIGN v-qt-pendente = MAXIMUM(0, tt-item-falta-f.quant-saldo).

        FIND LAST tt-dist-f NO-ERROR.
        ASSIGN v-last-seq = IF AVAILABLE tt-dist-f THEN tt-dist-f.i-seq ELSE 0.

        /* Cenario A: nenhuma localizacao com saldo */
        IF v-last-seq = 0 THEN DO:
            ASSIGN v-print-loc = ""
                   v-print-qt  = v-qt-pendente
                   v-print-obs = c-observacao.
            {&GRAVA-LINHA-FALTA}
        END.
        /* Cenario B: exatamente 1 localizacao */
        ELSE IF v-last-seq = 1 THEN DO:
            FIND FIRST tt-dist-f.
            ASSIGN v-print-loc = tt-dist-f.c-local
                   v-print-qt  = v-qt-pendente
                   v-print-obs = tt-dist-f.c-observacao-dist.
            {&GRAVA-LINHA-FALTA}
        END.
        /* Cenario C: multiplas localizacoes */
        ELSE DO:
            FOR EACH tt-dist-f BY tt-dist-f.i-seq:
                IF v-qt-pendente <= 0 THEN LEAVE.

                IF tt-dist-f.i-seq = v-last-seq THEN DO:
                    ASSIGN v-print-loc = tt-dist-f.c-local
                           v-print-qt  = v-qt-pendente
                           v-print-obs = tt-dist-f.c-observacao-dist.
                    {&GRAVA-LINHA-FALTA}
                    ASSIGN v-qt-pendente = 0.
                END.
                ELSE DO:
                    ASSIGN v-qt-imprimir = MINIMUM(v-qt-pendente, tt-dist-f.qt-disponivel).
                    IF v-qt-imprimir > 0 THEN DO:
                        ASSIGN v-print-loc = tt-dist-f.c-local
                               v-print-qt  = v-qt-imprimir
                               v-print-obs = tt-dist-f.c-observacao-dist.
                        {&GRAVA-LINHA-FALTA}
                        ASSIGN v-qt-pendente = v-qt-pendente - v-qt-imprimir.
                    END.
                END.
            END.
        END.
    END.

    CREATE tt_retorno.
    ASSIGN tt_retorno.cod_erro  = 0
           tt_retorno.desc_erro = "OK".

    END. /* BLOCO-FALTAS */

    IF NOT CAN-FIND(FIRST tt_retorno) THEN DO:
        EMPTY TEMP-TABLE tt_falta_op.
        EMPTY TEMP-TABLE tt_falta_linha.
        CREATE tt_retorno.
        ASSIGN tt_retorno.cod_erro  = -1
               tt_retorno.desc_erro = "Erro inesperado ao gerar a relacao de faltas do pedido " +
                                       STRING(p-nr-pedido) + ". Contate o suporte.".
    END.
END PROCEDURE.
