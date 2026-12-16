import SceneKit
import simd
import TreinoCore

/// Geometria dos objetos da cena (barra, halter, banco...): nó criado a partir
/// de `ObjetoCena`. Quem posiciona é `HumanoObjetos` (maos do humano + parados).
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
            return banco(tamanho: objeto.tamanho, posicao: objeto.posicao)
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
                disco.position = SCNVector3(0, Float(sinal * (comprimento / 2 - 0.03)), 0)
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
            disco.position = SCNVector3(0, Float(sinal * 0.07), 0)
            no.addChildNode(disco)
        }
        return no
    }

    /// Banco: `posicao` é o centro do TAMPO (em cima); a caixa desce do tampo
    /// até o chão (y = 0), centrada em x/z da posição. Altura = `posicao.y`
    /// (ou `tamanho.y`, se vier no JSON).
    private static func banco(tamanho: Vetor3?, posicao: Vetor3?) -> SCNNode {
        let largura = CGFloat(tamanho?.x ?? 0.30)
        // `posicao.y` e `tamanho.y` são Double (vêm do Core): a geometria pede
        // CGFloat, então a altura vira CGFloat logo aqui.
        let altura = CGFloat(max(posicao?.y ?? tamanho?.y ?? 0.45, 0.05))
        let comprimento = CGFloat(tamanho?.z ?? 1.20)
        let no = SCNNode(geometry: SCNBox(width: largura, height: altura, length: comprimento, chamferRadius: 0.02))
        no.geometry?.firstMaterial = AvatarCena.material(cor: AvatarCena.corBanco)
        if let posicao {
            no.position = SCNVector3(Float(posicao.x), Float(altura / 2), Float(posicao.z))
        }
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
}