import Foundation
import TreinoCore

/// Os dados de mentira do modo captura: nada aqui toca o disco.
///
/// O exercicio do anel é sempre o supino reto (o `supino-reto` do catálogo, que
/// tem animação e é o primeiro do grupo Peito), 4 séries, 10 repetições, 40 kg.
enum DadosDeDemonstracao {
    /// Quantas séries a sessão de demonstração tem.
    static let totalDeSeries = 4
    /// Repetições e peso de cada série da demonstração.
    static let repeticoes = 10
    static let peso = 40.0

    /// O exercício da demonstração, buscado pelo catálogo de verdade (id estável).
    static func exercicioDoAnelNoCatalogo(_ catalogo: Catalogo) -> Exercicio? {
        return catalogo.exercicio(id: "supino-reto")
    }

    // MARK: - Sessões da tela do exercício

    /// 1 de 4 séries feitas, no descanso: a série saiu há 18 s e o descanso de
    /// 60 s sobra 42 s ("0:42" no anel).
    static func sessaoEmDescanso(em agora: Date) -> SessaoDeExercicio {
        var sessao = sessaoBase(em: agora)
        sessao.concluirSerie(repeticoes: repeticoes, peso: peso,
                             em: agora.addingTimeInterval(-18))
        return sessao
    }

    /// 1 de 4 séries feitas, já de volta à série (o anel mostra "SÉRIE 2 de 4",
    /// o botão "Concluir série 2"): a série 1 saiu há 5 min — bem mais que o
    /// descanso de 60 s — e o tique devolveu a série.
    static func sessaoEmSerie(em agora: Date) -> SessaoDeExercicio {
        var sessao = sessaoBase(em: agora)
        sessao.concluirSerie(repeticoes: repeticoes, peso: peso,
                             em: agora.addingTimeInterval(-300))
        // O descanso já terminou: o `atualizar` volta para a série.
        sessao.atualizar(em: agora)
        return sessao
    }

    /// As 4 séries feitas (40 repetições, 1.600 kg, 6:12): a tela do "Realizado".
    static func sessaoRealizada(em agora: Date) -> SessaoDeExercicio {
        var sessao = SessaoDeExercicio(exercicioID: "supino-reto",
                                       totalDeSeries: totalDeSeries,
                                       descanso: 60,
                                       inicio: agora.addingTimeInterval(-372))
        // Uma série a cada 93 s: a última fecha em `agora`, e 372 s = 6:12.
        // Entre uma série e a próxima o descanso é pulado (senão o
        // `concluirSerie` seguinte seria um nada na fase `.descansando`).
        for passo in stride(from: 3, through: 0, by: -1) {
            let momento = agora.addingTimeInterval(TimeInterval(-93 * passo))
            sessao.concluirSerie(repeticoes: repeticoes, peso: peso, em: momento)
            if passo > 0 { sessao.pularDescanso(em: momento) }
        }
        return sessao
    }

    private static func sessaoBase(em agora: Date) -> SessaoDeExercicio {
        return SessaoDeExercicio(exercicioID: "supino-reto",
                                 totalDeSeries: totalDeSeries,
                                 descanso: 60,
                                 inicio: agora.addingTimeInterval(-90))
    }

    // MARK: - Histórico

    /// Treino em 5 dos últimos 7 dias, com 3 seguidos até hoje (hoje, ontem,
    /// antes de ontem; uma folga; e mais dois dias na semana).
    static func historico(em agora: Date) -> Historico {
        var historico = Historico()
        let plano: [(dias: Int, hora: Int, itens: [(id: String, nome: String, series: Int)])] = [
            (0, 10, [("supino-reto", "Supino reto com barra", 4),
                     ("desenvolvimento-halteres", "Desenvolvimento de halteres", 3)]),
            (1, 19, [("agachamento-livre", "Agachamento livre", 4),
                     ("leg-press-45", "Leg press 45 graus", 3)]),
            (2, 8, [("puxada-frontal-aberta", "Puxada frontal aberta", 4),
                    ("rosca-direta", "Rosca direta", 3)]),
            (5, 17, [("levantamento-terra", "Levantamento terra", 3),
                     ("stiff", "Stiff", 3)]),
            (6, 9, [("flexao-de-bracos", "Flexão de braços", 4),
                    ("prancha", "Prancha", 3)]),
        ]
        for dia in plano {
            for item in dia.itens {
                historico.adicionar(registro(item: item, dia: dia.dias, hora: dia.hora, em: agora))
            }
        }
        return historico
    }

    private static func registro(item: (id: String, nome: String, series: Int),
                                 dia: Int, hora: Int, em agora: Date) -> RegistroDeExercicio {
        let data = horaDoDia(dia: dia, hora: hora, em: agora)
        let series = (1...item.series).map { numero in
            SerieFeita(numero: numero, repeticoes: repeticoes, peso: peso, horario: data)
        }
        return RegistroDeExercicio(id: UUID(),
                                   exercicioID: item.id,
                                   nomeDoExercicio: item.nome,
                                   data: data,
                                   series: series,
                                   duracao: 60 * Double(item.series) * 1.5)
    }

    /// O mesmo horário de `hora` h no dia `dia` dias atrás.
    private static func horaDoDia(dia: Int, hora: Int, em agora: Date) -> Date {
        let calendario = Calendar.current
        let base = calendario.date(byAdding: .day, value: -dia, to: agora) ?? agora
        var partes = calendario.dateComponents([.year, .month, .day], from: base)
        partes.hour = hora
        partes.minute = 20
        return calendario.date(from: partes) ?? base
    }

