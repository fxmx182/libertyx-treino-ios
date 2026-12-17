import SceneKit
import simd
import TreinoCore

/// Coloca os objetos da cena. Barra e halter ficam presos as MAOS do humano
/// pela mesma regra da previa 007f (`objetos_previa.py`): cada mao e o punho
/// do rig + 9 cm ao longo do eixo local Y do osso, na posicao de mundo do
/// MODELO (`simdWorldTransform`); o objeto vai no meio das maos e gira com
/// elas. Banco e barra fixa ficam parados na `posicao` do JSON do exercicio.
enum HumanoObjetos {
    /// A mao humana fica 9 cm alem do `wrist` do rig (o trecho do Core).
    private static let alcanceMao: Float = 0.09

    static func para(_ no: SCNNode, objeto: ObjetoCena, maos: [Ponto: SCNNode]) {
        switch objeto.tipo {
        case .banco:
            break   // `AvatarObjetos.criar` ja deixou o tampo em `posicao`.
        case .barraFixa:
            if let posicao = objeto.posicao { no.position = posicao.scn }
        case .barra, .halter, .puxador, .kettlebell:
            colocar(no, objeto: objeto, maos: maos)
        }
    }

    /// Meio das maos indicadas em `presoEm`; com duas maos, o eixo local Y do
    /// objeto acompanha a direcao maoE -> maoD (a barra e deitada nelas).
    private static func colocar(_ no: SCNNode, objeto: ObjetoCena, maos: [Ponto: SCNNode]) {
        let pontos = (objeto.presoEm ?? []).compactMap { maos[$0] }.map(posicaoDaMao)
        guard !pontos.isEmpty else {
            if let posicao = objeto.posicao { no.position = posicao.scn }
            return
        }
        let meio = pontos.reduce(SIMD3<Float>(0, 0, 0)) { $0 + $1 } / Float(pontos.count)
        no.simdPosition = meio
        if pontos.count == 2 {
            AvatarGeometria.orientarEixo(no, pontos[0] - pontos[1])
        }
    }

    /// Posicao de mundo da mao: origem do osso + 9 cm no eixo local Y. O eixo
    /// Y do `wrist` aponta na direcao do osso (invariante do Blender, onde o
    /// JSON foi gerado). Le a matriz do MODELO, nao a `presentation`: dentro de
    /// `renderer(_:updateAtTime:)` a presentation ainda e o quadro anterior e a
    /// mao ficaria um quadro atras do corpo.
    private static func posicaoDaMao(_ no: SCNNode) -> SIMD3<Float> {
        let mundo = no.simdWorldTransform
        let origem = SIMD3<Float>(mundo.columns.3.x, mundo.columns.3.y, mundo.columns.3.z)
        let y = SIMD3<Float>(mundo.columns.1.x, mundo.columns.1.y, mundo.columns.1.z)
        let comprimento = simd_length(y)
        guard comprimento > 1e-6 else { return origem }
        return origem + (y / comprimento) * alcanceMao
    }
}