import SwiftUI
import TreinoCore

/// O formulário do perfil: o que a pessoa conta sobre si para o Personal
/// responder melhor. Tudo é opcional; o que fica vazio não vai no pedido.
///
/// A rota vem de quem abre (Ajustes ou o convite da primeira vez).
struct PerfilView: View {
    @Environment(\.dismiss) private var fechar
    let perfil: PerfilStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Tema.grade * 2) {
                // A barra de navegação fica escondida: o voltar é nosso
                // (e guarda o que foi digitado antes de sair).
                Button {
                    perfil.salvar()
                    fechar()
                } label: {
                    Image(systemName: "chevron.left")
                }
                .buttonStyle(BotaoDeIcone())
                .accessibilityLabel("Voltar")
                Cabecalho()
                FormularioDoPerfil(perfil: perfil, aoSalvar: { fechar() })
            }
            .padding(.horizontal, Tema.margem)
            .padding(.top, Tema.grade * 2)
            .padding(.bottom, 28)
        }
        .fundoDeTela()
        .background(alignment: .top) { Brilho(opacidade: 0.08) }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .toolbar(.hidden, for: .navigationBar)
        .tecladoComOK()
    }

    private struct Cabecalho: View {
        var body: some View {
            VStack(alignment: .leading, spacing: 4) {
                Versalete(texto: "Personal LibertyX")
                TituloGrande(texto: "Meu perfil")
                Text("O que o Personal usa para responder. Tudo é opcional.")
                    .font(.system(size: 13))
                    .foregroundStyle(Tema.textoSecundario)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, 4)
        }
    }
}

