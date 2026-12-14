/**
 * Diferença em relação ao do Saldo/Reposição: lá a URL base era fixa
 * (só existia um relatório). Aqui é genérico — quem informa é o
 * RelatorioConfig de cada relatório (config.apiBaseUrl).
 */
export async function postTotvs<T>(apiBaseUrl: string, endpoint: string, payload?: unknown): Promise<T> {
  const resposta = await fetch(apiBaseUrl + endpoint, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(payload || { vazio: 'vazio' })
  });

  if (!resposta.ok) {
    // Inclui o corpo da resposta (quando houver) na mensagem - o
    // Progress costuma devolver o erro real (ABL error, rota nao
    // encontrada, etc.) no corpo, e sem isso so' sobra o status HTTP,
    // que nao ajuda a diagnosticar nada.
    const corpo = await resposta.text().catch(() => '');
    throw new Error(`Requisição falhou: ${resposta.status} ${resposta.statusText}${corpo ? ' — ' + corpo.slice(0, 500) : ''}`);
  }

  return resposta.json() as Promise<T>;
}
