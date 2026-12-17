import SwiftUI
import TreinoCore

/// O chat com o Personal: as mensagens (o texto chegando em streaming), o erro
/// de rede e o campo de escrever.
///
/// A resposta é montada no Core (`PedidoAoPersonal`), enviada pelo
/// `ClienteDoPersonal` e escrita na conversa a cada pedaço; o arquivo só é
/// salvo no fim.
struct ChatView: View {
    let conversas: ConversasStore
    let perfil: PerfilStore
    let historico: HistoricoStore
    let conversaID: UUID

    @State private var texto = ""
    @State private var enviando = false
    @State private var erro: String?
    /// A conexão da resposta; `nil` quando não há resposta em andamento.
    @State private var tarefa: Task<Void, Never>?

    private let cliente = ClienteDoPersonal()

    var body: some View {
        ScrollViewReader { rola in
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    if mensagens.isEmpty {
                        AvisoDoChat(acao: usarSugestao)
                    }
                    ForEach(mensagens) { mensagem in
                        BalaoDoChat(mensagem: mensagem).id(mensagem.id)
                    }
                    if esperandoTexto {
                        PontinhosDoChat().id("pontinhos")
                    }
                    if let erro {
                        BalaoDeErro(mensagem: erro, tentarDeNovo: tentarDeNovo).id("erro")
                    }
                }
                .padding(.horizontal, Tema.margem)
                .padding(.top, Tema.grade * 2)
                .padding(.bottom, Tema.grade)
            }
            .scrollIndicators(.hidden)
            .onChange(of: chaveParaRolar) { _, _ in rolarAteOFim(rola) }
            .onAppear { rolarAteOFim(rola) }
        }
        .fundoDeTela()
        .background(alignment: .top) { Brilho(opacidade: 0.08) }
        .navigationTitle(titulo)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        // O campo flutua sobre o chat: sem ele, a barra de abas some (a rota não está vazia).
        .safeAreaInset(edge: .bottom, spacing: 0) {
            CampoDeMensagem(texto: $texto, enviando: enviando, enviar: enviar, parar: parar)
                .padding(.horizontal, Tema.margem)
                .padding(.top, 8)
                .padding(.bottom, 12)
        }
        .onDisappear { parar() }
    }

    // MARK: - O que a tela lê

    private var mensagens: [MensagemDoChat] {
        conversas.conversa(conversaID)?.mensagens ?? []
    }

    private var titulo: String {
        conversas.conversa(conversaID)?.titulo ?? "Personal"
    }

    /// Pontos pulsando: a resposta começou e ainda não chegou palavra nenhuma.
    private var esperandoTexto: Bool {
        enviando && mensagens.last?.papel != .personal
    }

    /// Muda a cada pedaço que chega: é o gatilho de rolar para o fim.
    private var chaveParaRolar: String {
        let ultima = mensagens.last
        return "\(mensagens.count)-\(ultima?.texto.count ?? 0)-\(esperandoTexto)-\(erro ?? "")"
    }

    private var ultimoID: Hashable? {
        if erro != nil { return "erro" }
        if esperandoTexto { return "pontinhos" }
        return mensagens.last?.id
    }

    // MARK: - Enviar

    private func enviar() {
        let bruto = texto.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !bruto.isEmpty, !enviando else { return }
        texto = ""
        conversas.acrescentarUsuario(bruto, na: conversaID)
        responder(pedidoAtual())
    }

    /// Uma sugestão do aviso vira mensagem mandada na hora.
    private func usarSugestao(_ sugestao: String) {
        guard !enviando else { return }
        texto = sugestao
        enviar()
    }

    /// Repete a última pergunta (o botão "Tentar de novo" do balão de erro).
    private func tentarDeNovo() {
        guard !enviando, erro != nil else { return }
        responder(pedidoAtual())
    }

    private func pedidoAtual() -> PedidoAoPersonal {
        return PedidoAoPersonal.montar(conversa: conversas.conversa(conversaID),
                                       perfil: perfil.perfil,
                                       historico: historico.historico)
    }

    /// Manda o pedido e escreve cada pedaço na conversa; salva no fim.
    private func responder(_ pedido: PedidoAoPersonal) {
        erro = nil
        enviando = true
        var acumulado = ""
        tarefa = Task { @MainActor in
            do {
                try await cliente.enviar(pedido: pedido) { pedaco in
                    acumulado += pedaco
                    conversas.escreverResposta(acumulado, na: conversaID)
                }
            } catch let falha as ClienteDoPersonal.Falha {
                erro = falha.mensagem
            } catch is CancellationError {
                // O botão parar: o texto que chegou fica na conversa.
            } catch {
                erro = "Não deu para responder. Tente de novo."
            }
            conversas.salvar()
            enviando = false
            tarefa = nil
        }
    }

    /// Cancela a conexão (botão parar ou sair do chat) e guarda o que veio.
    private func parar() {
        guard tarefa != nil else { return }
        tarefa?.cancel()
        tarefa = nil
        enviando = false
        conversas.salvar()
    }

    // MARK: - Rolar

    private func rolarAteOFim(_ rola: ScrollViewProxy) {
        guard let fim = ultimoID else { return }
        withAnimation(.easeOut(duration: 0.2)) { rola.scrollTo(fim, anchor: .bottom) }
    }
}