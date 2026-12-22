import Foundation
import TreinoCore

/// As telas que o modo captura sabe abrir (o valor cru é o que vem na linha de
/// comando `-captura <nome>`).
enum TelaDeCaptura: String {
    case inicio
    case grupo
    case ocultar
    case lista
    case escolher
    case guia
    case exercicioSerie = "exercicio-serie"
    case exercicioPeso = "exercicio-peso"
    case exercicioDescanso = "exercicio-descanso"
    case realizado
    case historico
    case personal
    case conversa
    case perfil
    case ajustes
}

/// O modo captura: o app subindo com `-captura <nome>` mostra uma tela pronta,
/// com dados de mentirinha, para a CI tirar a captura de tela.
///
/// Regras do modo: nada de disco (os stores vêm em memória), nada de permissão
/// de notificação (nem `NotificacaoDeDescanso`) e a rota inicial já aberta.
/// Os dados ficam em `DadosDeDemonstracao.swift`; as telas não sabem que isto
/// existe — só o `TreinoApp` pergunta e injeta.
enum ModoCaptura {
    /// A tela pedida na linha de comando; `nil` quando o app roda normal.
    /// Um nome que não existe também dá `nil` (o app abre normal).
    static func tela() -> TelaDeCaptura? {
        guard let bruto = UserDefaults.standard.string(forKey: "captura") else { return nil }
        return TelaDeCaptura(rawValue: bruto.trimmingCharacters(in: .whitespaces).lowercased())
    }

    /// O modo está ligado?
    static var estaLigado: Bool { tela() != nil }

    /// A aba que a tela pedida pede (0 Treinar, 1 Personal, 2 Histórico, 3 Ajustes).
    static func aba() -> Int {
        switch tela() {
        case .historico: return 2
        case .personal, .conversa: return 1
        case .perfil, .ajustes: return 3
        case .inicio, .grupo, .ocultar, .lista, .escolher, .guia, .exercicioSerie, .exercicioPeso,
             .exercicioDescanso, .realizado, nil: return 0
        }
    }

    // MARK: - Os stores de mentirinha

    static func historicoStore() -> HistoricoStore {
        guard estaLigado else { return HistoricoStore() }
        return HistoricoStore(demonstracao: DadosDeDemonstracao.historico(em: Date()))
    }

    static func preferenciasStore() -> PreferenciasStore {
        guard estaLigado else { return PreferenciasStore() }
        return PreferenciasStore(demonstracao: DadosDeDemonstracao.preferencias())
    }

    static func escolhasStore() -> EscolhasStore {
        guard estaLigado else { return EscolhasStore() }
        return EscolhasStore(demonstracao: DadosDeDemonstracao.escolhas())
    }

    @MainActor static func saudeStore() -> SaudeStore {
        SaudeStore(demonstracao: estaLigado)
    }

    static func conversasStore() -> ConversasStore {
        guard estaLigado else { return ConversasStore() }
        return ConversasStore(demonstracao: DadosDeDemonstracao.conversas(em: Date()))
    }

    static func perfilStore() -> PerfilStore {
        guard estaLigado else { return PerfilStore() }
        return PerfilStore(demonstracao: DadosDeDemonstracao.perfil())
    }

    // MARK: - O que a aba "Treinar" abre

    /// O exercício da demonstração (o supino reto do catálogo).
    static func exercicio(_ catalogo: Catalogo) -> Exercicio? {
        guard let tela = tela(), tela.abreExercicio else { return nil }
        return DadosDeDemonstracao.exercicioDoAnelNoCatalogo(catalogo)
    }

    /// A sessão pronta da tela pedida (série, descanso ou realizado).
    static func sessao() -> SessaoDeExercicio? {
        let agora = Date()
        switch tela() {
        case .exercicioSerie, .exercicioPeso, .guia: return DadosDeDemonstracao.sessaoEmSerie(em: agora)
        case .exercicioDescanso: return DadosDeDemonstracao.sessaoEmDescanso(em: agora)
        case .realizado: return DadosDeDemonstracao.sessaoRealizada(em: agora)
        case .inicio, .grupo, .ocultar, .lista, .escolher, .historico, .personal, .conversa,
             .perfil, .ajustes, nil: return nil
        }
    }

    /// O "Exercício realizado" já aberto (só na tela `realizado`).
    static var mostraRealizado: Bool { tela() == .realizado }

    /// A rota inicial da aba "Treinar": a lista do grupo Peito (na tela `grupo`).
    static var grupoDaCaptura: GrupoDoApp? {
        tela() == .grupo || tela() == .ocultar ? .peito : nil
    }

    /// A lista do grupo já no modo de ocultar.
    static var mostraOcultar: Bool { tela() == .ocultar }

    /// A primeira lista da pessoa aberta (e, em `escolher`, a folha por cima).
    static var mostraLista: Bool { tela() == .lista || tela() == .escolher }
    static var mostraEscolher: Bool { tela() == .escolher }

    /// O "Como fazer" aberto por cima do exercício.
    static var mostraGuia: Bool { tela() == .guia }

    // MARK: - O que as outras abas abrem

    /// A conversa já aberta no chat (na tela `conversa`): a mesma do store de
    /// mentirinha, senão o `id` não casa e o chat abre vazio.
    static var conversaDaCaptura: UUID? {
        guard tela() == .conversa else { return nil }
        return DadosDeDemonstracao.conversaAberta(em: Date()).id
    }

    /// O perfil aberto direto (na tela `perfil`).
    static var mostraPerfil: Bool { tela() == .perfil }
}

extension TelaDeCaptura {
    /// A tela abre o exercício por cima da aba "Treinar".
    var abreExercicio: Bool {
        self == .exercicioSerie || self == .exercicioPeso || self == .exercicioDescanso || self == .realizado
            || self == .guia
    }
}