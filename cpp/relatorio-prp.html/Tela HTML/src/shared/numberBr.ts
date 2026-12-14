/** Substitui o pipe numberBr do Angular/AngularJS — mesma lógica, função pura. */
export function numberBr(valor: unknown, decimais = 3): string {
  const num = Number(valor);
  if (valor === null || valor === undefined || Number.isNaN(num)) return '-';

  const casas = Number.isInteger(num) ? 0 : decimais;
  return num.toLocaleString('pt-BR', {
    minimumFractionDigits: casas,
    maximumFractionDigits: casas
  });
}
