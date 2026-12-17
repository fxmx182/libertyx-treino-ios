// As rotas do servidor: saúde (livre) e a conversa com o personal, em stream.
import { createServer } from 'node:http';

import { chamarIA } from './ia.js';
import { cortarMensagens, validarMensagens } from './mensagens.js';
import { montarPrompt } from './prompt.js';
import { sanitizarPerfil, sanitizarTreinos } from './perfil.js';
import { compararSegredo, enviarJson, erroRequisicao, lerCorpo } from './respostas.js';

const CORPO_MAXIMO = 200 * 1024;

function escreverStream(resposta) {
  resposta.writeHead(200, {
    'content-type': 'text/event-stream; charset=utf-8',
    'cache-control': 'no-store',
    'x-accel-buffering': 'no',
  });
  resposta.flushHeaders();
  return {
    pedaco: (texto) => resposta.write(`data: ${JSON.stringify({ texto })}\n\n`),
    fim: () => { resposta.write('data: {"fim":true}\n\n'); resposta.end(); },
    erro: (mensagem) => { resposta.write(`data: ${JSON.stringify({ erro: mensagem })}\n\n`); resposta.end(); },
  };
}

function validarAparelho(requisicao) {
  const bruto = typeof requisicao.headers['x-aparelho'] === 'string' ? requisicao.headers['x-aparelho'].trim() : '';
  if (!bruto || bruto.length > 64 || !/^[A-Za-z0-9_-]+$/.test(bruto)) {
    throw erroRequisicao(400, 'Envie o identificador do aparelho no cabeçalho X-Aparelho.');
  }
  return bruto;
}

export function criarServidor({ config, contador, fila, agora = Date.now, log = () => {} }) {
  async function tratarMensagem(requisicao, resposta) {
    if (!compararSegredo(requisicao.headers['x-chave-app'], config.chaveApp)) {
      throw erroRequisicao(401, 'Chave do app inválida.');
    }
    const aparelho = validarAparelho(requisicao);
    const bruto = await lerCorpo(requisicao, resposta, CORPO_MAXIMO);
    let corpo;
    try {
      corpo = JSON.parse(bruto);
    } catch {
      throw erroRequisicao(400, 'A mensagem não é um JSON válido.');
    }
    const mensagens = validarMensagens(corpo?.mensagens);

    const limite = contador.checar(aparelho);
    if (!limite.ok) throw erroRequisicao(429, limite.mensagem);
    contador.registrar(aparelho);

    const prompt = montarPrompt(sanitizarPerfil(corpo.perfil), sanitizarTreinos(corpo.treinosRecentes));
    const paraIA = [{ role: 'system', content: prompt }].concat(
      cortarMensagens(mensagens).map((m) => ({ role: m.papel === 'usuario' ? 'user' : 'assistant', content: m.texto })),
    );

    // Se o app cai no meio, aborta a chamada à IA em vez de deixar ela trabalhando.
    const clienteDesconectado = new AbortController();
    resposta.on('close', () => { if (!resposta.writableEnded) clienteDesconectado.abort(); });

    const inicio = agora();
    let stream = null;
    try {
      await fila.executar((sinalDaFila) => chamarIA({
        url: config.iaUrl,
        chave: config.iaChave,
        modelo: config.iaModelo,
        mensagens: paraIA,
        sinal: AbortSignal.any([sinalDaFila, clienteDesconectado.signal]),
        aoConectar: () => { stream = escreverStream(resposta); },
        aoPedaco: (texto) => stream.pedaco(texto),
      }));
      if (stream) stream.fim();
      log({ aparelho: aparelho.slice(0, 8), bytes: Buffer.byteLength(JSON.stringify(corpo)), ms: agora() - inicio });
    } catch (erro) {
      log({ aparelho: aparelho.slice(0, 8), bytes: Buffer.byteLength(JSON.stringify(corpo)), ms: agora() - inicio });
      if (erro.cancelado) { resposta.end(); return; }
      if (stream) { stream.erro(erro.message); return; }
      throw erro;
    }
  }

  return createServer(async (requisicao, resposta) => {
    try {
      const caminho = new URL(requisicao.url, 'http://local').pathname;
      if (requisicao.method === 'GET' && caminho === '/api/saude') {
        enviarJson(resposta, 200, { ok: true });
        return;
      }
      if (requisicao.method === 'POST' && caminho === '/api/personal/mensagem') {
        await tratarMensagem(requisicao, resposta);
        return;
      }
      enviarJson(resposta, 404, { erro: 'Rota não encontrada.' });
    } catch (erro) {
      // Alguém já respondeu (corpo estourado, stream aberto): não escreve de novo.
      if (resposta.headersSent || resposta.writableEnded) return;
      enviarJson(resposta, erro.status || 500, { erro: erro.message });
    }
  });
}