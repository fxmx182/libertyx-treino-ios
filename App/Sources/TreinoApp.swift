import SwiftUI
import TreinoCore

/// O app: quatro abas (Treinar, Personal, Histórico, Ajustes) e a barra própria
/// flutuante por cima.
///
/// Não há `TabView`: cada aba é um `NavigationStack` com sua própria rota, e a
/// `BarraDeAbas` é um `ZStack` embaixo. Assim a barra some sozinha quando a rota
/// da aba não está vazia (lista do grupo, conversa aberta) e a tela do exercício,
/// que vem por `fullScreenCover`, cobre tudo.
///
/// O modo captura (`-captura <nome>`) troca os stores pelos de mentirinha e já
/// abre a rota pedida — as telas não sabem disso.
@main
struct TreinoApp: App {
    @State private var catalogo = CatalogoStore()
    @State private var historico = ModoCaptura.historicoStore()
    @State private var preferencias = ModoCaptura.preferenciasStore()
    @State private var conversas = ModoCaptura.conversasStore()
    @State private var perfil = ModoCaptura.perfilStore()
    @State private var escolhas = ModoCaptura.escolhasStore()
    @State private var saude = ModoCaptura.saudeStore()
    @State private var aba = ModoCaptura.aba()

    @Environment(\.scenePhase) private var fase

    /// A rota de cada aba (o `NavigationStack` a lê e escreve).
    @State private var rotaTreinar = NavigationPath()
    @State private var rotaPersonal = NavigationPath()
    @State private var rotaAjustes = NavigationPath()

    /// A barra só aparece na raiz da aba ativa.
    private var mostraBarra: Bool {
        switch aba {
        case 1: return rotaPersonal.isEmpty
        case 3: return rotaAjustes.isEmpty
        default: return rotaTreinar.isEmpty
        }
    }

    var body: some Scene {
        WindowGroup {
            ZStack(alignment: .bottom) {
                conteudoDaAba()
                if mostraBarra {
                    BarraDeAbas(abas: Self.abas, selecionada: $aba)
                        .padding(.horizontal, Tema.margem)
                        .padding(.bottom, 10)
                }
            }
            .preferredColorScheme(.dark)
            .onAppear { rotasDaCaptura() }
            // Exercício concluído, opção recém-ligada ou app de volta à frente.
            .onChange(of: historico.historico.registros.count) { enviarAoSaude() }
            .onChange(of: saude.envio.ligado) { enviarAoSaude() }
            .onChange(of: fase, initial: true) { if fase == .active { enviarAoSaude() } }
        }
    }

    private static let abas: [AbaDeNavegacao] = [
        AbaDeNavegacao(id: 0, nome: "Treinar", simbolo: "figure.strengthtraining.traditional"),
        AbaDeNavegacao(id: 1, nome: "Personal", simbolo: "bubble.left.and.text.bubble.right.fill"),
        AbaDeNavegacao(id: 2, nome: "Histórico", simbolo: "clock"),
        AbaDeNavegacao(id: 3, nome: "Ajustes", simbolo: "gearshape"),
    ]

    /// Só a aba ativa é desenhada; a rota de cada uma fica no `TreinoApp`.
    @ViewBuilder
    private func conteudoDaAba() -> some View {
        switch aba {
        case 0:
            InicioView(catalogo: catalogo, historico: historico, preferencias: preferencias,
                       perfil: perfil, escolhas: escolhas, rota: $rotaTreinar)
        case 1:
            ConversasView(conversas: conversas, perfil: perfil, historico: historico,
                          rota: $rotaPersonal)
        case 2:
            HistoricoView(historico: historico)
        default:
            AjustesView(preferencias: preferencias, perfil: perfil, escolhas: escolhas,
                        saude: saude, rota: $rotaAjustes)
        }
    }

    private func enviarAoSaude() {
        saude.sincronizar(historico.historico, pesoKg: perfil.perfil.pesoKg)
    }

    /// Abre a rota que o modo captura pede (nada quando o app roda normal).
    private func rotasDaCaptura() {
        if let grupo = ModoCaptura.grupoDaCaptura {
            rotaTreinar.append(grupo)
        }
        if ModoCaptura.mostraLista, let lista = escolhas.escolhas.listas.first {
            rotaTreinar.append(RotaDaLista(id: lista.id))
        }
        if let conversa = ModoCaptura.conversaDaCaptura {
            rotaPersonal.append(conversa)
        }
        if ModoCaptura.mostraPerfil {
            rotaAjustes.append(true)
        }
    }
}