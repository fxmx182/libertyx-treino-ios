// A IA atende um pedido por vez: fila, tempo máximo, IA fora do ar e o app que
// desconecta no meio.
import assert from 'node:assert/strict';
import { request } from 'node:http';
import { test } from 'node:test';

import { criarFila } from './fila.js';
import { criarIaFalsa, criarIaFora } from './ia-falsa.js';
import { APARELHO, CHAVE, corpoPadrao, criarAmbiente, enviarMensagem } from './ajuda-testes.js';

async function esperar(condicao, limiteMs = 3000) {
  const inicio = Date.now();
  while (Date.now() < inicio + limiteMs) {
    if (condicao()) return true;
    await new Promise((resolver) => setTimeout(resolver, 20));
  }
  return false;
}

test('IA fora do ar devolve 503', async () => {
  const ambiente = await criarAmbiente({ iaUrl: await criarIaFora() });
  try {
    const resposta = await enviarMensagem(ambiente.url, corpoPadrao());
    assert.equal(resposta.status, 503);
    assert.match((await resposta.json()).erro, /fora do ar/);
  } finally {
    await ambiente.fechar();
  }
});

test('fila cheia devolve 503 na hora', async () => {
  const ia = await criarIaFalsa({ pedacos: ['ok'], atraso: 400 });
  const ambiente = await criarAmbiente({ iaUrl: ia.url, fila: criarFila({ capacidade: 1 }) });
  try {
    const respostas = await Promise.all([
      enviarMensagem(ambiente.url, corpoPadrao('a')),
      enviarMensagem(ambiente.url, corpoPadrao('b')),
      enviarMensagem(ambiente.url, corpoPadrao('c')),
    ]);
    const corpos = await Promise.all(respostas.map((r) => r.text()));
    const negadas = corpos.filter((_, i) => respostas[i].status === 503);
    assert.equal(negadas.length, 1, 'com a fila de 1, um pedido passa e o terceiro é negado');
    assert.match(JSON.parse(negadas[0]).erro, /atendendo outras pessoas, tente em instantes/);
    assert.equal(respostas.filter((r) => r.status === 200).length, 2);
  } finally {
    await ambiente.fechar();
    await ia.fechar();
  }
});

test('resposta que demora demais estoura o tempo máximo', async () => {
  const ia = await criarIaFalsa({ silencioso: true });
  const ambiente = await criarAmbiente({ iaUrl: ia.url, fila: criarFila({ tempoMaximo: 60 }) });
  try {
    const resposta = await enviarMensagem(ambiente.url, corpoPadrao());
    assert.equal(resposta.status, 503);
    assert.match((await resposta.json()).erro, /demorou demais/);
  } finally {
    await ambiente.fechar();
    await ia.fechar();
  }
});

test('app que desconecta aborta a chamada à IA', async () => {
  const ia = await criarIaFalsa({ pedacos: ['ok', 'ok'], atraso: 250 });
  const ambiente = await criarAmbiente({ iaUrl: ia.url });
  const alvo = new URL('/api/personal/mensagem', ambiente.url);
  try {
    const requisicao = request({
      hostname: alvo.hostname,
      port: alvo.port,
      path: alvo.pathname,
      method: 'POST',
      headers: {
        'content-type': 'application/json',
        'x-chave-app': CHAVE,
        'x-aparelho': APARELHO,
      },
    }, (resposta) => resposta.resume());
    requisicao.on('error', () => {});
    requisicao.write(JSON.stringify(corpoPadrao('oi')));
    requisicao.end();

    assert.equal(await esperar(() => ia.pedidos.length === 1), true, 'a IA tem de receber o pedido');
    requisicao.destroy();
    assert.equal(await esperar(() => ia.abortados() > 0), true, 'a IA tem de ver a conexão cair');
  } finally {
    await ambiente.fechar();
    await ia.fechar();
  }
});