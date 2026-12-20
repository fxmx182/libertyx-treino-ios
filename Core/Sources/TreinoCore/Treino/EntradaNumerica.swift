import Foundation

/// O que a pessoa digita no teclado próprio do app (peso e repetições).
///
/// Funciona como calculadora: ao abrir, o valor atual aparece "selecionado" e a
/// primeira tecla de número começa um valor novo; "⌫" e os atalhos (+2,5, −5)
/// mexem no valor que está lá. A vírgula é sempre a casa decimal, seja qual for
/// a região do iPhone (antes o teclado do sistema dava "." num iPhone com região
/// do Japão e o peso "42.5" não era lido).
public struct EntradaNumerica: Equatable {
    public private(set) var texto: String
    /// 0 nas repetições; 2 no peso (1,25 kg de anilha).
    public let casasDecimais: Int
    public let maximo: Double
    /// O valor que veio ao abrir está selecionado: a próxima tecla de número o troca.
    public private(set) var substituir: Bool

    public init(texto: String, casasDecimais: Int, maximo: Double) {
        self.casasDecimais = casasDecimais
        self.maximo = maximo
        if let valor = Self.ler(texto) {
            self.texto = Self.formatar(min(valor, maximo), casas: casasDecimais)
        } else {
            self.texto = ""
        }
        self.substituir = true
    }

    /// O número digitado; `nil` quando está vazio.
    public var valor: Double? { Self.ler(texto) }

    public mutating func digitar(_ digito: Int) {
        guard (0...9).contains(digito) else { return }
        if substituir { texto = ""; substituir = false }
        if let virgula = texto.firstIndex(of: ",") {
            let casas = texto.distance(from: virgula, to: texto.endIndex) - 1
            guard casas < casasDecimais else { return }
        }
        var novo = texto == "0" ? "" : texto
        novo += String(digito)
        guard let valor = Self.ler(novo), valor <= maximo else { return }
        texto = novo
    }

    public mutating func virgula() {
        guard casasDecimais > 0 else { return }
        if substituir { texto = ""; substituir = false }
        guard !texto.contains(",") else { return }
        texto = texto.isEmpty ? "0," : texto + ","
    }

    public mutating func apagar() {
        substituir = false
        if !texto.isEmpty { texto.removeLast() }
    }

    public mutating func limpar() {
        substituir = false
        texto = ""
    }

    /// Os atalhos "+2,5", "−5": somam ao valor (vazio conta como zero), nunca
    /// abaixo de zero nem acima do máximo.
    public mutating func somar(_ delta: Double) {
        let novo = min(maximo, max(0, (valor ?? 0) + delta))
        texto = Self.formatar(novo, casas: casasDecimais)
        substituir = false
    }

    /// Lê "42,5", "42.5", "42," ou " 40 "; `nil` quando não é número.
    public static func ler(_ texto: String) -> Double? {
        var limpo = texto.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: ".")
        if limpo.hasSuffix(".") { limpo.removeLast() }
        guard !limpo.isEmpty, limpo.allSatisfy({ $0.isNumber || $0 == "." }),
              limpo.filter({ $0 == "." }).count <= 1 else { return nil }
        return Double(limpo)
    }

    /// "40", "42,5", "1,25": vírgula decimal, sem zeros sobrando e sem milhar.
    public static func formatar(_ valor: Double, casas: Int) -> String {
        let fator = pow(10, Double(casas))
        let arredondado = (valor * fator).rounded() / fator
        var texto = String(format: "%.\(casas)f", arredondado)
        if texto.contains(".") {
            while texto.hasSuffix("0") { texto.removeLast() }
            if texto.hasSuffix(".") { texto.removeLast() }
        }
        return texto.replacingOccurrences(of: ".", with: ",")
    }
}
