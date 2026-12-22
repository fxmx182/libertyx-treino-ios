import SwiftUI
import TreinoCore

/// Detalhe do exercício, sem o avatar (a tela de execução vem na tarefa 011b):
/// cabeçalho com o sugerido e as seções de texto.
struct DetalheExercicioView: View {
    let exercicio: Exercicio

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Tema.grade * 2) {
                Cabecalho(exercicio: exercicio)
                CartaoDeVideo(exercicio: exercicio)
                SecaoDeTexto(texto: "Como fazer") {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(Array(exercicio.execucao.enumerated()), id: \.offset) { indice, passo in
                            HStack(alignment: .top, spacing: 8) {
                                Text("\(indice + 1).")
                                    .font(.subheadline)
                                    .foregroundStyle(Tema.textoSecundario)
                                Text(passo)
                                    .font(.subheadline)
                                    .foregroundStyle(Tema.texto)
                            }
                        }
                    }
                }
                SecaoDeTexto(texto: "Dicas") { ListaDePontos(itens: exercicio.dicas, simbolo: "checkmark") }
                SecaoDeTexto(texto: "Erros comuns") {
                    ListaDePontos(itens: exercicio.errosComuns, simbolo: "xmark")
                }
                SecaoDeTexto(texto: "Respiração") {
                    Text(exercicio.respiracao)
                        .font(.subheadline)
                        .foregroundStyle(Tema.texto)
                }
                SecaoDeTexto(texto: "Músculos") { ChipsDeMusculos(exercicio: exercicio) }
            }
            .padding(.horizontal, Tema.margem)
            .padding(.top, Tema.grade * 2)
            .padding(.bottom, 28)
        }
        .fundoDeTela()
        .background(alignment: .top) { Brilho(opacidade: 0.08) }
        .scrollIndicators(.hidden)
        .navigationTitle(exercicio.nome)
        .navigationBarTitleDisplayMode(.inline)
        // A tela inicial esconde a barra; aqui o título e o voltar precisam aparecer.
        .toolbar(.visible, for: .navigationBar)
    }
}

/// Nome, nível e o sugerido "3 × 8–12" em número grande.
private struct Cabecalho: View {
    let exercicio: Exercicio

    var body: some View {
        VStack(alignment: .leading, spacing: Tema.grade * 2) {
            Text("\(exercicio.seriesPadrao) × \(exercicio.repeticoes)")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(Tema.texto)
            HStack(spacing: 8) {
                Etiqueta(texto: exercicio.nivel.nome, forte: true)
                Etiqueta(texto: exercicio.tipo.nome)
            }
            ChipsDeEquipamento(equipamentos: exercicio.equipamentos)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Tema.grade * 2)
        .cartaoLX()
    }
}

/// Título da seção + conteúdo, num cartão. (`SecaoDeTexto`, e não `Secao`: o
/// formulário do perfil em `Personal/CamposDoPerfil.swift` já tem um `Secao`.)
private struct SecaoDeTexto<Conteudo: View>: View {
    let texto: String
    @ViewBuilder var conteudo: Conteudo

    var body: some View {
        VStack(alignment: .leading, spacing: Tema.grade * 2) {
            Versalete(texto: texto)
            conteudo
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Tema.grade * 2)
        .cartaoLX()
    }
}

/// Lista com um símbolo antes de cada item.
private struct ListaDePontos: View {
    let itens: [String]
    let simbolo: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(itens, id: \.self) { item in
                Label(item, systemImage: simbolo)
                    .font(.subheadline)
                    .foregroundStyle(Tema.texto.opacity(0.9))
                    .labelStyle(.titleAndIcon)
            }
        }
    }
}

/// Primários e secundários em cápsulas (os secundários mais apagados).
private struct ChipsDeMusculos: View {
    let exercicio: Exercicio

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            LinhaDeMusculos(titulo: "Principais", musculos: exercicio.musculosPrimarios, forte: true)
            if !exercicio.musculosSecundarios.isEmpty {
                LinhaDeMusculos(titulo: "Também", musculos: exercicio.musculosSecundarios, forte: false)
            }
        }
    }
}

private struct LinhaDeMusculos: View {
    let titulo: String
    let musculos: [GrupoMuscular]
    let forte: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(titulo)
                .font(.caption)
                .foregroundStyle(Tema.textoSecundario)
            HStack(spacing: 6) {
                ForEach(musculos, id: \.self) { musculo in
                    Etiqueta(texto: musculo.nome, forte: forte)
                }
                if musculos.isEmpty {
                    Text("nenhum")
                        .font(.caption)
                        .foregroundStyle(Tema.textoSecundario)
                }
            }
        }
    }
}

/// Cápsula pequena de texto (nível, tipo, músculo).
private struct Etiqueta: View {
    let texto: String
    var forte = false

    var body: some View {
        Text(texto)
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(forte ? Tema.texto : Tema.textoSecundario)
            .padding(.vertical, 5)
            .padding(.horizontal, 10)
            .background(Tema.cartaoElevado, in: Capsule())
            .overlay(Capsule().stroke(Tema.linhaFina, lineWidth: Tema.tracoBorda))
    }
}