/**
 * Uma linha de dados do relatório. Fica solto (Record<string, ...>) de
 * propósito, igual no AngularJS antigo (it[col.key]) — as colunas de um
 * relatório só são conhecidas em tempo de execução, via RelatorioConfig,
 * então não tem como (nem vale a pena) tipar um formato fixo aqui.
 */
export type LinhaRelatorio = Record<string, string | number | null | undefined>;

export type TipoColuna = 'texto' | 'numero' | 'badge' | 'data';

export interface ColunaConfig {
  key: string;
  label: string;
  tipo: TipoColuna;
  classe?: string;
  /** Só pra tipo 'numero' — casas decimais fixas (padrão 2 se omitido) */
  casasDecimais?: number;
  /** Texto mostrado quando o valor vier vazio/zero (padrão '-' se omitido) */
  vazioLabel?: string;
}

/** Coluna já com o estado de visibilidade juntado (o que fica no localStorage) */
export interface ColunaEstado extends ColunaConfig {
  visivel: boolean;
}

export type TipoFiltro = 'range' | 'texto' | 'data';

export interface FiltroConfig {
  key: string;
  label: string;
  tipo: TipoFiltro;
  /** Só pra tipo 'range' — outro campo da linha que também deve ser
   *  considerado na faixa De/Até (ex: nr_pedido também casando com nr_pedcli). */
  campoTambem?: string;
  /** Só pra tipo 'range' — adiciona um campo de "valores específicos"
   *  (separados por ; ou ,) que, quando preenchido, ignora a faixa De/Até. */
  permiteEspecificos?: boolean;
}

export interface CartaoDestaqueConfig {
  label: string;
  icone: string; // classe glyphicon, ex: 'glyphicon-warning-sign'
  condicao: (linha: LinhaRelatorio) => boolean;
}

/**
 * Cartão de indicador que soma um campo numérico de todas as linhas
 * filtradas (ex: valor total em aberto da carteira). Aparece junto com
 * os outros cartões de resumo no topo da tela.
 */
export interface IndicadorSomaConfig {
  /** Campo numérico da linha a somar (ex: 'vl_liq_abe') */
  campo: string;
  label: string;
  icone: string; // classe glyphicon
  /** Prefixo mostrado antes do valor formatado (ex: 'R$ ') */
  prefixo?: string;
  casasDecimais?: number;
}

/**
 * Cartão de indicador de pedidos atrasados (dt_entrega no passado).
 * Pedidos atrasados que já estão com `campoPercentualCompleto` = 100
 * (ex: % BOX já pronto) são contados à parte e DESCONTADOS do total
 * de atrasados mostrado no cartão principal — combinado que, mesmo
 * com a data vencida, um pedido já 100% coberto não é mais tratado
 * como "atrasado em aberto" pro indicador.
 */
export interface IndicadorAtrasadosConfig {
  /** Campo de data da linha usado pra comparar com hoje (ex: 'dt_entrega') */
  campoData: string;
  label: string;
  icone: string; // classe glyphicon
  /** Campo numérico 0-100 da linha (ex: 'perc_box') — atrasados com esse
   *  campo = 100 saem do total principal e viram o sub-contador "100%" */
  campoPercentualCompleto: string;
  labelPercentualCompleto?: string; // padrão: '100% cobertos'
  /** Campo numérico opcional (ex: 'vl_liq_abe') — se informado, o cartão
   *  também mostra o valor em aberto somado dos pedidos atrasados, e a
   *  aba "Atrasados" do popup de Indicadores ganha o toggle Valor/Quantidade */
  campoValor?: string;
}

/**
 * Painel de distribuição (% e quantidade) das linhas filtradas, agrupadas
 * por um campo categórico (ex: unidade_negocio -> Armazenagem, Proteína
 * Animal, Peças de Reposição...). Estilo "dashboard" simples, sem
 * depender de biblioteca de gráficos.
 */
export interface PainelDistribuicaoConfig {
  titulo: string;
  /** Campo categórico da linha usado pra agrupar (ex: 'unidade_negocio') */
  campo: string;
  /** Texto mostrado quando o valor do campo vier vazio (padrão 'Não informado') */
  vazioLabel?: string;
  /** Campo numérico opcional (ex: 'vl_liq_abe') — se informado, mostra
   *  também o valor somado de cada grupo, além da quantidade/percentual */
  campoValor?: string;
}

/**
 * Detalhe expansível ao clicar numa linha — mostra uma sub-tabela com
 * registros filhos que já vieram junto no mesmo retorno da API (outra
 * temp-table, ex: tt_item), ligados por uma chave em comum com a linha
 * principal (ex: nr_pedido). Opcional — só configura se o relatório
 * precisar disso.
 */
