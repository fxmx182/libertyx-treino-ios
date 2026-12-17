import SwiftUI
import TreinoCore

/// As peças do formulário do perfil: seções, campos e as opções dos Pickers.
/// Ficam aqui para o `PerfilView` (e o convite da 1ª vez) usar sem repetir código.

/// Uma seção do formulário: o título em versalete e os campos dentro de um cartão.
struct Secao<Conteudo: View>: View {
    let titulo: String
    @ViewBuilder let conteudo: () -> Conteudo

    var body: some View {
        VStack(alignment: .leading, spacing: Tema.grade * 2) {
            Versalete(texto: titulo, ouro: true)
            conteudo()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Tema.grade * 2)
        .cartaoLX()
    }
}

/// Um campo: rótulo acima, controle embaixo.
struct Campo<Conteudo: View>: View {
    let rotulo: String
    @ViewBuilder let conteudo: () -> Conteudo

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(rotulo)
                .font(.system(size: 12, weight: .medium))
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
            Text(rotulo).font(.system(size: 13)).foregroundStyle(Tema.textoSecundario)
            Spacer()
            Text(valor)
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundStyle(Tema.ouroClaro)
                .numero()
        }
        .padding(.top, Tema.grade)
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
    /// A cápsula dos campos do formulário: fundo escuro e hairline.
    func campo() -> some View {
        modifier(CampoDoFormulario())
    }
}

private struct CampoDoFormulario: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.system(size: 15))
            .foregroundStyle(Tema.texto)
            .tint(Tema.ouro)
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .background(Tema.cartaoElevado,
                        in: RoundedRectangle(cornerRadius: Tema.cantoPequeno, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Tema.cantoPequeno, style: .continuous)
                .stroke(Tema.linhaFina, lineWidth: Tema.tracoBorda))
    }
}