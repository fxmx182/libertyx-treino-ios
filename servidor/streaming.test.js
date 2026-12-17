// O stream para o app: pedaços na ordem, "fim" no final e erro no meio.
import assert from 'node:assert/strict';
import { test } from 'node:test';

import { criarIaFalsa } from './ia-falsa.js';
import { corpoPadrao, criarAmbiente, enviarMensagem, lerStream } from './ajuda-testes.js';

async function ambienteComIA(opcoesIA, opcoes = {}) {
  const ia = await criarIaFalsa(opcoesIA);
  const ambiente = await criarAmbiente({ ...opcoes, iaUrl: ia.url });
  return { ia, ambiente, fechar: async () => { await ambiente.fechar(); await ia.fechar(); } };
}

test('repassa os pedaços na ordem e termina com fim', async () => {
  const { ia, ambiente, fechar } = await ambienteComIA({ pedacos: ['Olá', ' Mariana', '!'] });
  try {
    const resposta = await enviarMensagem(ambiente.url, corpoPadrao('oi'));
    assert.equal(resposta.status, 200);
    assert.match(resposta.headers.get('content-type'), /text\/event-stream/);

    const stream = await lerStream(resposta);
    assert.deepEqual(stream.textos, ['Olá', ' Mariana', '!']);
    assert.equal(stream.fim, true);
    assert.equal(stream.erro, null);

    const pedido = ia.pedidos[0];
    assert.equal(pedido.corpo.model, 'qwen4');
    assert.equal(pedido.corpo.stream, true);
    assert.equal(pedido.corpo.temperature, 0.7);
    assert.equal(pedido.corpo.max_tokens, 1200);
    assert.equal(pedido.headers.authorization, 'Bearer chave-da-ia');
    assert.equal(pedido.corpo.messages[0].role, 'system');
    assert.match(pedido.corpo.messages[0].content, /Personal LibertyX/);
    assert.deepEqual(pedido.corpo.messages[1], { role: 'user', content: 'oi' });
  } finally {
    await fechar();
  }
});

test('só as últimas 20 mensagens vão para a IA', async () => {
  const { ia, ambiente, fechar } = await ambienteComIA({ pedacos: ['ok'] });
  try {
    const mensagens = [
      ...Array.from({ length: 25 }, (_, i) => ({ papel: 'usuario', texto: `m${i}` })),
      { papel: 'usuario', texto: 'agora' },
    ];
    const resposta = await enviarMensagem(ambiente.url, { mensagens });
    await resposta.text();
    const paraIA = ia.pedidos[0].corpo.messages;
    assert.equal(paraIA.length, 21); // system + 20
    assert.equal(paraIA[1].content, 'm6');
    assert.equal(paraIA.at(-1).content, 'agora');
  } finally {
    await fechar();
  }
});

test('reasoning_content é ignorado', async () => {
  const { ambiente, fechar } = await ambienteComIA({
    pedacos: [{ reasoning_content: 'pensando…' }, 'Resposta curta'],
  });
  try {
    const stream = await lerStream(await enviarMensagem(ambiente.url, corpoPadrao()));
    assert.deepEqual(stream.textos, ['Resposta curta']);
    assert.equal(stream.fim, true);
  } finally {
    await fechar();
  }
});

test('a IA cai no meio da resposta → evento de erro no stream', async () => {
  const { ambiente, fechar } = await ambienteComIA({ pedacos: ['Olá', 'e', 'mais'], cortarDepois: 1 });
  try {
    const stream = await lerStream(await enviarMensagem(ambiente.url, corpoPadrao()));
    assert.equal(stream.fim, false);
    assert.match(stream.erro, /fora do ar/);
  } finally {
    await fechar();
  }
});