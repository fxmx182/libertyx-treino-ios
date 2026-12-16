import SceneKit
import TreinoCore

/// Nó "tronco": caixa arredondada do meio das coxas até o meio dos ombros,
/// com volume (o avatar sem ele fica com um palito só na lombar).
enum AvatarTronco {
    /// Profundidade do tronco (frente-trás) e o chanfro dos cantos.
    private static let profundidade: CGFloat = 0.20
    private static let chanfro: CGFloat = 0.06

    /// Cria o nó; a cor depende dos músculos trabalhados (peito, costas, abdomen).
    static func criar(primarios: [GrupoMuscular], secundarios: [GrupoMuscular]) -> SCNNode {
        let cor: UIColor
        if primarios.contains(where { troncoEhDele($0) }) {
            cor = AvatarCena.corPrimaria
        } else if secundarios.contains(where { troncoEhDele($0) }) {
            cor = AvatarCena.corSecundaria
        } else {
            cor = AvatarCena.corCorpo
        }
        let no = SCNNode(geometry: SCNBox(width: 0.44, height: 0.54, length: profundidade,
                                          chamferRadius: chanfro))
        no.geometry?.firstMaterial = AvatarCena.material(cor: cor)
        return no
    }

    /// Músculos que o tronco pinta: peito, costas e abdomen.
    private static func troncoEhDele(_ grupo: GrupoMuscular) -> Bool {
        switch grupo {
        case .peito, .costas, .abdomen: return true
        default: return false
        }
    }

    /// Ajusta o tronco ao quadro: posição no meio entre as coxas e os ombros,
    /// tamanho a partir das juntas e orientação (Y de baixo para cima, X de
    /// ombroD para ombroE).
    static func orientar(_ no: SCNNode, posicoes: [Ponto: Vetor3]) {
        guard let coxaE = posicoes[.coxaE], let coxaD = posicoes[.coxaD],
              let ombroE = posicoes[.ombroE], let ombroD = posicoes[.ombroD] else { return }
        let meioCoxas = (coxaE + coxaD) * 0.5
        let meioOmbros = (ombroE + ombroD) * 0.5
        let largura = CGFloat(ombroE.distancia(ate: ombroD) + 0.06)
        let comprimento = CGFloat(max(meioCoxas.distancia(ate: meioOmbros), 0.1))
        ajustarTamanho(no, largura: largura, comprimento: comprimento)
        // Sem isto o tronco fica parado na origem, no chão.
        no.position = ((meioCoxas + meioOmbros) * 0.5).scn
        AvatarGeometria.orientarTronco(no, de: meioCoxas.scn, ate: meioOmbros.scn,
                                       x: (ombroE - ombroD).scn)
    }

    /// Recria a geometria só quando o tamanho muda de verdade (o esqueleto é
    /// rígido, então na prática muda uma vez).
    private static func ajustarTamanho(_ no: SCNNode, largura: CGFloat, comprimento: CGFloat) {
        let atual = no.geometry as? SCNBox
        if let atual, abs(atual.width - largura) < 0.01, abs(atual.height - comprimento) < 0.01 {
            return
        }
        let material = atual?.firstMaterial ?? no.geometry?.firstMaterial
        let caixa = SCNBox(width: largura, height: comprimento, length: profundidade,
                           chamferRadius: min(chanfro, min(largura, comprimento) / 2 - 0.005))
        caixa.firstMaterial = material
        no.geometry = caixa
    }
}