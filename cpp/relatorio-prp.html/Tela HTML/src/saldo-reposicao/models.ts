/** Uma linha de saldo/reposição, como vem do ABL (tt_saldo_reposicao). */
export interface SaldoItem {
  it_codigo: string;
  desc_item: string;
  nr_linha: string;
  obtencao: 'Comprado' | 'Fabricado';
  un: string;
  cod_localiz: string;
  qtd_localizacao: number;
  saldo_prp: number;
  saldo_geral: number;
  deposito_pad: string;
  qt_max: number;
  qt_rep: number;
  ordens_compra: string;
  ordens_prod: string;
  /** Só vem preenchido quando cod_localiz = "SEPARACAO_PRP". */
  pedidos_separados: string;
}

/** Envelope de retorno padrão do RP ABL (mesmo padrão do projeto api_recebimento). */
export interface RespostaTotvs<T> {
  tt_retorno?: Array<{ cod_erro: number; desc_erro: string }>;
  tt_saldo_reposicao?: T[];
}

export type TipoColuna = 'texto' | 'numero' | 'badge';

export interface ColunaDef {
  key: keyof SaldoItem;
  label: string;
  tipo: TipoColuna;
  classe?: string;
  visivel: boolean;
}

export interface FiltroSaldo {
  it_codigo_de: string;
  it_codigo_ate: string;
  itens_especificos: string;
  cod_localiz_de: string;
  cod_localiz_ate: string;
  desc_item: string;
}

export function filtroVazio(): FiltroSaldo {
  return {
    it_codigo_de: '', it_codigo_ate: '', itens_especificos: '',
    cod_localiz_de: '', cod_localiz_ate: '', desc_item: ''
  };
}

/** Mesma lista COLUNAS_PADRAO que estava hard-coded no controller antigo. */
export const COLUNAS_PADRAO: ColunaDef[] = [
  { key: 'it_codigo',       label: 'Item',                tipo: 'texto',  classe: 'td-code', visivel: true },
  { key: 'desc_item',       label: 'Descrição',           tipo: 'texto',                      visivel: true },
  { key: 'nr_linha',        label: 'Linha',               tipo: 'texto',                      visivel: true },
  { key: 'obtencao',        label: 'Obtenção',            tipo: 'badge',                       visivel: true },
  { key: 'un',              label: 'Un',                  tipo: 'texto',                       visivel: true },
  { key: 'cod_localiz',     label: 'Localização',         tipo: 'texto',                       visivel: true },
  { key: 'pedidos_separados', label: 'Pedidos Separados', tipo: 'texto',  classe: 'td-muted', visivel: true },
  { key: 'qtd_localizacao', label: 'Qtd na Localização',  tipo: 'numero',                      visivel: true },
  { key: 'saldo_prp',       label: 'Saldo PRP (total)',   tipo: 'numero',                      visivel: true },
  { key: 'saldo_geral',     label: 'Saldo Geral',         tipo: 'numero',                      visivel: true },
  { key: 'deposito_pad',    label: 'Dep. Padrão',         tipo: 'texto',                       visivel: true },
  { key: 'qt_max',          label: 'Qtd Máx',             tipo: 'numero',                      visivel: true },
  { key: 'qt_rep',          label: 'Qtd Reposição',       tipo: 'numero',                      visivel: true },
  { key: 'ordens_compra',   label: 'Ordens de Compra',    tipo: 'texto',  classe: 'td-muted', visivel: true },
  { key: 'ordens_prod',     label: 'Ordens de Produção',  tipo: 'texto',  classe: 'td-muted', visivel: true }
];
