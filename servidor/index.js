// Arranque do servidor do Personal IA (Node 22, sem dependências).
import { join } from 'node:path';

import { criarContador } from './contador-uso.js';
import { criarFila } from './fila.js';
import { lerConfiguracao } from './configuracao.js';
import { criarServidor } from './servidor.js';

const config = lerConfiguracao(process.env);

const contador = criarContador({
  caminho: join(config.dados, 'uso.json'),
  limiteHora: config.limiteHora,
  limiteDia: config.limiteDia,
});

// Log só com aparelho (8 primeiros caracteres), tamanho e tempo: nunca o texto
// da conversa.
const log = (dados) => console.log(`aparelho ${dados.aparelho}: ${dados.bytes} bytes em ${dados.ms} ms`);

const servidor = criarServidor({ config, contador, fila: criarFila(), log });

servidor.listen(config.porta, process.env.HOST || '127.0.0.1', () => {
  console.log(`Personal LibertyX em http://0.0.0.0:${config.porta} (modelo ${config.iaModelo})`);
  if (!config.iaUrl) console.log('Aviso: IA_URL não definido — as conversas vão devolver 503.');
  if (!config.chaveApp) console.log('Aviso: CHAVE_APP não definido — o app não passa na chave.');
  if (!config.iaChave) console.log('Aviso: sem chave da IA (IA_CHAVE_ARQUIVO).');
});