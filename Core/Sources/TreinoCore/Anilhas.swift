import Foundation

/// Resultado da montagem de uma carga: o que vai em cada lado da barra.
public struct ResultadoAnilhas: Equatable {
    public let porLado: [Double]      // anilhas de UM lado, da maior para a menor
    public let pesoAlcancado: Double  // barra + 2 * soma(porLado)
    public let exato: Bool            // |pesoAlcancado - pesoPedido| < 0.001

    public init(porLado: [Double], pesoAlcancado: Double, exato: Bool) {
        self.porLado = porLado
        self.pesoAlcancado = pesoAlcancado
        self.exato = exato
    }
}

/// Reparte um peso total entre barra e anilhas, sem passar do pedido.
/// Quantidade ilimitada de cada anilha; escolha sempre a maior que cabe (guloso).
public struct CalculadoraDeAnilhas {
    private static let tolerancia: Double = 1e-9
    private static let margemExato: Double = 0.001

    public let pesoBarra: Double
    public let anilhasDisponiveis: [Double]

    public init(pesoBarra: Double = 20, anilhasDisponiveis: [Double] = [25, 20, 15, 10, 5, 2.5, 1.25]) {
        self.pesoBarra = pesoBarra
        self.anilhasDisponiveis = anilhasDisponiveis
    }

    public func calcular(pesoTotal: Double) -> ResultadoAnilhas {
        // Da maior para a menor; anilhas sem valor útil ficam de fora.
        let disponiveis = anilhasDisponiveis.filter { $0 > 0 }.sorted(by: >)

        var porLado: [Double] = []
        var falta = (pesoTotal - pesoBarra) / 2
        if falta > Self.tolerancia {
            for anilha in disponiveis {
                while falta + Self.tolerancia >= anilha {
                    porLado.append(anilha)
                    falta -= anilha
                }
            }
        }

        let alcancado = pesoBarra + 2 * porLado.reduce(0, +)
        let exato = abs(alcancado - pesoTotal) < Self.margemExato
        return ResultadoAnilhas(porLado: porLado, pesoAlcancado: alcancado, exato: exato)
    }
}