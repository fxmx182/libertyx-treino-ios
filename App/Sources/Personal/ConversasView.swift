import SwiftUI
import TreinoCore

/// Aba "Personal": as conversas (a mais recente primeiro) e o botão grande de
/// nova conversa. Deslizar o cartão para o lado apaga, com confirmação.
///
/// Na primeira vez que a aba abre (e sem perfil escrito) o app oferece o
/// formulário do perfil; dá para responder "Agora não".
struct ConversasView: View {
    let conversas: ConversasStore
    let perfil: PerfilStore
    let historico: HistoricoStore

    /// A conversa marcada para apagar (nil quando nada está sendo apagado).
    @State private var apagando: UUID?
    @State private var mostraPerfil = false
    /// O perfil já foi oferecido? Uma vez só, no aparelho.
    @AppStorage("LibertyXTreino.Personal.PerfilOferecido") private var perfilOferecido = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 14) {
                Cabecalho(total: conversas.arquivo.conversas.count)
                    .padding(.horizontal)
                    .padding(.top, 8)
                BotaoGrandeDeNova(acao: novaConversa)
                    .padding(.horizontal)
                if conversas.estaVazio {
                    MascoteDoPersonal()
                        .frame(maxHeight: .infinity)
                } else {
                    ListaDeConversas(conversas: conversas, marcarParaApagar: { apagando = $0 })
                }
            }
            .fundoDeTela()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { id in
                ChatView(conversas: conversas, perfil: perfil, historico: historico, conversaID: id)
            }
            .sheet(isPresented: $mostraPerfil) { ConviteDoPerfil(perfil: perfil) }
            .confirmationDialog("Apagar a conversa?", isPresented: ligacaoDoApagar,
                                titleVisibility: .visible) {
                Button("Apagar", role: .destructive) { apagarMarcada() }
                Button("Cancelar", role: .cancel) { apagando = nil }
            } message: {
                Text(tituloDaMarcada)
            }
            .onAppear { oferecerPerfilNaPrimeiraVez() }
        }
    }

    // MARK: - Ações

    private func novaConversa() {
        _ = conversas.novaConversa()
    }

    private func apagarMarcada() {
        guard let id = apagando else { return }
        conversas.apagar(id)
        apagando = nil
    }

    /// O perfil na 1ª vez da aba: só quando ele ainda está vazio.
    private func oferecerPerfilNaPrimeiraVez() {
        guard !perfilOferecido else { return }
        perfilOferecido = true
        guard !perfil.estaPreenchido else { return }
        mostraPerfil = true
    }

    // MARK: - O que a tela lê

    private var tituloDaMarcada: String {
        guard let id = apagando else { return "" }
        return conversas.conversa(id)?.titulo ?? "Esta conversa"
    }

    private var ligacaoDoApagar: Binding<Bool> {
        Binding(get: { apagando != nil }, set: { if !$0 { apagando = nil } })
    }
}

/// Título da aba e quantas conversas existem.
private struct Cabecalho: View {
    let total: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Personal")
                .font(.largeTitle.weight(.bold))
                .foregroundStyle(Tema.texto)
            Text(Formatacao.contagem(total, singular: "conversa", plural: "conversas"))
                .font(.subheadline)
                .foregroundStyle(Tema.textoSecundario)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// O botão grande de ouro que abre uma conversa nova.
private struct BotaoGrandeDeNova: View {
    let acao: () -> Void

    var body: some View {
        Button(action: acao) {
            Label("Nova conversa", systemImage: "plus.circle.fill")
        }
        .buttonStyle(BotaoOuro())
    }
}

/// Nada conversado ainda: o mascote e o convite.
private struct MascoteDoPersonal: View {
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: "figure.strengthtraining.functional")
                .font(.system(size: 56))
                .foregroundStyle(Tema.degradeOuro)
            Text("Pergunte ao seu Personal")
                .font(.title3.weight(.semibold))
                .foregroundStyle(Tema.texto)
            Text("Treino, alimentação e recuperação: ele responde usando o que você já fez no app.")
                .font(.subheadline)
                .foregroundStyle(Tema.textoSecundario)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 20)
        .padding(.vertical, 34)
        .cartao()
        .padding(.horizontal)
    }
}

/// As conversas em uma lista (o cartão desliza para o lado e apaga).
private struct ListaDeConversas: View {
    let conversas: ConversasStore
    let marcarParaApagar: (UUID) -> Void

    var body: some View {
        List {
            ForEach(conversas.arquivo.conversas) { conversa in
                NavigationLink(value: conversa.id) {
                    CartaoDeConversa(conversa: conversa)
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                    Button(role: .destructive) { marcarParaApagar(conversa.id) } label: {
                        Label("Apagar", systemImage: "trash")
                    }
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }
}

/// Título, data relativa e a prévia da última mensagem.
private struct CartaoDeConversa: View {
    let conversa: Conversa

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .firstTextBaseline) {
                Text(conversa.titulo)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Tema.texto)
                    .lineLimit(1)
                Spacer(minLength: 8)
                Text(Formatacao.tempoRelativo(conversa.atualizadaEm))
                    .font(.caption)
                    .foregroundStyle(Tema.textoSecundario)
            }
            if let previa = conversa.previa {
                Text(previa)
                    .font(.caption)
                    .foregroundStyle(Tema.textoSecundario)
                    .lineLimit(2)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .cartao()
    }
}