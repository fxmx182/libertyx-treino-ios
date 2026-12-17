// IA falsa para os testes: um servidor local que fala em stream igual à IA de
// verdade. Os testes rodam com --network none, então nada sai do contêainer.
import { createServer } from 'node:http';

// `pedacos`: string vira delta.content; objeto vira o delta inteiro (dá para
// testar o descarte do reasoning_content). `silencioso`: nunca responde.
export async function criarIaFalsa({ pedacos = [], atraso = 0, status = 200, silencioso = false, cortarDepois } = {}) {
  const pedidos = [];
  let abortados = 0;

  const servidor = createServer((requisicao, resposta) => {
    let corpo = '';
    requisicao.on('data', (pedaco) => { corpo += pedaco; });
    requisicao.on('end', async () => {
      pedidos.push({ corpo: JSON.parse(corpo), headers: requisicao.headers });
      if (silencioso) return;
      // `connection: close` para o teste não ficar esperando o keep-alive do fetch.
      resposta.writeHead(status, { 'content-type': 'text/event-stream', connection: 'close' });
      let escritos = 0;
      for (const pedaco of pedacos) {
        if (atraso) await new Promise((resolver) => setTimeout(resolver, atraso));
        const delta = typeof pedaco === 'string' ? { content: pedaco } : pedaco;
        resposta.write(`data: ${JSON.stringify({ choices: [{ delta }] })}\n\n`);
        escritos += 1;
        // Corta a conexão no meio da resposta: é o "erro no stream".
        if (cortarDepois !== undefined && escritos >= cortarDepois) {
          resposta.destroy();
          return;
        }
      }
      resposta.write('data: [DONE]\n\n');
      resposta.end();
    });
    // Cliente que cai no meio: a resposta nunca termina.
    resposta.on('close', () => { if (!resposta.writableEnded) abortados += 1; });
  });

  await new Promise((resolver) => servidor.listen(0, '127.0.0.1', resolver));

  return {
    url: `http://127.0.0.1:${servidor.address().port}/v1/chat/completions`,
    pedidos,
    abortados: () => abortados,
    // Derruba as conexões antes de fechar: senão o close espera o keep-alive do
    // fetch (4 s) e o teste demora à toa.
    fechar: () => new Promise((resolver) => {
      servidor.closeAllConnections();
      servidor.close(resolver);
    }),
  };
}

// Uma porta que ninguém atende: é o "IA fora do ar".
export async function criarIaFora() {
  const servidor = createServer();
  await new Promise((resolver) => servidor.listen(0, '127.0.0.1', resolver));
  const porta = servidor.address().port;
  await new Promise((resolver) => servidor.close(resolver));
  return `http://127.0.0.1:${porta}/v1/chat/completions`;
}