import ExcelJS from 'exceljs';
import JsBarcode from 'jsbarcode';
import { dateBr } from '../shared/dateBr';

/**
 * Gera o Excel de "Relação de Faltas" de UM pedido — porte da ESFT4006
 * (esft4006rp.p, bloco i-relatorio = 1), que no Progress só funcionava
 * client-side via automação OLE do Microsoft Excel (por isso nunca
 * rodou no AppServer Linux, que não tem Office instalado).
 *
 * Em vez de reconstruir o layout do relatório na mão, este módulo
 * CARREGA o modelo real (public/templates/relacao-faltas-modelo.xlsx —
 * editado à mão pela equipe a partir do escpft4006-faltas.xls, aba
 * "Modelo": fontes, cores, bordas, mesclagens e a logo da CASP, tudo
 * vindo do arquivo de verdade) e clona a aba "Modelo" uma vez pra cada
 * Ordem de Produção, igual ao macro original fazia
 * (`Sheets:Item("Modelo"):COPY(...)`), só que via ExcelJS em vez de
 * automação OLE. Só as células de dado (pedido, cliente, OP, itens,
 * código de barras) são preenchidas por cima da cópia — o resto do
 * visual (inclusive a logo, clonada junto) vem 100% do arquivo real.
 *
 * IMPORTANTE: os endereços de célula abaixo (CEL_* e COLUNAS_TABELA)
 * são um retrato do layout ATUAL do template. Se o template for
 * editado de novo no Excel (campo movido, coluna removida/adicionada),
 * esses endereços têm que ser atualizados junto — não tem como
 * descobrir isso sozinho a partir do arquivo.
 */

const URL_TEMPLATE = 'templates/relacao-faltas-modelo.xlsx';
const ABA_MODELO = 'Modelo';

// Endereços das células de dado no modelo (layout atual, pós-edição:
// colunas "1°/2°/3°" removidas e campos reposicionados no Excel).
const CEL_PEDIDO = 'E7';
const CEL_REPRESENTANTE = 'Q7';
const CEL_DATA_ENTREGA = 'AB7';
const CEL_CLIENTE = 'E8';
const CEL_OP = 'E9';
const CEL_SITUACAO = 'O9';
const CEL_QT_ORDEM = 'AB9';
const CEL_ITEM_PAI = 'E10';
const CEL_DESC_ITEM_PAI = 'S10';

const LINHA_TABELA_CABECALHO = 12;
const LINHA_PRIMEIRO_ITEM = 13;
const ULTIMA_COLUNA = 35; // AI - largura atual do modelo

// Área do código de barras no modelo (mesclada AF2:AI4).
const BARCODE_ANCORA = { col: 31, row: 1 }; // 0-indexado: AF=31, linha 2=1
const BARCODE_TAMANHO = { width: 260, height: 50 };

// Colunas da tabela de itens (linha 12 = cabecalho, já vem pronta do
// modelo) — faixas 1-indexadas iguais às mesclagens que o macro
// original aplica em cada linha de dado (ver &IMPRIME-LINHA), já sem
// as colunas "1°/2°/3°" (removidas do modelo por não serem usadas).
const COLUNAS_TABELA = {
  item: [1, 5], descricao: [6, 20], quantidade: [21, 23], un: [24, 25],
  peso: [26, 28], percFalta: [29, 30], atende: [31, 31],
  saldoEstoq: [32, 32], local: [33, 33], observacao: [34, 35]
} as const;

export interface FaltaOp {
  nr_ord_prod: number;
  nr_pedcli: string;
  representante: string;
  dt_entrega: string | null;
  nome_emit: string;
  situacao: string;
  qt_ordem: number;
  item_pai: string;
  desc_item_pai: string;
  codigo_barra: string;
}

export interface FaltaLinha {
  nr_ord_prod: number;
  it_codigo: string;
  desc_item: string;
  quantidade: number;
  un: string;
  peso: number;
  perc_falta: number;
  atende: string;
  saldo_estoq: number;
  local: string;
  observacao: string;
}

