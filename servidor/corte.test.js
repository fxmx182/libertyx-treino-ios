// O corte do que vai para a IA: últimas 20 mensagens e ~16.000 caracteres.
import assert from 'node:assert/strict';
import { test } from 'node:test';

import { CARACTERES_MAXIMOS, cortarMensagens } from './mensagens.js';

const mensagem = (texto) => ({ papel: 'usuario', texto });

test('guarda só as últimas 20 mensagens', () => {
  const mensagens = Array.from({ length: 30 }, (_, i) => mensagem(`m${i}`));
  const cortadas = cortarMensagens(mensagens);
  assert.equal(cortadas.length, 20);
  assert.equal(cortadas[0].texto, 'm10');
  assert.equal(cortadas.at(-1).texto, 'm29');
});

test('corta das mais antigas até caber em 16.000 caracteres', () => {
  const mensagens = Array.from({ length: 20 }, () => mensagem('x'.repeat(1000)));
  const cortadas = cortarMensagens(mensagens);
  const total = cortadas.reduce((soma, m) => soma + m.texto.length, 0);
  assert.ok(total <= CARACTERES_MAXIMOS, `total ${total}`);
  assert.equal(cortadas.length, 16);
  assert.equal(cortadas.at(-1).texto, 'x'.repeat(1000));
});

test('uma mensagem só nunca é cortada', () => {
  const cortadas = cortarMensagens([mensagem('x'.repeat(CARACTERES_MAXIMOS + 1))]);
  assert.equal(cortadas.length, 1);
  assert.ok(cortadas[0].texto.length > CARACTERES_MAXIMOS);
});

test('conversa pequena passa inteira', () => {
  const mensagens = [mensagem('oi'), mensagem('tudo bem?')];
  assert.deepEqual(cortarMensagens(mensagens), mensagens);
});