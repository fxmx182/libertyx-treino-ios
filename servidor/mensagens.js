// Validação das mensagens do app e o corte do que vai para a IA.
import { erroRequisicao } from './respostas.js';

export const TEXTO_MAXIMO = 4000;
export const MENSAGENS_MAXIMAS = 20;
export const CARACTERES_MAXIMOS = 16000;

// Caracteres de controle (inclusive quebra de linha) viram espaço: o texto não
// pode quebrar o prompt nem o JSON do stream.
const CONTROLES = new RegExp('[\\u0000-\\u001F\\u007F]', 'g');

export function limparTexto(valor, maximo) {
  const texto = typeof valor === 'string' ? valor : '';
  return texto.replace(CONTROLES, ' ').trim().slice(0, maximo);
}

export function validarMensagens(lista) {
  if (!Array.isArray(lista) || lista.length === 0) {
    throw erroRequisicao(400, 'Envie a mensagem do usuário.');
  }
  const validas = lista.map((mensagem) => {
    if (!mensagem || typeof mensagem !== 'object') {
      throw erroRequisicao(400, 'Cada mensagem precisa ter "papel" e "texto".');
    }
    const papel = mensagem.papel === 'usuario' || mensagem.papel === 'personal' ? mensagem.papel : null;
    if (!papel) {
      throw erroRequisicao(400, 'O papel de cada mensagem tem de ser "usuario" ou "personal".');
    }
    if (typeof mensagem.texto !== 'string' || mensagem.texto.trim().length === 0) {
      throw erroRequisicao(400, 'A mensagem não pode ser vazia.');
    }
    if (mensagem.texto.length > TEXTO_MAXIMO) {
      throw erroRequisicao(400, `A mensagem tem de ter no máximo ${TEXTO_MAXIMO} caracteres.`);
    }
    return { papel, texto: limparTexto(mensagem.texto, TEXTO_MAXIMO) };
  });
  if (validas[validas.length - 1].papel !== 'usuario') {
    throw erroRequisicao(400, 'A última mensagem tem de ser do usuário.');
  }
  return validas;
}

// Só as últimas 20 mensagens, e no máximo ~16.000 caracteres no total: o corte
// sai das mais antigas, para a conversa nunca perder a última fala.
export function cortarMensagens(mensagens) {
  const cortadas = mensagens.slice(-MENSAGENS_MAXIMAS);
  let total = cortadas.reduce((soma, mensagem) => soma + mensagem.texto.length, 0);
  while (cortadas.length > 1 && total > CARACTERES_MAXIMOS) {
    const primeira = cortadas.shift();
    total -= primeira.texto.length;
  }
  return cortadas;
}