import SwiftUI
import TreinoCore

/// A rota da tela de uma lista (só o id: a lista muda enquanto está aberta).
struct RotaDaLista: Hashable {
    let id: UUID
}

/// "MINHAS LISTAS" no Início: um cartão por lista e o "Criar lista".
struct SecaoDeListas: View {
    let catalog: Catalogo
    let historico: HistoricoStore
    let escolhas: EscolhasStore
    @Binding var rota: NavigationPath

    @State private var pedeNome = false

    private var listas: [ListaDeExercicios] { escolhas.escolhas.listas }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Versalete(texto: "Minhas listas")
            ForEach(listas) { lista in
                Button {
                    rota.append(RotaDaLista(id: lista.id))
                } label: {
                    CartaoDaLista(nome: lista.nome, resumo: resumo(lista))
                }
                .buttonStyle(CartaoTocavel())
            }
            Button {
                pedeNome = true
            } label: {
                BotaoDeCriar(primeira: listas.isEmpty)
            }
            .buttonStyle(CartaoTocavel())
        }
        .pedirNomeDaLista(titulo: "Nova lista", aberto: $pedeNome) { nome in
            rota.append(RotaDaLista(id: escolhas.criarLista(nome: nome)))
        }
    }

    /// "6 exercícios" ou "6 exercícios · 2 feitos hoje".
    private func resumo(_ lista: ListaDeExercicios) -> String {
        let exercicios = catalog.exerciciosDa(lista: lista)
        let feitos = historico.feitosHojeIDs()
        let total = Formatacao.contagem(exercicios.count, singular: "exercício", plural: "exercícios")
        let hoje = exercicios.filter { feitos.contains($0.id) }.count
        guard hoje > 0 else { return total }
        return total + " · " + Formatacao.contagem(hoje, singular: "feito hoje", plural: "feitos hoje")
    }
}

private struct CartaoDaLista: View {
    let nome: String
    let resumo: String

    var body: some View {
        HStack(spacing: 14) {
            QuadradoDeIcone(simbolo: "list.bullet", cor: Tema.ouro, lado: 40, fonte: 17)
            VStack(alignment: .leading, spacing: 3) {
                Text(nome)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Tema.texto)
                    .lineLimit(1)
                Text(resumo)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Tema.textoSecundario)
                    .numero()
            }
            Spacer(minLength: 8)
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Tema.textoTerciario)
        }
        .padding(.horizontal, 16)
        .frame(minHeight: 72)
        .cartaoLX()
    }
}

/// Na primeira vez explica para que serve; depois é só "Criar lista".
private struct BotaoDeCriar: View {
    let primeira: Bool

    var body: some View {
        HStack(spacing: 14) {
            QuadradoDeIcone(simbolo: "plus", cor: Tema.ouro, lado: 40, fonte: 17)
            VStack(alignment: .leading, spacing: 3) {
                Text("Criar lista")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Tema.texto)
                if primeira {
                    Text("Junte só os exercícios que você faz")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Tema.textoSecundario)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .frame(minHeight: primeira ? 72 : 60)
        .cartaoLX()
    }
}
