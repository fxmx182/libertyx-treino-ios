import SceneKit
import simd
import SwiftUI
import TreinoCore

/// SCNView do humano: monta o modelo e os ossos da cena base e aplica as
/// transformacoes do Core (`AnimacaoEsqueletal`) a cada quadro.
struct HumanoCena: UIViewRepresentable {
    let exercicio: Exercicio
    let humano: SCNScene
    let animacao: AnimacaoEsqueletal
    let tocando: Bool
    let velocidade: Double
    let lado: Bool

    func makeCoordinator() -> CoordenadorHumano { CoordenadorHumano(animacao: animacao) }

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        let cena = AvatarCena.construir()
        view.scene = cena
        view.delegate = context.coordinator
        view.allowsCameraControl = true
        view.rendersContinuously = true
        view.antialiasingMode = .multisampling4X
        context.coordinator.scnView = view
        context.coordinator.montar(cena: cena, humano: humano, exercicio: exercicio)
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

/// Dono dos nos de osso e do tempo; move os ossos e os objetos a cada quadro.
final class CoordenadorHumano: NSObject, SCNSceneRendererDelegate {
    private let animacao: AnimacaoEsqueletal
    private var ossos: [String: SCNNode] = [:]      // id do JSON -> no do .dae
    private var maos: [Ponto: SCNNode] = [:]        // maoE/maoD -> no do punho
    private var objetos: [(objeto: ObjetoCena, no: SCNNode)] = []
    private var camera: SCNNode?
    /// Vista do SceneKit (fraca): depois que o usuario gira com o dedo, o
    /// `pointOfView` dele e o que tem de ser reposicionado.
    weak var scnView: SCNView?
    private var alvoCamera = SCNVector3Zero
    private var distanciaCamera: Float = 3.5
    private var tempo: Double = 0
    private var ultimoRelogio: TimeInterval?

    var tocando = true
    var velocidade = 1.0
    var lado = false

    /// A animacao vem da vista (ela e a dona do `.dae` e do JSON).
    init(animacao: AnimacaoEsqueletal) {
        self.animacao = animacao
        super.init()
    }

    func montar(cena: SCNScene, humano: SCNScene, exercicio: Exercicio) {
        for no in humano.rootNode.childNodes {
            cena.rootNode.addChildNode(no)
        }
        var faltando = 0
        for osso in animacao.ossos {
            let no = cena.rootNode.childNode(withName: osso.id, recursively: true)
                ?? cena.rootNode.childNode(withName: osso.nome, recursively: true)
            if let no {
                ossos[osso.id] = no
            } else {
                faltando += 1
            }
        }
        if faltando > 0 {
            print("HumanoCena: \(faltando) de \(animacao.ossos.count) ossos do JSON nao encontrados no .dae")
        }
        // Os punhos do rig (wrist.L/wrist.R) prendem barra e halter nas maos.
        // O id do no vem do proprio JSON (o osso se chama "wrist.L"/"wrist.R"
        // la), nao se monta o id na mao.
        for (ponto, nome) in [(Ponto.maoE, "wrist.L"), (Ponto.maoD, "wrist.R")] {
            guard let osso = animacao.ossos.first(where: { $0.nome == nome }) else {
                print("HumanoCena: o JSON nao tem o osso \(nome); a mao fica sem objeto preso")
                continue
            }
            if let no = ossos[osso.id] { maos[ponto] = no }
        }
        for objeto in exercicio.animacao.objetos {
            let no = AvatarObjetos.criar(objeto)
            cena.rootNode.addChildNode(no)
            objetos.append((objeto, no))
            HumanoObjetos.para(no, objeto: objeto, maos: maos)
        }
        camera = cena.rootNode.childNodes.first { $0.camera != nil }
        scnView?.pointOfView = camera
        enquadrar()
        atualizar(em: tempo)
    }

    // MARK: - Camera

    /// Enquadra tudo: amostra a animacao e usa a caixa que envolve ossos e
    /// objetos parados. Le as posicoes de mundo dos nos apos aplicar as poses.
    private func enquadrar() {
        var minimo = SCNVector3(1e9, 1e9, 1e9)
        var maximo = SCNVector3(-1e9, -1e9, -1e9)
        func observar(_ v: SIMD3<Float>) {
            minimo = SCNVector3(min(minimo.x, v.x), min(minimo.y, v.y), min(minimo.z, v.z))
            maximo = SCNVector3(max(maximo.x, v.x), max(maximo.y, v.y), max(maximo.z, v.z))
        }
        for i in 0..<12 {
            aplicar(em: animacao.duracao * Double(i) / 12)
            for no in ossos.values { observar(no.simdWorldPosition) }
        }
        for (objeto, _) in objetos {
            if let posicao = objeto.posicao { observar(posicao.simd) }
        }
        alvoCamera = SCNVector3((minimo.x + maximo.x) / 2, (minimo.y + maximo.y) / 2,
                                (minimo.z + maximo.z) / 2)
        let diagonal = simd_length(SIMD3<Float>(maximo.x - minimo.x, maximo.y - minimo.y,
                                                maximo.z - minimo.z))
        distanciaCamera = max(diagonal / 2 * 2.2, 1.5)
        posicionarCamera()
    }

    /// Move a camera para a vista frente/lado, com animacao de 0,4 s.
    func posicionarCamera() {
        guard let camera else { return }
        let noCamera = scnView?.pointOfView ?? camera
        let direcao = simd_normalize(lado ? SIMD3<Float>(1, 0.25, 0.001) : SIMD3<Float>(0, 0.25, 1))
        let alvo = SIMD3<Float>(alvoCamera.x, alvoCamera.y, alvoCamera.z)
        let posicao = alvo + direcao * distanciaCamera
        SCNTransaction.begin()
        SCNTransaction.animationDuration = 0.4
        noCamera.simdPosition = posicao
        noCamera.look(at: alvoCamera)
        SCNTransaction.commit()
    }

    // MARK: - Quadro a quadro

    func renderer(_ renderer: SCNSceneRenderer, updateAtTime time: TimeInterval) {
        defer { ultimoRelogio = time }
        guard let anterior = ultimoRelogio else { return }
        if tocando {
            // Pausado = tempo congelado; o passo e limitado para engasgos.
            tempo += min(max(time - anterior, 0), 0.1) * velocidade
        }
        atualizar(em: tempo)
    }

    /// Aplica as transformacoes locais do Core em cada osso (sem mexer nos
    /// objetos: no enquadramento so interessam as posicoes do corpo).
    private func aplicar(em tempo: Double) {
        let transformacoes = animacao.transformacoes(em: tempo)
        for (id, no) in ossos {
            if let (t, q) = transformacoes[id] {
                no.simdTransform = MatrizDoCore.local(t: t, q: q)
            }
        }
    }

    private func atualizar(em tempo: Double) {
        aplicar(em: tempo)
        for (objeto, no) in objetos {
            HumanoObjetos.para(no, objeto: objeto, maos: maos)
        }
    }
}