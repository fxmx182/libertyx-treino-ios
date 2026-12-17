import SceneKit
import simd
import TreinoCore

/// Cores e materiais da cena do avatar, e a cena base (chao, luzes, camera).
/// A geometria do corpo veio com o humano da 007h: aqui ficam so as cores
/// (ainda usadas pelo texto dos musculos) e a cena base.
enum AvatarCena {
    /// Fundo neutro que funciona no modo claro e no escuro.
    static let corDeFundo = UIColor(red: 0.42, green: 0.44, blue: 0.47, alpha: 1)

    /// Musculo primario trabalhado: laranja forte (só no texto da secao).
    static let corPrimaria = UIColor(red: 0.95, green: 0.42, blue: 0.10, alpha: 1)
    /// Musculo secundario: laranja claro (so no texto da secao).
    static let corSecundaria = UIColor(red: 0.98, green: 0.70, blue: 0.42, alpha: 1)
    /// Objetos de ferro: cinza escuro.
    static let corFerro = UIColor(red: 0.25, green: 0.26, blue: 0.28, alpha: 1)
    static let corBanco = UIColor(red: 0.20, green: 0.22, blue: 0.30, alpha: 1)

    /// Material fisicamente correto para uma cor solida.
    static func material(cor: UIColor) -> SCNMaterial {
        let material = SCNMaterial()
        material.diffuse.contents = cor
        material.lightingModel = .physicallyBased
        // `roughness`/`metalness` sao SCNMaterialProperty: o numero vai em `.contents`.
        material.roughness.contents = 0.55
        material.metalness.contents = 0.05
        return material
    }

    /// Cena base: fundo, chao com reflexo leve, luz ambiente e direcional.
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

        // Ambiente para o PBR nao ficar escuro sem textura de IBL.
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

/// Orientacao de eixos usada pelos objetos da cena.
enum AvatarGeometria {
    /// Gira o no para que o eixo local Y acompanhe `eixo` (em mundo).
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
}