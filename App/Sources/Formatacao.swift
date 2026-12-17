import Foundation
import TreinoCore

/// Textos em pt-BR das telas: saudação, data por extenso, hora, quilos e tempo.
enum Formatacao {
    static let local = Locale(identifier: "pt_BR")

    /// "Bom dia", "Boa tarde" ou "Boa noite", pela hora do aparelho.
    static func saudacao(em agora: Date = Date(),
                         calendario: Calendar = Calendar.current) -> String {
        switch calendario.component(.hour, from: agora) {
        case 5..<12: return "Bom dia"
        case 12..<18: return "Boa tarde"
        default: return "Boa noite"
        }
    }

    /// Data por extenso com a primeira letra maiúscula: "Quinta-feira, 17 de dezembro".
    ///
    /// O parâmetro se chama `dia` (e não `data`) para não esconder a função: com o
    /// mesmo nome, `data(...)` dentro do arquivo virava chamada de um `Date`.
    static func data(_ dia: Date) -> String {
        let texto = dia.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(local))
        return texto.prefix(1).uppercased() + texto.dropFirst()
    }

    /// A data do cabeçalho do Início, curta e em caixa alta: "QUINTA, 18 DEZ"
    /// (o `Versalete` já deixa em maiúscula; aqui sai sem o "de").
    static func dataCurta(_ dia: Date) -> String {
        return formatadorCurto.string(from: dia) ?? data(dia)
    }

    /// "Bom dia, Mauricio"; sem nome, só "Bom dia".
    static func saudacaoComNome(_ nome: String?, em agora: Date = Date()) -> String {
        guard let nome, !nome.isEmpty else { return saudacao(em: agora) }
        return "\(saudacao(em: agora)), \(nome)"
    }

    /// Hora curta: "14:32".
    static func hora(_ dia: Date) -> String {
        return dia.formatted(.dateTime.hour().minute().locale(local))
    }

    /// O rótulo de um dia na semana do Início: três letras, "SEG", "TER", "QUA",
    /// "QUI", "SEX", "SÁB", "DOM" (a inicial seca dá "S S D S", sem sentido).
    static func letraDoDia(_ dia: Date, calendario: Calendar = Calendar.current) -> String {
        let texto = dia.formatted(.dateTime.weekday(.wide).locale(local))
        return String(texto.prefix(3)).uppercased()
    }

    /// Cabeçalho do dia no histórico: "Hoje", "Ontem" ou "17 de dez. de 2026".
    static func diaDoHistorico(_ dia: Date, calendario: Calendar = Calendar.current) -> String {
        if calendario.isDateInToday(dia) { return "Hoje" }
        if calendario.isDateInYesterday(dia) { return "Ontem" }
        return dia.formatted(.dateTime.day().month(.abbreviated).year().locale(local))
    }

    /// Data relativa da conversa: "agora", "8 min", "Ontem", "3 dias", "17 de dez.".
    static func tempoRelativo(_ dia: Date, agora: Date = Date(),
                              calendario: Calendar = Calendar.current) -> String {
        let segundos = agora.timeIntervalSince(dia)
        if segundos < 0 { return diaDoHistorico(dia, calendario: calendario) }
        if segundos < 60 { return "agora" }
        if segundos < 3600 { return "\(Int(segundos / 60)) min" }
        if calendario.isDateInToday(dia) { return hora(dia) }
        if calendario.isDateInYesterday(dia) { return "Ontem" }
        let dias = calendario.dateComponents([.day], from: calendario.startOfDay(for: dia),
                                             to: calendario.startOfDay(for: agora)).day ?? 0
        if dias < 7 { return "\(dias) dias" }
        return dia.formatted(.dateTime.day().month(.abbreviated).locale(local))
    }

    /// Peso em kg com milhar pt-BR: "1.200 kg".
    static func quilos(_ valor: Double) -> String {
        let numero = formatadorNumeros.string(from: NSNumber(value: valor)) ?? String(format: "%.0f", valor)
        return "\(numero) kg"
    }

    /// Tempo do treino: "12 min" até uma hora; depois "1:05:30".
    static func tempo(_ segundos: TimeInterval) -> String {
        let total = max(0, Int(segundos.rounded()))
        let horas = total / 3600
        let minutos = (total % 3600) / 60
        if horas == 0 { return "\(minutos) min" }
        let segundosRestantes = total % 60
        return String(format: "%d:%02d:%02d", horas, minutos, segundosRestantes)
    }

    /// Descanso no estilo do timer: "1:00", "1:15", "5:00".
    static func descanso(_ segundos: TimeInterval) -> String {
        let total = max(0, Int(segundos.rounded()))
        return String(format: "%d:%02d", total / 60, total % 60)
    }

    /// Tempo da tela do exercício: "4:32" (minutos e segundos).
    static func tempoDoExercicio(_ segundos: TimeInterval) -> String {
        let total = max(0, Int(segundos.rounded()))
        return String(format: "%d:%02d", total / 60, total % 60)
    }

    /// O que o campo mostra no começo: "10" ou "7,5"; vazio quando não há sugestão.
    static func repeticoesParaCampo(_ repeticoes: Int?) -> String {
        guard let repeticoes else { return "" }
        return String(repeticoes)
    }

    static func pesoParaCampo(_ peso: Double?) -> String {
        guard let peso else { return "" }
        return formatadorComCasas.string(from: NSNumber(value: peso)) ?? String(peso)
    }

    /// Lê o que a pessoa escreveu ("10", "7,5"); nil quando não é número.
    static func inteiroDoCampo(_ texto: String) -> Int? {
        let numero = formatadorInteiro.number(from: texto.trimmingCharacters(in: .whitespaces))
        return numero?.intValue
    }

    static func decimalDoCampo(_ texto: String) -> Double? {
        let numero = formatadorDecimal.number(from: texto.trimmingCharacters(in: .whitespaces))
        return numero?.doubleValue
    }

    /// "1 exercício" / "12 exercícios", "1 série" / "4 séries".
    static func contagem(_ total: Int, singular: String, plural: String) -> String {
        return "\(total) \(total == 1 ? singular : plural)"
    }

    /// Séries do ajuste: "Do exercício" quando é nil.
    static func series(_ numero: Int?) -> String {
        guard let numero else { return "Do exercício" }
        return contagem(numero, singular: "série", plural: "séries")
    }

    /// Soma peso × repetição das séries (o volume do registro).
    static func volume(_ series: [SerieFeita]) -> Double {
        return series.reduce(0) { $0 + ($1.volume ?? 0) }
    }

    /// "qui., 18 dez" → o `Versalete` passa para "QUI., 18 DEZ"; o "qui" inteiro
    /// vem de `.wide`, sem vírgula.
    private static let formatadorCurto: DateFormatter = {
        let formatador = DateFormatter()
        formatador.locale = Locale(identifier: "pt_BR")
        formatador.dateFormat = "EEEE, dd MMM"
        return formatador
    }()

    private static let formatadorNumeros: NumberFormatter = {
        let formatador = NumberFormatter()
        formatador.locale = Locale(identifier: "pt_BR")
        formatador.numberStyle = .decimal
        formatador.maximumFractionDigits = 0
        return formatador
    }()

    /// Para o campo de repetições: só número inteiro ("7,5" não vale).
    private static let formatadorInteiro: NumberFormatter = {
        let formatador = NumberFormatter()
        formatador.locale = Locale(identifier: "pt_BR")
        formatador.allowsFloats = false
        formatador.maximumFractionDigits = 0
        return formatador
    }()

    /// Para o campo de peso: casa decimal com vírgula pt-BR.
    private static let formatadorComCasas: NumberFormatter = {
        let formatador = NumberFormatter()
        formatador.locale = Locale(identifier: "pt_BR")
        formatador.numberStyle = .decimal
        formatador.maximumFractionDigits = 1
        return formatador
    }()

    private static let formatadorDecimal: NumberFormatter = {
        let formatador = NumberFormatter()
        formatador.locale = Locale(identifier: "pt_BR")
        formatador.numberStyle = .decimal
        formatador.maximumFractionDigits = 2
        return formatador
    }()
}

/// O nível do exercício em pt-BR, com acento certo: "Iniciante",
/// "Intermediário", "Avançado" (o `rawValue` sem acento não vai para a tela).
extension Nivel {
    var nome: String {
        switch self {
        case .iniciante: return "Iniciante"
        case .intermediario: return "Intermediário"
        case .avancado: return "Avançado"
        }
    }
}