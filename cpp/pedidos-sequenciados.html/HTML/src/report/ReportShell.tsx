import { useEffect, useMemo, useState } from 'react';
import { postTotvs } from '../core/totvsApi';
import { buscarDesenhoItem } from '../core/desenhoApi';
import { useUiState } from '../core/uiState';
import { numberBr, numberCompactoBr } from '../shared/numberBr';
import { dateBr } from '../shared/dateBr';
import { useColunasSortable } from '../shared/useColunasSortable';
import { carregarColunas, salvarColunas } from './colunasPersistidas';
import { exportarExcel } from './exportExcel';
// "Imprimir Faltas" (porte da ESFT4006) DESATIVADO - decisão de negócio
// de não seguir com essa geração no navegador; time pediu pra manter o
// código comentado (não apagar) caso a decisão seja revista depois.
// Ver o restante do "IMPRIMIR FALTAS" comentado mais abaixo, dentro de
// ModalDetalhe.
// import { gerarExcelFaltas } from './faltasExcel';
// import type { FaltaLinha, FaltaOp } from './faltasExcel';
import { filtroVazio } from './report.models';
import { DonutChart } from './DonutChart';
import type {
  ColunaConfig, ColunaEstado, DetalheConfig, FiltroConfig, FiltroRelatorio,
  LinhaRelatorio, RelatorioConfig, RespostaTotvs
} from './report.models';
import './ReportShell.css';

/**
 * Componente 100% genérico — não conhece nenhum relatório específico.
 * Tudo que varia entre relatórios entra pela prop `config`. Pra criar um
 * relatório novo, você NÃO mexe neste arquivo — só escreve um novo
 * report.config.ts (veja App.tsx).
 */
