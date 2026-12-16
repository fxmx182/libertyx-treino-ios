import SceneKit
import simd
import TreinoCore

/// Objetos da cena (barra, halter, banco...): nó criado a partir de
/// `ObjetoCena` e reposicionado a cada quadro.
enum AvatarObjetos {
    static func criar(_ objeto: ObjetoCena) -> SCNNode {
        switch objeto.tipo {
        case .barra:
            return barra(comprimento: 1.8, raio: 0.014, anilha: 0.22)
        case .puxador:
            return barra(comprimento: 0.6, raio: 0.014, anilha: 0)
        case .halter:
            return halter()
        case .banco:
            return banco(tamanho: objeto.tamanho)
        case .barraFixa:
            return barraFixa()
        case .kettlebell:
            return kettlebell()
        }
    }

    /// Barra com anilhas nas pontas; eixo local Y. Halter: curto, com 2 discos.
    private static func barra(comprimento: CGFloat, raio: CGFloat, anilha: CGFloat) -> SCNNode {
        let no = SCNNode()
        no.addChildNode(cilindro(radius: raio, height: comprimento, cor: AvatarCena.corFerro))
        if anilha > 0 {
            for sinal in [CGFloat(-1), CGFloat(1)] {
                let disco = cilindro(radius: anilha, height: 0.03, cor: AvatarCena.corFerro)
                disco.position = SCNVector3(0, sinal * (comprimento / 2 - 0.03), 0)
                no.addChildNode(disco)
            }
        }
        return no
    }

    private static func halter() -> SCNNode {
        let no = SCNNode()
        no.addChildNode(cilindro(radius: 0.018, height: 0.16, cor: AvatarCena.corFerro))
        for sinal in [CGFloat(-1), CGFloat(1)] {
            let disco = cilindro(radius: 0.055, height: 0.025, cor: AvatarCena.corFerro)
            disco.position = SCNVector3(0, sinal * 0.07, 0)
            no.addChildNode(disco)
        }
        return no
    }

    /// Banco: caixa (0.30 × 0.45 × 1.20) ou o `tamanho` do JSON.
    private static func banco(tamanho: Vetor3?) -> SCNNode {
        let largura = CGFloat(tamanho?.x ?? 0.30)
        let altura = CGFloat(tamanho?.y ?? 0.45)
        let comprimento = CGFloat(tamanho?.z ?? 1.20)
        let no = SCNNode(geometry: SCNBox(width: largura, height: altura, length: comprimento, chamferRadius: 0.02))
        no.geometry?.firstMaterial = AvatarCena.material(cor: AvatarCena.corBanco)
        return no
    }

    /// Barra fixa: cilindro horizontal de 1.2 m (eixo X).
    private static func barraFixa() -> SCNNode {
        let no = SCNNode()
        no.addChildNode(cilindro(radius: 0.02, height: 1.2, cor: AvatarCena.corFerro))
        AvatarGeometria.orientarEixo(no, SIMD3<Float>(1, 0, 0))
        return no
    }

    /// Kettlebell: esfera com alça (toro em pé).
    private static func kettlebell() -> SCNNode {
        let no = SCNNode()
        let corpo = SCNNode(geometry: SCNSphere(radius: 0.09))
        corpo.geometry?.firstMaterial = AvatarCena.material(cor: AvatarCena.corFerro)
        no.addChildNode(corpo)
        let alca = SCNNode(geometry: SCNTorus(ringRadius: 0.06, pipeRadius: 0.014))
        alca.geometry?.firstMaterial = AvatarCena.material(cor: AvatarCena.corFerro)
        alca.position = SCNVector3(0, 0.10, 0)
        alca.simdOrientation = simd_quatf(angle: .pi / 2, axis: SIMD3<Float>(1, 0, 0))
        no.addChildNode(alca)
        return no
    }

    private static func cilindro(radius: CGFloat, height: CGFloat, cor: UIColor) -> SCNNode {
        let no = SCNNode(geometry: SCNCylinder(radius: radius, height: height))
        no.geometry?.firstMaterial = AvatarCena.material(cor: cor)
        return no
    }

    /// Reposiciona o nó do objeto segundo as posicoes do quadro.
    static func posicionar(_ no: SCNNode, objeto: ObjetoCena, posicoes: [Ponto: Vetor3]) {
        switch objeto.tipo {
        case .banco, .barraFixa:
            if let posicao = objeto.posicao { no.position = posicao.scn }
        case .halter, .kettlebell:
            colocarNaMao(no, objeto: objeto, posicoes: posicoes, alinharAntebraco: objeto.tipo == .halter)
        case .barra, .puxador:
            colocarEntreOsPontos(no, objeto: objeto, posicoes: posicoes)
        }
    }

    /// Barra/puxador: centro no meio das duas maos, alinhado com elas.
    private static func colocarEntreOsPontos(_ no: SCNNode, objeto: ObjetoCena, posicoes: [Ponto: Vetor3]) {
        let pontos = (objeto.presoEm ?? []).compactMap { posicoes[$0] }
        guard pontos.count >= 2 else {
            if let posicao = objeto.posicao { no.position = posicao.scn }
            return
        }
        let a = pontos[0]
        let b = pontos[1]
        no.position = ((a + b) * 0.5).scn
        AvatarGeometria.orientarEixo(no, SIMD3<Float>(Float(b.x - a.x), Float(b.y - a.y), Float(b.z - a.z)))
    }

    /// Halter/kettlebell na mao; o halter alinha com o antebraco (punho -> mao).
    private static func colocarNaMao(_ no: SCNNode, objeto: ObjetoCena, posicoes: [Ponto: Vetor3], alinharAntebraco: Bool) {
        guard let mao = objeto.presoEm?.first, let posMao = posicoes[mao] else {
            if let posicao = objeto.posicao { no.position = posicao.scn }
            return
        }
        no.position = posMao.scn
        guard alinharAntebraco else { return }
        let punho = mao == .maoE ? Ponto.punhoE : Ponto.punhoD
        guard let posPunho = posicoes[punho] else { return }
        let eixo = SIMD3<Float>(Float(posMao.x - posPunho.x), Float(posMao.y - posPunho.y), Float(posMao.z - posPunho.z))
        if simd_length(eixo) > 1e-6 { AvatarGeometria.orientarEixo(no, eixo) }
    }
}