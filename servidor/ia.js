// Chamada à IA local (servidor compatível com OpenAI). A IA atende com stream,
// e o servidor repassa cada pedaço para quem chamou.
import { StringDecoder } from 'node:string_decoder';

const FORA_DO_AR = 'A IA do personal está fora do ar; tente em instantes.';
const erroIa = (mensagem) => Object.assign(new Error(mensagem), { status: 503 });
const erroCancelado = () => Object.assign(new Error('pedido cancelado'), { cancelado: true });

// Separa as linhas do stream mesmo quando um pedaço corta uma linha ao meio.
async function* lerLinhas(corpo) {
  const decodificador = new StringDecoder('utf8');
  let pendente = '';
  for await (const pedacoBruto of corpo) {
    pendente += decodificador.write(pedacoBruto);
    let corte = pendente.indexOf('\n');
    while (corte !== -1) {
      yield pendente.slice(0, corte);
      pendente = pendente.slice(corte + 1);
      corte = pendente.indexOf('\n');
    }
  }
  pendente += decodificador.end();
  if (pendente.trim()) yield pendente;
}

// `reasoning_content` (o "pensamento" do modelo) é ignorado: só o texto final.
function pedacoDaLinha(linha) {
  if (!linha.startsWith('data:')) return null;
  const dados = linha.slice('data:'.length).trim();
  if (!dados) return null;
  if (dados === '[DONE]') return { fim: true };
  let json;
  try {
    json = JSON.parse(dados);
  } catch {
    return null;
  }
  const delta = json.choices?.[0]?.delta ?? {};
  return typeof delta.content === 'string' && delta.content ? { texto: delta.content } : null;
}

export async function chamarIA({ url, chave, modelo, mensagens, sinal, aoConectar, aoPedaco }) {
  let resposta;
  try {
    resposta = await fetch(url, {
      method: 'POST',
      headers: { 'content-type': 'application/json', ...(chave ? { authorization: `Bearer ${chave}` } : {}) },
      body: JSON.stringify({ model: modelo, messages: mensagens, stream: true, temperature: 0.7, max_tokens: 1200 }),
      signal: sinal,
    });
  } catch {
    // Abortado é cancelamento (app saiu, tempo estourado), não "IA fora do ar".
    throw sinal.aborted ? erroCancelado() : erroIa(FORA_DO_AR);
  }
  if (!resposta.ok) throw erroIa(FORA_DO_AR);
  aoConectar();

  try {
    for await (const linha of lerLinhas(resposta.body)) {
      if (sinal.aborted) throw erroCancelado();
      const pedaco = pedacoDaLinha(linha);
      if (pedaco?.texto) aoPedaco(pedaco.texto);
      if (pedaco?.fim) break;
    }
  } catch (erro) {
    if (erro.cancelado) throw erro;
    throw erroIa(FORA_DO_AR);
  } finally {
    resposta.body?.destroy?.();
  }
}