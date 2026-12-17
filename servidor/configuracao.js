// Configuração do servidor do Personal IA. Tudo vem de variáveis de ambiente.
import { readFileSync } from 'node:fs';

const inteiroPadrao = (valor, padrao) => {
  const numero = Number.parseInt(valor, 10);
  return Number.isFinite(numero) && numero > 0 ? numero : padrao;
};

// A chave da IA mora num arquivo (IA_CHAVE_ARQUIVO). Lemos uma única vez, no
// arranque: nunca no meio de um pedido. Se o arquivo não existir, a chave fica
// vazia e o servidor responde 503 nas conversas (o /api/saude continua de pé).
function lerChave(caminho) {
  if (!caminho) return '';
  try {
    return readFileSync(caminho, 'utf8').trim();
  } catch {
    return '';
  }
}

export function lerConfiguracao(ambiente = process.env) {
  return {
    porta: inteiroPadrao(ambiente.PORTA, 8799),
    iaUrl: ambiente.IA_URL || '',
    iaChave: lerChave(ambiente.IA_CHAVE_ARQUIVO),
    iaModelo: ambiente.IA_MODELO || 'qwen4',
    chaveApp: ambiente.CHAVE_APP || '',
    dados: ambiente.DADOS || '.',
    limiteHora: inteiroPadrao(ambiente.LIMITE_HORA, 30),
    limiteDia: inteiroPadrao(ambiente.LIMITE_DIA, 150),
  };
}