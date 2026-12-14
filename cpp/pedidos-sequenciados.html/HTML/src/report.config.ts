import type { RelatorioConfig } from './report/report.models';

/* =========================================================================
   CONFIG - É AQUI QUE VOCÊ MEXE PRA CADA RELATÓRIO NOVO.
   Mesmo objeto que já era o CONFIG do relatorio.ctrl.js (AngularJS) e o
   report.config.ts (Angular) — só o jeito de escrever mudou de framework,
   o formato é o mesmo.
   ========================================================================= */
export const REPORT_CONFIG: RelatorioConfig = {
  appId: 'pedidos_sequenciados',

  tituloPagina: 'Carteira de Pedidos - 150 Plus',
  subtituloPagina: '',
  tituloExcel: 'RELATÓRIO DE PEDIDOS SEQUENCIADOS',

  apiBaseUrl: `${window.location.origin}/api/cpp/v1/api_pedidos_sequenciados/`,
  endpointListar: 'listar/',
  campoRespostaLista: 'tt_linha',
  campoOrdenacaoInicial: 'dt_entrega',

  colunas: [
    { key: 'nr_pedido',          label: 'Pedido',            tipo: 'texto', classe: 'td-code' },
    { key: 'nr_pedcli',          label: 'Ped. Cliente',      tipo: 'texto' },
    { key: 'cod_emitente',       label: 'Cód. Cliente',      tipo: 'texto' },
    { key: 'nome_abrev',         label: 'Cliente',           tipo: 'texto' },
    { key: 'nome_emitente',      label: 'Razão Social',      tipo: 'texto' },
    { key: 'representante',      label: 'Representante',     tipo: 'texto' },
    { key: 'cod_estabel',        label: 'Estab.',            tipo: 'texto' },
    { key: 'dt_implant',         label: 'Implantação',       tipo: 'data' },
    { key: 'dt_entorig',         label: 'Entr. Orig.',       tipo: 'data' },
    { key: 'dt_entrega',         label: 'Entrega',           tipo: 'data' },
    { key: 'tp_pedido',          label: 'TP',                tipo: 'texto' },
    { key: 'unidade_negocio',    label: 'Unidade Negócio',   tipo: 'texto' },
    { key: 'cod_priori',         label: 'Prioridade',        tipo: 'numero', casasDecimais: 0 },
    { key: 'vl_tot_ped',         label: 'Valor Pedido',      tipo: 'numero' },
    { key: 'vl_liq_abe',         label: 'Valor Aberto',      tipo: 'numero' },
    { key: 'situacao_pedido',    label: 'Situação',          tipo: 'badge' },
    { key: 'valor_box',          label: 'BOX',                tipo: 'numero' },
    { key: 'perc_box',           label: '% BOX',              tipo: 'numero' },
    { key: 'cubagem',            label: 'Cubagem (m³)',       tipo: 'numero' },
    { key: 'peso_bruto',         label: 'Peso Bruto (KG)',    tipo: 'numero' },
    { key: 'situacao_embarque',  label: 'Situação Embarque',  tipo: 'badge' },
    { key: 'saldo_disponivel',   label: 'Saldo Disponível',   tipo: 'badge' }
  ],

  filtros: [
    { key: 'nr_pedido',         label: 'Pedido',           tipo: 'range', campoTambem: 'nr_pedcli', permiteEspecificos: true },
    { key: 'nome_abrev',        label: 'Cliente',          tipo: 'texto' },
    { key: 'representante',     label: 'Representante',    tipo: 'texto' },
    { key: 'dt_entrega',        label: 'Data Entrega',     tipo: 'data' }
  ],

  cartaoDestaque: {
    label: 'Saldo disponível para atender',
    icone: 'glyphicon-ok-sign',
    condicao: (it) => it['saldo_disponivel'] === 'Sim'
  },

  indicadoresSoma: [
    { campo: 'vl_liq_abe', label: 'Valor Total em Aberto', icone: 'glyphicon-usd', prefixo: 'R$ ' },
    { campo: 'valor_box', label: 'Valor Total do Box', icone: 'glyphicon-inbox', prefixo: 'R$ ' }
  ],

  indicadorAtrasados: {
    campoData: 'dt_entrega',
    label: 'Pedidos Atrasados',
    icone: 'glyphicon-time',
    campoPercentualCompleto: 'perc_box',
    labelPercentualCompleto: '100% Box',
    campoValor: 'vl_liq_abe'
  },

  painelDistribuicao: {
    titulo: 'Distribuição por Unidade de Negócio',
    campo: 'unidade_negocio',
    vazioLabel: 'Não classificado',
    campoValor: 'vl_liq_abe'
  },

  detalhe: {
    campoChave: 'nr_pedido',
    campoRespostaDetalhe: 'tt_item',
    titulo: 'Itens do pedido',
    itensPorPagina: 15,
    campoDesenho: 'it_codigo',
    colunas: [
      { key: 'it_codigo',              label: 'Item',            tipo: 'texto', classe: 'td-code' },
      { key: 'desc_item',              label: 'Descrição',       tipo: 'texto' },
      { key: 'situacao_item',          label: 'Situação',        tipo: 'badge' },
      { key: 'qt_falta',               label: 'Qtd. Faltando',   tipo: 'numero' },
      // Saldo Total = normal + PRP somados, sempre exibido. Saldo PRP só
      // vem preenchido quando o pedido é de um tp-pedido que usa o PRP
      // (ver pi-usa-deposito-prp no backend) — é ELE (não o total) que
      // decide o Sim/Não desses pedidos.
      { key: 'saldo_disponivel_item',  label: 'Saldo Total Disponível', tipo: 'numero' },
      { key: 'saldo_disponivel_prp',   label: 'Saldo Disponível PRP',   tipo: 'numero' }
    ],
    // Expande a linha do item pra mostrar de onde vem o atendimento
    // da falta: OP já vinculada ao pedido, saldo em estoque, ou OP
    // iniciada disponível do mesmo item (ver api_pedidos_sequenciadosrp.p).
    colunasExpandidas: [
      { key: 'origem_atendimento',     label: 'Origem',          tipo: 'badge', vazioLabel: 'Aguardando OP' },
      { key: 'nr_ord_produ',           label: 'OP',              tipo: 'texto', vazioLabel: 'Sem OP' },
      { key: 'estado_ordem',           label: 'Estado OP',       tipo: 'texto', vazioLabel: 'Sem OP' },
      { key: 'grupo_maquina',          label: 'Grupo Máquina',   tipo: 'texto', vazioLabel: 'Sem OP' },
      // Tempos da operação atual da OP (oper-ord.tempo-prepar/tempo-homem/tempo-maquin)
      { key: 'tempo_preparacao',       label: 'Tempo Preparação', tipo: 'numero', vazioLabel: 'Não Informado' },
      { key: 'tempo_homem',            label: 'Tempo Homem',      tipo: 'numero', vazioLabel: 'Não Informado' },
      { key: 'tempo_maquina',          label: 'Tempo Máquina',    tipo: 'numero', vazioLabel: 'Não Informado' },
      // Além da OP acima (do próprio item, quando existe), o item também
      // pode estar reservado como matéria-prima de uma OP de outro item
      // (item pai) do mesmo pedido — só vem preenchido quando isso ocorre.
      { key: 'nr_ord_produ_comp',      label: 'Também Reservado em OP', tipo: 'texto' },
      { key: 'desc_item_pai',          label: 'Item Pai da OP',   tipo: 'texto' }
    ],
    // Origem/OP é cara de calcular (varre Ordem de Produção/Operação) —
    // roda num endpoint separado, chamado só depois que a listagem
    // principal já apareceu na tela, e mescla o resultado por chave.
    origemAssincrona: {
      endpoint: 'origem-atendimento/',
      campoResposta: 'tt_origem_item',
      chaves: ['nr_pedido', 'it_codigo'],
      mensagemCarregando: 'Buscando origem de atendimento (OP)...'
    },
    filtroSituacao: {
      campo: 'situacao_item',
      opcoes: [
        { valor: 'Faltando', label: 'Faltando' },
        { valor: 'Atendido', label: 'Atendido' }
      ]
    },
    // Dentro da aba "Faltando", permite refinar entre as que já tem
    // saldo disponível suficiente pra cobrir a falta e as que não tem.
    filtroSaldo: {
      situacaoAtivadora: 'Faltando',
      campoFalta: 'qt_falta',
      // Não é o "Saldo Total Disponível" (informativo) — é o valor que
      // realmente decide o Sim/Não do pedido (PRP-only pra pedido PRP,
      // normal-only pros demais). Ver saldo_disponivel_decisao no backend.
      campoSaldo: 'saldo_disponivel_decisao'
    },
    // Filtro por grupo de máquina — o campo só é preenchido depois que
    // origemAssincrona volta, então fica desabilitado enquanto carrega.
    filtroColuna: {
      campo: 'grupo_maquina',
      label: 'Grupo Máquina',
      placeholder: 'Filtrar por grupo de máquina...'
    }
  }
};
