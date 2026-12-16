import SceneKit
import simd
import TreinoCore

/// Cores e materiais da cena do avatar, e a cena base (chão, luzes, câmera).
enum AvatarCena {
    /// Fundo neutro que funciona no modo claro e no escuro.
    static let corDeFundo = UIColor(red: 0.42, green: 0.44, blue: 0.47, alpha: 1)

    /// Corpo: cinza-azulado neutro.
    static let corCorpo = UIColor(red: 0.55, green: 0.60, blue: 0.66, alpha: 1)
    /// Músculo primário trabalhado: laranja forte.
    static let corPrimaria = UIColor(red: 0.95, green: 0.42, blue: 0.10, alpha: 1)
    /// Músculo secundário: laranja claro.
    static let corSecundaria = UIColor(red: 0.98, green: 0.70, blue: 0.42, alpha: 1)
    /// Objetos de ferro: cinza escuro.
    static let corFerro = UIColor(red: 0.25, green: 0.26, blue: 0.28, alpha: 1)
    static let corBanco = UIColor(red: 0.20, green: 0.22, blue: 0.30, alpha: 1)

    /// Material fisicamente correto para uma cor sólida.
    static func material(cor: UIColor) -> SCNMaterial {
        let material = SCNMaterial()
        material.diffuse.contents = cor
        material.lightingModel = .physicallyBased
        material.roughness = 0.55
        material.metalness = 0.05
        return material
    }

    /// Cena base: fundo, chão com reflexo leve, luz ambiente e direcional.
    static func construir() -> SCNScene {
        let cena = SCNScene()
        cena.background.contents = corDeFundo

        let chao = SCNFloor()
        chao.reflectivity = 0.15
        chao.firstMaterial = material(cor: UIColor(red: 0.35, green: 0.37, blue: 0.40, alpha: 1))
        let noChao = SCNNode(geometry: chao)
        cena.rootNode.addChildNode(noChao)

        let ambiente = SCNLight()
        ambiente.type = .ambient
        ambiente.intensity = 350
        let noAmbiente = SCNNode()
        noAmbiente.light = ambiente
        cena.rootNode.addChildNode(noAmbiente)

        let direcional = SCNLight()
        direcional.type = .directional
        direcional.intensity = 700
        direcional.castsShadow = true
        direcional.shadowRadius = 6
        direcional.shadowColor = UIColor(white: 0, alpha: 0.35)
        let noDirecional = SCNNode()
        noDirecional.light = direcional
        noDirecional.position = SCNVector3(2.5, 4, 2)
        noDirecional.look(at: SCNVector3Zero)
        cena.rootNode.addChildNode(noDirecional)

        // Ambiente para o PBR não ficar escuro sem textura de IBL.
        cena.lightingEnvironment.contents = UIColor(white: 0.6, alpha: 1)
        cena.lightingEnvironment.intensity = 1.2

        let camera = SCNCamera()
        let noCamera = SCNNode()
        noCamera.camera = camera
        cena.rootNode.addChildNode(noCamera)
        return cena
    }
}

extension Vetor3 {
    /// Vetor do Core (Y para cima, Z para a frente) vira SCNVector3.
    var scn: SCNVector3 { SCNVector3(Float(x), Float(y), Float(z)) }
}

/// Geometria: nós do corpo e orientação de eixos.
enum AvatarGeometria {
    /// Raio da esfera de cada junta: o da cápsula mais grossa que chega nela,
    /// para não aparecer degrau entre o membro e a junta.
    static let raioDaJunta: [Ponto: CGFloat] = {
        var raio: [Ponto: CGFloat] = [:]
        for par in Esqueleto.segmentos {
            let r = raioDoSegmento(par.1)
            raio[par.1] = max(raio[par.1] ?? 0, r)
        }
        for ponto in Ponto.allCases where raio[ponto] == nil {
            raio[ponto] = 0.055   // raiz (quadril) e pontos sem cápsula chegando
        }
        return raio
    }()

    /// Esfera para um ponto do corpo; `cabeca` ganha um nariz na frente.
    static func noParaPonto(_ ponto: Ponto) -> SCNNode {
        if ponto == .cabeca {
            let no = SCNNode(geometry: SCNSphere(radius: 0.11))
            no.geometry?.firstMaterial = AvatarCena.material(cor: AvatarCena.corCorpo)
            let nariz = SCNNode(geometry: SCNSphere(radius: 0.028))
            nariz.geometry?.firstMaterial = AvatarCena.material(cor: AvatarCena.corCorpo)
            nariz.position = SCNVector3(0, -0.01, 0.10)
            no.addChildNode(nariz)
            return no
        }
        let no = SCNNode(geometry: SCNSphere(radius: raioDaJunta[ponto] ?? 0.045))
        no.geometry?.firstMaterial = AvatarCena.material(cor: AvatarCena.corCorpo)
        return no
    }

