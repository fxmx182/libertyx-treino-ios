import SwiftUI
import TreinoCore

/// O formulário do perfil: o que a pessoa conta sobre si para o Personal
/// responder melhor. Tudo é opcional; o que fica vazio não vai no pedido.
struct PerfilView: View {
    let perfil: PerfilStore

    var body: some View {
        ScrollView {
            FormularioDoPerfil(perfil: perfil)
                .padding(.horizontal)
                .padding(.top, 10)
                .padding(.bottom, 28)
        }
        .fundoDeTela()
        .navigationTitle("Meu perfil")
    }
}

/// Os campos do perfil, sem rolagem: o `PerfilView` (em Ajustes) e o convite da
/// primeira vez compartilham o mesmo formulário.
struct FormularioDoPerfil: View {
    let perfil: PerfilStore

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            CartaoDeVoce(perfil: perfil)
            CartaoDeTreino(perfil: perfil)
            CartaoDeComida(perfil: perfil)
            BotoesDoFormulario(perfil: perfil)
            if let aviso = perfil.erro {
                Text(aviso).font(.caption).foregroundStyle(Tema.ouro)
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
                          text: texto(perfil, do: { perfil.perfil.nome },
                                      gravar: { perfil.perfil.nome = $0 })).campo()
            }
            Campo(rotulo: "Idade") {
                TextField("anos",
                          text: inteiro(perfil, do: { perfil.perfil.idade },
                                        gravar: { perfil.perfil.idade = $0 }))
                    .keyboardType(.numberPad)
                    .campo()
            }
            Campo(rotulo: "Sexo") {
                Picker("Sexo", selection: escolha(perfil, do: { perfil.perfil.sexo },
                                                 gravar: { perfil.perfil.sexo = $0 })) {
                    opcoes(SexoDoAluno?.none, casos: SexoDoAluno.allCases, nome: nomeDo)
                }
                .campo()
            }
            Campo(rotulo: "Peso (kg)") {
                TextField("kg",
                          text: numero(perfil, do: { perfil.perfil.pesoKg },
                                       gravar: { perfil.perfil.pesoKg = $0 }))
                    .keyboardType(.decimalPad)
                    .campo()
            }
            Campo(rotulo: "Altura (cm)") {
                TextField("cm",
                          text: numero(perfil, do: { perfil.perfil.alturaCm },
                                       gravar: { perfil.perfil.alturaCm = $0 }))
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
                Picker("Objetivo", selection: escolha(perfil, do: { perfil.perfil.objetivo },
                                                     gravar: { perfil.perfil.objetivo = $0 })) {
                    opcoes(ObjetivoDoAluno?.none, casos: ObjetivoDoAluno.allCases, nome: nomeDo)
                }
                .campo()
            }
            Campo(rotulo: "Nível") {
                Picker("Nível", selection: escolha(perfil, do: { perfil.perfil.nivel },
                                                  gravar: { perfil.perfil.nivel = $0 })) {
                    opcoes(Nivel?.none, casos: Nivel.allCases, nome: \.nome)
                }
                .campo()
            }
            Campo(rotulo: "Dias por semana") {
                Picker("Dias por semana", selection: escolha(perfil, do: { perfil.perfil.diasPorSemana },
                                                             gravar: { perfil.perfil.diasPorSemana = $0 })) {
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
                          text: texto(perfil, do: { perfil.perfil.restricoes },
                                      gravar: { perfil.perfil.restricoes = $0 })).campo()
            }
            Campo(rotulo: "Alimentação") {
                TextField("vegetariana, sem lactose…",
                          text: texto(perfil, do: { perfil.perfil.alimentacao },
                                      gravar: { perfil.perfil.alimentacao = $0 })).campo()
            }
        }
    }
}

/// Guardar (no aparelho) e apagar o perfil.
private struct BotoesDoFormulario: View {
    let perfil: PerfilStore

    var body: some View {
        VStack(spacing: 10) {
            Button("Salvar") { perfil.salvar() }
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

/// Uma ligação de leitura e escrita para um campo opcional do perfil.
private func escolha<T>(_ perfil: PerfilStore,
                        do ler: @escaping () -> T?,
                        gravar: @escaping (T?) -> Void) -> Binding<T?> {
    Binding(get: ler, set: gravar)
}

/// Texto simples: o campo vazio fica `nil` no perfil.
private func texto(_ perfil: PerfilStore,
                   do ler: @escaping () -> String?,
                   gravar: @escaping (String?) -> Void) -> Binding<String> {
    Binding(get: { ler() ?? "" }, set: { gravar($0.isEmpty ? nil : $0) })
}

/// Inteiro: o texto que não dá para ler fica `nil` (não inventa valor).
private func inteiro(_ perfil: PerfilStore,
                     do ler: @escaping () -> Int?,
                     gravar: @escaping (Int?) -> Void) -> Binding<String> {
    Binding(get: { ler().map(String.init) ?? "" },
            set: { gravar(Int($0.trimmingCharacters(in: .whitespaces))) })
}

/// Decimal: aceita vírgula ou ponto; 70 vira "70" e 72,5 vira "72.5".
private func numero(_ perfil: PerfilStore,
                    do ler: @escaping () -> Double?,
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