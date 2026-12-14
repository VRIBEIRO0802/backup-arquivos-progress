import * as XLSX from 'xlsx';
import type { ColunaEstado, LinhaRelatorio } from './report.models';
import { dateBr } from '../shared/dateBr';

export function exportarExcel(
  linhas: LinhaRelatorio[],
  colunas: ColunaEstado[],
  opcoes: { appId: string; tituloExcel: string; comFiltro: boolean }
): void {
  const subtitulo =
    'Gerado em ' + new Date().toLocaleString('pt-BR') +
    (opcoes.comFiltro ? ' · com filtro aplicado' : '');

  const headers = colunas.map(c => c.label);

  const linhasExcel = linhas.map(item =>
    colunas.map(c => {
      if (c.tipo === 'numero') return Number(item[c.key]) || 0;
      if (c.tipo === 'data') return dateBr(item[c.key]);
      return item[c.key] ?? '';
    })
  );

  const aoa: unknown[][] = [[opcoes.tituloExcel], [subtitulo], headers, ...linhasExcel];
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
    const casas = c.casasDecimais ?? 2;
    const formato = casas > 0 ? `#,##0.${'0'.repeat(casas)}` : '#,##0';
    for (let r = 3; r < aoa.length; r++) {
      const addr = XLSX.utils.encode_cell({ r, c: colIdx });
      if (ws[addr]) ws[addr].z = formato;
    }
  });

  const wb = XLSX.utils.book_new();
  XLSX.utils.book_append_sheet(wb, ws, 'Dados');
  XLSX.writeFile(wb, `${opcoes.appId}.xlsx`);
}
