import SwiftUI
import TreinoCore

/// Aba "Ajustes": descanso, séries, som e vibração (no JSON), o perfil do
/// Personal e o app (versão e build).
///
/// A rota vem do `TreinoApp`: `rota.append(true)` abre o formulário do perfil.
///
/// Desde a tarefa 011a não tem mais o seletor Mulher/Homem: o avatar saiu do app.
struct AjustesView: View {
    let preferencias: PreferenciasStore
    let perfil: PerfilStore
    let escolhas: EscolhasStore
    let saude: SaudeStore
    @Binding var rota: NavigationPath

    var body: some View {
        NavigationStack(path: $rota) {
            ScrollView {
                VStack(alignment: .leading, spacing: Tema.grade * 2) {
                    Versalete(texto: "O app")
                    TituloGrande(texto: "Ajustes")
                    CartaoDeTreino(preferencias: preferencias)
                    if saude.existe {
                        CartaoDoSaude(saude: saude, temPeso: perfil.perfil.pesoKg != nil)
                    }
                    CartaoDoPerfil(perfil: perfil, abrir: { rota.append(true) })
                    if !escolhas.escolhas.ocultos.isEmpty {
                        CartaoDeOcultos(escolhas: escolhas)
                    }
                    CartaoDoApp(versao: versao, carimbo: carimbo)
                }
                .padding(.horizontal, Tema.margem)
                .padding(.top, Tema.grade * 2)
                .padding(.bottom, 110)
            }
            .scrollIndicators(.hidden)
            .fundoDeTela()
            .background(alignment: .top) { Brilho(opacidade: 0.08) }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Bool.self) { _ in
                PerfilView(perfil: perfil)
            }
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

/// Quantos exercícios estão ocultos e o "Mostrar todos" (só aparece se houver).
private struct CartaoDeOcultos: View {
    let escolhas: EscolhasStore

    var body: some View {
        VStack(alignment: .leading, spacing: Tema.grade) {
            Versalete(texto: "Catálogo", ouro: true)
            LinhaDeLista(titulo: "Exercícios ocultos",
                         valor: "\(escolhas.escolhas.ocultos.count)", simbolo: "eye.slash")
            Button("Mostrar todos de novo") {
                withAnimation(Tema.mola) { escolhas.mudar { $0.mostrarTodos() } }
            }
            .buttonStyle(BotaoDeContorno())
        }
        .padding(Tema.grade * 2)
        .cartaoLX()
    }
}

/// Descanso, séries, som e vibração.
private struct CartaoDeTreino: View {
    let preferencias: PreferenciasStore

    var body: some View {
        VStack(alignment: .leading, spacing: Tema.grade * 2) {
            Versalete(texto: "Treino", ouro: true)
            Stepper(value: ligacaoDoDescanso,
                    in: PreferenciasDeTreino.descansoMinimo...PreferenciasDeTreino.descansoMaximo,
                    step: 15) {
                LinhaDeLista(titulo: "Descanso entre séries",
                             valor: Formatacao.descanso(preferencias.preferencias.descansoPadrao),
                             simbolo: "hourglass")
            }
            Divider().overlay(Tema.linhaFina)
            Stepper(value: ligacaoDasSeries, in: 0...10) {
                LinhaDeLista(titulo: "Séries por exercício",
                             valor: Formatacao.series(preferencias.preferencias.seriesPadrao),
                             simbolo: "list.number")
            }
            Divider().overlay(Tema.linhaFina)
            Alternativa(ligado: preferencias.preferencias.som,
                        rotulo: "Som",
                        descricao: "Bipes ao terminar a série",
                        simbolo: "speaker.wave.2.fill") { preferencias.ajustarSom($0) }
            Alternativa(ligado: preferencias.preferencias.vibracao,
                        rotulo: "Vibração",
                        descricao: "Aparelho avisa no fim da série",
                        simbolo: "waveform") { preferencias.ajustarVibracao($0) }
        }
        .padding(Tema.grade * 2)
        .cartaoLX()
    }

    private var ligacaoDoDescanso: Binding<Double> {
        Binding(get: { preferencias.preferencias.descansoPadrao },
                set: { preferencias.ajustarDescanso(para: $0) })
    }

    /// 0 séries quer dizer "a do exercício" (`nil` no Core).
    private var ligacaoDasSeries: Binding<Int> {
        Binding(get: { preferencias.preferencias.seriesPadrao ?? 0 },
                set: { preferencias.ajustarSeries($0 == 0 ? nil : $0) })
    }
}

/// Um Toggle com o ícone colorido, o nome em cima e a descrição embaixo.
struct Alternativa: View {
    let ligado: Bool
    let rotulo: String
    let descricao: String
    let simbolo: String
    let acao: (Bool) -> Void

    var body: some View {
        HStack(spacing: 12) {
            QuadradoDeIcone(simbolo: simbolo, cor: Tema.textoSecundario, lado: 28, fonte: 13)
            VStack(alignment: .leading, spacing: 2) {
                Text(rotulo)
                    .font(.subheadline)
                    .foregroundStyle(Tema.texto)
                Text(descricao)
                    .font(.caption)
                    .foregroundStyle(Tema.textoTerciario)
            }
            Spacer(minLength: 8)
            Toggle(isOn: Binding(get: { ligado }, set: acao)) { EmptyView() }
                .labelsHidden()
                .tint(Tema.ouro)
        }
        .padding(.vertical, 4)
    }
}

/// O perfil que o Personal usa: o cartão abre o formulário (o mesmo da aba).
private struct CartaoDoPerfil: View {
    let perfil: PerfilStore
    let abrir: () -> Void

    var body: some View {
        Button(action: abrir) {
            HStack(spacing: 12) {
                QuadradoDeIcone(simbolo: "person.fill", cor: Tema.ouro, lado: 28, fonte: 13)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Meu perfil")
                        .font(.subheadline)
                        .foregroundStyle(Tema.texto)
                    Text(perfil.estaPreenchido ? "Preenchido" : "Vazio — o Personal pergunta melhor com ele")
                        .font(.caption)
                        .foregroundStyle(Tema.textoTerciario)
                }
                Spacer(minLength: 8)
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Tema.textoTerciario)
            }
        }
        .buttonStyle(CartaoTocavel())
        .padding(Tema.grade * 2)
        .cartaoLX()
    }
}

/// Versão e build.
private struct CartaoDoApp: View {
    let versao: String
    let carimbo: String

    var body: some View {
        VStack(alignment: .leading, spacing: Tema.grade) {
            Versalete(texto: "App")
            LinhaDeLista(titulo: "Versão", valor: versao, simbolo: "info.circle")
            Divider().overlay(Tema.linhaFina)
            LinhaDeLista(titulo: "Build", valor: carimbo, simbolo: "hammer")
        }
        .padding(Tema.grade * 2)
        .cartaoLX()
    }
}