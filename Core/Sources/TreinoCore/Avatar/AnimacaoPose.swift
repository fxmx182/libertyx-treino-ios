import Foundation

extension Animacao {
    /// Posicoes 3D de todos os pontos: FK + ancora (translacao) + alvos.
    /// No corpo padrao os bracos com alvo saem por IK; em outro corpo:
    /// - alvo no MUNDO: IK no corpo para o MESMO ponto do mundo que o
    ///   padrao usa (barra no chao/peito/... e posicao absoluta: 007e2);
    /// - alvo no TRONCO: o movimento aprovado e COPIADO (mesmas direcoes
    ///   angulares, comprimentos do corpo; tarefa 007e).
    /// A ancora `pes` no corpo tambem leva IK de pe para o pe de `D` (007e2).
    public func posicoes(em tempo: Double, esqueleto: Esqueleto = .padrao) -> [Ponto: Vetor3] {
        guard !quadros.isEmpty, duracao > 0 else { return esqueleto.posicoes(esqueleto.poseRepouso()) }
        var posicoes = basePosicoes(em: tempo, esqueleto: esqueleto)

        // Alvos: a ancora .maos nao usa alvos (as maos ja sao a ancora).
        if ancora != .maos {
            let alvos = alvosDoInstante(em: tempo)
            if !alvos.isEmpty {
                // Alvos no mundo: o mesmo ponto do mundo que o padrao tem.
                let alvosMundo = alvos.mapValues {
                    $0.referencial == .tronco ? mundoDoPadrao($0, tempo) : $0
                }
                posicoes = resolverAlvos(pose(em: tempo, raizPadrao: esqueleto.raizPadrao),
                                         posicoes, alvos: alvosMundo, esqueleto: esqueleto)
                if esqueleto.proporcoes != .padrao {
                    posicoes = copiandoAlvosDeTronco(posicoes, alvos: alvos, em: tempo,
                                                     esqueleto: esqueleto)
                }
            }
        }
        if ancora == .pes && esqueleto.proporcoes != .padrao {
            posicoes = pesNoChao(posicoes, tempo, esqueleto: esqueleto)
        }
        return posicoes
    }

    /// FK + ancora, SEM alvos (a base que os alvos e o pe corrigem depois).
    private func basePosicoes(em tempo: Double, esqueleto: Esqueleto) -> [Ponto: Vetor3] {
        var posicoes = esqueleto.posicoes(pose(em: tempo, raizPadrao: esqueleto.raizPadrao))

        // ancora = translacao que prende o corpo no mundo (chao y=0).
        switch ancora {
        case .pes:
            let pes: [Ponto] = [.calcanharE, .calcanharD, .pontaPeE, .pontaPeD]
            let maisBaixo = pes.map { posicoes[$0]!.y }.min() ?? 0
            let meio = (posicoes[.calcanharE]! + posicoes[.calcanharD]!) * 0.5
            posicoes = posicoes.mapValues { $0 + Vetor3(-meio.x, -maisBaixo, -0.05 - meio.z) }
        case .maos:
            guard let ancoraPonto = posicaoAncora else { return posicoes }
            let meio = (posicoes[.maoE]! + posicoes[.maoD]!) * 0.5
            posicoes = posicoes.mapValues { $0 + (ancoraPonto - meio) }
        case .livre:
            break
        }
        return posicoes
    }

    /// O alvo `tronco` no mundo igual ao que o padrao usa (corpo em uso
    /// so tem esse mundo; o tronco proprio dele nao vale mais).
    private func mundoDoPadrao(_ alvo: AlvoMao, _ tempo: Double) -> AlvoMao {
        let D = basePosicoes(em: tempo, esqueleto: .padrao)
        let pose = pose(em: tempo, raizPadrao: Esqueleto.padrao.raizPadrao)
        let rPeito = Esqueleto.padrao.rotacoes(pose)[.peito]!
        var copiado = alvo
        copiado.posicao = D[.peito]! + rPeito(alvo.posicao)
        copiado.referencial = .mundo
        return copiado
    }

    /// Interpola os alvos do trecho (suavizacao s); vazio = sem alvos.
    private func alvosDoInstante(em tempo: Double) -> [Ponto: AlvoMao] {
        let t = trecho(em: tempo)
        let s = t.u * t.u * (3 - 2 * t.u)
        return interpolandoAlvos(t.a.alvosEspelhados(espelhar: espelhar),
                                 t.b.alvosEspelhados(espelhar: espelhar), s: s)
    }

    /// Copia o movimento aprovado SOMENTE nos brazos com alvo no TRONCO: em
    /// `D` (padrao, com IK) cada braco tem tres direcoes unitarias
    /// (ombro->cotovelo, cotovelo->punho, punho->mao) e o corpo as refaz com
    /// os seus comprimentos (tarefa 007e). Alvos no mundo ficam como o IK
    /// (007e2) os deixou.
    private func copiandoAlvosDeTronco(_ base: [Ponto: Vetor3], alvos: [Ponto: AlvoMao],
                                       em tempo: Double, esqueleto: Esqueleto) -> [Ponto: Vetor3] {
        let aprovado = self.posicoes(em: tempo, esqueleto: .padrao)
        var saida = base
        for mao in [Ponto.maoE, Ponto.maoD]
            where alvos[mao] != nil && alvos[mao]!.referencial == .tronco {
            let ladoE = mao == .maoE
            let ombro = ladoE ? Ponto.ombroE : Ponto.ombroD
            let cotovelo = ladoE ? Ponto.cotoveloE : Ponto.cotoveloD
            let punho = ladoE ? Ponto.punhoE : Ponto.punhoD
            var ponto = base[ombro]!
            for (filho, pai) in [(cotovelo, ombro), (punho, cotovelo), (mao, punho)] {
                let braco = aprovado[filho]! - aprovado[pai]!
                let c = braco.comprimento
                // Sem direcao definida (pai == filho em D), o braco cai reto.
                let direcao = c > 1e-9 ? braco * (1 / c) : Vetor3(0, -1, 0)
                ponto = ponto + direcao * esqueleto.proporcoes.deslocamento(filho).comprimento
                saida[filho] = ponto
            }
        }
        return saida
    }

