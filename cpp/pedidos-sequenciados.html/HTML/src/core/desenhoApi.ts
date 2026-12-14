/**
 * Cliente pro endpoint de desenho/imagem de item (buscarDesenho/), que mora
 * num módulo TOTVS diferente do resto desta tela (api_buscador_item,
 * projeto Busca-Item) — por isso tem sua própria API_BASE_URL, separada de
 * core/totvsApi.ts. Mesmo padrão usado no relatorio-prp (Saldo/Reposição).
 */
const DESENHO_API_BASE_URL = `${window.location.origin}/api/cep/v1/api_buscador_item/`;

export interface RespostaDesenho {
  l_ok: boolean;
  c_mensagem: string;
  c_extensao: string;
  c_base64: string;
}

export async function buscarDesenhoItem(itCodigo: string): Promise<RespostaDesenho> {
  const resposta = await fetch(DESENHO_API_BASE_URL + 'buscarDesenho/', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ tt_req_desenho: [{ it_codigo: itCodigo }] })
  });

  if (!resposta.ok) {
    throw new Error(`Requisição falhou: ${resposta.status}`);
  }

  const dados = await resposta.json();
  const resultado = dados?.tt_res_desenho?.[0];

  if (!resultado) {
    throw new Error('A API não retornou dados de desenho.');
  }

  return resultado as RespostaDesenho;
}
