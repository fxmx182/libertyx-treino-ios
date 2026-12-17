// Chave do app, corpo e aparelho: os erros que acontecem antes de chamar a IA.
import assert from 'node:assert/strict';
import { test } from 'node:test';

import { corpoPadrao, criarAmbiente, enviarMensagem, pedirSaude } from './ajuda-testes.js';

test('a saúde responde sem chave e sem aparelho', async () => {
  const ambiente = await criarAmbiente();
  try {
    const resposta = await pedirSaude(ambiente.url);
    assert.equal(resposta.status, 200);
    assert.deepEqual(await resposta.json(), { ok: true });
  } finally {
    await ambiente.fechar();
  }
});

test('chave errada devolve 401', async () => {
  const ambiente = await criarAmbiente();
  try {
    const resposta = await enviarMensagem(ambiente.url, corpoPadrao(), { chave: 'outra-coisa' });
    assert.equal(resposta.status, 401);
    assert.match((await resposta.json()).erro, /inválida/);
  } finally {
    await ambiente.fechar();
  }
});

test('sem chave devolve 401', async () => {
  const ambiente = await criarAmbiente();
  try {
    const resposta = await enviarMensagem(ambiente.url, corpoPadrao(), { chave: null });
    assert.equal(resposta.status, 401);
  } finally {
    await ambiente.fechar();
  }
});

test('sem aparelho devolve 400', async () => {
  const ambiente = await criarAmbiente();
  try {
    const resposta = await enviarMensagem(ambiente.url, corpoPadrao(), { aparelho: null });
    assert.equal(resposta.status, 400);
    assert.match((await resposta.json()).erro, /X-Aparelho/);
  } finally {
    await ambiente.fechar();
  }
});

test('corpo que não é JSON devolve 400', async () => {
  const ambiente = await criarAmbiente();
  try {
    const resposta = await enviarMensagem(ambiente.url, 'isso não é JSON');
    assert.equal(resposta.status, 400);
    assert.match((await resposta.json()).erro, /JSON/);
  } finally {
    await ambiente.fechar();
  }
});

test('sem mensagens devolve 400', async () => {
  const ambiente = await criarAmbiente();
  try {
    const resposta = await enviarMensagem(ambiente.url, { mensagens: [] });
    assert.equal(resposta.status, 400);
  } finally {
    await ambiente.fechar();
  }
});

test('papel desconhecido devolve 400', async () => {
  const ambiente = await criarAmbiente();
  try {
    const resposta = await enviarMensagem(ambiente.url, {
      mensagens: [{ papel: 'robô', texto: 'oi' }],
    });
    assert.equal(resposta.status, 400);
    assert.match((await resposta.json()).erro, /papel/);
  } finally {
    await ambiente.fechar();
  }
});

test('última mensagem do personal devolve 400', async () => {
  const ambiente = await criarAmbiente();
  try {
    const resposta = await enviarMensagem(ambiente.url, {
      mensagens: [
        { papel: 'usuario', texto: 'oi' },
        { papel: 'personal', texto: 'opa' },
      ],
    });
    assert.equal(resposta.status, 400);
    assert.match((await resposta.json()).erro, /última mensagem/);
  } finally {
    await ambiente.fechar();
  }
});

test('texto maior que 4.000 caracteres devolve 400', async () => {
  const ambiente = await criarAmbiente();
  try {
    const resposta = await enviarMensagem(ambiente.url, {
      mensagens: [{ papel: 'usuario', texto: 'a'.repeat(4001) }],
    });
    assert.equal(resposta.status, 400);
    assert.match((await resposta.json()).erro, /4000/);
  } finally {
    await ambiente.fechar();
  }
});

test('corpo acima de 200 KB devolve 400', async () => {
  const ambiente = await criarAmbiente();
  try {
    const resposta = await enviarMensagem(ambiente.url, {
      mensagens: [{ papel: 'usuario', texto: 'a'.repeat(201 * 1024) }],
    });
    assert.equal(resposta.status, 400);
    assert.match((await resposta.json()).erro, /grande demais/);
  } finally {
    await ambiente.fechar();
  }
});