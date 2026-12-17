// Contador de uso por aparelho: LIMITE_HORA por hora e LIMITE_DIA por dia,
// guardado em DADOS/uso.json. O relógio entra por fora (agora) para os testes.
import { mkdirSync, readFileSync, renameSync, writeFileSync } from 'node:fs';
import { dirname } from 'node:path';

const MINUTO = 60 * 1000;
const HORA = 60 * MINUTO;
const DIA = 24 * HORA;

function lerRegistros(caminho) {
  try {
    const dados = JSON.parse(readFileSync(caminho, 'utf8'));
    return dados && typeof dados === 'object' ? dados : {};
  } catch {
    return {};
  }
}

const naJanela = (marcas, desde) => marcas.filter((marca) => marca >= desde);

function negado(mensagem) {
  return { ok: false, mensagem };
}

export function criarContador({ caminho, limiteHora, limiteDia, agora = Date.now }) {
  let registros = lerRegistros(caminho);

  function checar(aparelho) {
    const instante = agora();
    const marcas = registros[aparelho] || [];

    const naHora = naJanela(marcas, instante - HORA).length;
    if (naHora >= limiteHora) {
      // A marca mais antiga da janela é a que libera a próxima vaga.
      const libera = marcas[marcas.length - limiteHora] + HORA;
      const minutos = Math.max(1, Math.ceil((libera - instante) / MINUTO));
      return negado(`Você usou o limite de mensagens desta hora; volte em ${minutos} min.`);
    }

    const noDia = naJanela(marcas, instante - DIA).length;
    if (noDia >= limiteDia) {
      const libera = marcas[marcas.length - limiteDia] + DIA;
      const horas = Math.max(1, Math.ceil((libera - instante) / HORA));
      return negado(`Você usou o limite de mensagens deste dia; volte em ${horas} h.`);
    }

    return { ok: true };
  }

  function gravar() {
    mkdirSync(dirname(caminho), { recursive: true });
    // Escrita atômica: .tmp pronto e renomeado por cima. Ninguém lê pela metade.
    const temporario = `${caminho}.tmp`;
    writeFileSync(temporario, JSON.stringify(registros));
    renameSync(temporario, caminho);
  }

  function registrar(aparelho) {
    const instante = agora();
    const marcas = (registros[aparelho] || []).concat(instante).filter((marca) => instante - marca < DIA);
    registros[aparelho] = marcas;
    gravar();
  }

  return { checar, registrar };
}