import Foundation

/// Uma mensagem no corpo do pedido: só papel e texto.
public struct MensagemParaOPersonal: Codable, Equatable {
    public var papel: PapelDoChat
    public var texto: String
}

/// Um treino recente que vai no corpo do pedido (`data` em "yyyy-MM-dd").
public struct TreinoRecente: Codable, Equatable {
    public var data: String
    public var exercicio: String
    public var series: Int?
    public var repeticoes: Int?
    public var volumeKg: Double?
}

/// O corpo do `POST /api/personal/mensagem` da tarefa 013: as últimas 20
/// mensagens da conversa, o perfil e os treinos dos últimos 7 dias.
public struct PedidoAoPersonal: Encodable, Equatable {
    public static let mensagensMaximas = 20
    public static let treinosMaximos = 30
    public static let diasDoHistorico = 7

    public var mensagens: [MensagemParaOPersonal]
    public var perfil: PerfilDoAluno
    public var treinosRecentes: [TreinoRecente]

    public func codificar() throws -> Data {
        return try JSONEncoder().encode(self)
    }

    /// Monta o pedido a partir da conversa aberta, do perfil e do histórico.
    public static func montar(conversa: Conversa?, perfil: PerfilDoAluno, historico: Historico,
                              em: Date = Date(), calendario: Calendar = Calendar.current) -> PedidoAoPersonal {
        return PedidoAoPersonal(mensagens: mensagensDaConversa(conversa),
                                perfil: perfil,
                                treinosRecentes: treinosDoHistorico(historico, em: em, calendario: calendario))
    }

    // MARK: - Peças

    /// Mensagens com texto, sem as do Personal no fim (o servidor exige que a
    /// última seja do usuário) e só as últimas 20.
    private static func mensagensDaConversa(_ conversa: Conversa?) -> [MensagemParaOPersonal] {
        let comTexto: [MensagemParaOPersonal] = (conversa?.mensagens ?? []).compactMap { mensagem in
            guard let texto = mensagem.textoLimpo else { return nil }
            return MensagemParaOPersonal(papel: mensagem.papel, texto: texto)
        }
        var restantes = comTexto
        while let ultima = restantes.last, ultima.papel == .personal {
            restantes.removeLast()
        }
        return Array(restantes.suffix(mensagensMaximas))
    }

    /// Registros dos últimos 7 dias, do mais novo para o mais antigo, no máximo
    /// 30 itens (o servidor guarda só os 10 mais novos).
    private static func treinosDoHistorico(_ historico: Historico, em: Date, calendario: Calendar) -> [TreinoRecente] {
        let desde = calendario.date(byAdding: .day, value: -diasDoHistorico, to: em) ?? em
        let registros = historico.registros
            .filter { $0.data >= desde && $0.data <= em }
            .sorted(by: { $0.data > $1.data })
            .prefix(treinosMaximos)
        let formato = formatadorDeDia(calendario.timeZone)
        return registros.map { registro in
            TreinoRecente(data: formato.string(from: registro.data),
                          exercicio: registro.nomeDoExercicio,
                          series: registro.series.count,
                          repeticoes: mediaDasRepeticoes(registro.series),
                          volumeKg: volumeDoRegistro(registro.series))
        }
    }

    /// Média das repetições (arredondada); nil quando nenhuma série tem.
    private static func mediaDasRepeticoes(_ series: [SerieFeita]) -> Int? {
        let comRepeticao = series.compactMap(\.repeticoes).filter { $0 > 0 }
        guard !comRepeticao.isEmpty else { return nil }
        return Int((Double(comRepeticao.reduce(0, +)) / Double(comRepeticao.count)).rounded())
    }

    /// Soma peso × repetição; nil quando nenhuma série tem volume.
    private static func volumeDoRegistro(_ series: [SerieFeita]) -> Double? {
        let volumes = series.compactMap(\.volume)
        return volumes.isEmpty ? nil : volumes.reduce(0, +).rounded()
    }

    private static func formatadorDeDia(_ zona: TimeZone) -> DateFormatter {
        let formato = DateFormatter()
        formato.locale = Locale(identifier: "en_US_POSIX")
        formato.dateFormat = "yyyy-MM-dd"
        formato.timeZone = zona
        return formato
    }
}