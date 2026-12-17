// Ajuda de HTTP: comparação em tempo constante, JSON de erro e leitura do corpo.
import { createHash, timingSafeEqual } from 'node:crypto';

// Compara dois segredos sem dar pista pelo tempo de execução: os dois passam
// pelo mesmo digest antes do timingSafeEqual (que exige tamanhos iguais).
export function compararSegredo(a = '', b = '') {
  const digestA = createHash('sha256').update(String(a)).digest();
  const digestB = createHash('sha256').update(String(b)).digest();
  return timingSafeEqual(digestA, digestB);
}

// Erro com status HTTP pronto. O texto vai para o app em pt-BR.
export function erroRequisicao(status, mensagem) {
  const erro = new Error(mensagem);
  erro.status = status;
  return erro;
}

export function enviarJson(resposta, status, corpo) {
  const texto = JSON.stringify(corpo);
  resposta.writeHead(status, {
    'content-type': 'application/json; charset=utf-8',
    'content-length': Buffer.byteLength(texto),
    'cache-control': 'no-store',
  });
  resposta.end(texto);
}

// Lê o corpo até `limiteBytes`. Estourou o limite: responde 400 e derruba a
// conexão, para não gastar memória com um corpo gigante.
export function lerCorpo(requisicao, resposta, limiteBytes) {
  return new Promise((resolver, rejeitar) => {
    const partes = [];
    let total = 0;
    const estourou = () => {
      rejeitar(erroRequisicao(400, 'A mensagem é grande demais.'));
      // Responde antes de derrubar a conexão; senão o app só vê a queda.
      const corpo = JSON.stringify({ erro: 'A mensagem é grande demais.' });
      resposta.writeHead(400, {
        'content-type': 'application/json; charset=utf-8',
        'content-length': Buffer.byteLength(corpo),
      });
      resposta.end(corpo, () => requisicao.destroy());
    };
    requisicao.on('data', (pedaco) => {
      total += pedaco.length;
      if (total > limiteBytes) {
        estourou();
        return;
      }
      partes.push(pedaco);
    });
    requisicao.on('end', () => resolver(Buffer.concat(partes).toString('utf8')));
    requisicao.on('error', () => rejeitar(erroRequisicao(400, 'Não foi possível ler a mensagem.')));
  });
}