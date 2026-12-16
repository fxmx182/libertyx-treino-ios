import SceneKit
import simd
import SwiftUI
import TreinoCore

/// Avatar 3D do exercício (SceneKit): nós por ponto e por segmento,
/// animados pelo `Animacao.posicoes(em:)` do Core.
struct AvatarView: UIViewRepresentable {
    let exercicio: Exercicio
    let tocando: Bool
    let velocidade: Double
    let lado: Bool   // false = frente, true = lado

    func makeCoordinator() -> Coordenador { Coordenador() }

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        let cena = AvatarCena.construir()
        view.scene = cena
        view.delegate = context.coordinator
        view.allowsCameraControl = true
        view.rendersContinuously = true
        view.antialiasingMode = .multisampling4X
        context.coordinator.scnView = view
        context.coordinator.montar(cena: cena, exercicio: exercicio)
        return view
    }

    func updateUIView(_ view: SCNView, context: Context) {
        context.coordinator.tocando = tocando
        context.coordinator.velocidade = velocidade
        if context.coordinator.lado != lado {
            context.coordinator.lado = lado
            context.coordinator.posicionarCamera()
        }
    }
}

/// Dono dos nós e do tempo da animação; move os nós a cada quadro.
final class Coordenador: NSObject, SCNSceneRendererDelegate {
    private var animacao: Animacao?
    private var pontos: [Ponto: SCNNode] = [:]
    private var segmentos: [(par: (Ponto, Ponto), no: SCNNode)] = []
    private var objetos: [(objeto: ObjetoCena, no: SCNNode)] = []
    private var tronco: SCNNode?
    private var camera: SCNNode?
    /// Vista do SceneKit (fraca): depois que o usuário gira com o dedo, o
    /// `pointOfView` dele é o que tem de ser reposicionado.
    weak var scnView: SCNView?
    private var alvoCamera = SCNVector3Zero
    private var distanciaCamera: Float = 3.5
    private var tempo: Double = 0
    private var ultimoRelogio: TimeInterval?

    var tocando = true
    var velocidade = 1.0
    var lado = false

    func montar(cena: SCNScene, exercicio: Exercicio) {
        animacao = exercicio.animacao
        for ponto in Ponto.allCases {
            let no = AvatarGeometria.noParaPonto(ponto)
            cena.rootNode.addChildNode(no)
            pontos[ponto] = no
        }
        let destaque = segmentosDestacados(primarios: exercicio.musculosPrimarios,
                                           secundarios: exercicio.musculosSecundarios)
        for par in Esqueleto.segmentos {
            let no = AvatarGeometria.noParaSegmento(par)
            let chave = chaveDoSegmento(par)
            if destaque.primarios.contains(chave) {
                no.geometry?.firstMaterial = AvatarCena.material(cor: AvatarCena.corPrimaria)
            } else if destaque.secundarios.contains(chave) {
                no.geometry?.firstMaterial = AvatarCena.material(cor: AvatarCena.corSecundaria)
            }
            cena.rootNode.addChildNode(no)
            segmentos.append((par, no))
        }
        for objeto in exercicio.animacao.objetos {
            let no = AvatarObjetos.criar(objeto)
            cena.rootNode.addChildNode(no)
            objetos.append((objeto, no))
        }
        let noTronco = AvatarTronco.criar(primarios: exercicio.musculosPrimarios,
                                          secundarios: exercicio.musculosSecundarios)
        cena.rootNode.addChildNode(noTronco)
        tronco = noTronco
        camera = cena.rootNode.childNodes.first { $0.camera != nil }
        // A câmera da cena é o pointOfView: é ela que o botão Frente/Lado move.
        scnView?.pointOfView = camera
        enquadrar()
        atualizar(em: tempo)
    }

    // MARK: - Câmera

    /// Enquadra tudo: amostra a animação e usa a esfera que envolve corpo e objetos.
    private func enquadrar() {
        guard let animacao else { return }
        var minimo = SCNVector3(1e9, 1e9, 1e9)
        var maximo = SCNVector3(-1e9, -1e9, -1e9)
        func observar(_ v: Vetor3) {
            minimo = SCNVector3(min(minimo.x, Float(v.x)), min(minimo.y, Float(v.y)), min(minimo.z, Float(v.z)))
            maximo = SCNVector3(max(maximo.x, Float(v.x)), max(maximo.y, Float(v.y)), max(maximo.z, Float(v.z)))
        }
        for i in 0..<12 {
            let posicoes = animacao.posicoes(em: animacao.duracao * Double(i) / 12)
            for v in posicoes.values { observar(v) }
        }
        for (objeto, _) in objetos {
            if let posicao = objeto.posicao { observar(posicao) }
        }
        alvoCamera = SCNVector3((minimo.x + maximo.x) / 2, (minimo.y + maximo.y) / 2, (minimo.z + maximo.z) / 2)
        let raio = simd_length(SIMD3<Float>(maximo.x - minimo.x, maximo.y - minimo.y, maximo.z - minimo.z)) / 2
        distanciaCamera = max(raio * 2.2, 1.5)
        posicionarCamera()
    }

    /// Move a câmera para a vista frente/lado, com animação de 0,4 s. Usa o
    /// `pointOfView` da vista (o que o usuário pode ter movido com o dedo).
    func posicionarCamera() {
        guard let camera else { return }
        let noCamera = scnView?.pointOfView ?? camera
        let direcao = simd_normalize(lado ? SIMD3<Float>(1, 0.25, 0.001) : SIMD3<Float>(0, 0.25, 1))
        let alvo = SIMD3<Float>(alvoCamera.x, alvoCamera.y, alvoCamera.z)
        let posicao = alvo + direcao * distanciaCamera
        SCNTransaction.begin()
        SCNTransaction.animationDuration = 0.4
        noCamera.position = SCNVector3(posicao.x, posicao.y, posicao.z)
        noCamera.look(at: alvoCamera)
        SCNTransaction.commit()
    }

    // MARK: - Quadro a quadro

    func renderer(_ renderer: SCNSceneRenderer, updateAtTime time: TimeInterval) {
        guard animacao != nil else { return }
        defer { ultimoRelogio = time }
        guard let anterior = ultimoRelogio else { return }
        if tocando {
            // Pausado = tempo congelado; o passo é limitado para engasgos.
            tempo += min(max(time - anterior, 0), 0.1) * velocidade
        }
        atualizar(em: tempo)
    }

    private func atualizar(em tempo: Double) {
        guard let animacao else { return }
        let posicoes = animacao.posicoes(em: tempo)
        for (ponto, no) in pontos {
            if let v = posicoes[ponto] { no.position = v.scn }
        }
        for (par, no) in segmentos {
            if let a = posicoes[par.0], let b = posicoes[par.1] {
                AvatarGeometria.orientarEntre(no, de: a.scn, ate: b.scn)
            }
        }
        for (objeto, no) in objetos {
            AvatarObjetos.posicionar(no, objeto: objeto, posicoes: posicoes)
        }
        if let tronco {
            AvatarTronco.orientar(tronco, posicoes: posicoes)
        }
    }
}