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
        let no = SCNNode(geometry: SCNSphere(radius: 0.045))
        no.geometry?.firstMaterial = AvatarCena.material(cor: AvatarCena.corCorpo)
        return no
    }

    /// Raio do cápsula do segmento: pernas 0.055, braços/pescoço 0.045, tronco 0.09.
    static func raioDoSegmento(_ filho: Ponto) -> CGFloat {
        switch filho {
        case .coluna, .peito:
            return 0.09
        case .pescoco, .ombroE, .ombroD, .cotoveloE, .cotoveloD,
             .punhoE, .punhoD, .maoE, .maoD:
            return 0.045
        default:
            return 0.055
        }
    }

    /// Cápsule de um segmento (pai, filho); a orientação é feita a cada quadro.
    static func noParaSegmento(_ par: (Ponto, Ponto)) -> SCNNode {
        let raio = raioDoSegmento(par.1)
        let no = SCNNode(geometry: SCNCapsule(capRadius: raio, height: 0.02))
        no.geometry?.firstMaterial = AvatarCena.material(cor: AvatarCena.corCorpo)
        return no
    }

    /// Coloca o nó entre dois pontos (cápsule/cilindro orientado pelo eixo).
    static func orientarEntre(_ no: SCNNode, de a: SCNVector3, ate b: SCNVector3) {
        no.position = SCNVector3((a.x + b.x) / 2, (a.y + b.y) / 2, (a.z + b.z) / 2)
        orientarEixo(no, SIMD3<Float>(b.x - a.x, b.y - a.y, b.z - a.z))
    }

    /// Gira o nó para que o eixo local Y acompanhe `eixo` (em mundo).
    static func orientarEixo(_ no: SCNNode, _ eixo: SIMD3<Float>) {
        let comprimento = simd_length(eixo)
        if comprimento < 1e-6 { return }
        let direcao = eixo / comprimento
        let y = SIMD3<Float>(0, 1, 0)
        let produto = simd_dot(y, direcao)
        if produto > 0.99999 {
            no.simdOrientation = simd_quatf()
        } else if produto < -0.99999 {
            no.simdOrientation = simd_quatf(angle: .pi, axis: SIMD3<Float>(1, 0, 0))
        } else {
            no.simdOrientation = simd_quatf(angle: acos(produto), axis: simd_normalize(simd_cross(y, direcao)))
        }
    }
}