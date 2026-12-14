/** Substitui o pipe numberBr do Angular/AngularJS — mesma lógica, função pura. */
export function numberBr(valor: unknown, decimais = 2): string {
  const num = Number(valor);
  if (valor === null || valor === undefined || Number.isNaN(num)) return '-';

  return num.toLocaleString('pt-BR', {
    minimumFractionDigits: decimais,
    maximumFractionDigits: decimais
  });
}

/**
 * Versão compacta pra espaços apertados (ex: centro de um donut) — evita
 * texto longo quebrando linha num círculo pequeno. 1.225.000 -> "1,2 mi",
 * 25000 -> "25 mil". O valor cheio continua disponível em numberBr() pra
 * onde tem espaço (cartões, legenda etc).
 */
export function numberCompactoBr(valor: unknown, decimais = 1): string {
  const num = Number(valor);
  if (valor === null || valor === undefined || Number.isNaN(num)) return '-';
  const abs = Math.abs(num);
  if (abs >= 1_000_000) return `${numberBr(num / 1_000_000, decimais)} mi`;
  if (abs >= 1_000) return `${numberBr(num / 1_000, decimais)} mil`;
  return numberBr(num, 0);
}