    /// Resolve cada braco com alvo por IK no corpo em uso, para o alvo dado
    /// (ja no referencial dele). Alvos do mundo chegam como os do padrao (007e2).
    private func resolverAlvos(_ pose: Pose, _ posicoes: [Ponto: Vetor3],
                               alvos: [Ponto: AlvoMao], esqueleto: Esqueleto) -> [Ponto: Vetor3] {
        let rotacoes = esqueleto.rotacoes(pose)
        let rPeito = rotacoes[.peito]!
        var saida = posicoes
        for (mao, alvo) in alvos {
            guard mao == .maoE || mao == .maoD else { continue }
            let ladoE = mao == .maoE
            let ombro = ladoE ? Ponto.ombroE : Ponto.ombroD
            let cotovelo = ladoE ? Ponto.cotoveloE : Ponto.cotoveloD
            let punho = ladoE ? Ponto.punhoE : Ponto.punhoD
            // Posicao do alvo no mundo JAancorado (tronco = no referencial do
            // corpo em uso; os alvos de mundo ja chegam prontos do padrao).
            let alvoMundo = alvo.referencial == .tronco
                ? posicoes[.peito]! + rPeito(alvo.posicao)
                : alvo.posicao
            // Polo = direcao do cotovelo levada ao mundo pela rotacao do peito.
            // Os comprimentos do braco vem do corpo em uso.
            let ik = BracoIK(ombro: posicoes[ombro]!, alvo: alvoMundo,
                             polo: rPeito(alvo.direcaoCotovelo(ladoE: ladoE)),
                             comprimentos: ComprimentosBraco.doEsqueleto(esqueleto, ladoE: ladoE))
            let r = ik.resolver()
            saida[cotovelo] = r.cotovelo
            saida[punho] = r.punho
            saida[mao] = r.mao
        }
        return saida
    }

}

extension Animacao {
    /// Interpola dois quadros (suavizacao s = u*u*(3-2*u)) e incrusta a
    /// dobradica: soma na flexao da raiz e das coxas (pernas ficam no lugar,
    /// tronco inclina pelo quadril com a coluna reta).
    func interpolar(entre a: QuadroAnimacao, e b: QuadroAnimacao, u: Double,
                    raizPadrao: Vetor3 = Vetor3(0, 0.95, 0)) -> Pose {
        let s = u * u * (3 - 2 * u)
        let quadroA = espelhar ? espelhado(a.articulacoes) : a.articulacoes
        let quadroB = espelhar ? espelhado(b.articulacoes) : b.articulacoes
        var angulos: [Ponto: Angulos] = [:]
        for ponto in Set(quadroA.keys).union(quadroB.keys) {
            let da = quadroA[ponto] ?? .zero
            let db = quadroB[ponto] ?? .zero
            angulos[ponto] = Angulos(
                da.flexao + (db.flexao - da.flexao) * s,
                da.abducao + (db.abducao - da.abducao) * s,
                da.rotacao + (db.rotacao - da.rotacao) * s)
        }
        let raizPosicao = (a.raizPosicao ?? raizPadrao) +
            (((b.raizPosicao ?? raizPadrao) - (a.raizPosicao ?? raizPadrao)) * s)
        var raizRotacao = Angulos(
            (a.raizRotacao?.flexao ?? 0) + ((b.raizRotacao?.flexao ?? 0) - (a.raizRotacao?.flexao ?? 0)) * s,
            (a.raizRotacao?.abducao ?? 0) + ((b.raizRotacao?.abducao ?? 0) - (a.raizRotacao?.abducao ?? 0)) * s,
            (a.raizRotacao?.rotacao ?? 0) + ((b.raizRotacao?.rotacao ?? 0) - (a.raizRotacao?.rotacao ?? 0)) * s)

        // Dobradica (interpolada, ausente = 0).
        let dobr = (a.dobradica ?? 0) + ((b.dobradica ?? 0) - (a.dobradica ?? 0)) * s
        if dobr != 0 {
            raizRotacao.flexao += dobr
            for coxa in [Ponto.coxaE, Ponto.coxaD] {
                var c = angulos[coxa] ?? .zero
                c.flexao += dobr
                angulos[coxa] = c
            }
        }
        return Pose(raizPosicao: raizPosicao, raizRotacao: raizRotacao, angulos: angulos)
    }
}

/// Interpola posicao e cotovelo dos alvos entre dois quadros (suavizacao s).
private func interpolandoAlvos(_ a: [Ponto: AlvoMao], _ b: [Ponto: AlvoMao], s: Double) -> [Ponto: AlvoMao] {
    var resultado: [Ponto: AlvoMao] = [:]
    for ponto in Set(a.keys).union(b.keys) {
        guard let ra = a[ponto], let rb = b[ponto] else {
            resultado[ponto] = a[ponto] ?? b[ponto]!
            continue
        }
        let posicao = ra.posicao + (rb.posicao - ra.posicao) * s
        let cotovelo = ra.cotovelo.flatMap { ca in rb.cotovelo.map { ca + ($0 - ca) * s } }
        resultado[ponto] = AlvoMao(posicao: posicao, referencial: ra.referencial, cotovelo: cotovelo)
    }
    return resultado
}