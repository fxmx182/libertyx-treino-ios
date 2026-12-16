import Foundation

/// Destaque de músculos: quais segmentos do avatar cada grupo muscular pinta.
public extension GrupoMuscular {
    /// Segmentos do avatar pintados quando este músculo é trabalhado.
    var segmentos: [(Ponto, Ponto)] {
        Esqueleto.segmentos.filter { parEhMeu($0) }
    }

    /// O par (pai, filho) pertence a este músculo? Lado a lado: os pares com
    /// E e D contam como o mesmo músculo.
    private func parEhMeu(_ par: (Ponto, Ponto)) -> Bool {
        let pai = par.0
        let filho = par.1
        switch self {
        case .peito:
            return pai == .peito && (filho == .ombroE || filho == .ombroD)
        case .costas:
            return (pai == .coluna && filho == .peito)
                || (pai == .peito && (filho == .ombroE || filho == .ombroD))
        case .ombros, .biceps, .triceps:
            return (pai == .ombroE && filho == .cotoveloE)
                || (pai == .ombroD && filho == .cotoveloD)
        case .antebraco:
            return (pai == .cotoveloE && filho == .punhoE)
                || (pai == .cotoveloD && filho == .punhoD)
        case .abdomen, .obliquos, .lombar:
            return (pai == .quadril && filho == .coluna)
                || (pai == .coluna && filho == .peito)
        case .trapezio:
            return pai == .peito && filho == .pescoco
        case .quadriceps, .posteriores, .adutores, .abdutores:
            return (pai == .coxaE && filho == .joelhoE)
                || (pai == .coxaD && filho == .joelhoD)
        case .gluteos:
            return pai == .quadril && (filho == .coxaE || filho == .coxaD)
        case .panturrilhas:
            return (pai == .joelhoE && filho == .tornozeloE)
                || (pai == .joelhoD && filho == .tornozeloD)
        }
    }
}

/// Chave de um segmento, igual às pares de `Esqueleto.segmentos`: "pai-filho".
public func chaveDoSegmento(_ par: (Ponto, Ponto)) -> String {
    "\(par.0.rawValue)-\(par.1.rawValue)"
}

/// Chaves dos segmentos a pintar. Um segmento primário nunca aparece também
/// em secundários (o primário vence).
public func segmentosDestacados(primarios: [GrupoMuscular],
                                secundarios: [GrupoMuscular]) -> (primarios: Set<String>, secundarios: Set<String>) {
    var primariosChaves = Set<String>()
    for musculo in primarios {
        for par in musculo.segmentos { primariosChaves.insert(chaveDoSegmento(par)) }
    }
    var secundariosChaves = Set<String>()
    for musculo in secundarios {
        for par in musculo.segmentos {
            let chave = chaveDoSegmento(par)
            if !primariosChaves.contains(chave) { secundariosChaves.insert(chave) }
        }
    }
    return (primariosChaves, secundariosChaves)
}