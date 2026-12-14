/** Formata uma data (ISO "yyyy-mm-dd", "yyyy-mm-ddTHH:mm:ss" ou Date) para dd/mm/aaaa. */
export function dateBr(valor: unknown): string {
  if (valor === null || valor === undefined || valor === '') return '-';

  const texto = String(valor);
  const isoMatch = texto.match(/^(\d{4})-(\d{2})-(\d{2})/);
  if (isoMatch) {
    const [, ano, mes, dia] = isoMatch;
    return `${dia}/${mes}/${ano}`;
  }

  const data = new Date(texto);
  if (!Number.isNaN(data.getTime())) return data.toLocaleDateString('pt-BR');

  return texto;
}