export function ReportShell({ config }: { config: RelatorioConfig }) {
  const ui = useUiState();

  const [itens, setItens] = useState<LinhaRelatorio[]>([]);
  const [itensDetalhe, setItensDetalhe] = useState<LinhaRelatorio[]>([]);
  const [modalChave, setModalChave] = useState<string | number | null>(null);
  const [ultimaAtualizacao, setUltimaAtualizacao] = useState<Date | null>(null);
  // Dados extras (ex: origem/OP de cada item faltante) que chegam DEPOIS
  // da listagem principal, num segundo pedido em background — ver
  // config.detalhe.origemAssincrona e buscarOrigemAssincrona() abaixo.
  const [origemCarregando, setOrigemCarregando] = useState(false);

  const [filtroAberto, setFiltroAberto] = useState(false);
  const [colunasAberto, setColunasAberto] = useState(false);
  const [mostrarApenasDestaque, setMostrarApenasDestaque] = useState(false);
  // Painel de indicadores (distribuição por categoria) abre em popup, sem
  // sair da tela da tabela — só o gráfico é "extra", os totais principais
  // (valor em aberto etc.) já ficam sempre visíveis nos cartões do topo.
  const [indicadoresAberto, setIndicadoresAberto] = useState(false);
  // Categoria selecionada clicando na legenda do popup (ex: "PECAS DE
  // REPOSICAO") — filtra a tabela e os cartões só pra ela. null = sem filtro.
  const [filtroCategoria, setFiltroCategoria] = useState<string | null>(null);
  // Modo de cálculo do % mostrado no popup de indicadores: por padrão, se o
  // relatório tiver um campo de valor configurado (ex: vl_liq_abe), o % é
  // sobre o valor da carteira de cada categoria; senão cai pra quantidade de
  // pedidos. O usuário pode alternar pelo botão dentro do popup sem perder
  // o que já existia (distribuição por quantidade continua disponível).
  const [modoIndicador, setModoIndicador] = useState<'valor' | 'quantidade'>(
    () => (config.painelDistribuicao?.campoValor ? 'valor' : 'quantidade')
  );
  // Aba ativa dentro do popup de Indicadores: distribuição normal (donut)
  // ou "Atrasados" (quanto de cada segmento está atrasado). O cartão de
  // Pedidos Atrasados abre o mesmo popup já nessa segunda aba.
  const [abaIndicador, setAbaIndicador] = useState<'distribuicao' | 'atraso'>('distribuicao');

  // Filtro "estilo Excel" por coluna — clica no funil do cabeçalho e marca
  // quais valores daquela coluna quer ver. Cada entrada do map é o Set dos
  // valores (formatados como string) MARCADOS; coluna sem entrada = sem
  // filtro (mostra tudo).
  const [filtrosColuna, setFiltrosColuna] = useState<Record<string, Set<string>>>({});
  const [popoverColuna, setPopoverColuna] = useState<{ key: string; top: number; left: number } | null>(null);
  const [rascunhoColunaSelecao, setRascunhoColunaSelecao] = useState<Set<string>>(new Set());
  const [buscaColuna, setBuscaColuna] = useState('');

  const [filtro, setFiltro] = useState<FiltroRelatorio>(() => filtroVazio(config.filtros));
  const [filtroRascunho, setFiltroRascunho] = useState<FiltroRelatorio>(() => filtroVazio(config.filtros));

  const [colunas, setColunas] = useState<ColunaEstado[]>(() => carregarColunas(config.appId, config.colunas));
  const [ordenacao, setOrdenacao] = useState<{ campo: string; direcao: 'asc' | 'desc' }>({
    campo: config.campoOrdenacaoInicial || config.colunas[0].key,
    direcao: 'asc'
  });

  // =========================================================
  // DERIVADOS
  // =========================================================
  const colunasVisiveis = useMemo(() => colunas.filter(c => c.visivel), [colunas]);
  const qtdColunasVisiveis = colunasVisiveis.length;

  const temFiltroAtivo = useMemo(() => Object.values(filtro).some(v => !!v), [filtro]);

  const linhasFiltradas = useMemo(
    () => itens.filter(it => linhaPassaFiltro(it, filtro, config.filtros)),
    [itens, filtro, config.filtros]
  );

  // Categoria (ex: unidade_negocio) escolhida clicando na legenda do popup
  // de Indicadores — funciona como um filtro a mais, por cima dos filtros
  // normais. Fica de fora de `distribuicao` de propósito: o popup precisa
  // continuar mostrando a quebra completa (todas as categorias) mesmo com
  // um filtro de categoria já ativo, senão o usuário não consegue trocar
  // de categoria sem antes limpar o filtro.
  const linhasComCategoria = useMemo(() => {
    const cfg = config.painelDistribuicao;
    if (!filtroCategoria || !cfg) return linhasFiltradas;
    const vazioLabel = cfg.vazioLabel || 'Não informado';
    return linhasFiltradas.filter(it => (String(it[cfg.campo] ?? '').trim() || vazioLabel) === filtroCategoria);
  }, [linhasFiltradas, filtroCategoria, config.painelDistribuicao]);

  // Filtros "estilo Excel" marcados nos cabeçalhos das colunas — por cima
  // da categoria, igual um AND de mais uma condição.
  const linhasComColunas = useMemo(
    () => linhasComCategoria.filter(it => linhaPassaFiltrosColuna(it, filtrosColuna)),
    [linhasComCategoria, filtrosColuna]
  );

  const qtdLinhasListadas = linhasComColunas.length;

  const qtdDestaque = useMemo(() => {
    if (!config.cartaoDestaque) return 0;
    return linhasComColunas.filter(config.cartaoDestaque.condicao).length;
  }, [linhasComColunas, config.cartaoDestaque]);

  // Pedidos atrasados (dt_entrega no passado) — os que já estão com
  // campoPercentualCompleto (ex: perc_box) = 100 saem do total principal
  // e viram o sub-contador "100%" (ver IndicadorAtrasadosConfig).
  const indicadorAtrasados = useMemo(() => {
    const cfg = config.indicadorAtrasados;
    if (!cfg) return null;
    // Compara só a parte "yyyy-mm-dd", igual linhaPassaFiltro — o valor
    // vindo do TOTVS pode trazer hora junto (ex: "...T00:00:00").
    const hojeIso = new Date().toISOString().slice(0, 10);
    const atrasados = linhasComColunas.filter(it => String(it[cfg.campoData] ?? '').slice(0, 10) < hojeIso);
    const emAtraso = atrasados.filter(it => Number(it[cfg.campoPercentualCompleto]) !== 100);
    const qtd100 = atrasados.length - emAtraso.length;
    const valorSemBox = cfg.campoValor
      ? emAtraso.reduce((soma, it) => soma + (Number(it[cfg.campoValor!]) || 0), 0)
      : null;
    return { qtdBruto: atrasados.length, qtdSemBox: emAtraso.length, qtd100, valorSemBox };
  }, [linhasComColunas, config.indicadorAtrasados]);

  // Cartões de soma (ex: valor total em aberto da carteira filtrada)
  const somasIndicadores = useMemo(() => {
    if (!config.indicadoresSoma) return [];
    return config.indicadoresSoma.map(ind => ({
      config: ind,
      total: linhasComColunas.reduce((soma, it) => soma + (Number(it[ind.campo]) || 0), 0)
    }));
  }, [linhasComColunas, config.indicadoresSoma]);

  // Distribuição por categoria (ex: unidade_negocio) — qtd, % e, se
  // configurado, valor somado de cada grupo, ordenado do maior pro menor.
  // Calculada sempre em cima de `linhasFiltradas` (SEM o filtro de
  // categoria) — ver comentário de linhasComCategoria acima.
  const distribuicao = useMemo(() => {
    const cfg = config.painelDistribuicao;
    if (!cfg) return [];
    const vazioLabel = cfg.vazioLabel || 'Não informado';
    const mapa = new Map<string, { qtd: number; valor: number }>();
    for (const it of linhasFiltradas) {
      const chave = String(it[cfg.campo] ?? '').trim() || vazioLabel;
      const atual = mapa.get(chave) || { qtd: 0, valor: 0 };
      atual.qtd += 1;
      if (cfg.campoValor) atual.valor += Number(it[cfg.campoValor]) || 0;
      mapa.set(chave, atual);
    }
    const total = linhasFiltradas.length || 1;
    const totalValor = Array.from(mapa.values()).reduce((soma, v) => soma + v.valor, 0) || 1;
    return Array.from(mapa.entries())
      .map(([label, v]) => ({
        label,
        qtd: v.qtd,
        valor: v.valor,
        percentual: (v.qtd / total) * 100,
        percentualValor: (v.valor / totalValor) * 100
      }))
      .sort((a, b) => b.qtd - a.qtd);
  }, [linhasFiltradas, config.painelDistribuicao]);

  // Quanto de cada segmento (ex: unidade_negocio) está atrasado — mesma
  // definição de "atrasado" do cartão/config.indicadorAtrasados (dt no
  // passado, descontando os já 100% cobertos), só que quebrado por
  // categoria em vez de um total único. Alimenta a aba "Atrasados" do
  // popup de Indicadores.
  const distribuicaoAtraso = useMemo(() => {
    const cfgDist = config.painelDistribuicao;
    const cfgAtraso = config.indicadorAtrasados;
    if (!cfgDist || !cfgAtraso) return [];
    const vazioLabel = cfgDist.vazioLabel || 'Não informado';
    const hojeIso = new Date().toISOString().slice(0, 10);
    const mapa = new Map<string, { qtdTotal: number; qtdAtrasado: number; valorAtrasado: number }>();
    for (const it of linhasFiltradas) {
      const chave = String(it[cfgDist.campo] ?? '').trim() || vazioLabel;
      const atual = mapa.get(chave) || { qtdTotal: 0, qtdAtrasado: 0, valorAtrasado: 0 };
      atual.qtdTotal += 1;
      const emAtraso = String(it[cfgAtraso.campoData] ?? '').slice(0, 10) < hojeIso
        && Number(it[cfgAtraso.campoPercentualCompleto]) !== 100;
      if (emAtraso) {
        atual.qtdAtrasado += 1;
        if (cfgAtraso.campoValor) atual.valorAtrasado += Number(it[cfgAtraso.campoValor]) || 0;
      }
      mapa.set(chave, atual);
    }
    const totalAtrasado = Array.from(mapa.values()).reduce((soma, v) => soma + v.qtdAtrasado, 0) || 1;
    const totalValorAtrasado = Array.from(mapa.values()).reduce((soma, v) => soma + v.valorAtrasado, 0) || 1;
    return Array.from(mapa.entries())
      .map(([label, v]) => ({
        label,
        qtdTotal: v.qtdTotal,
        qtdAtrasado: v.qtdAtrasado,
        valorAtrasado: v.valorAtrasado,
        // % do segmento que está atrasado (ex: 40% da Armazenagem atrasada) —
        // vai na legenda como métrica secundária.
        percentualAtraso: v.qtdTotal ? (v.qtdAtrasado / v.qtdTotal) * 100 : 0,
        // % que este segmento representa dentro do total de atrasados —
        // é essa fatia que alimenta o donut, pra somar 100% igual o outro.
        // Tem uma versão por quantidade e uma por valor (toggle na aba).
        percentualDoTotalAtrasado: (v.qtdAtrasado / totalAtrasado) * 100,
        percentualDoTotalAtrasadoValor: (v.valorAtrasado / totalValorAtrasado) * 100
      }))
      .sort((a, b) => b.qtdAtrasado - a.qtdAtrasado);
  }, [linhasFiltradas, config.painelDistribuicao, config.indicadorAtrasados]);

  const linhasExibidas = useMemo(() => {
    let base = linhasComColunas;
    if (mostrarApenasDestaque && config.cartaoDestaque) base = base.filter(config.cartaoDestaque.condicao);
    return ordenarLista(base, ordenacao);
  }, [linhasComColunas, mostrarApenasDestaque, config.cartaoDestaque, ordenacao]);

  // Opções disponíveis pro popover de filtro de coluna aberto no momento —
  // calculadas em cima de linhasComCategoria, considerando os filtros de
  // TODAS as OUTRAS colunas (não a que está sendo editada), pra dar aquele
  // efeito "em cascata" do Excel: os valores oferecidos vão se ajustando
  // conforme outros filtros de coluna já aplicados.
  const opcoesColunaPopover = useMemo(() => {
    if (!popoverColuna) return [];
    const col = colunas.find(c => c.key === popoverColuna.key);
    if (!col) return [];
    const mapa = new Map<string, number>();
    for (const it of linhasComCategoria) {
      if (!linhaPassaFiltrosColuna(it, filtrosColuna, col.key)) continue;
      const raw = String(it[col.key] ?? '');
      mapa.set(raw, (mapa.get(raw) || 0) + 1);
    }
    return Array.from(mapa.entries())
      .map(([raw, qtd]) => ({ raw, qtd, label: valorFormatadoColuna(col, raw) }))
      .sort((a, b) => a.label.localeCompare(b.label, 'pt-BR', { numeric: true }));
  }, [popoverColuna, colunas, linhasComCategoria, filtrosColuna]);

  function linhaDestaque(it: LinhaRelatorio): boolean {
    return !!(config.cartaoDestaque && config.cartaoDestaque.condicao(it));
  }

  function abrirModalDetalhe(chave: string | number): void {
    setModalChave(chave);
  }

  function fecharModalDetalhe(): void {
    setModalChave(null);
  }

  // =========================================================
  // FILTRO "ESTILO EXCEL" POR COLUNA (funil no cabeçalho)
  // =========================================================
  function abrirFiltroColuna(col: ColunaEstado, elemento: HTMLElement): void {
    const rect = elemento.getBoundingClientRect();
    setPopoverColuna({ key: col.key, top: rect.bottom + 6, left: rect.left });
    setBuscaColuna('');

    const existente = filtrosColuna[col.key];
    if (existente) {
      setRascunhoColunaSelecao(new Set(existente));
      return;
    }
    // Sem filtro ainda pra essa coluna: começa com tudo marcado (mesmo
    // comportamento do Excel ao abrir o filtro pela primeira vez).
    const disponiveis = new Set<string>();
    for (const it of linhasComCategoria) {
      if (!linhaPassaFiltrosColuna(it, filtrosColuna, col.key)) continue;
      disponiveis.add(String(it[col.key] ?? ''));
    }
    setRascunhoColunaSelecao(disponiveis);
  }

  function fecharPopoverColuna(): void {
    setPopoverColuna(null);
  }

  function alternarOpcaoColuna(raw: string): void {
    setRascunhoColunaSelecao(atual => {
      const copia = new Set(atual);
      if (copia.has(raw)) copia.delete(raw); else copia.add(raw);
      return copia;
    });
  }

  function selecionarTodasOpcoesColuna(): void {
    setRascunhoColunaSelecao(new Set(opcoesColunaPopover.map(o => o.raw)));
  }

  function limparSelecaoOpcoesColuna(): void {
    setRascunhoColunaSelecao(new Set());
  }

  function aplicarFiltroColuna(): void {
    if (!popoverColuna) return;
    const key = popoverColuna.key;
    const totalDisponivel = opcoesColunaPopover.length;
    setFiltrosColuna(atual => {
      const copia = { ...atual };
      // Tudo marcado == equivalente a não ter filtro nenhum na coluna.
      if (rascunhoColunaSelecao.size >= totalDisponivel) delete copia[key];
      else copia[key] = new Set(rascunhoColunaSelecao);
      return copia;
    });
    setPopoverColuna(null);
  }

  function limparFiltroColuna(key: string): void {
    setFiltrosColuna(atual => {
      const copia = { ...atual };
      delete copia[key];
      return copia;
    });
    setPopoverColuna(null);
  }

  function limparTodosFiltrosColuna(): void {
    setFiltrosColuna({});
  }

  const colunasSortableRef = useColunasSortable((de, para) => {
    setColunas(lista => {
      const copia = [...lista];
      const [movida] = copia.splice(de, 1);
      copia.splice(para, 0, movida);
      salvarColunas(config.appId, copia);
      return copia;
    });
  }, colunasAberto);

  // =========================================================
  // BUSCAR / INICIALIZAÇÃO
  // =========================================================
  async function buscar() {
    ui.mostrarLoading('Consultando...');
    try {
      const dados = await postTotvs<RespostaTotvs>(config.apiBaseUrl, config.endpointListar);
      ui.ocultarLoading();

      const retorno = dados.tt_retorno?.[0];
      if (retorno && retorno.cod_erro !== 0) {
        ui.mostrarModal(retorno.desc_erro || 'Erro ao consultar os dados.', true);
        return;
      }

      setItens((dados[config.campoRespostaLista] as LinhaRelatorio[]) || []);
      if (config.detalhe) {
        setItensDetalhe((dados[config.detalhe.campoRespostaDetalhe] as LinhaRelatorio[]) || []);
      }
      setUltimaAtualizacao(new Date());

      // Dispara em segundo plano, sem travar a listagem principal que
      // já apareceu na tela — falha aqui não afeta o resto do relatório,
      // só deixa as colunas de origem/OP em branco.
      if (config.detalhe?.origemAssincrona) buscarOrigemAssincrona();
    } catch {
      ui.ocultarLoading();
      ui.mostrarModal('Não foi possível consultar os dados. Tente novamente.', true);
    }
  }

  async function buscarOrigemAssincrona(): Promise<void> {
    const cfg = config.detalhe?.origemAssincrona;
    if (!cfg) return;
    setOrigemCarregando(true);
    try {
      const dados = await postTotvs<RespostaTotvs>(config.apiBaseUrl, cfg.endpoint);
      const extras = (dados[cfg.campoResposta] as LinhaRelatorio[]) || [];
      if (extras.length) {
        setItensDetalhe(atual => mesclarPorChave(atual, extras, cfg.chaves));
      }
    } catch {
      // Falha silenciosa — a listagem principal ja' esta' na tela, so' as
      // colunas de origem/OP ficam com o valor "vazio" padrao (ex: "Sem OP").
    } finally {
      setOrigemCarregando(false);
    }
  }

  useEffect(() => {
    const pai = window.parent as any;
    if (pai?.controller?.loadedModules) {
      pai.controller.addModule(window.location.href, config.tituloPagina);
    }
    buscar();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []); // roda só na montagem — se o config mudasse em runtime precisaria repensar, mas cada app tem 1 config fixo

  // =========================================================
  // ORDENAÇÃO / FILTRO / COLUNAS / EXPORTAR
  // =========================================================
  function ordenarPor(campo: string): void {
    setOrdenacao(atual =>
      atual.campo === campo
        ? { campo, direcao: atual.direcao === 'asc' ? 'desc' : 'asc' }
        : { campo, direcao: 'asc' }
    );
  }

  // Atualiza um campo por vez, sempre a partir do estado mais atual do
  // React (forma funcional do setState) — nunca de uma cópia capturada
  // em fechamento (closure), que é o que causava campos se sobrescrevendo
  // quando duas mudanças aconteciam muito próximas no tempo (batching).
  function onFiltroRascunhoChange(chave: string, valor: string): void {
    setFiltroRascunho(prev => ({ ...prev, [chave]: valor }));
  }

  function toggleFiltro(): void {
    if (!filtroAberto) setFiltroRascunho(filtro);
    setFiltroAberto(a => !a);
  }

  function aplicarFiltro(): void {
    setFiltro(filtroRascunho);
    setFiltroAberto(false);
  }

  function limparFiltro(): void {
    const vazio = filtroVazio(config.filtros);
    setFiltroRascunho(vazio);
    setFiltro(vazio);
    setFiltroAberto(false);
  }

  function onMudarColuna(key: string, visivel: boolean): void {
    setColunas(lista => {
      let nova = lista.map(c => (c.key === key ? { ...c, visivel } : c));
      if (nova.every(c => !c.visivel)) {
        ui.mostrarModal('Deixe pelo menos uma coluna marcada.', true);
        nova = nova.map(c => ({ ...c, visivel: true }));
      }
      salvarColunas(config.appId, nova);
      return nova;
    });
  }

  function restaurarColunasPadrao(): void {
    const padrao = config.colunas.map(c => ({ ...c, visivel: true }));
    setColunas(padrao);
    salvarColunas(config.appId, padrao);
  }

  function exportar(): void {
    if (!linhasExibidas.length) {
      ui.mostrarModal('Não há dados para exportar.', true);
      return;
    }
    exportarExcel(linhasExibidas, colunasVisiveis, {
      appId: config.appId,
      tituloExcel: config.tituloExcel,
      comFiltro: temFiltroAtivo
    });
  }

  // =========================================================
  // RENDER
  // =========================================================
  return (
    <div className="page-wrapper">
      <div className="page-title-bar">
        <img src="assets/img/LogoCasp.png" alt="Logo CASP" className="company-logo" />
        <div>
          <h2 className="page-title">{config.tituloPagina}</h2>
          <p className="page-subtitle">{config.subtituloPagina}</p>
        </div>
      </div>

      {itens.length > 0 && (
        <div className="stats-row">
          <div className="stat-card">
            <div className="stat-icon blue"><span className="glyphicon glyphicon-th-list" /></div>
            <div>
              <p className="stat-label">Total de Pedidos</p>
              <p className="stat-value">{numberBr(qtdLinhasListadas, 0)}</p>
            </div>
          </div>

          {config.cartaoDestaque && (
            <div
              className={`stat-card stat-card-click${mostrarApenasDestaque ? ' ativo' : ''}`}
              onClick={() => setMostrarApenasDestaque(v => !v)}
              title="Clique para mostrar só essas linhas"
            >
              <div className="stat-icon amber"><span className={`glyphicon ${config.cartaoDestaque.icone}`} /></div>
              <div>
                <p className="stat-label">{config.cartaoDestaque.label}</p>
                <p className="stat-value">{numberBr(qtdDestaque, 0)}</p>
              </div>
              <span className={`stat-card-hint glyphicon ${mostrarApenasDestaque ? 'glyphicon-remove-circle' : 'glyphicon-filter'}`} />
            </div>
          )}

          {config.indicadorAtrasados && indicadorAtrasados && (
            <div
              className="stat-card stat-card-click"
              onClick={() => { setAbaIndicador('atraso'); setIndicadoresAberto(true); }}
              title="Clique para ver quanto de cada segmento está atrasado"
            >
              <div className="stat-icon red"><span className={`glyphicon ${config.indicadorAtrasados.icone}`} /></div>
              <div>
                <p className="stat-label">{config.indicadorAtrasados.label}</p>
                <p className="stat-value">{numberBr(indicadorAtrasados.qtdSemBox, 0)}</p>
                {indicadorAtrasados.valorSemBox !== null && (
                  <p className="stat-sublabel">R$ {numberBr(indicadorAtrasados.valorSemBox, 2)} em aberto</p>
                )}
              </div>
              <span className="stat-card-hint glyphicon glyphicon-stats" />
            </div>
          )}

          {somasIndicadores.map(({ config: ind, total }) => (
            <div className="stat-card" key={ind.campo}>
              <div className="stat-icon green"><span className={`glyphicon ${ind.icone}`} /></div>
              <div>
                <p className="stat-label">{ind.label}</p>
                <p className="stat-value">{ind.prefixo || ''}{numberBr(total, ind.casasDecimais)}</p>
              </div>
            </div>
          ))}
        </div>
      )}

      <div className="toolbar">
        <button className="btn btn-atualizar" onClick={buscar}>
          <span className="glyphicon glyphicon-refresh" />&nbsp; Atualizar
        </button>

        <button className={`btn btn-filtrar${filtroAberto || temFiltroAtivo ? ' ativo' : ''}`} onClick={toggleFiltro}>
          <span className="glyphicon glyphicon-filter" />&nbsp; Filtrar
          {temFiltroAtivo && <span className="filtro-badge">ativo</span>}
        </button>

        <button className={`btn btn-filtrar${colunasAberto ? ' ativo' : ''}`} onClick={() => setColunasAberto(a => !a)}>
          <span className="glyphicon glyphicon-th-list" />&nbsp; Colunas
          {qtdColunasVisiveis < colunas.length && (
            <span className="filtro-badge">{qtdColunasVisiveis}/{colunas.length}</span>
          )}
        </button>

        <button className="btn btn-exportar" onClick={exportar}>
          <span className="glyphicon glyphicon-download-alt" />&nbsp; Exportar Excel
        </button>

        {config.painelDistribuicao && (
          <button className={`btn btn-filtrar${filtroCategoria ? ' ativo' : ''}`} onClick={() => { setAbaIndicador('distribuicao'); setIndicadoresAberto(true); }}>
            <span className="glyphicon glyphicon-stats" />&nbsp; Indicadores
            {filtroCategoria && (
              <span className="filtro-badge filtro-badge-categoria">
                <span className="filtro-badge-texto">{filtroCategoria}</span>
                <span
                  className="filtro-badge-limpar"
                  onClick={e => { e.stopPropagation(); setFiltroCategoria(null); }}
                  title="Remover filtro de categoria"
                >×</span>
              </span>
            )}
          </button>
        )}

        <div className="toolbar-info">
          <strong>{linhasExibidas.length}</strong> {linhasExibidas.length === 1 ? 'linha' : 'linhas'}
          {mostrarApenasDestaque && config.cartaoDestaque && <span> ({config.cartaoDestaque.label.toLowerCase()})</span>}
          {filtroCategoria && <span> · categoria: {filtroCategoria}</span>}
          {Object.keys(filtrosColuna).length > 0 && (
            <span>
              {' · '}{Object.keys(filtrosColuna).length} {Object.keys(filtrosColuna).length === 1 ? 'filtro de coluna' : 'filtros de coluna'}
              {' '}<button type="button" className="link-limpar" onClick={limparTodosFiltrosColuna}>limpar</button>
            </span>
          )}
          {' · '}atualizado às {ultimaAtualizacao ? ultimaAtualizacao.toLocaleTimeString('pt-BR') : '-'}
        </div>
      </div>

      {filtroAberto && (
        <div className="filtro-panel">
          <div className="row">
            {config.filtros.map(f => (
              <div className="col-sm-6 form-group" key={f.key}>
                <CampoFiltro filtro={f} rascunho={filtroRascunho} onChange={onFiltroRascunhoChange} onEnter={aplicarFiltro} />
              </div>
            ))}
          </div>
          <div className="filtro-actions">
            <button className="btn btn-default" onClick={limparFiltro}>Limpar</button>
            <button className="btn btn-primary" onClick={aplicarFiltro}>Aplicar Filtro</button>
          </div>
        </div>
      )}

      {colunasAberto && (
        <div className="filtro-panel">
          <p className="colunas-hint">
            Marque/desmarque para exibir ou ocultar. Arraste pela <span className="glyphicon glyphicon-menu-hamburger" /> para mudar a ordem das colunas na tabela.
          </p>
          <div className="colunas-grid" ref={colunasSortableRef}>
            {colunas.map(col => (
              <label className="coluna-check" key={col.key}>
                <span className="coluna-drag-handle glyphicon glyphicon-menu-hamburger" />
                <input type="checkbox" checked={col.visivel} onChange={e => onMudarColuna(col.key, e.target.checked)} />
                {col.label}
              </label>
            ))}
          </div>
          <div className="filtro-actions">
            <button className="btn btn-default" onClick={restaurarColunasPadrao}>Restaurar Padrão</button>
          </div>
        </div>
      )}

      <div className="table-card">
        {linhasExibidas.length > 0 ? (
          <div className="table-scroll">
            <table className="sec-tbl">
              <thead>
                <tr>
                  {config.detalhe && <th className="th-expandir" />}
                  {colunasVisiveis.map(col => (
                    <th key={col.key} className={`th-ordenavel${col.tipo === 'numero' ? ' text-right' : ''}`}>
                      <div className="th-conteudo">
                        <span className="th-label" onClick={() => ordenarPor(col.key)}>
                          {col.label}
                          <span className={`glyphicon sort-icon${ordenacao.campo === col.key ? ' ativo' : ''} ${
                            ordenacao.campo === col.key && ordenacao.direcao === 'asc' ? 'glyphicon-triangle-top' : 'glyphicon-triangle-bottom'
                          }`} />
                        </span>
                        <button
                          type="button"
                          className={`th-filtro-btn${filtrosColuna[col.key] ? ' ativo' : ''}`}
                          onClick={e => { e.stopPropagation(); abrirFiltroColuna(col, e.currentTarget); }}
                          title={`Filtrar ${col.label}`}
                        >
                          <span className="glyphicon glyphicon-filter" />
                        </button>
                      </div>
                    </th>
                  ))}
                </tr>
              </thead>
              <tbody>
                {linhasExibidas.map((it, idx) => {
                  const chaveDetalheRaw = config.detalhe ? it[config.detalhe.campoChave] : undefined;
                  const chaveDetalhe = chaveDetalheRaw === null ? undefined : chaveDetalheRaw;
                  return (
                    <tr
                      key={idx}
                      className={`${linhaDestaque(it) ? 'row-abaixo-minimo' : ''}${config.detalhe ? ' row-expansivel' : ''}`}
                      onClick={() => config.detalhe && chaveDetalhe !== undefined && abrirModalDetalhe(chaveDetalhe)}
                    >
                      {config.detalhe && (
                        <td className="td-expandir">
                          <span className="glyphicon glyphicon-list-alt" title="Ver itens do pedido" />
                        </td>
                      )}
                      {colunasVisiveis.map(col => (
                        <td key={col.key} className={`${col.classe || ''} ${col.tipo === 'numero' ? 'text-right' : ''}`}>
                          {col.tipo === 'badge' && <span className="t-badge badge-comprado">{it[col.key]}</span>}
                          {col.tipo === 'numero' && <span>{numberBr(it[col.key], col.casasDecimais)}</span>}
                          {col.tipo === 'data' && <span>{dateBr(it[col.key])}</span>}
                          {col.tipo === 'texto' && <span>{it[col.key] || '-'}</span>}
                        </td>
                      ))}
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </div>
        ) : (
          <div className="empty-state">
            <span className="glyphicon glyphicon-inbox" />
            <p>{itens.length === 0 ? 'Nenhum dado encontrado.' : 'Nenhuma linha bate com o filtro atual.'}</p>
          </div>
        )}
      </div>

      {config.detalhe && modalChave !== null && (
        <ModalDetalhe
          config={config.detalhe}
          // apiBaseUrl={config.apiBaseUrl} -- só usado pelo "Imprimir Faltas" desativado (ver abaixo)
          chave={modalChave}
          itens={itensDetalhe.filter(d => d[config.detalhe!.campoChave] === modalChave)}
          origemCarregando={origemCarregando}
          onFechar={fecharModalDetalhe}
        />
      )}

      {indicadoresAberto && config.painelDistribuicao && (
        <ModalIndicadores
          distribuicao={distribuicao}
          titulo={config.painelDistribuicao.titulo}
          mostrarValor={!!config.painelDistribuicao.campoValor}
          modo={modoIndicador}
          onMudarModo={setModoIndicador}
          categoriaAtiva={filtroCategoria}
          onSelecionarCategoria={label => {
            setFiltroCategoria(atual => (atual === label ? null : label));
            setIndicadoresAberto(false);
          }}
          distribuicaoAtraso={distribuicaoAtraso}
          mostrarValorAtraso={!!config.indicadorAtrasados?.campoValor}
          labelAtraso={config.indicadorAtrasados?.label || 'Atrasados'}
          aba={abaIndicador}
          onMudarAba={setAbaIndicador}
          onFechar={() => setIndicadoresAberto(false)}
        />
      )}

      {popoverColuna && (() => {
        const col = colunas.find(c => c.key === popoverColuna.key);
        const termo = buscaColuna.trim().toUpperCase();
        const opcoesFiltradas = termo
          ? opcoesColunaPopover.filter(o => o.label.toUpperCase().includes(termo))
          : opcoesColunaPopover;
        return (
          <>
            <div className="coluna-filtro-backdrop" onClick={fecharPopoverColuna} />
            <div className="coluna-filtro-popover" style={{ top: popoverColuna.top, left: popoverColuna.left }}>
              <p className="coluna-filtro-titulo">{col?.label}</p>
              <div className="coluna-filtro-busca">
                <span className="glyphicon glyphicon-search" />
                <input
                  type="text"
                  value={buscaColuna}
                  onChange={e => setBuscaColuna(e.target.value)}
                  placeholder="Buscar valor..."
                  autoFocus
                />
              </div>
              <div className="coluna-filtro-acoes-rapidas">
                <button type="button" onClick={selecionarTodasOpcoesColuna}>Selecionar tudo</button>
                <button type="button" onClick={limparSelecaoOpcoesColuna}>Limpar seleção</button>
              </div>
              <div className="coluna-filtro-lista">
                {opcoesFiltradas.length > 0 ? opcoesFiltradas.map(o => (
                  <label className="coluna-filtro-opcao" key={o.raw}>
                    <input
                      type="checkbox"
                      checked={rascunhoColunaSelecao.has(o.raw)}
                      onChange={() => alternarOpcaoColuna(o.raw)}
                    />
                    <span className="coluna-filtro-opcao-label">{o.label}</span>
                    <span className="coluna-filtro-opcao-qtd">{o.qtd}</span>
                  </label>
                )) : (
                  <p className="coluna-filtro-vazio">Nenhum valor encontrado.</p>
                )}
              </div>
              <div className="coluna-filtro-rodape">
                <button type="button" className="btn btn-default" onClick={() => limparFiltroColuna(popoverColuna.key)}>Limpar filtro</button>
                <button type="button" className="btn btn-primary" onClick={aplicarFiltroColuna}>Aplicar</button>
              </div>
            </div>
          </>
        );
      })()}
    </div>
  );
}

/** Paleta de cores fixa pra distinguir as fatias do donut/legenda — se a
 *  distribuição tiver mais grupos do que cores, repete o ciclo. */
const CORES_DISTRIBUICAO = ['#2563eb', '#16a34a', '#d97706', '#7c3aed', '#e11d48', '#0891b2', '#64748b'];

/**
 * Popup de indicadores — abre por cima da tabela (sem trocar de tela) e
 * mostra a distribuição por categoria (ex: unidade_negocio) num donut CSS
 * (conic-gradient, sem depender de lib de gráfico) com legenda ao lado.
 * Os totais principais (valor em aberto etc.) já ficam sempre visíveis
 * nos cartões da tela principal — aqui só entra o que é "extra".
 */
function ModalIndicadores({
  distribuicao, titulo, mostrarValor, modo, onMudarModo, categoriaAtiva, onSelecionarCategoria,
  distribuicaoAtraso, mostrarValorAtraso, labelAtraso, aba, onMudarAba, onFechar
}: {
  distribuicao: Array<{ label: string; qtd: number; valor: number; percentual: number; percentualValor: number }>;
  titulo: string;
  mostrarValor: boolean;
  modo: 'valor' | 'quantidade';
  onMudarModo: (modo: 'valor' | 'quantidade') => void;
  categoriaAtiva: string | null;
  onSelecionarCategoria: (label: string) => void;
  /** Quanto de cada segmento está atrasado — aba extra, só aparece se não vazia (ver config.indicadorAtrasados) */
  distribuicaoAtraso: Array<{
    label: string; qtdTotal: number; qtdAtrasado: number; valorAtrasado: number;
    percentualAtraso: number; percentualDoTotalAtrasado: number; percentualDoTotalAtrasadoValor: number;
  }>;
  /** Se true, a aba "Atrasados" também ganha o toggle Valor/Quantidade (ver config.indicadorAtrasados.campoValor) */
  mostrarValorAtraso: boolean;
  labelAtraso: string;
  aba: 'distribuicao' | 'atraso';
  onMudarAba: (aba: 'distribuicao' | 'atraso') => void;
  onFechar: () => void;
}) {
  const temAbaAtraso = distribuicaoAtraso.length > 0;
  const naAbaAtraso = temAbaAtraso && aba === 'atraso';
  // Só faz sentido alternar o modo quando a aba atual tem campo de valor
  // configurado — senão a % sempre foi (e continua sendo) por quantidade.
  const mostrarToggleModo = naAbaAtraso ? mostrarValorAtraso : mostrarValor;
  const porValor = mostrarValor && modo === 'valor';
  const porValorAtraso = mostrarValorAtraso && modo === 'valor';
  // Categoria sob o mouse — sincroniza o destaque entre o donut e a
  // legenda, independente de qual dos dois disparou o hover.
  const [categoriaHover, setCategoriaHover] = useState<string | null>(null);

  const totalGrupos = distribuicao.reduce((soma, g) => soma + g.qtd, 0) || 1;
  const totalValor = distribuicao.reduce((soma, g) => soma + g.valor, 0);

  // Ordena pela métrica em uso, pra fatia maior aparecer primeiro tanto no
  // donut quanto na legenda.
  const ordenada = [...distribuicao].sort((a, b) =>
    porValor ? b.valor - a.valor : b.qtd - a.qtd
  );

  let acumulado = 0;
  const fatias = ordenada.map((g, idx) => {
    const inicio = acumulado;
    acumulado += porValor ? g.percentualValor : g.percentual;
    return { ...g, cor: CORES_DISTRIBUICAO[idx % CORES_DISTRIBUICAO.length], inicio, fim: acumulado };
  });

  // Mesma mecânica de fatias/cores do donut de distribuição acima, só que
  // com os pedidos atrasados de cada segmento — as fatias já somam 100%
  // porque cada pedido atrasado pertence a exatamente um segmento.
  const totalAtrasados = distribuicaoAtraso.reduce((soma, g) => soma + g.qtdAtrasado, 0);
  const totalValorAtrasados = distribuicaoAtraso.reduce((soma, g) => soma + g.valorAtrasado, 0);
  const ordenadaAtraso = [...distribuicaoAtraso]
    .filter(g => g.qtdAtrasado > 0)
    .sort((a, b) => (porValorAtraso ? b.valorAtrasado - a.valorAtrasado : b.qtdAtrasado - a.qtdAtrasado));
  const fatiasAtraso = ordenadaAtraso.map((g, idx) => ({ ...g, cor: CORES_DISTRIBUICAO[idx % CORES_DISTRIBUICAO.length] }));

  return (
    <div className="modal-overlay" onClick={onFechar}>
      <div className="modal-detalhe modal-indicadores" onClick={e => e.stopPropagation()}>
        <div className="modal-detalhe-header">
          <div>
            <p className="modal-detalhe-titulo">{naAbaAtraso ? labelAtraso : titulo}</p>
            <p className="modal-detalhe-subtitulo">
              {naAbaAtraso
                ? 'Percentual de pedidos atrasados dentro de cada segmento'
                : <>{numberBr(totalGrupos, 0)} {totalGrupos === 1 ? 'pedido' : 'pedidos'} · clique numa categoria pra filtrar a tabela</>}
            </p>
          </div>
          <button className="modal-detalhe-fechar" onClick={onFechar} aria-label="Fechar">
            <span className="glyphicon glyphicon-remove" />
          </button>
        </div>

        {temAbaAtraso && (
          <div className="modal-indicadores-modo" role="tablist" aria-label="Ver aba">
            <button
              type="button"
              role="tab"
              aria-selected={!naAbaAtraso}
              className={`modo-btn${!naAbaAtraso ? ' ativo' : ''}`}
              onClick={() => onMudarAba('distribuicao')}
            >
              <span className="glyphicon glyphicon-stats" />{titulo}
            </button>
            <button
              type="button"
              role="tab"
              aria-selected={naAbaAtraso}
              className={`modo-btn${naAbaAtraso ? ' ativo' : ''}`}
              onClick={() => onMudarAba('atraso')}
            >
              <span className="glyphicon glyphicon-time" />{labelAtraso}
            </button>
          </div>
        )}

        {mostrarToggleModo && (
          <div className="modal-indicadores-modo" role="tablist" aria-label="Ver % por">
            <button
              type="button"
              role="tab"
              aria-selected={modo === 'valor'}
              className={`modo-btn${modo === 'valor' ? ' ativo' : ''}`}
              onClick={() => onMudarModo('valor')}
            >
              <span className="glyphicon glyphicon-usd" />Valor
            </button>
            <button
              type="button"
              role="tab"
              aria-selected={modo === 'quantidade'}
              className={`modo-btn${modo === 'quantidade' ? ' ativo' : ''}`}
              onClick={() => onMudarModo('quantidade')}
            >
              <span className="glyphicon glyphicon-th-list" />Quantidade
            </button>
          </div>
        )}

        {naAbaAtraso ? (
          <div className="modal-indicadores-corpo">
            {fatiasAtraso.length > 0 ? (
              <div className="distribuicao-corpo">
                <DonutChart
                  data={fatiasAtraso.map(f => ({ label: f.label, value: porValorAtraso ? f.valorAtrasado : f.qtdAtrasado, color: f.cor }))}
                  size={172}
                  strokeWidth={20}
                  hoveredLabel={categoriaHover}
                  onHoverChange={setCategoriaHover}
                  onSegmentClick={onSelecionarCategoria}
                  centerContent={
                    porValorAtraso ? (
                      <>
                        <span className="donut-centro-valor">R$ {numberCompactoBr(totalValorAtrasados)}</span>
                        <span className="donut-centro-label">atrasado</span>
                      </>
                    ) : (
                      <>
                        <span className="donut-centro-valor">{numberBr(totalAtrasados, 0)}</span>
                        <span className="donut-centro-label">{totalAtrasados === 1 ? 'atrasado' : 'atrasados'}</span>
                      </>
                    )
                  }
                />
                <div className="distribuicao-legenda">
                  {fatiasAtraso.map(f => {
                    const pct = porValorAtraso ? f.percentualDoTotalAtrasadoValor : f.percentualDoTotalAtrasado;
                    return (
                      <button
                        type="button"
                        className={`legenda-item${categoriaAtiva === f.label ? ' ativa' : ''}${categoriaHover === f.label ? ' hover-sync' : ''}`}
                        key={f.label}
                        onClick={() => onSelecionarCategoria(f.label)}
                        onMouseEnter={() => setCategoriaHover(f.label)}
                        onMouseLeave={() => setCategoriaHover(null)}
                        title={categoriaAtiva === f.label ? 'Clique pra remover o filtro' : `Filtrar tabela por ${f.label}`}
                      >
                        <span className="legenda-linha-principal">
                          <span className="legenda-cor" style={{ background: f.cor }} />
                          <span className="legenda-label">{f.label}</span>
                          <span className="legenda-percentual">{numberBr(pct, 1)}%</span>
                        </span>
                        <span className="legenda-barra">
                          <span className="legenda-barra-fill" style={{ width: `${pct}%`, background: f.cor }} />
                        </span>
                        <span className="legenda-secundario">
                          {porValorAtraso ? (
                            <>R$ {numberBr(f.valorAtrasado, 2)}<span className="legenda-secundario-sep">·</span>{numberBr(f.qtdAtrasado, 0)} {f.qtdAtrasado === 1 ? 'pedido' : 'pedidos'}</>
                          ) : (
                            <>{numberBr(f.qtdAtrasado, 0)} {f.qtdAtrasado === 1 ? 'pedido' : 'pedidos'}</>
                          )}
                          <span className="legenda-secundario-sep">·</span>
                          {numberBr(f.percentualAtraso, 1)}% dos pedidos atrasado
                        </span>
                      </button>
                    );
                  })}
                </div>
              </div>
            ) : (
              <p className="detalhe-vazio">Nenhum pedido atrasado no momento.</p>
            )}
          </div>
        ) : (
        <div className="modal-indicadores-corpo">
          {fatias.length > 0 ? (
            <div className="distribuicao-corpo">
              <DonutChart
                data={fatias.map(f => ({ label: f.label, value: porValor ? f.valor : f.qtd, color: f.cor }))}
                size={172}
                strokeWidth={20}
                hoveredLabel={categoriaHover}
                onHoverChange={setCategoriaHover}
                onSegmentClick={onSelecionarCategoria}
                centerContent={
                  porValor ? (
                    <>
                      <span className="donut-centro-valor">R$ {numberCompactoBr(totalValor)}</span>
                      <span className="donut-centro-label">em aberto</span>
                    </>
                  ) : (
                    <>
                      <span className="donut-centro-valor">{numberBr(totalGrupos, 0)}</span>
                      <span className="donut-centro-label">{totalGrupos === 1 ? 'pedido' : 'pedidos'}</span>
                    </>
                  )
                }
              />
              <div className="distribuicao-legenda">
                {fatias.map(f => {
                  const pct = porValor ? f.percentualValor : f.percentual;
                  return (
                    <button
                      type="button"
                      className={`legenda-item${categoriaAtiva === f.label ? ' ativa' : ''}${categoriaHover === f.label ? ' hover-sync' : ''}`}
                      key={f.label}
                      onClick={() => onSelecionarCategoria(f.label)}
                      onMouseEnter={() => setCategoriaHover(f.label)}
                      onMouseLeave={() => setCategoriaHover(null)}
                      title={categoriaAtiva === f.label ? 'Clique pra remover o filtro' : `Filtrar tabela por ${f.label}`}
                    >
                      <span className="legenda-linha-principal">
                        <span className="legenda-cor" style={{ background: f.cor }} />
                        <span className="legenda-label">{f.label}</span>
                        <span className="legenda-percentual">{numberBr(pct, 1)}%</span>
                      </span>
                      <span className="legenda-barra">
                        <span className="legenda-barra-fill" style={{ width: `${pct}%`, background: f.cor }} />
                      </span>
                      <span className="legenda-secundario">
                        {porValor ? (
                          <>R$ {numberBr(f.valor, 2)}<span className="legenda-secundario-sep">·</span>{numberBr(f.qtd, 0)} {f.qtd === 1 ? 'pedido' : 'pedidos'}</>
                        ) : (
                          <>{numberBr(f.qtd, 0)} {f.qtd === 1 ? 'pedido' : 'pedidos'}{mostrarValor && <><span className="legenda-secundario-sep">·</span>R$ {numberBr(f.valor, 2)}</>}</>
                        )}
                      </span>
                    </button>
                  );
                })}
              </div>
            </div>
          ) : (
            <p className="detalhe-vazio">Nenhum dado pra exibir.</p>
          )}
        </div>
        )}
      </div>
    </div>
  );
}

/** Modal com os itens de detalhe (ex: itens do pedido) — com abas de filtro e paginação */
function ModalDetalhe({
  config, /* apiBaseUrl, */ chave, itens, origemCarregando, onFechar
}: {
  config: DetalheConfig;
  // apiBaseUrl: string; -- só usado pelo "Imprimir Faltas" desativado (ver imprimirFaltas comentado abaixo)
  chave: string | number;
  itens: LinhaRelatorio[];
  origemCarregando: boolean;
  onFechar: () => void;
}) {
  const ui = useUiState();
  const [filtroValor, setFiltroValor] = useState<string | null>(null);
  const [filtroColunaValor, setFiltroColunaValor] = useState('');
  const [filtroSaldoValor, setFiltroSaldoValor] = useState<'todos' | 'suficiente' | 'insuficiente'>('todos');
  const [pagina, setPagina] = useState(1);
  // const [imprimindoFaltas, setImprimindoFaltas] = useState(false); -- ver imprimirFaltas comentado abaixo
  const porPagina = config.itensPorPagina || 15;
  const [desenho, setDesenho] = useState<{ url: string; nome: string } | null>(null);
  // Índice (dentro da página atual) da linha expandida mostrando
  // config.colunasExpandidas — só uma por vez, fecha ao trocar de
  // pedido/aba/página pra não sobrar um painel "órfão" apontando
  // pra uma linha que já saiu da tela.
  const [linhaExpandida, setLinhaExpandida] = useState<number | null>(null);

  useEffect(() => {
    setFiltroValor(null);
    setFiltroColunaValor('');
    setPagina(1);
    setLinhaExpandida(null);
  }, [chave]);

  function onFiltroColunaChange(valor: string): void {
    setFiltroColunaValor(valor);
    setPagina(1);
    setLinhaExpandida(null);
  }

  function alternarExpandida(idx: number): void {
    setLinhaExpandida(atual => (atual === idx ? null : idx));
  }

  async function abrirDesenho(codigo: string): Promise<void> {
    if (!codigo) return;
    ui.mostrarLoading('Buscando desenho do item...');
    try {
      const resultado = await buscarDesenhoItem(codigo);
      ui.ocultarLoading();

      if (!resultado.l_ok || !resultado.c_base64) {
        ui.mostrarModal(resultado.c_mensagem || 'Desenho não encontrado.', true);
        return;
      }

      const url = base64ParaBlobUrl(resultado.c_base64, 'application/pdf');
      const nome = codigo + (resultado.c_extensao || '.pdf');

      if ((resultado.c_extensao || '').toLowerCase() === '.pdf') {
        setDesenho({ url, nome });
      } else {
        // Extensão que não seja PDF — baixa direto, igual no relatorio-prp.
        const link = document.createElement('a');
        link.href = url;
        link.download = nome;
        document.body.appendChild(link);
        link.click();
        document.body.removeChild(link);
        URL.revokeObjectURL(url);
      }
    } catch {
      ui.ocultarLoading();
      ui.mostrarModal('Falha de comunicação com o servidor ao buscar o desenho.', true);
    }
  }

  function fecharDesenho(): void {
    if (desenho) URL.revokeObjectURL(desenho.url);
    setDesenho(null);
  }

  /**
   * Botão "Imprimir Faltas" — porte da ESFT4006 (só o bloco de itens
   * faltantes, "Relação de Faltas") pro pedido aberto neste modal.
   * No Progress isso só funcionava via automação OLE do Excel (por
   * isso nunca rodou no AppServer Linux); a planilha era montada
   * inteiramente no navegador (ver faltasExcel.ts), sem depender de
   * Office em lugar nenhum.
   *
   * DESATIVADO: o time não ficou satisfeito com o resultado (o ideal
   * seria manter a geração idêntica ao ESFT4006 original, o que não é
   * possível no navegador) e decidiu não seguir com essa geração por
   * enquanto. Mantido comentado (não apagado) caso a decisão seja
   * revista - reativar exige também descomentar: o import de
   * gerarExcelFaltas/FaltaOp/FaltaLinha, a prop apiBaseUrl (aqui e no
   * ReportShell), o estado imprimindoFaltas e o botão no JSX abaixo.
   * O endpoint Progress (pi-relacao-faltas) e o faltasExcel.ts
   * continuam existindo, só não são chamados por lugar nenhum.
   */
  // async function imprimirFaltas(): Promise<void> {
  //   setImprimindoFaltas(true);
  //   ui.mostrarLoading('Consultando faltas do pedido...');
  //   try {
  //     const dados = await postTotvs<{
  //       tt_falta_op?: FaltaOp[];
  //       tt_falta_linha?: FaltaLinha[];
  //       tt_retorno?: Array<{ cod_erro: number; desc_erro: string }>;
  //     }>(apiBaseUrl, 'relacao-faltas/', { nr_pedido: chave });
  //
  //     const retorno = dados.tt_retorno?.[0];
  //     if (retorno && retorno.cod_erro !== 0) {
  //       ui.ocultarLoading();
  //       ui.mostrarModal(retorno.desc_erro || 'Erro ao consultar as faltas do pedido.', true);
  //       return;
  //     }
  //
  //     const ops = dados.tt_falta_op || [];
  //     if (!ops.length) {
  //       ui.ocultarLoading();
  //       ui.mostrarModal('Este pedido não tem itens em falta no momento.', false);
  //       return;
  //     }
  //
  //     await gerarExcelFaltas(ops, dados.tt_falta_linha || [], { nrPedido: chave });
  //     ui.ocultarLoading();
  //   } catch (erro) {
  //     console.error('Falha ao gerar relação de faltas:', erro);
  //     ui.ocultarLoading();
  //     ui.mostrarModal('Não foi possível gerar a relação de faltas. Tente novamente.', true);
  //   } finally {
  //     setImprimindoFaltas(false);
  //   }
  // }

  const itensFiltrados = useMemo(() => {
    let base = itens;
    if (config.filtroSituacao && filtroValor) {
      base = base.filter(it => it[config.filtroSituacao!.campo] === filtroValor);
    }
    if (config.filtroColuna && filtroColunaValor.trim()) {
      const termo = filtroColunaValor.trim().toUpperCase();
      base = base.filter(it => String(it[config.filtroColuna!.campo] ?? '').toUpperCase().includes(termo));
    }
    if (
      config.filtroSaldo &&
      filtroValor === config.filtroSaldo.situacaoAtivadora &&
      filtroSaldoValor !== 'todos'
    ) {
      const { campoFalta, campoSaldo } = config.filtroSaldo;
      base = base.filter(it => {
        const suficiente = Number(it[campoSaldo] ?? 0) >= Number(it[campoFalta] ?? 0);
        return filtroSaldoValor === 'suficiente' ? suficiente : !suficiente;
      });
    }
    return base;
  }, [itens, config.filtroSituacao, filtroValor, config.filtroColuna, filtroColunaValor, config.filtroSaldo, filtroSaldoValor]);

  const totalPaginas = Math.max(1, Math.ceil(itensFiltrados.length / porPagina));
  const paginaSegura = Math.min(pagina, totalPaginas);
  const itensPagina = itensFiltrados.slice((paginaSegura - 1) * porPagina, paginaSegura * porPagina);

  function mudarFiltro(valor: string | null): void {
    setFiltroValor(valor);
    setFiltroSaldoValor('todos');
    setPagina(1);
    setLinhaExpandida(null);
  }

  function mudarFiltroSaldo(valor: 'todos' | 'suficiente' | 'insuficiente'): void {
    setFiltroSaldoValor(valor);
    setPagina(1);
    setLinhaExpandida(null);
  }

  function mudarPagina(nova: number): void {
    setPagina(nova);
    setLinhaExpandida(null);
  }

  return (
    <>
    <div className="modal-overlay" onClick={onFechar}>
      <div className="modal-detalhe" onClick={e => e.stopPropagation()}>
        <div className="modal-detalhe-header">
          <div>
            <p className="modal-detalhe-titulo">{config.titulo}</p>
            <p className="modal-detalhe-subtitulo">Pedido {chave} · {itensFiltrados.length} {itensFiltrados.length === 1 ? 'item' : 'itens'}</p>
          </div>
          <div className="modal-detalhe-header-acoes">
            {/* Botão "Imprimir Faltas" desativado - ver imprimirFaltas comentado acima.
            <button
              type="button"
              className="btn btn-default modal-detalhe-imprimir-faltas"
              onClick={imprimirFaltas}
              disabled={imprimindoFaltas}
              title="Gera um Excel com os itens em falta deste pedido, uma aba por Ordem de Produção"
            >
              <span className={`glyphicon ${imprimindoFaltas ? 'glyphicon-refresh spin' : 'glyphicon-print'}`} />&nbsp; Imprimir Faltas
            </button>
            */}
            <button className="modal-detalhe-fechar" onClick={onFechar} aria-label="Fechar">
              <span className="glyphicon glyphicon-remove" />
            </button>
          </div>
        </div>

        {(config.filtroSituacao || config.filtroColuna) && (
          <div className="modal-detalhe-barra-filtros">
            {config.filtroSituacao && (
              <div className="modal-detalhe-abas">
                <button className={`aba-filtro${filtroValor === null ? ' ativa' : ''}`} onClick={() => mudarFiltro(null)}>
                  Todos ({itens.length})
                </button>
                {config.filtroSituacao.opcoes.map(op => {
                  const qtd = itens.filter(it => it[config.filtroSituacao!.campo] === op.valor).length;
                  return (
                    <button
                      key={op.valor}
                      className={`aba-filtro${filtroValor === op.valor ? ' ativa' : ''}`}
                      onClick={() => mudarFiltro(op.valor)}
                    >
                      {op.label} ({qtd})
                    </button>
                  );
                })}
              </div>
            )}

            {config.filtroSaldo && filtroValor === config.filtroSaldo.situacaoAtivadora && (() => {
              const { campoFalta, campoSaldo } = config.filtroSaldo;
              const base = itens.filter(it => it[config.filtroSituacao!.campo] === filtroValor);
              const qtdSuficiente = base.filter(it => Number(it[campoSaldo] ?? 0) >= Number(it[campoFalta] ?? 0)).length;
              const qtdInsuficiente = base.length - qtdSuficiente;
              return (
                <div className="modal-detalhe-abas modal-detalhe-abas-saldo">
                  <button className={`aba-filtro${filtroSaldoValor === 'todos' ? ' ativa' : ''}`} onClick={() => mudarFiltroSaldo('todos')}>
                    Todas as faltas ({base.length})
                  </button>
                  <button className={`aba-filtro${filtroSaldoValor === 'insuficiente' ? ' ativa' : ''}`} onClick={() => mudarFiltroSaldo('insuficiente')}>
                    Sem saldo suficiente ({qtdInsuficiente})
                  </button>
                  <button className={`aba-filtro${filtroSaldoValor === 'suficiente' ? ' ativa' : ''}`} onClick={() => mudarFiltroSaldo('suficiente')}>
                    Com saldo suficiente ({qtdSuficiente})
                  </button>
                </div>
              );
            })()}

            {config.filtroColuna && (
              <div className="modal-detalhe-filtro-coluna">
                <span className="glyphicon glyphicon-filter" />
                <input
                  type="text"
                  className="form-control"
                  value={filtroColunaValor}
                  disabled={origemCarregando}
                  onChange={e => onFiltroColunaChange(e.target.value)}
                  placeholder={
                    origemCarregando
                      ? 'Aguarde o carregamento das OPs...'
                      : (config.filtroColuna.placeholder || `Filtrar por ${config.filtroColuna.label}`)
                  }
                />
                {filtroColunaValor && (
                  <button
                    type="button"
                    className="modal-detalhe-filtro-limpar"
                    onClick={() => onFiltroColunaChange('')}
                    aria-label="Limpar filtro"
                  >
                    <span className="glyphicon glyphicon-remove" />
                  </button>
                )}
              </div>
            )}
          </div>
        )}

        {config.origemAssincrona && origemCarregando && (
          <div className="modal-detalhe-aviso">
            <span className="glyphicon glyphicon-refresh spin" />
            {config.origemAssincrona.mensagemCarregando}
          </div>
        )}

        <div className="modal-detalhe-corpo">
          {itensPagina.length === 0 ? (
            <p className="detalhe-vazio">Nenhum item encontrado.</p>
          ) : (
            <table className="sec-tbl sec-tbl-detalhe">
              <thead>
                <tr>
                  {config.colunasExpandidas && <th className="th-expandir" />}
                  {config.colunas.map(col => (
                    <th key={col.key} className={col.tipo === 'numero' ? 'text-right' : ''}>{col.label}</th>
                  ))}
                </tr>
              </thead>
              <tbody>
                {itensPagina.map((it, idx) => (
                  <>
                  <tr
                    key={idx}
                    className={config.colunasExpandidas ? 'row-expansivel' : ''}
                    onClick={() => config.colunasExpandidas && alternarExpandida(idx)}
                  >
                    {config.colunasExpandidas && (
                      <td className="td-expandir">
                        <span
                          className={`glyphicon ${linhaExpandida === idx ? 'glyphicon-triangle-bottom' : 'glyphicon-triangle-right'}`}
                          title="Ver origem do atendimento"
                        />
                      </td>
                    )}
                    {config.colunas.map(col => (
                      <td key={col.key} className={`${col.classe || ''} ${col.tipo === 'numero' ? 'text-right' : ''}`}>
                        {col.tipo === 'badge' && <span className="t-badge badge-comprado">{it[col.key]}</span>}
                        {col.tipo === 'numero' && <span>{numberBr(it[col.key], col.casasDecimais)}</span>}
                        {col.tipo === 'data' && <span>{dateBr(it[col.key])}</span>}
                        {col.tipo === 'texto' && col.key === config.campoDesenho && (
                          <button type="button" className="item-link" onClick={e => { e.stopPropagation(); abrirDesenho(String(it[col.key] ?? '')); }} title="Ver desenho do item">
                            {it[col.key] || '-'}
                            <span className="glyphicon glyphicon-picture item-link-icon" />
                          </button>
                        )}
                        {col.tipo === 'texto' && col.key !== config.campoDesenho && <span>{it[col.key] || '-'}</span>}
                      </td>
                    ))}
                  </tr>
                  {config.colunasExpandidas && linhaExpandida === idx && (
                    <tr className="linha-expandida">
                      <td colSpan={config.colunas.length + 1}>
                        <div className="detalhe-expandido-painel">
                          {config.colunasExpandidas.map(col => (
                            <div className="detalhe-expandido-campo" key={col.key}>
                              <span className="detalhe-expandido-label">{col.label}</span>
                              {origemCarregando ? (
                                <span className="detalhe-expandido-valor detalhe-expandido-carregando">
                                  <span className="glyphicon glyphicon-refresh spin" />Carregando...
                                </span>
                              ) : col.tipo === 'badge' ? (
                                <span className="t-badge badge-comprado">{it[col.key] || col.vazioLabel || '-'}</span>
                              ) : col.tipo === 'numero' ? (
                                <span className="detalhe-expandido-valor">
                                  {it[col.key] ? numberBr(it[col.key], col.casasDecimais) : (col.vazioLabel || '-')}
                                </span>
                              ) : (
                                <span className="detalhe-expandido-valor">{it[col.key] || col.vazioLabel || '-'}</span>
                              )}
                            </div>
                          ))}
                        </div>
                      </td>
                    </tr>
                  )}
                  </>
                ))}
              </tbody>
            </table>
          )}
        </div>

        {totalPaginas > 1 && (
          <div className="modal-detalhe-paginacao">
            <button className="btn btn-default" disabled={paginaSegura <= 1} onClick={() => mudarPagina(paginaSegura - 1)}>
              <span className="glyphicon glyphicon-chevron-left" />
            </button>
            <span>Página {paginaSegura} de {totalPaginas}</span>
            <button className="btn btn-default" disabled={paginaSegura >= totalPaginas} onClick={() => mudarPagina(paginaSegura + 1)}>
              <span className="glyphicon glyphicon-chevron-right" />
            </button>
          </div>
        )}
      </div>
    </div>

    {desenho && (
      <div className="modal-overlay" onClick={fecharDesenho}>
        <div className="modal-desenho" onClick={e => e.stopPropagation()}>
          <div className="modal-desenho-header">
            <span className="modal-desenho-titulo">
              <span className="glyphicon glyphicon-picture" />&nbsp; {desenho.nome}
            </span>
            <div className="modal-desenho-acoes">
              <button type="button" className="btn btn-default" onClick={() => window.open(desenho.url, '_blank')}>
                <span className="glyphicon glyphicon-new-window" />&nbsp; Nova guia
              </button>
              <a className="btn btn-default" href={desenho.url} download={desenho.nome}>
                <span className="glyphicon glyphicon-download-alt" />&nbsp; Baixar
              </a>
              <button type="button" className="btn btn-default modal-desenho-fechar" onClick={fecharDesenho}>
                <span className="glyphicon glyphicon-remove" />
              </button>
            </div>
          </div>
          <iframe className="modal-desenho-iframe" src={desenho.url} title={desenho.nome} />
        </div>
      </div>
    )}
    </>
  );
}

/** Base64 (vindo da API de desenho) -> URL de Blob local, pro <iframe>/download. */
function base64ParaBlobUrl(base64: string, mime: string): string {
  const binario = atob(base64);
  const bytes = new Uint8Array(binario.length);
  for (let i = 0; i < binario.length; i++) bytes[i] = binario.charCodeAt(i);
  return URL.createObjectURL(new Blob([bytes], { type: mime }));
}

/** Campo dinâmico do painel de filtro — 'texto' ou 'range', a partir de FiltroConfig */
function CampoFiltro({
  filtro, rascunho, onChange, onEnter
}: {
  filtro: FiltroConfig;
  rascunho: FiltroRelatorio;
  onChange: (chave: string, valor: string) => void;
  onEnter: () => void;
}) {
  const handleEnter = (e: React.KeyboardEvent) => { if (e.key === 'Enter') onEnter(); };

  if (filtro.tipo === 'texto') {
    return (
      <>
        <label>{filtro.label}</label>
        <input type="text" className="form-control" value={rascunho[filtro.key] ?? ''}
          onChange={e => onChange(filtro.key, e.target.value)}
          onKeyDown={handleEnter} />
      </>
    );
  }

  const chaveDe = filtro.key + '_de';
  const chaveAte = filtro.key + '_ate';
  const chaveEspecificos = filtro.key + '_especificos';
  const tipoInput = filtro.tipo === 'data' ? 'date' : 'text';
  return (
    <>
      <div className="row">
        <div className="col-xs-6">
          <label>{filtro.label} - De</label>
          <input type={tipoInput} className="form-control" value={rascunho[chaveDe] ?? ''}
            onChange={e => onChange(chaveDe, e.target.value)}
            onKeyDown={handleEnter} />
        </div>
        <div className="col-xs-6">
          <label>{filtro.label} - Até</label>
          <input type={tipoInput} className="form-control" value={rascunho[chaveAte] ?? ''}
            onChange={e => onChange(chaveAte, e.target.value)}
            onKeyDown={handleEnter} />
        </div>
      </div>
      {filtro.permiteEspecificos && (
        <div className="filtro-especificos">
          <label>{filtro.label} Específicos</label>
          <input type="text" className="form-control" value={rascunho[chaveEspecificos] ?? ''}
            onChange={e => onChange(chaveEspecificos, e.target.value)}
            onKeyDown={handleEnter} placeholder="Ex: 12345; 67890" />
          <p className="filtro-campo-hint">Separe os valores por ponto e vírgula. Quando preenchido, ignora a faixa De/Até.</p>
        </div>
      )}
    </>
  );
}

// =========================================================
// FUNÇÕES PURAS
// =========================================================

/**
 * Mescla `extras` (ex: origem/OP vindos do endpoint em segundo plano)
 * dentro de `base` (itens de detalhe já carregados), casando pelas
 * colunas de `chaves`. Itens de `base` sem correspondência em `extras`
 * saem inalterados — a mesclagem é aditiva, nunca some com dado.
 */
function mesclarPorChave(base: LinhaRelatorio[], extras: LinhaRelatorio[], chaves: string[]): LinhaRelatorio[] {
  const chaveDe = (it: LinhaRelatorio) => chaves.map(c => String(it[c] ?? '')).join('||');
  const mapaExtras = new Map(extras.map(extra => [chaveDe(extra), extra]));
  return base.map(it => {
    const extra = mapaExtras.get(chaveDe(it));
    return extra ? { ...it, ...extra } : it;
  });
}

/**
 * Filtro "estilo Excel" por coluna — `filtrosColuna` é um map de
 * `key da coluna -> Set dos valores marcados`. Uma coluna sem entrada no
 * map não tem filtro (passa sempre). `excetoKey`, quando informado, pula
 * o filtro daquela coluna — usado pra calcular as opções disponíveis no
 * popover de uma coluna considerando só os filtros das OUTRAS colunas
 * (efeito "em cascata" do Excel).
 */
function linhaPassaFiltrosColuna(
  it: LinhaRelatorio, filtrosColuna: Record<string, Set<string>>, excetoKey?: string
): boolean {
  for (const [colKey, selecionados] of Object.entries(filtrosColuna)) {
    if (colKey === excetoKey || !selecionados || selecionados.size === 0) continue;
    if (!selecionados.has(String(it[colKey] ?? ''))) return false;
  }
  return true;
}

/** Mesma formatação usada na célula da tabela, pra rotular cada opção do popover de filtro de coluna. */
function valorFormatadoColuna(col: ColunaConfig, raw: string): string {
  if (raw === '') return col.vazioLabel || '(Vazio)';
  if (col.tipo === 'numero') return numberBr(raw, col.casasDecimais);
  if (col.tipo === 'data') return dateBr(raw);
  return raw;
}

function linhaPassaFiltro(it: LinhaRelatorio, f: FiltroRelatorio, filtrosConfig: FiltroConfig[]): boolean {
  return filtrosConfig.every(cfg => {
    if (cfg.tipo === 'data') {
      const de = f[cfg.key + '_de'];
      const ate = f[cfg.key + '_ate'];
      // Compara só a parte "yyyy-mm-dd" — o valor vindo do TOTVS pode trazer
      // hora junto (ex: "...T00:00:00"), o que bagunçaria a comparação de
      // string contra o "até" (que só tem a data).
      const valor = String(it[cfg.key] ?? '').slice(0, 10);
      if (de && valor < de) return false;
      if (ate && valor > ate) return false;
      return true;
    }
    if (cfg.tipo === 'range') return linhaPassaFiltroRange(it, f, cfg);
    const termo = f[cfg.key];
    if (!termo) return true;
    const alvo = String(it[cfg.key] ?? '').toUpperCase();
    return alvo.includes(termo.toUpperCase());
  });
}

/**
 * Filtro de faixa (De/Até). Se `campoTambem` estiver configurado, a linha
 * passa quando QUALQUER um dos dois campos (ex: nr_pedido OU nr_pedcli)
 * cai dentro da faixa — não precisa dos dois ao mesmo tempo.
 * Se `permiteEspecificos` e o campo de valores específicos estiver
 * preenchido, ignora a faixa De/Até e casa por igualdade exata (lista
 * separada por ; ou ,) contra qualquer um dos dois campos.
 */
function linhaPassaFiltroRange(it: LinhaRelatorio, f: FiltroRelatorio, cfg: FiltroConfig): boolean {
  const principal = String(it[cfg.key] ?? '').trim().toUpperCase();
  const alternativo = cfg.campoTambem ? String(it[cfg.campoTambem] ?? '').trim().toUpperCase() : null;

  if (cfg.permiteEspecificos) {
    const especificos = String(f[cfg.key + '_especificos'] ?? '')
      .split(/[;,]/).map(v => v.trim().toUpperCase()).filter(Boolean);
    if (especificos.length > 0) {
      return especificos.includes(principal) || (alternativo !== null && especificos.includes(alternativo));
    }
  }

  const de = String(f[cfg.key + '_de'] ?? '').trim().toUpperCase();
  const ate = String(f[cfg.key + '_ate'] ?? '').trim().toUpperCase();
  if (!de && !ate) return true;

  const dentroPrincipal = (!de || principal >= de) && (!ate || principal <= ate);
  if (dentroPrincipal) return true;
  if (alternativo !== null) return (!de || alternativo >= de) && (!ate || alternativo <= ate);
  return false;
}

function ordenarLista(
  lista: LinhaRelatorio[],
  ordenacao: { campo: string; direcao: 'asc' | 'desc' }
): LinhaRelatorio[] {
  const sinal = ordenacao.direcao === 'asc' ? 1 : -1;
  return [...lista].sort((a, b) => {
    const va = a[ordenacao.campo];
    const vb = b[ordenacao.campo];
    if (typeof va === 'number' && typeof vb === 'number') return (va - vb) * sinal;
    return String(va ?? '').localeCompare(String(vb ?? ''), 'pt-BR') * sinal;
  });
}
