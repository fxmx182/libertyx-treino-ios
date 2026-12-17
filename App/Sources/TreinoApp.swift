import SwiftUI

/// O app: três abas (Treinar, Histórico, Ajustes) no tema LibertyX.
///
/// iOS 17: `TabView` com `.tabItem` (o `Tab(systemImage:)` só existe no iOS 18).
/// A `aba` é guardada para poder trocar de aba por código.
@main
struct TreinoApp: App {
    @State private var catalogo = CatalogoStore()
    @State private var historico = HistoricoStore()
    @State private var preferencias = PreferenciasStore()
    @State private var aba = 0

    var body: some Scene {
        WindowGroup {
            TabView(selection: $aba) {
                InicioView(catalogo: catalogo, historico: historico, preferencias: preferencias)
                    .tabItem {
                        Label("Treinar", systemImage: "figure.strengthtraining.traditional")
                    }
                    .tag(0)

                HistoricoView(historico: historico)
                    .tabItem {
                        Label("Histórico", systemImage: "clock")
                    }
                    .tag(1)

                AjustesView(preferencias: preferencias)
                    .tabItem {
                        Label("Ajustes", systemImage: "gearshape")
                    }
                    .tag(2)
            }
            .tint(Tema.acento)
            .preferredColorScheme(.dark)
        }
    }
}