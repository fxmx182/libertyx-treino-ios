// A IA atende um pedido por vez. A fila segura no máximo `capacidade` pedidos
// à espera; passou disso, 503 na hora. Cada pedido tem tempo máximo.
const MINUTO = 60 * 1000;

const erroFila = (mensagem) => Object.assign(new Error(mensagem), { status: 503 });

export function criarFila({ capacidade = 6, tempoMaximo = 3 * MINUTO } = {}) {
  let emAtendimento = false;
  const fila = [];

  function liberar() {
    emAtendimento = false;
    atender();
  }

  function atender() {
    if (emAtendimento || fila.length === 0) return;
    const item = fila.shift();
    emAtendimento = true;

    const controlador = new AbortController();
    // unref(): o cronômetro não segura o processo vivo sozinho.
    const cronometro = setTimeout(() => {
      item.rejeitar(erroFila('A IA demorou demais para responder; tente de novo.'));
      controlador.abort();
      liberar();
    }, tempoMaximo);
    cronometro.unref();

    let entregue = false;
    const finalizar = (fn) => {
      if (entregue) return;
      entregue = true;
      clearTimeout(cronometro);
      fn();
      liberar();
    };

    try {
      Promise.resolve(item.trabalho(controlador.signal)).then(
        (valor) => finalizar(() => item.resolver(valor)),
        (erro) => finalizar(() => item.rejeitar(erro)),
      );
    } catch (erro) {
      finalizar(() => item.rejeitar(erro));
    }
  }

  return {
    executar(trabalho) {
      if (emAtendimento && fila.length >= capacidade) {
        return Promise.reject(erroFila('O personal está atendendo outras pessoas, tente em instantes'));
      }
      return new Promise((resolver, rejeitar) => {
        fila.push({ trabalho, resolver, rejeitar });
        atender();
      });
    },
    emEspera: () => fila.length,
    emAtendimento: () => emAtendimento,
  };
}