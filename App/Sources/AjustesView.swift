import SwiftUI
import TreinoCore

/// Aba "Ajustes": descanso, séries, som e vibração (no JSON), o perfil do
/// Personal e o app (versão e build).
///
/// Desde a tarefa 011a não tem mais o seletor Mulher/Homem: o avatar saiu do app.
struct AjustesView: View {
    let preferencias: PreferenciasStore
    let perfil: PerfilStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("Ajustes")
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(Tema.texto)
                    CartaoDeTreino(preferencias: preferencias)
                    CartaoDoPerfil(perfil: perfil)
                    CartaoDoApp(versao: versao, carimbo: carimbo)
                }
                .padding(.horizontal)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .fundoDeTela()
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var versao: String {
        (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String) ?? "?"
    }

    /// Carimbo que o CI grava no Info.plist (o commit do build).
    private var carimbo: String {
        (Bundle.main.object(forInfoDictionaryKey: "LibertyXTreinoBuild") as? String) ?? "dev"
    }
}

/// Descanso, séries, som e vibração.
private struct CartaoDeTreino: View {
    let preferencias: PreferenciasStore

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Treino")
                .font(.headline)
                .foregroundStyle(Tema.texto)
            Stepper(value: Binding(get: { preferencias.preferencias.descansoPadrao },
                                   set: { preferencias.ajustarDescanso(para: $0) }),
                    in: PreferenciasDeTreino.descansoMinimo...PreferenciasDeTreino.descansoMaximo,
                    step: 15) {
                Linha(rotulo: "Descanso entre séries",
                      valor: Formatacao.descanso(preferencias.preferencias.descansoPadrao))
            }
            Stepper(value: Binding(get: { preferencias.preferencias.seriesPadrao ?? 0 },
                                   set: { preferencias.ajustarSeries($0 == 0 ? nil : $0) }),
                    in: 0...10) {
                Linha(rotulo: "Séries",
                      valor: Formatacao.series(preferencias.preferencias.seriesPadrao))
            }
            Alternativa(ligado: preferencias.preferencias.som,
                        rotulo: "Som",
                        descricao: "Bipes ao terminar a série") { preferencias.ajustarSom($0) }
            Alternativa(ligado: preferencias.preferencias.vibracao,
                        rotulo: "Vibração",
                        descricao: "Aparelho avisa no fim da série") { preferencias.ajustarVibracao($0) }
        }
        .padding(18)
        .cartao()
    }
}

/// Um Toggle com o nome em cima e a descrição embaixo.
private struct Alternativa: View {
    let ligado: Bool
    let rotulo: String
    let descricao: String
    let acao: (Bool) -> Void

    var body: some View {
        Toggle(isOn: Binding(get: { ligado }, set: { acao($0) })) {
            VStack(alignment: .leading, spacing: 2) {
                Text(rotulo).foregroundStyle(Tema.texto)
                Text(descricao)
                    .font(.caption)
                    .foregroundStyle(Tema.textoSecundario)
            }
        }
        .tint(Tema.acento)
    }
}

/// O perfil que o Personal usa: abre o formulário (mesmo da aba Personal).
private struct CartaoDoPerfil: View {
    let perfil: PerfilStore

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Perfil")
                .font(.headline)
                .foregroundStyle(Tema.texto)
            NavigationLink {
                PerfilView(perfil: perfil)
            } label: {
                HStack {
                    Text("Meu perfil").foregroundStyle(Tema.texto)
                    Spacer()
                    Text(perfil.estaPreenchido ? "Preenchido" : "Vazio")
                        .font(.caption)
                        .foregroundStyle(Tema.textoSecundario)
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Tema.ouro)
                }
            }
        }
        .padding(18)
        .cartao()
    }
}

/// Versão e build.
private struct CartaoDoApp: View {
    let versao: String
    let carimbo: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("App")
                .font(.headline)
                .foregroundStyle(Tema.texto)
            Linha(rotulo: "Versão", valor: versao)
            Linha(rotulo: "Build", valor: carimbo)
        }
        .padding(18)
        .cartao()
    }
}

/// Rótulo à esquerda, valor à direita.
private struct Linha: View {
    let rotulo: String
    let valor: String

    var body: some View {
        HStack {
            Text(rotulo).foregroundStyle(Tema.texto)
            Spacer()
            Text(valor)
                .monospacedDigit()
                .foregroundStyle(Tema.textoSecundario)
        }
    }
}