    /// Raio do cápsula do segmento (olha o ponto filho):
    /// tronco 0.09, ombro→cotovelo e coxa→joelho 0.06, cotovelo→punho 0.045,
    /// joelho→tornozelo 0.05, resto 0.055.
    static func raioDoSegmento(_ filho: Ponto) -> CGFloat {
        switch filho {
        case .coluna, .peito:
            return 0.09
        case .cotoveloE, .cotoveloD, .joelhoE, .joelhoD:
            return 0.06
        case .pescoco, .ombroE, .ombroD, .punhoE, .punhoD, .maoE, .maoD:
            return 0.045
        case .tornozeloE, .tornozeloD:
            return 0.05
        default:
            return 0.055
        }
    }

    /// Cápsule de um segmento (pai, filho); o comprimento e a orientação são
    /// ajustados a cada quadro em `orientarEntre`.
    static func noParaSegmento(_ par: (Ponto, Ponto)) -> SCNNode {
        let raio = raioDoSegmento(par.1)
        let no = SCNNode(geometry: SCNCapsule(capRadius: raio, height: 2 * raio))
        no.geometry?.firstMaterial = AvatarCena.material(cor: AvatarCena.corCorpo)
        return no
    }

    /// Coloca o nó entre dois pontos e ajusta o comprimento da cápsula
    /// (o `scale` deformaria as pontas, então mexemos no `height`).
    static func orientarEntre(_ no: SCNNode, de a: SCNVector3, ate b: SCNVector3) {
        let delta = SIMD3<Float>(b.x - a.x, b.y - a.y, b.z - a.z)
        let comprimento = simd_length(delta)
        if let capsule = no.geometry as? SCNCapsule {
            capsule.height = max(comprimento + 2 * capsule.capRadius, 2 * capsule.capRadius)
        }
        no.position = SCNVector3((a.x + b.x) / 2, (a.y + b.y) / 2, (a.z + b.z) / 2)
        orientarEixo(no, delta)
    }

    /// Gira o nó para que o eixo local Y acompanhe `eixo` (em mundo).
    static func orientarEixo(_ no: SCNNode, _ eixo: SIMD3<Float>) {
        let comprimento = simd_length(eixo)
        if comprimento < 1e-6 { return }
        let direcao = eixo / comprimento
        let y = SIMD3<Float>(0, 1, 0)
        let produto = simd_dot(y, direcao)
        if produto > 0.99999 {
            no.simdOrientation = simd_quatf(angle: 0, axis: SIMD3<Float>(0, 1, 0))
        } else if produto < -0.99999 {
            no.simdOrientation = simd_quatf(angle: .pi, axis: SIMD3<Float>(1, 0, 0))
        } else {
            no.simdOrientation = simd_quatf(angle: acos(produto), axis: simd_normalize(simd_cross(y, direcao)))
        }
    }

    /// Orienta o nó com o eixo local Y de `baixo` para `cima` e o eixo local X
    /// na direção dada (usado no tronco: `x` é `ombroE − ombroD`, já uma
    /// DIREÇÃO, não um ponto). Os dois eixos são ortogonalizados.
    static func orientarTronco(_ no: SCNNode, de baixo: SCNVector3, ate cima: SCNVector3, x: SCNVector3) {
        let y = SIMD3<Float>(cima.x - baixo.x, cima.y - baixo.y, cima.z - baixo.z)
        let comprimentoY = simd_length(y)
        guard comprimentoY > 1e-6 else { return }
        let eixoY = y / comprimentoY
        var eixoX = SIMD3<Float>(x.x, x.y, x.z)
        // Gram-Schmidt: tira a componente de eixoX sobre o eixo Y.
        eixoX -= eixoY * simd_dot(eixoY, eixoX)
        if simd_length(eixoX) < 1e-6 {
            eixoX = simd_cross(eixoY, SIMD3<Float>(0, 0, 1))
        }
        eixoX = simd_normalize(eixoX)
        let eixoZ = simd_normalize(simd_cross(eixoX, eixoY))
        var base = matrix_identity_float3x3
        base.columns = (eixoX, eixoY, eixoZ)
        no.simdOrientation = simd_quatf(base)
    }
}