export async function gerarExcelFaltas(
  ops: FaltaOp[],
  linhas: FaltaLinha[],
  opcoes: { nrPedido: number | string }
): Promise<void> {
  const { workbook: wbModelo, worksheet: wsModelo } = await carregarModelo();

  const wb = new ExcelJS.Workbook();
  wb.creator = 'CASP - Pedidos Sequenciados';
  wb.created = new Date();

  for (const op of ops) {
    const nomeAba = ('OP ' + (op.nr_ord_prod || op.nr_pedcli)).slice(0, 31);
    const ws = clonarPlanilha(wbModelo, wsModelo, wb, nomeAba);

    preencherCabecalho(ws, op);
    const linhasOp = linhas.filter(l => l.nr_ord_prod === op.nr_ord_prod);
    preencherTabelaItens(ws, linhasOp);

    // Repete as linhas do cabeçalho (título até o cabeçalho da tabela)
    // em toda página impressa, quando a relação de faltas passar de
    // uma página — sem isso, só a 1a página mostra pedido/cliente/OP.
    ws.pageSetup.printTitlesRow = `1:${LINHA_TABELA_CABECALHO}`;

    try {
      const base64 = gerarBarcodeBase64(op.codigo_barra || String(op.nr_ord_prod || op.nr_pedcli));
      const imageId = wb.addImage({ base64, extension: 'png' });
      ws.addImage(imageId, { tl: BARCODE_ANCORA, ext: BARCODE_TAMANHO });
    } catch {
      // Sem canvas/DOM disponível (não deveria acontecer no navegador) —
      // não trava a geração da planilha por causa do código de barras.
    }
  }

  const buffer = await wb.xlsx.writeBuffer();
  const blob = new Blob([buffer], { type: 'application/octet-stream' });
  const url = URL.createObjectURL(blob);
  const link = document.createElement('a');
  link.href = url;
  link.download = `relacao-faltas-pedido-${opcoes.nrPedido}.xlsx`;
  document.body.appendChild(link);
  link.click();
  document.body.removeChild(link);
  URL.revokeObjectURL(url);
}

async function carregarModelo(): Promise<{ workbook: ExcelJS.Workbook; worksheet: ExcelJS.Worksheet }> {
  const resposta = await fetch(URL_TEMPLATE);
  if (!resposta.ok) {
    throw new Error(`Não foi possível carregar o modelo do Excel (${URL_TEMPLATE}): HTTP ${resposta.status}`);
  }
  const buffer = await resposta.arrayBuffer();
  const workbook = new ExcelJS.Workbook();
  await workbook.xlsx.load(buffer);

  const worksheet = workbook.getWorksheet(ABA_MODELO);
  if (!worksheet) {
    throw new Error(`A aba "${ABA_MODELO}" não foi encontrada no modelo (${URL_TEMPLATE}).`);
  }
  return { workbook, worksheet };
}

/**
 * Clona uma planilha (valores, estilos, mesclagens, larguras de coluna,
 * alturas de linha e imagens embutidas — inclusive a logo) pra dentro
 * de outro workbook. Equivalente ao `Sheets:Item("Modelo"):COPY(...)`
 * do macro original, só que ExcelJS não tem um "duplicar aba" pronto,
 * daí a cópia célula a célula (e imagem a imagem) aqui.
 */
function clonarPlanilha(
  wbOrigem: ExcelJS.Workbook, origem: ExcelJS.Worksheet,
  destino: ExcelJS.Workbook, nomeNovo: string
): ExcelJS.Worksheet {
  const nova = destino.addWorksheet(nomeNovo, {
    pageSetup: origem.pageSetup,
    views: origem.views
  });

  origem.columns.forEach((col, idx) => {
    nova.getColumn(idx + 1).width = col.width;
  });

  origem.eachRow({ includeEmpty: true }, (linha, numeroLinha) => {
    const novaLinha = nova.getRow(numeroLinha);
    if (linha.height) novaLinha.height = linha.height;
    linha.eachCell({ includeEmpty: true }, (celula, numeroColuna) => {
      const novaCelula = novaLinha.getCell(numeroColuna);
      novaCelula.value = celula.value;
      novaCelula.style = { ...celula.style };
    });
    novaLinha.commit();
  });

  for (const range of origem.model.merges) {
    nova.mergeCells(range);
  }

  // Imagens embutidas no modelo (logo da CASP) - sem isso a aba clonada
  // fica sem a logo, já que ela não é um valor/estilo de célula comum.
  for (const img of origem.getImages()) {
    const media = wbOrigem.getImage(Number(img.imageId));
    const novoId = destino.addImage(media);
    nova.addImage(novoId, img.range);
  }

  return nova;
}

