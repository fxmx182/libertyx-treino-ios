// Ajuda dos testes: sobe o servidor numa porta livre e conversa com ele.
import { mkdtempSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

import { criarContador } from './contador-uso.js';
import { criarFila } from './fila.js';
import { criarServidor } from './servidor.js';

export const CHAVE = 'segredo-do-app';
export const APARELHO = 'aaaa1111-2222-3333-4444-555555555555';

export async function criarAmbiente(opcoes = {}) {
  const pasta = mkdtempSync(join(tmpdir(), 'personal-'));
  const config = {
    porta: 0,
    iaUrl: opcoes.iaUrl ?? 'http://127.0.0.1:1/v1/chat/completions',
    iaChave: 'chave-da-ia',
    iaModelo: 'qwen4',
    chaveApp: CHAVE,
    dados: pasta,
    limiteHora: 30,
    limiteDia: 150,
    ...opcoes.config,
  };

  const contador = opcoes.contador ?? criarContador({
    caminho: join(pasta, 'uso.json'),
    limiteHora: config.limiteHora,
    limiteDia: config.limiteDia,
    agora: opcoes.agora,
  });
  const fila = opcoes.fila ?? criarFila(opcoes.filaOpcoes);

  const servidor = criarServidor({
    config,
    contador,
    fila,
    agora: opcoes.agora ?? Date.now,
    log: opcoes.log ?? (() => {}),
  });
  await new Promise((resolver) => servidor.listen(0, '127.0.0.1', resolver));

  return {
    servidor,
    url: `http://127.0.0.1:${servidor.address().port}`,
    pasta,
    config,
    fechar: () => new Promise((resolver) => {
      servidor.closeAllConnections();
      servidor.close(resolver);
      rmSync(pasta, { recursive: true, force: true });
    }),
  };
}

export const corpoPadrao = (texto = 'Quanto peso no supino?') => ({
  mensagens: [{ papel: 'usuario', texto }],
});

export async function enviarMensagem(url, corpo, { chave = CHAVE, aparelho = APARELHO } = {}) {
  const cabecalhos = { 'content-type': 'application/json' };
  if (chave) cabecalhos['x-chave-app'] = chave;
  if (aparelho) cabecalhos['x-aparelho'] = aparelho;
  return fetch(`${url}/api/personal/mensagem`, {
    method: 'POST',
    headers: cabecalhos,
    body: typeof corpo === 'string' ? corpo : JSON.stringify(corpo),
  });
}

export async function pedirSaude(url) {
  return fetch(`${url}/api/saude`);
}

// Lê o stream inteiro e separa os pedaços, o "fim" e o eventual "erro".
export async function lerStream(resposta) {
  const bruto = await resposta.text();
  const eventos = bruto.split('\n\n').filter((evento) => evento.trim());
  const textos = [];
  let fim = false;
  let erro = null;
  for (const evento of eventos) {
    let json;
    try {
      json = JSON.parse(evento.replace(/^data:\s*/, ''));
    } catch {
      continue;
    }
    if (typeof json.texto === 'string') textos.push(json.texto);
    if (json.fim === true) fim = true;
    if (typeof json.erro === 'string') erro = json.erro;
  }
  return { status: resposta.status, textos, fim, erro };
}