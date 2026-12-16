import SwiftUI

@main
struct TreinoApp: App {
    @State private var catalogo = CatalogoStore()

    var body: some Scene {
        WindowGroup {
            // iOS 17: TabView com tabItem (o Tab(systemImage:) só existe no iOS 18).
            TabView {
                ConteudoEmBreve(descricao: "O treino guiado, com séries e descanso, chega na próxima versão.")
                    .tabItem { Label("Treinar", systemImage: "figure.strengthtraining.traditional") }
                ListaExerciciosView(catalogo: catalogo)
                    .tabItem { Label("Exercícios", systemImage: "list.bullet.rectangle") }
                ConteudoEmBreve(descricao: "Seus treinos concluídos ficam aqui.")
                    .tabItem { Label("Histórico", systemImage: "clock.arrow.circlepath") }
                AjustesView()
                    .tabItem { Label("Ajustes", systemImage: "gearshape") }
            }
        }
    }
}

/// Place-holder das abas que ainda não funcionam.
private struct ConteudoEmBreve: View {
    let descricao: String

    var body: some View {
        ContentUnavailableView("Em breve", systemImage: "hourglass", description: Text(descricao))
    }
}