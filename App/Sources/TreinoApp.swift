import SwiftUI

@main
struct TreinoApp: App {
    @State private var catalogo = CatalogoStore()

    var body: some Scene {
        WindowGroup {
            TabView {
                Tab("Treinar", systemImage: "figure.strengthtraining.traditional") {
                    ConteudoEmBreve(descricao: "O treino guiado, com séries e descanso, chega na próxima versão.")
                }
                Tab("Exercícios", systemImage: "list.bullet.rectangle") {
                    ListaExerciciosView(catalogo: catalogo)
                }
                Tab("Histórico", systemImage: "clock.arrow.circlepath") {
                    ConteudoEmBreve(descricao: "Seus treinos concluídos ficam aqui.")
                }
                Tab("Ajustes", systemImage: "gearshape") {
                    AjustesView()
                }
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