import SwiftUI
import TreinoCore

/// Aba "Personal": a moeda de ouro com o "P", o botão de nova conversa e as
/// conversas em cartões (a mais recente primeiro). Deslizar o cartão apaga, com
/// confirmação.
///
/// A rota vem do `TreinoApp` (a barra de abas some quando a conversa abre). Na
/// primeira vez que a aba abre, e sem perfil escrito, o app oferece o formulário.
struct ConversasView: View {
    let conversas: ConversasStore
    let perfil: PerfilStore
    let historico: HistoricoStore
    @Binding var rota: NavigationPath

    /// A conversa marcada para apagar (nil quando nada está sendo apagado).
    @State private var apagando: UUID?
    @State private var mostraPerfil = false
    /// O perfil já foi oferecido? Uma vez só, no aparelho.
    @AppStorage("LibertyXTreino.Personal.PerfilOferecido") private var perfilOferecido = false

    var body: some View {
        NavigationStack(path: $rota) {
            VStack(spacing: Tema.grade * 2) {
                CabecalhoDoPersonal(total: conversas.arquivo.conversas.count)
                    .padding(.horizontal, Tema.margem)
                    .padding(.top, 16)
                BotaoDeNovaConversa(acao: novaConversa)
                    .padding(.horizontal, Tema.margem)
                if conversas.estaVazio {
                    MascoteDoPersonal()
                        .frame(maxHeight: .infinity)
                } else {
                    ListaDeConversas(conversas: conversas, abrir: { rota.append($0) },
                                     marcarParaApagar: { apagando = $0 })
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
        let criada = conversas.novaConversa()
        rota.append(criada.id)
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

/// A moeda de ouro com o "P" e o nome do Personal.
private struct CabecalhoDoPersonal: View {
    let total: Int

    var body: some View {
        HStack(spacing: 14) {
            Moeda()
            VStack(alignment: .leading, spacing: 2) {
                Text("Personal LibertyX")
                    .font(.system(size: 24, weight: .bold))
                    .tracking(-0.5)
                    .foregroundStyle(Tema.texto)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                Text("Treino e nutrição · \(Formatacao.contagem(total, singular: "conversa", plural: "conversas"))")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Tema.textoSecundario)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }
            Spacer(minLength: 8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// O círculo de ouro com o "P" escuro — a marca do Personal.
    private struct Moeda: View {
        var body: some View {
            Text("P")
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundStyle(Tema.sobreOuro)
                .frame(width: 48, height: 48)
                .background(Tema.degradeOuro, in: Circle())
                .overlay(Circle().stroke(Tema.ouroClaro.opacity(0.5), lineWidth: Tema.tracoBorda))
                .shadow(color: Tema.ouro.opacity(0.3), radius: 14, y: 6)
                .accessibilityHidden(true)
        }
    }
}

/// O botão de ouro que abre uma conversa nova.
private struct BotaoDeNovaConversa: View {
    let acao: () -> Void

    var body: some View {
        Button(action: acao) {
            Label("Nova conversa", systemImage: "plus")
        }
        .buttonStyle(BotaoOuro())
    }
}

/// Nada conversado ainda: o convite.
private struct MascoteDoPersonal: View {
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: "bubble.left.and.text.bubble.right")
                .font(.system(size: 40))
                .foregroundStyle(Tema.textoTerciario)
            Text("Pergunte ao seu Personal")
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(Tema.texto)
            Text("Treino, alimentação e recuperação: ele responde usando o que você já fez no app.")
                .font(.subheadline)
                .foregroundStyle(Tema.textoSecundario)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, Tema.margem)
        .padding(.vertical, 34)
        .cartaoLX()
        .padding(.horizontal, Tema.margem)
    }
}

/// As conversas em cartões (o cartão desliza para o lado e apaga).
private struct ListaDeConversas: View {
    let conversas: ConversasStore
    let abrir: (UUID) -> Void
    let marcarParaApagar: (UUID) -> Void

    var body: some View {
        List {
            ForEach(conversas.arquivo.conversas) { conversa in
                CartaoDeConversa(conversa: conversa, aoAbrir: abrir)
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 6, leading: Tema.margem, bottom: 6,
                                              trailing: Tema.margem))
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button(role: .destructive) { marcarParaApagar(conversa.id) } label: {
                            Label("Apagar", systemImage: "trash")
                        }
                    }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        // Espaço para a barra de abas flutuante não cobrir o último cartão.
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Color.clear.frame(height: 96)
        }
    }
}

/// Título, data relativa e a prévia da última mensagem.
private struct CartaoDeConversa: View {
    let conversa: Conversa
    let aoAbrir: (UUID) -> Void

    var body: some View {
        Button {
            aoAbrir(conversa.id)
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .firstTextBaseline) {
                    Text(conversa.titulo)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Tema.texto)
                        .lineLimit(1)
                    Spacer(minLength: 8)
                    Text(Formatacao.tempoRelativo(conversa.atualizadaEm))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Tema.textoTerciario)
                }
                if let previa = conversa.previa {
                    Text(previa)
                        .font(.system(size: 13))
                        .foregroundStyle(Tema.textoSecundario)
                        .lineLimit(2)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .cartaoLX()
        }
        .buttonStyle(CartaoTocavel())
    }
}