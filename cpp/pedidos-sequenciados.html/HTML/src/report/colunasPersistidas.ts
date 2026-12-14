import type { ColunaConfig, ColunaEstado } from './report.models';

interface ColunaSalva { key: string; visivel: boolean; }

function chave(appId: string): string {
  return `relatorio_${appId}_colunas_v1`;
}

export function carregarColunas(appId: string, colunasConfig: ColunaConfig[]): ColunaEstado[] {
  const padrao: ColunaEstado[] = colunasConfig.map(c => ({ ...c, visivel: true }));

  try {
    const salvo = localStorage.getItem(chave(appId));
    if (!salvo) return padrao;

    const listaSalva: ColunaSalva[] = JSON.parse(salvo);
    const padraoPorKey = new Map(padrao.map(c => [c.key, c]));

    const resultado: ColunaEstado[] = [];
    const jaColocadas = new Set<string>();

    for (const item of listaSalva) {
      const def = padraoPorKey.get(item.key);
      if (!def) continue;
      resultado.push({ ...def, visivel: !!item.visivel });
      jaColocadas.add(item.key);
    }

    for (const c of padrao) {
      if (!jaColocadas.has(c.key)) resultado.push({ ...c });
    }

    return resultado;
  } catch {
    return padrao;
  }
}

export function salvarColunas(appId: string, colunas: ColunaEstado[]): void {
  const lista: ColunaSalva[] = colunas.map(c => ({ key: c.key, visivel: c.visivel }));
  localStorage.setItem(chave(appId), JSON.stringify(lista));
}