    // MARK: - Personal

    /// O perfil da demonstração: Mauricio, 80 kg, 175 cm, hipertrofia.
    static func perfil() -> PerfilDoAluno {
        return PerfilDoAluno(nome: "Mauricio", idade: 38, sexo: .masculino,
                             pesoKg: 80, alturaCm: 175, objetivo: .hipertrofia,
                             nivel: .intermediario, diasPorSemana: 4,
                             restricoes: "Nada que me impeça",
                             alimentacao: "Almoço no escritório nas tardes de treino")
    }

    /// A lista da aba Personal: 3 conversas. O arquivo é construído uma vez só:
    /// o chat da tela `conversa` precisa achar a MESMA conversa do store (os `id`
    /// de mentirinha são aleatórios, então construir duas vezes daria outro `id`
    /// e o chat abriria vazio).
    private static var cacheDeConversas: ArquivoDeConversas?

    static func conversas(em agora: Date) -> ArquivoDeConversas {
        if let cacheDeConversas { return cacheDeConversas }
        let construido = construirConversas(em: agora)
        cacheDeConversas = construido
        return construido
    }

    /// A conversa que o chat abre na tela `conversa` (a mais recente do arquivo).
    static func conversaAberta(em agora: Date) -> Conversa {
        return conversas(em: agora).conversas[0]
    }

    private static func construirConversas(em agora: Date) -> ArquivoDeConversas {
        let primeira = conversaDePeito(em: agora)
        let segunda = conversaDeNutricao(em: agora)
        var terceira = Conversa(criadaEm: agora.addingTimeInterval(-86_400 * 4),
                                atualizadaEm: agora.addingTimeInterval(-86_400 * 4))
        terceira.titulo = "Como ajustar o descanso"
        return ArquivoDeConversas(conversas: [primeira, segunda, terceira])
    }

    /// A conversa aberta no chat: 4 mensagens, a última do Personal com lista.
    static func conversaDePeito(em agora: Date) -> Conversa {
        var conversa = Conversa(criadaEm: agora.addingTimeInterval(-600),
                               atualizadaEm: agora.addingTimeInterval(-120))
        conversa.acrescentar(MensagemDoChat(papel: .usuario, texto: "Monte meu treino de peito desta semana",
                                            data: agora.addingTimeInterval(-600)))
        conversa.acrescentar(MensagemDoChat(papel: .personal,
                                            texto: "Com hipertrofia e 4 dias: dois estímulos de peito e um de ombro já dá conta. Qual o seu nível no supino?",
                                            data: agora.addingTimeInterval(-540)))
        conversa.acrescentar(MensagemDoChat(papel: .usuario, texto: "Intermediário, 60 kg de barra",
                                            data: agora.addingTimeInterval(-480)))
        conversa.acrescentar(MensagemDoChat(papel: .personal,
                                            texto: """
                                            **Treino de peito**

                                            - Supino reto: 4 × 8–12, 60 kg
                                            - Supino inclinado com halteres: 3 × 10–12
                                            - Crucifixo na máquina: 3 × 15
                                            - Tríceps na polia: 3 × 12

                                            Descanse 90 s nas duas primeiras e 60 s no resto.
                                            """,
                                            data: agora.addingTimeInterval(-120)))
        return conversa
    }

    private static func conversaDeNutricao(em agora: Date) -> Conversa {
        var conversa = Conversa(criadaEm: agora.addingTimeInterval(-86_400 * 2),
                               atualizadaEm: agora.addingTimeInterval(-86_400 * 2 + 300))
        conversa.acrescentar(MensagemDoChat(papel: .usuario, texto: "Quantas proteína por dia para 80 kg?",
                                            data: agora.addingTimeInterval(-86_400 * 2)))
        conversa.acrescentar(MensagemDoChat(papel: .personal,
                                            texto: "Para 80 kg em hipertrofia: **120–160 g por dia**, em 4 refeições.",
                                            data: agora.addingTimeInterval(-86_400 * 2 + 300)))
        return conversa
    }

    // MARK: - Listas

    /// Duas listas e dois ocultos em Peito (para o rodapé da lista do grupo).
    static func escolhas() -> EscolhasDoUsuario {
        var escolhas = EscolhasDoUsuario()
        let treinoA = escolhas.criarLista(nome: "Treino A").id
        for id in ["supino-reto", "crucifixo-em-pe-maquina", "supino-inclinado-halteres",
                   "triceps-polia-corda", "triceps-frances-barra"] {
            escolhas.alternar(id, naLista: treinoA)
        }
        let treinoB = escolhas.criarLista(nome: "Treino B").id
        escolhas.alternar("puxada-frontal-aberta", naLista: treinoB)
        escolhas.ocultar(["supino-declinado-barra", "crucifixo-inclinado-halteres"])
        return escolhas
    }

    // MARK: - Ajustes

    /// Os ajustes da demonstração (o descanso padrão de 60 s do anel).
    static func preferencias() -> PreferenciasDeTreino {
        var preferencias = PreferenciasDeTreino()
        preferencias.descansoPadrao = 60
        preferencias.seriesPadrao = totalDeSeries
        return preferencias
    }
}