/// Os campos do perfil, sem rolagem: o `PerfilView` (em Ajustes) e o convite da
/// primeira vez compartilham o mesmo formulário.
struct FormularioDoPerfil: View {
    let perfil: PerfilStore
    /// Chamado depois de salvar sem erro (quem abriu fecha a tela).
    var aoSalvar: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: Tema.grade * 2) {
            CartaoDeVoce(perfil: perfil)
            CartaoDeTreino(perfil: perfil)
            CartaoDeComida(perfil: perfil)
            BotoesDoFormulario(perfil: perfil, aoSalvar: aoSalvar)
            if let aviso = perfil.erro {
                Text(aviso)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Tema.ouro)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Você: nome, idade, sexo, peso e altura (+ o IMC que o Core calcula).
private struct CartaoDeVoce: View {
    let perfil: PerfilStore

    var body: some View {
        Secao(titulo: "Você") {
            Campo(rotulo: "Nome") {
                TextField("Como te chamar?",
                          text: texto(do: { perfil.perfil.nome },
                                      gravar: { valor in perfil.mudando { $0.nome = valor } })).campo()
            }
            Campo(rotulo: "Idade") {
                TextField("anos",
                          text: inteiro(do: { perfil.perfil.idade },
                                        gravar: { valor in perfil.mudando { $0.idade = valor } }))
                    .keyboardType(.numberPad)
                    .campo()
            }
            Campo(rotulo: "Sexo") {
                Picker("Sexo", selection: escolha(do: { perfil.perfil.sexo },
                                                 gravar: { valor in perfil.mudando { $0.sexo = valor } })) {
                    opcoes(SexoDoAluno?.none, casos: SexoDoAluno.allCases, nome: nomeDo)
                }
                .campo()
            }
            Campo(rotulo: "Peso (kg)") {
                TextField("kg",
                          text: vinculoNumerico(do: { perfil.perfil.pesoKg },
                                       gravar: { valor in perfil.mudando { $0.pesoKg = valor } }))
                    .keyboardType(.decimalPad)
                    .campo()
            }
            Campo(rotulo: "Altura (cm)") {
                TextField("cm",
                          text: vinculoNumerico(do: { perfil.perfil.alturaCm },
                                       gravar: { valor in perfil.mudando { $0.alturaCm = valor } }))
                    .keyboardType(.decimalPad)
                    .campo()
            }
            if let imc = perfil.perfil.imcArredondado {
                LinhaDeInfo(rotulo: "IMC", valor: "\(imc)")
            }
        }
    }
}

/// Treino: objetivo, nível e quantos dias por semana.
private struct CartaoDeTreino: View {
    let perfil: PerfilStore

    var body: some View {
        Secao(titulo: "Treino") {
            Campo(rotulo: "Objetivo") {
                Picker("Objetivo", selection: escolha(do: { perfil.perfil.objetivo },
                                                     gravar: { valor in perfil.mudando { $0.objetivo = valor } })) {
                    opcoes(ObjetivoDoAluno?.none, casos: ObjetivoDoAluno.allCases, nome: nomeDo)
                }
                .campo()
            }
            Campo(rotulo: "Nível") {
                Picker("Nível", selection: escolha(do: { perfil.perfil.nivel },
                                                  gravar: { valor in perfil.mudando { $0.nivel = valor } })) {
                    opcoes(Nivel?.none, casos: Nivel.allCases, nome: \.nome)
                }
                .campo()
            }
            Campo(rotulo: "Dias por semana") {
                Picker("Dias por semana", selection: escolha(do: { perfil.perfil.diasPorSemana },
                                                             gravar: { valor in perfil.mudando { $0.diasPorSemana = valor } })) {
                    opcoes(Int?.none, casos: Array(1...7), nome: { "\($0) dias" })
                }
                .campo()
            }
        }
    }
}

/// Corpo e comida: restrições e alimentação.
private struct CartaoDeComida: View {
    let perfil: PerfilStore

    var body: some View {
        Secao(titulo: "Corpo e comida") {
            Campo(rotulo: "Lesões e restrições") {
                TextField("joelho, ombro…",
                          text: texto(do: { perfil.perfil.restricoes },
                                      gravar: { valor in perfil.mudando { $0.restricoes = valor } })).campo()
            }
            Campo(rotulo: "Alimentação") {
                TextField("vegetariana, sem lactose…",
                          text: texto(do: { perfil.perfil.alimentacao },
                                      gravar: { valor in perfil.mudando { $0.alimentacao = valor } })).campo()
            }
        }
    }
}

/// Guardar (no aparelho) e apagar o perfil.
private struct BotoesDoFormulario: View {
    let perfil: PerfilStore
    let aoSalvar: () -> Void

    var body: some View {
        VStack(spacing: 10) {
            Button("Salvar") {
                perfil.salvar()
                if perfil.erro == nil { aoSalvar() }
            }
                .buttonStyle(BotaoOuro())
                .frame(maxWidth: .infinity)
            if perfil.estaPreenchido {
                Button("Apagar o perfil", role: .destructive) { perfil.apagar() }
                    .buttonStyle(BotaoDeContorno())
                    .frame(maxWidth: .infinity)
            }
        }
    }
}

// MARK: - Ligações dos campos

/// Uma ligação de leitura e escrita para um campo opcional do perfil. Quem
/// chama passa um `gravar` que faz `perfil.mudando { $0.campo = valor }`.
private func escolha<T>(do ler: @escaping () -> T?,
                        gravar: @escaping (T?) -> Void) -> Binding<T?> {
    Binding(get: ler, set: gravar)
}

/// Texto simples: o campo vazio fica `nil` no perfil.
private func texto(do ler: @escaping () -> String?,
                   gravar: @escaping (String?) -> Void) -> Binding<String> {
    Binding(get: { ler() ?? "" }, set: { gravar($0.isEmpty ? nil : $0) })
}

/// Inteiro: o texto que não dá para ler fica `nil` (não inventa valor).
private func inteiro(do ler: @escaping () -> Int?,
                     gravar: @escaping (Int?) -> Void) -> Binding<String> {
    Binding(get: { ler().map(String.init) ?? "" },
            set: { gravar(Int($0.trimmingCharacters(in: .whitespaces))) })
}

/// Decimal: aceita vírgula ou ponto; 70 vira "70" e 72,5 vira "72.5".
private func vinculoNumerico(do ler: @escaping () -> Double?,
                             gravar: @escaping (Double?) -> Void) -> Binding<String> {
    Binding(get: {
        guard let valor = ler() else { return "" }
        return valor == valor.rounded() ? String(Int(valor)) : String(valor)
    }, set: { gravar(lendoNumero($0)) })
}

private func lendoNumero(_ texto: String) -> Double? {
    let limpo = texto.replacingOccurrences(of: ",", with: ".")
        .trimmingCharacters(in: .whitespaces)
    return Double(limpo)
}