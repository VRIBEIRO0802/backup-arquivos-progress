const API_BASE_URL = `${window.location.origin}/api/cpp/v1/api_saldo_reposicao/`;

/**
 * Substitui o TotvsApiService (Angular)/createTotvsReq (AngularJS). Usa
 * fetch nativo em vez de HttpClient/$http — não precisa de lib extra pra
 * requisição HTTP simples como essa.
 */
export async function postTotvs<T>(endpoint: string, payload?: unknown): Promise<T> {
  const resposta = await fetch(API_BASE_URL + endpoint, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(payload || { vazio: 'vazio' })
  });

  if (!resposta.ok) {
    throw new Error(`Requisição falhou: ${resposta.status}`);
  }

  return resposta.json() as Promise<T>;
}
