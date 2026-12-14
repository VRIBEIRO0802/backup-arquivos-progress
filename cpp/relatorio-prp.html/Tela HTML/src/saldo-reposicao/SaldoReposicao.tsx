import { useEffect, useMemo, useState } from 'react';
import { postTotvs } from '../core/totvsApi';
import { buscarDesenhoItem } from '../core/desenhoApi';
import { useUiState } from '../core/uiState';
import { numberBr } from '../shared/numberBr';
import { useColunasSortable } from '../shared/useColunasSortable';
import { carregarColunas, salvarColunas } from './colunasPersistidas';
import { exportarExcel } from './exportExcel';
import { COLUNAS_PADRAO, filtroVazio } from './models';
import type { ColunaDef, FiltroSaldo, RespostaTotvs, SaldoItem } from './models';
import './SaldoReposicao.css';

export function SaldoReposicao() {
  const ui = useUiState();

  // =========================================================
  // ESTADO (useState no lugar de signal)
  // =========================================================
  const [itens, setItens] = useState<SaldoItem[]>([]);
  const [ultimaAtualizacao, setUltimaAtualizacao] = useState<Date | null>(null);

  const [filtroAberto, setFiltroAberto] = useState(false);
  const [colunasAberto, setColunasAberto] = useState(false);
  const [mostrarApenasAbaixoMinimo, setMostrarApenasAbaixoMinimo] = useState(false);

  const [desenho, setDesenho] = useState<{ url: string; nome: string } | null>(null);

  const [filtro, setFiltro] = useState<FiltroSaldo>(filtroVazio());
  // Rascunho do filtro: estado local do painel, só vira "filtro" de verdade em aplicarFiltro()
  const [filtroRascunho, setFiltroRascunho] = useState<FiltroSaldo>(filtroVazio());

  const [colunas, setColunas] = useState<ColunaDef[]>(() => carregarColunas());
  const [ordenacao, setOrdenacao] = useState<{ campo: keyof SaldoItem; direcao: 'asc' | 'desc' }>({
    campo: 'it_codigo', direcao: 'asc'
  });

  // =========================================================
  // VALORES DERIVADOS (useMemo no lugar de computed()) — só
  // recalcula quando algo do array de dependências muda de fato,
  // mesma ideia do Angular, jeito idiomático do React.
  // =========================================================
  const colunasVisiveis = useMemo(() => colunas.filter(c => c.visivel), [colunas]);
  const qtdColunasVisiveis = colunasVisiveis.length;

  const temFiltroAtivo = useMemo(
    () => !!(filtro.it_codigo_de || filtro.it_codigo_ate || filtro.itens_especificos ||
      filtro.desc_item || filtro.cod_localiz_de || filtro.cod_localiz_ate),
    [filtro]
  );

  const linhasFiltradas = useMemo(
    () => itens.filter(it => linhaPassaFiltro(it, filtro)),
    [itens, filtro]
  );

  const qtdItensListados = useMemo(() => contarItensDistintos(linhasFiltradas), [linhasFiltradas]);
  const qtdItensAbaixoMinimo = useMemo(
    () => contarItensDistintos(linhasFiltradas.filter(itemAbaixoMinimo)),
    [linhasFiltradas]
  );

  const linhasExibidas = useMemo(() => {
    let base = linhasFiltradas;
    if (mostrarApenasAbaixoMinimo) base = base.filter(itemAbaixoMinimo);
    return ordenarLista(base, ordenacao);
  }, [linhasFiltradas, mostrarApenasAbaixoMinimo, ordenacao]);

  // =========================================================
  // COLUNAS ARRASTÁVEIS
  // =========================================================
  const colunasSortableRef = useColunasSortable((de, para) => {
    setColunas(lista => {
      const copia = [...lista];
      const [movida] = copia.splice(de, 1);
      copia.splice(para, 0, movida);
      salvarColunas(copia);
      return copia;
    });
  });

  // =========================================================
  // BUSCAR / INICIALIZAÇÃO
  // =========================================================
  async function buscar() {
    ui.mostrarLoading('Consultando saldos...');
    try {
      const dados = await postTotvs<RespostaTotvs<SaldoItem>>('listarSaldoReposicao/');
      ui.ocultarLoading();

      const retorno = dados.tt_retorno?.[0];
      if (retorno && retorno.cod_erro !== 0) {
        ui.mostrarModal(retorno.desc_erro || 'Erro ao consultar os saldos.', true);
        return;
      }

      setItens(dados.tt_saldo_reposicao || []);
      setUltimaAtualizacao(new Date());
    } catch {
      ui.ocultarLoading();
      ui.mostrarModal('Não foi possível consultar os dados. Tente novamente.', true);
    }
  }

  // =========================================================
  // DESENHO DO ITEM
  // =========================================================
  async function abrirDesenho(itCodigo: string): Promise<void> {
    ui.mostrarLoading('Buscando desenho do item...');
    try {
      const resultado = await buscarDesenhoItem(itCodigo);
      ui.ocultarLoading();

      if (!resultado.l_ok || !resultado.c_base64) {
        ui.mostrarModal(resultado.c_mensagem || 'Desenho não encontrado.', true);
        return;
      }

      const url = base64ParaBlobUrl(resultado.c_base64, 'application/pdf');
      const nome = itCodigo + (resultado.c_extensao || '.pdf');

      if ((resultado.c_extensao || '').toLowerCase() === '.pdf') {
        setDesenho({ url, nome });
      } else {
        // Extensão que não seja PDF - baixa direto, como fazia a tela AngularJS original.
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

  useEffect(() => {
    registrarNoMenu();
    buscar();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []); // roda só na montagem, equivalente ao ngOnInit

  function registrarNoMenu(): void {
    const pai = window.parent as any;
    if (pai?.controller?.loadedModules) {
      pai.controller.addModule(window.location.href, 'Saldo de Estoque e Reposição - PRP');
    }
  }

  // =========================================================
  // ORDENAÇÃO
  // =========================================================
  function ordenarPor(campo: keyof SaldoItem): void {
    setOrdenacao(atual =>
      atual.campo === campo
        ? { campo, direcao: atual.direcao === 'asc' ? 'desc' : 'asc' }
        : { campo, direcao: 'asc' }
    );
  }

  // =========================================================
  // FILTRO
  // =========================================================
  function toggleFiltro(): void {
    if (!filtroAberto) setFiltroRascunho(filtro);
    setFiltroAberto(a => !a);
  }

  function aplicarFiltro(): void {
    setFiltro(filtroRascunho);
    setFiltroAberto(false);
  }

  function limparFiltro(): void {
    const vazio = filtroVazio();
    setFiltroRascunho(vazio);
    setFiltro(vazio);
    setFiltroAberto(false);
  }

  // =========================================================
  // COLUNAS
  // =========================================================
  function onMudarColuna(key: ColunaDef['key'], visivel: boolean): void {
    setColunas(lista => {
      let nova = lista.map(c => (c.key === key ? { ...c, visivel } : c));
      if (nova.every(c => !c.visivel)) {
        ui.mostrarModal('Deixe pelo menos uma coluna marcada.', true);
        nova = nova.map(c => ({ ...c, visivel: true }));
      }
      salvarColunas(nova);
      return nova;
    });
  }

  function restaurarColunasPadrao(): void {
    const padrao = COLUNAS_PADRAO.map(c => ({ ...c }));
    setColunas(padrao);
    salvarColunas(padrao);
  }

  // =========================================================
  // EXPORTAR
  // =========================================================
  function exportar(): void {
    if (!linhasExibidas.length) {
      ui.mostrarModal('Não há dados para exportar.', true);
      return;
    }
    exportarExcel(linhasExibidas, colunasVisiveis, {
      comFiltro: temFiltroAtivo,
      somenteAbaixoMinimo: mostrarApenasAbaixoMinimo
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
          <h2 className="page-title">Saldo de Estoque</h2>
          <p className="page-subtitle">Depósito PRP</p>
        </div>
      </div>

      {itens.length > 0 && (
        <div className="stats-row">
          <div className="stat-card">
            <div className="stat-icon blue"><span className="glyphicon glyphicon-th-list" /></div>
            <div>
              <p className="stat-label">Itens listados</p>
              <p className="stat-value">{numberBr(qtdItensListados)}</p>
            </div>
          </div>

          <div
            className={`stat-card stat-card-click${mostrarApenasAbaixoMinimo ? ' ativo' : ''}`}
            onClick={() => setMostrarApenasAbaixoMinimo(v => !v)}
            title="Clique para mostrar só os itens abaixo do mínimo"
          >
            <div className="stat-icon amber"><span className="glyphicon glyphicon-warning-sign" /></div>
            <div>
              <p className="stat-label">Abaixo do mínimo</p>
              <p className="stat-value">{numberBr(qtdItensAbaixoMinimo)}</p>
            </div>
            <span className={`stat-card-hint glyphicon ${mostrarApenasAbaixoMinimo ? 'glyphicon-remove-circle' : 'glyphicon-filter'}`} />
          </div>

          <div className="stat-card">
            <div className="stat-icon slate"><span className="glyphicon glyphicon-time" /></div>
            <div>
              <p className="stat-label">Atualizado às</p>
              <p className="stat-value">{ultimaAtualizacao ? ultimaAtualizacao.toLocaleTimeString('pt-BR') : '-'}</p>
            </div>
          </div>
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

        <div className="toolbar-info">
          <strong>{linhasExibidas.length}</strong> {linhasExibidas.length === 1 ? 'linha' : 'linhas'}
          {mostrarApenasAbaixoMinimo && <span> (abaixo do mínimo)</span>}
        </div>
      </div>

      {filtroAberto && (
        <div className="filtro-panel">
          <div className="row">
            <div className="col-sm-3 form-group">
              <label>Item - De</label>
              <input type="text" className="form-control" value={filtroRascunho.it_codigo_de}
                onChange={e => setFiltroRascunho(prev => ({ ...prev, it_codigo_de: e.target.value }))}
                onKeyDown={e => e.key === 'Enter' && aplicarFiltro()} placeholder="Ex: 010000" />
            </div>
            <div className="col-sm-3 form-group">
              <label>Item - Até</label>
              <input type="text" className="form-control" value={filtroRascunho.it_codigo_ate}
                onChange={e => setFiltroRascunho(prev => ({ ...prev, it_codigo_ate: e.target.value }))}
                onKeyDown={e => e.key === 'Enter' && aplicarFiltro()} placeholder="Ex: 019999" />
            </div>
            <div className="col-sm-3 form-group">
              <label>Localização - De</label>
              <input type="text" className="form-control" value={filtroRascunho.cod_localiz_de}
                onChange={e => setFiltroRascunho(prev => ({ ...prev, cod_localiz_de: e.target.value }))}
                onKeyDown={e => e.key === 'Enter' && aplicarFiltro()} placeholder="Ex: A-01" />
            </div>
            <div className="col-sm-3 form-group">
              <label>Localização - Até</label>
              <input type="text" className="form-control" value={filtroRascunho.cod_localiz_ate}
                onChange={e => setFiltroRascunho(prev => ({ ...prev, cod_localiz_ate: e.target.value }))}
                onKeyDown={e => e.key === 'Enter' && aplicarFiltro()} placeholder="Ex: A-99" />
            </div>
          </div>
          <div className="row">
            <div className="col-sm-12 form-group">
              <label>Itens Específicos</label>
              <input type="text" className="form-control" value={filtroRascunho.itens_especificos}
                onChange={e => setFiltroRascunho(prev => ({ ...prev, itens_especificos: e.target.value }))}
                onKeyDown={e => e.key === 'Enter' && aplicarFiltro()} placeholder="Ex: A; C; Z" />
              <p className="filtro-campo-hint">Separe os códigos por ponto e vírgula. Quando preenchido, ignora a faixa Item De/Até.</p>
            </div>
          </div>
          <div className="row">
            <div className="col-sm-12 form-group">
              <label>Descrição do Item</label>
              <input type="text" className="form-control" value={filtroRascunho.desc_item}
                onChange={e => setFiltroRascunho(prev => ({ ...prev, desc_item: e.target.value }))}
                onKeyDown={e => e.key === 'Enter' && aplicarFiltro()} placeholder="Ex: registro silo" />
            </div>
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
                  {colunasVisiveis.map(col => (
                    <th key={col.key} className={`th-ordenavel${col.tipo === 'numero' ? ' text-right' : ''}`} onClick={() => ordenarPor(col.key)}>
                      {col.label}
                      <span className={`glyphicon sort-icon${ordenacao.campo === col.key ? ' ativo' : ''} ${
                        ordenacao.campo === col.key && ordenacao.direcao === 'asc' ? 'glyphicon-triangle-top' : 'glyphicon-triangle-bottom'
                      }`} />
                    </th>
                  ))}
                </tr>
              </thead>
              <tbody>
                {linhasExibidas.map((it, idx) => (
                  <tr key={`${it.it_codigo}_${it.cod_localiz}_${it.nr_linha}_${idx}`} className={itemAbaixoMinimo(it) ? 'row-abaixo-minimo' : ''}>
                    {colunasVisiveis.map(col => (
                      <td key={col.key} className={`${col.classe || ''} ${col.tipo === 'numero' ? 'text-right' : ''}`}>
                        {col.tipo === 'badge' && (
                          <span className={`t-badge ${it[col.key] === 'Comprado' ? 'badge-comprado' : 'badge-fabricado'}`}>{it[col.key]}</span>
                        )}
                        {col.tipo === 'numero' && <span>{numberBr(it[col.key])}</span>}
                        {col.tipo === 'texto' && col.key === 'it_codigo' && (
                          <button type="button" className="item-link" onClick={() => abrirDesenho(it.it_codigo)} title="Ver desenho do item">
                            {it[col.key] || '-'}
                            <span className="glyphicon glyphicon-picture item-link-icon" />
                          </button>
                        )}
                        {col.tipo === 'texto' && col.key !== 'it_codigo' && <span>{it[col.key] || '-'}</span>}
                      </td>
                    ))}
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        ) : (
          <div className="empty-state">
            <span className="glyphicon glyphicon-inbox" />
            <p>{itens.length === 0 ? 'Nenhum item encontrado para os filtros informados.' : 'Nenhum item abaixo do mínimo no momento.'}</p>
          </div>
        )}
      </div>

      {desenho && (
        <div className="desenho-modal-backdrop" onClick={fecharDesenho}>
          <div className="desenho-modal" onClick={e => e.stopPropagation()}>
            <div className="desenho-modal-header">
              <span className="desenho-modal-titulo">
                <span className="glyphicon glyphicon-picture" />&nbsp; {desenho.nome}
              </span>
              <div className="desenho-modal-acoes">
                <button type="button" className="btn btn-default" onClick={() => window.open(desenho.url, '_blank')}>
                  <span className="glyphicon glyphicon-new-window" />&nbsp; Nova guia
                </button>
                <a className="btn btn-default" href={desenho.url} download={desenho.nome}>
                  <span className="glyphicon glyphicon-download-alt" />&nbsp; Baixar
                </a>
                <button type="button" className="btn btn-default desenho-modal-fechar" onClick={fecharDesenho}>
                  <span className="glyphicon glyphicon-remove" />
                </button>
              </div>
            </div>
            <iframe className="desenho-modal-iframe" src={desenho.url} title={desenho.nome} />
          </div>
        </div>
      )}
    </div>
  );
}

// =========================================================
// FUNÇÕES PURAS (mesmas de sempre, independentes de framework)
// =========================================================

/** Converte o base64 que a API de desenho manda numa URL de Blob local, pro <iframe>/download. */
function base64ParaBlobUrl(base64: string, mime: string): string {
  const binario = atob(base64);
  const bytes = new Uint8Array(binario.length);
  for (let i = 0; i < binario.length; i++) bytes[i] = binario.charCodeAt(i);
  return URL.createObjectURL(new Blob([bytes], { type: mime }));
}

/**
 * Normaliza um código pra comparação: sem espaço nas pontas e sem diferença
 * de maiúsc/minúsc. Usa String(...) em vez de "valor || ''" porque o ABL
 * pode mandar campo todo numérico (ex: it_codigo "010000") como number no
 * JSON — nesse caso "valor || ''" devolveria o number puro e quebraria o
 * .trim() a seguir.
 */
function normalizarCodigo(valor: string | number | null | undefined): string {
  return String(valor ?? '').trim().toUpperCase();
}

/** "A; C; Z" / "A, C, Z" -> ['A', 'C', 'Z'], já normalizados e sem entradas vazias. */
function parseItensEspecificos(valor: string): string[] {
  return valor
    .split(/[;,]/)
    .map(normalizarCodigo)
    .filter(Boolean);
}

function linhaPassaFiltro(it: SaldoItem, f: FiltroSaldo): boolean {
  const codigoItem = normalizarCodigo(it.it_codigo);

  const itensEspecificos = parseItensEspecificos(f.itens_especificos);
  if (itensEspecificos.length > 0) {
    // Busca por itens específicos tem prioridade sobre a faixa De/Até.
    if (!itensEspecificos.includes(codigoItem)) return false;
  } else {
    const de = normalizarCodigo(f.it_codigo_de);
    const ate = normalizarCodigo(f.it_codigo_ate);
    if (de && codigoItem < de) return false;
    if (ate && codigoItem > ate) return false;
  }

  const localizacao = normalizarCodigo(it.cod_localiz);
  const localizDe = normalizarCodigo(f.cod_localiz_de);
  const localizAte = normalizarCodigo(f.cod_localiz_ate);
  if (localizDe && localizacao < localizDe) return false;
  if (localizAte && localizacao > localizAte) return false;

  if (f.desc_item && !(it.desc_item || '').toUpperCase().includes(f.desc_item.trim().toUpperCase())) return false;
  return true;
}

function itemAbaixoMinimo(it: SaldoItem): boolean {
  return Number(it.qt_rep) > 0 && Number(it.saldo_prp) < Number(it.qt_rep);
}

function contarItensDistintos(lista: SaldoItem[]): number {
  return new Set(lista.map(it => it.it_codigo)).size;
}

function ordenarLista(
  lista: SaldoItem[],
  ordenacao: { campo: keyof SaldoItem; direcao: 'asc' | 'desc' }
): SaldoItem[] {
  const sinal = ordenacao.direcao === 'asc' ? 1 : -1;
  return [...lista].sort((a, b) => {
    const va = a[ordenacao.campo];
    const vb = b[ordenacao.campo];
    if (typeof va === 'number' && typeof vb === 'number') return (va - vb) * sinal;
    return String(va).localeCompare(String(vb), 'pt-BR') * sinal;
  });
}
