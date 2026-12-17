import SwiftUI
import TreinoCore

/// As peças do formulário do perfil: seções, campos e as opções dos Pickers.
/// Ficam aqui para o `PerfilView` (e o convite da 1ª vez) usar sem repetir código.

/// Uma seção do formulário: título dourado pequeno e os campos embaixo.
struct Secao<Conteudo: View>: View {
    let titulo: String
    @ViewBuilder let conteudo: () -> Conteudo

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(titulo)
                .font(.caption.weight(.semibold))
                .foregroundStyle(Tema.ouro)
            conteudo()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .cartao()
    }
}

/// Um campo: rótulo acima, controle embaixo.
struct Campo<Conteudo: View>: View {
    let rotulo: String
    @ViewBuilder let conteudo: () -> Conteudo

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(rotulo)
                .font(.caption2)
                .foregroundStyle(Tema.textoSecundario)
            conteudo()
        }
    }
}

/// Rótulo e valor lado a lado (o IMC calculado).
struct LinhaDeInfo: View {
    let rotulo: String
    let valor: String

    var body: some View {
        HStack {
            Text(rotulo).font(.caption).foregroundStyle(Tema.textoSecundario)
            Spacer()
            Text(valor).font(.subheadline.weight(.semibold)).foregroundStyle(Tema.ouro).numero()
        }
    }
}

/// As opções do Picker: "Não informado" (o valor `nil`) e cada caso do enum.
/// `T` é Hashable (os enums do Core com rawValue são) e a seleção é `T?`.
@ViewBuilder
func opcoes<T: Hashable>(_ vazio: T?, casos: [T], nome: @escaping (T) -> String) -> some View {
    Text("Não informado").tag(nil as T?)
    ForEach(casos, id: \.self) { caso in
        Text(nome(caso)).tag(Optional(caso))
    }
}

/// Nomes em pt-BR dos enums do perfil (os valores crus vão crus ao servidor).
func nomeDo(_ sexo: SexoDoAluno) -> String {
    switch sexo {
    case .masculino: return "Masculino"
    case .feminino: return "Feminino"
    case .outro: return "Outro"
    }
}

func nomeDo(_ objetivo: ObjetivoDoAluno) -> String {
    switch objetivo {
    case .hipertrofia: return "Ganhar músculo"
    case .emagrecimento: return "Perder peso"
    case .condicionamento: return "Condicionamento"
    case .saude: return "Saúde"
    case .forca: return "Força"
    }
}

extension View {
    /// A cápsula dos campos do formulário: fundo escuro e borda de ouro.
    func campo() -> some View {
        modifier(CampoDoFormulario())
    }
}

private struct CampoDoFormulario: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.subheadline)
            .foregroundStyle(Tema.texto)
            .tint(Tema.acento)
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(Tema.borda, lineWidth: 1))
    }
}