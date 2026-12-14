import * as XLSX from 'xlsx';
import type { ColunaDef, SaldoItem } from './models';

export function exportarExcel(
  linhas: SaldoItem[],
  colunas: ColunaDef[],
  opcoes: { comFiltro: boolean; somenteAbaixoMinimo: boolean }
): void {
  const titulo = 'RELATÓRIO DE SALDO - DEP: PRP';
  const subtitulo =
    'Gerado em ' + new Date().toLocaleString('pt-BR') +
    (opcoes.comFiltro ? ' · com filtro aplicado' : '') +
    (opcoes.somenteAbaixoMinimo ? ' · somente abaixo do mínimo' : '');

  const headers = colunas.map(c => c.label);

  const linhasExcel = linhas.map(item =>
    colunas.map(c => (c.tipo === 'numero' ? Number(item[c.key]) || 0 : item[c.key] ?? ''))
  );

  const aoa: unknown[][] = [[titulo], [subtitulo], headers, ...linhasExcel];
  const ws = XLSX.utils.aoa_to_sheet(aoa);

  ws['!merges'] = [
    { s: { r: 0, c: 0 }, e: { r: 0, c: colunas.length - 1 } },
    { s: { r: 1, c: 0 }, e: { r: 1, c: colunas.length - 1 } }
  ];

  ws['!cols'] = colunas.map(c => ({
    wch: Math.max(c.label.length + 2, c.tipo === 'numero' ? 14 : 18)
  }));

  colunas.forEach((c, colIdx) => {
    if (c.tipo !== 'numero') return;
    for (let r = 3; r < aoa.length; r++) {
      const addr = XLSX.utils.encode_cell({ r, c: colIdx });
      if (ws[addr]) ws[addr].z = '#,##0.000';
    }
  });

  const wb = XLSX.utils.book_new();
  XLSX.utils.book_append_sheet(wb, ws, 'Saldo PRP');
  XLSX.writeFile(wb, 'Saldo_Estoque_Reposicao_PRP.xlsx');
}
