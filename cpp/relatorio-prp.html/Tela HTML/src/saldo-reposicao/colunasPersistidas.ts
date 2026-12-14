import { COLUNAS_PADRAO } from './models';
import type { ColunaDef } from './models';

const CHAVE_STORAGE = 'saldo_reposicao_colunas_v2';
interface ColunaSalva { key: string; visivel: boolean; }

export function carregarColunas(): ColunaDef[] {
  try {
    const salvo = localStorage.getItem(CHAVE_STORAGE);
    if (!salvo) return estruturaClonada(COLUNAS_PADRAO);

    const listaSalva: ColunaSalva[] = JSON.parse(salvo);
    const padraoPorKey = new Map(COLUNAS_PADRAO.map(c => [c.key, c]));

    const resultado: ColunaDef[] = [];
    const jaColocadas = new Set<string>();

    for (const item of listaSalva) {
      const def = padraoPorKey.get(item.key as ColunaDef['key']);
      if (!def) continue;
      resultado.push({ ...def, visivel: !!item.visivel });
      jaColocadas.add(item.key);
    }

    for (const c of COLUNAS_PADRAO) {
      if (!jaColocadas.has(c.key)) resultado.push({ ...c });
    }

    return resultado;
  } catch {
    return estruturaClonada(COLUNAS_PADRAO);
  }
}

export function salvarColunas(colunas: ColunaDef[]): void {
  const lista: ColunaSalva[] = colunas.map(c => ({ key: c.key, visivel: c.visivel }));
  localStorage.setItem(CHAVE_STORAGE, JSON.stringify(lista));
}

function estruturaClonada(colunas: ColunaDef[]): ColunaDef[] {
  return colunas.map(c => ({ ...c }));
}