export interface DetalheConfig {
  /** Campo presente tanto na linha principal quanto na linha de detalhe */
  campoChave: string;
  /** Nome do campo na resposta que traz o array de detalhe (ex: 'tt_item') */
  campoRespostaDetalhe: string;
  titulo: string;
  colunas: ColunaConfig[];
  /** Abas de filtro opcionais dentro do modal (ex: Todos / Faltando / Atendido) */
  filtroSituacao?: {
    campo: string;
    opcoes: Array<{ valor: string; label: string }>;
  };
  /**
   * Sub-filtro extra que só aparece quando uma opção específica de
   * `filtroSituacao` está ativa (ex: dentro de "Faltando", filtrar
   * pelas que têm ou não saldo disponível suficiente pra cobrir a
   * quantidade faltante). Compara dois campos numéricos da própria
   * linha de detalhe (ex: qt_falta x saldo_disponivel_item).
   */
  filtroSaldo?: {
    /** Valor de `filtroSituacao.opcoes` que precisa estar selecionado
     *  pra este sub-filtro aparecer (ex: 'Faltando') */
    situacaoAtivadora: string;
    /** Campo numérico com a quantidade faltante (ex: 'qt_falta') */
    campoFalta: string;
    /** Campo numérico com o saldo disponível (ex: 'saldo_disponivel_item') */
    campoSaldo: string;
  };
  /**
   * Filtro de texto livre dentro do modal, sobre um campo específico
   * (pode ser de `colunas` OU de `colunasExpandidas` — ex: grupo de
   * máquina, que só aparece expandido). Casa por "contém",
   * case-insensitive.
   */
  filtroColuna?: {
    campo: string;
    label: string;
    placeholder?: string;
  };
  /**
   * Key da coluna (ex: 'it_codigo') que, ao ser clicada, busca e abre o
   * desenho/imagem do item (mesmo endpoint api_buscador_item usado no
   * relatorio-prp / Saldo-Reposição).
   */
  campoDesenho?: string;
  /** Itens por página dentro do modal (padrão 15 se omitido) */
  itensPorPagina?: number;
  /**
   * Colunas extras que NÃO aparecem na tabela do modal — só ficam
   * visíveis quando o usuário expande uma linha (clica pra abrir um
   * painel abaixo dela). Útil pra informação secundária que não
   * precisa de coluna própria o tempo todo (ex: OP/grupo de máquina
   * de um item faltante). Se omitido, as linhas do modal não são
   * expansíveis.
   */
  colunasExpandidas?: ColunaConfig[];
  /**
   * Dados extras carregados em SEGUNDO PLANO, depois da listagem
   * principal já ter aparecido na tela — pra informação que é cara
   * de calcular no backend e não deve travar o carregamento inicial
   * (ex: origem de atendimento/OP de cada item faltante). O front
   * chama esse endpoint logo após a listagem principal responder e
   * mescla o resultado nos itens de detalhe já carregados, casando
   * pelas colunas de `chaves`.
   */
  origemAssincrona?: {
    /** Endpoint dentro da mesma apiBaseUrl (ex: 'origem-atendimento/') */
    endpoint: string;
    /** Nome do campo na resposta que traz o array de linhas extras */
    campoResposta: string;
    /** Colunas que identificam a linha, usadas pra mesclar com os
     *  itens de detalhe já carregados (ex: ['nr_pedido', 'it_codigo']) */
    chaves: string[];
    /** Mensagem mostrada no modal enquanto a busca não voltou */
    mensagemCarregando: string;
  };
}

/**
 * =========================================================================
 * CONFIG — é isto que você preenche pra cada relatório novo. Equivalente
 * direto ao objeto CONFIG que ficava no topo do relatorio.ctrl.js (AngularJS).
 * =========================================================================
 */
export interface RelatorioConfig {
  /** Identificador curto e ÚNICO — usado na chave do localStorage das colunas */
  appId: string;

  tituloPagina: string;
  subtituloPagina: string;
  tituloExcel: string;

  /** Base da URL do programa ABL publicado no Datasul, ex:
   *  `${window.location.origin}/api/cep/v1/api_NOME_DO_RELATORIO/` */
  apiBaseUrl: string;
  /** Endpoint do RP dentro da base acima (mesmo padrão do .p: pi-listar -> 'listar/') */
  endpointListar: string;
  /** Nome do campo na resposta que traz o array de linhas (ex: 'tt_linha') */
  campoRespostaLista: string;

  colunas: ColunaConfig[];
  filtros: FiltroConfig[];

  /** Terceiro cartão de resumo, opcional (era "Abaixo do mínimo" no Saldo/Reposição) */
  cartaoDestaque?: CartaoDestaqueConfig;

  /** Cartão(ões) extra de soma de um campo numérico (ex: valor total em aberto) */
  indicadoresSoma?: IndicadorSomaConfig[];

  /** Cartão de pedidos atrasados, opcional (ver IndicadorAtrasadosConfig) */
  indicadorAtrasados?: IndicadorAtrasadosConfig;

  /** Painel de distribuição por categoria, opcional (dashboard de %/qtd/valor) */
  painelDistribuicao?: PainelDistribuicaoConfig;

  /** Coluna usada pra ordenação inicial da tabela — se omitido, usa colunas[0].key */
  campoOrdenacaoInicial?: string;

  /** Detalhe expansível ao clicar na linha, opcional */
  detalhe?: DetalheConfig;
}

/** Envelope de retorno padrão do RP ABL (tt_retorno, igual em todos os relatórios) */
export interface RespostaTotvs {
  tt_retorno?: Array<{ cod_erro: number; desc_erro: string; qtd_itens?: number }>;
  [campoLista: string]: unknown;
}

export interface FiltroRelatorio {
  [chave: string]: string;
}

export function filtroVazio(filtros: FiltroConfig[]): FiltroRelatorio {
  const f: FiltroRelatorio = {};
  for (const cfg of filtros) {
    if (cfg.tipo === 'range' || cfg.tipo === 'data') {
      f[cfg.key + '_de'] = '';
      f[cfg.key + '_ate'] = '';
      if (cfg.permiteEspecificos) f[cfg.key + '_especificos'] = '';
    } else {
      f[cfg.key] = '';
    }
  }
  return f;
}
