// Limpa o perfil e os treinos recentes antes de entrarem no prompt. Campo
// desconhecido some; número sai no intervalo; texto perde quebra de linha (não
// dá para injetar papel novo no prompt com isso).
import { limparTexto } from './mensagens.js';

const SEXOS = new Set(['masculino', 'feminino', 'outro']);
const OBJETIVOS = new Set(['hipertrofia', 'emagrecimento', 'condicionamento', 'saude', 'forca']);
const NIVEIS = new Set(['iniciante', 'intermediario', 'avancado']);

const dentro = (valor, minimo, maximo) =>
  typeof valor === 'number' && Number.isFinite(valor) ? Math.min(maximo, Math.max(minimo, valor)) : null;

const inteiroDentro = (valor, minimo, maximo) => {
  const numero = dentro(valor, minimo, maximo);
  return numero === null ? null : Math.round(numero);
};

export function sanitizarPerfil(perfil) {
  if (!perfil || typeof perfil !== 'object') return {};
  return {
    nome: limparTexto(perfil.nome, 40),
    idade: inteiroDentro(perfil.idade, 10, 100),
    sexo: SEXOS.has(perfil.sexo) ? perfil.sexo : null,
    pesoKg: dentro(perfil.pesoKg, 25, 300),
    alturaCm: dentro(perfil.alturaCm, 100, 230),
    objetivo: OBJETIVOS.has(perfil.objetivo) ? perfil.objetivo : null,
    nivel: NIVEIS.has(perfil.nivel) ? perfil.nivel : null,
    diasPorSemana: inteiroDentro(perfil.diasPorSemana, 1, 7),
    restricoes: limparTexto(perfil.restricoes, 300),
    alimentacao: limparTexto(perfil.alimentacao, 300),
  };
}

export function sanitizarTreinos(lista) {
  if (!Array.isArray(lista)) return [];
  return lista.slice(-10).flatMap((treino) => {
    if (!treino || typeof treino !== 'object') return [];
    const exercicio = limparTexto(treino.exercicio, 60);
    if (!exercicio) return [];
    return [{
      data: limparTexto(treino.data, 10),
      exercicio,
      series: inteiroDentro(treino.series, 1, 30),
      repeticoes: inteiroDentro(treino.repeticoes, 1, 300),
      volumeKg: dentro(treino.volumeKg, 0, 100000),
    }];
  });
}