function preencherCabecalho(ws: ExcelJS.Worksheet, op: FaltaOp): void {
  ws.getCell(CEL_PEDIDO).value = op.nr_pedcli ?? '-';
  ws.getCell(CEL_REPRESENTANTE).value = op.representante || '-';
  ws.getCell(CEL_DATA_ENTREGA).value = dateBr(op.dt_entrega);
  ws.getCell(CEL_CLIENTE).value = op.nome_emit || '-';
  ws.getCell(CEL_OP).value = op.nr_ord_prod || '-';
  ws.getCell(CEL_SITUACAO).value = op.situacao || '-';
  ws.getCell(CEL_QT_ORDEM).value = op.qt_ordem || '-';
  ws.getCell(CEL_ITEM_PAI).value = op.item_pai || '-';
  ws.getCell(CEL_DESC_ITEM_PAI).value = op.desc_item_pai || '-';
  // Data/Hora de geração (topo direito) já vêm do próprio modelo como
  // fórmulas =TODAY()/=NOW() - recalculam sozinhas ao abrir no Excel,
  // não precisam ser sobrescritas aqui.
}

function preencherTabelaItens(ws: ExcelJS.Worksheet, linhas: FaltaLinha[]): void {
  const estiloBorda: Partial<ExcelJS.Border> = { style: 'thin', color: { argb: 'FF999999' } };
  const borda: Partial<ExcelJS.Borders> = { top: estiloBorda, left: estiloBorda, bottom: estiloBorda, right: estiloBorda };

  const mesclarEBordear = (linha: number, [ini, fim]: readonly [number, number], valor: string | number, numFmt?: string) => {
    if (fim > ini) ws.mergeCells(linha, ini, linha, fim);
    for (let c = ini; c <= fim; c++) ws.getCell(linha, c).border = borda;
    const cell = ws.getCell(linha, ini);
    cell.value = valor;
    if (numFmt) cell.numFmt = numFmt;
    cell.alignment = { vertical: 'middle', wrapText: true };
    return cell;
  };

  linhas.forEach((l, idx) => {
    const r = LINHA_PRIMEIRO_ITEM + idx;
    mesclarEBordear(r, COLUNAS_TABELA.item, l.it_codigo);
    mesclarEBordear(r, COLUNAS_TABELA.descricao, l.desc_item);
    mesclarEBordear(r, COLUNAS_TABELA.quantidade, l.quantidade, '#,##0.00');
    mesclarEBordear(r, COLUNAS_TABELA.un, l.un).alignment = { vertical: 'middle', horizontal: 'center' };
    mesclarEBordear(r, COLUNAS_TABELA.peso, l.peso, '#,##0.00');
    mesclarEBordear(r, COLUNAS_TABELA.percFalta, l.perc_falta, '0.0%');
    mesclarEBordear(r, COLUNAS_TABELA.atende, l.atende).alignment = { vertical: 'middle', horizontal: 'center' };
    mesclarEBordear(r, COLUNAS_TABELA.saldoEstoq, l.saldo_estoq, '#,##0.00');
    mesclarEBordear(r, COLUNAS_TABELA.local, l.local);
    mesclarEBordear(r, COLUNAS_TABELA.observacao, l.observacao);
  });

  // Borda no cabeçalho da tabela também (já vem do modelo, mas garante
  // consistência caso o modelo seja atualizado sem essa formatação).
  for (let c = 1; c <= ULTIMA_COLUNA; c++) {
    ws.getCell(LINHA_TABELA_CABECALHO, c).border = borda;
  }
}

function gerarBarcodeBase64(texto: string): string {
  const canvas = document.createElement('canvas');
  // Sem texto embaixo (displayValue) - fica mais parecido com o
  // código de barras "puro" que a fonte especial do relatório
  // original desenhava, e cabe melhor na área reservada no modelo.
  JsBarcode(canvas, texto, { format: 'CODE128', displayValue: false, height: 40, margin: 4 });
  return canvas.toDataURL('image/png').split(',')[1];
}
