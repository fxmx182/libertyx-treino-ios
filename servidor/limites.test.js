// Limites de uso por aparelho, com relógio injetável. Nada de esperar de verdade.
import assert from 'node:assert/strict';
import { existsSync, readdirSync } from 'node:fs';
import { test } from 'node:test';

import { criarContador } from './contador-uso.js';
import { criarIaFalsa } from './ia-falsa.js';
import { APARELHO, corpoPadrao, criarAmbiente, enviarMensagem } from './ajuda-testes.js';

const HORA = 60 * 60 * 1000;

function relogio(inicial) {
  let instante = inicial;
  return { agora: () => instante, avancar: (ms) => { instante += ms; } };
}

async function ambienteComIA(opcoes = {}) {
  const ia = await criarIaFalsa({ pedacos: ['ok'] });
  const ambiente = await criarAmbiente({ ...opcoes, iaUrl: ia.url });
  return {
    ia,
    ambiente,
    fechar: async () => { await ambiente.fechar(); await ia.fechar(); },
  };
}

test('30 mensagens por hora e a 31ª leva 429', async () => {
  const { ambiente, fechar } = await ambienteComIA({ config: { limiteHora: 30 } });
  try {
    for (let i = 0; i < 30; i += 1) {
      const resposta = await enviarMensagem(ambiente.url, corpoPadrao());
      assert.equal(resposta.status, 200, `mensagem ${i + 1}`);
      await resposta.text();
    }
    const resposta = await enviarMensagem(ambiente.url, corpoPadrao());
    assert.equal(resposta.status, 429);
    assert.match((await resposta.json()).erro, /desta hora; volte em 60 min/);
  } finally {
    await fechar();
  }
});

test('depois de uma hora o limite da hora libera', async () => {
  const relogioFake = relogio(Date.parse('2026-12-18T09:00:00Z'));
  const { ambiente, fechar } = await ambienteComIA({
    agora: relogioFake.agora,
    config: { limiteHora: 2, limiteDia: 100 },
  });
  try {
    assert.equal((await enviarMensagem(ambiente.url, corpoPadrao())).status, 200);
    assert.equal((await enviarMensagem(ambiente.url, corpoPadrao())).status, 200);
    assert.equal((await enviarMensagem(ambiente.url, corpoPadrao())).status, 429);
    relogioFake.avancar(HORA + 60 * 1000);
    assert.equal((await enviarMensagem(ambiente.url, corpoPadrao())).status, 200);
  } finally {
    await fechar();
  }
});

test('o limite do dia vale mesmo com a hora livre', async () => {
  const relogioFake = relogio(Date.parse('2026-12-18T09:00:00Z'));
  const { ambiente, fechar } = await ambienteComIA({
    agora: relogioFake.agora,
    config: { limiteHora: 100, limiteDia: 5 },
  });
  try {
    for (let i = 0; i < 5; i += 1) {
      assert.equal((await enviarMensagem(ambiente.url, corpoPadrao())).status, 200);
      relogioFake.avancar(60 * 1000);
    }
    const resposta = await enviarMensagem(ambiente.url, corpoPadrao());
    assert.equal(resposta.status, 429);
    assert.match((await resposta.json()).erro, /deste dia; volte em \d+ h/);
  } finally {
    await fechar();
  }
});

test('o uso fica em DADOS/uso.json e sobrevive a um novo contador', async () => {
  const relogioFake = relogio(Date.parse('2026-12-18T09:00:00Z'));
  const { ambiente, fechar } = await ambienteComIA({ agora: relogioFake.agora, config: { limiteHora: 2 } });
  try {
    await enviarMensagem(ambiente.url, corpoPadrao());
    await enviarMensagem(ambiente.url, corpoPadrao());
    const caminho = `${ambiente.pasta}/uso.json`;
    assert.ok(existsSync(caminho), 'uso.json tem de existir');
    assert.deepEqual(readdirSync(ambiente.pasta), ['uso.json'], 'não sobra arquivo .tmp');

    const contadorDeNovo = criarContador({
      caminho,
      limiteHora: 2,
      limiteDia: 100,
      agora: relogioFake.agora,
    });
    assert.equal(contadorDeNovo.checar(APARELHO).ok, false, 'o limite continua valendo após reler o arquivo');
  } finally {
    await fechar();
  }
});

test('cada aparelho conta separado', async () => {
  const { ambiente, fechar } = await ambienteComIA({ config: { limiteHora: 1, limiteDia: 10 } });
  try {
    assert.equal((await enviarMensagem(ambiente.url, corpoPadrao())).status, 200);
    assert.equal((await enviarMensagem(ambiente.url, corpoPadrao())).status, 429);
    const outro = await enviarMensagem(ambiente.url, corpoPadrao(), { aparelho: 'bbbb2222-3333-4444-5555-666666666666' });
    assert.equal(outro.status, 200);
  } finally {
    await fechar();
  }
});