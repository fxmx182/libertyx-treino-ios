#!/usr/bin/env python3
"""Desenha a prévia PNG de uma animação a partir do JSON da ferramenta previa.

Uso: previa.py [saida.png]  (JSON da prévia na entrada padrão)
"""
import json
import sys

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

TRONCO = {"quadril", "coluna", "peito", "pescoco", "cabeca", "topoCabeca"}
CINZA, AZUL, VERMELHO, PRETO = "#333333", "#1f77b4", "#d62728", "black"
VERDE, RAIO_CABECA = "green", 0.11


def cor_ponto(nome):
    if nome in TRONCO:
        return CINZA
    return AZUL if nome.endswith("E") else VERMELHO


def limites(dados):
    """Mesma escala (centro e meio-lado) para os eixos X, Y e Z em todos os quadros."""
    xs = ys = zs = 0.0
    for quadro in dados["quadros"]:
        for pos in quadro["pontos"].values():
            xs, ys, zs = max(xs, abs(pos[0])), max(ys, abs(pos[1])), max(zs, abs(pos[2]))
    return max(xs, ys, zs, 0.5) * 1.15


def desenha(quadro, segmentos, ax_lado, ax_frente, meio):
    pontos = quadro["pontos"]
    for a, b in segmentos:
        pa, pb = pontos[a], pontos[b]
        cor = cor_ponto(a) if cor_ponto(a) != CINZA else cor_ponto(b)
        ax_lado.plot([pa[2], pb[2]], [pa[1], pb[1]], color=cor, lw=2)
        ax_frente.plot([pa[0], pb[0]], [pa[1], pb[1]], color=cor, lw=2)
    cabeca = pontos.get("cabeca")
    if cabeca:
        for ax, (h, v) in ((ax_lado, (2, 1)), (ax_frente, (0, 1))):
            ax.add_patch(plt.Circle((cabeca[h], cabeca[v]), RAIO_CABECA, color=CINZA))
    for obj in quadro["objetos"]:
        alvos = obj["pontos"]
        largura = obj.get("tamanho", [1.2, 0.45, 0.4])[0]
        altura = obj.get("tamanho", [1.2, 0.45, 0.4])[1]
        if obj["tipo"] == "banco" and len(alvos) == 1:
            for ax, (h, v) in ((ax_lado, (2, 1)), (ax_frente, (0, 1))):
                ax.add_patch(plt.Rectangle((alvos[0][h] - largura / 2, alvos[0][v] - altura / 2),
                                           largura, altura, color=PRETO))
        elif len(alvos) >= 2:
            for ax, h in ((ax_lado, 2), (ax_frente, 0)):
                ax.plot([p[h] for p in alvos[:2]], [p[1] for p in alvos[:2]],
                        color=PRETO, lw=4)


def main():
    dados = json.load(sys.stdin)
    saida = sys.argv[1] if len(sys.argv) > 1 else None
    quadros = dados["quadros"]
    meio = limites(dados)
    n = len(quadros)
    fig, eixos = plt.subplots(2, n, figsize=(2.2 * n, 5.6), squeeze=False)
    for col, quadro in enumerate(quadros, start=1):
        desenha(quadro, dados["segmentos"], eixos[0][col - 1], eixos[1][col - 1], meio)
        for linha, rotulo in ((0, "LADO (Z/Y)"), (1, "FRENTE (X/Y)")):
            ax = eixos[linha][col - 1]
            ax.set_title(f"t={quadro['t']:.2f}", fontsize=9)
            ax.set(xlim=(-meio, meio), ylim=(-meio, meio), aspect="equal")
            ax.axhline(0, color="gray", lw=0.8, ls="--")
            ax.grid(alpha=0.2)
            ax.set_xlabel(rotulo if col == 1 else "", fontsize=7)
    problemas = dados["problemas"]
    fig.suptitle(f"{dados['nome']} ({dados['id']})")
    fig.text(0.01, 0.01,
             " | ".join(problemas) if problemas else "sem problemas",
             color="red" if problemas else VERDE, fontsize=8)
    fig.tight_layout(rect=(0, 0.04, 1, 0.95))
    if saida:
        fig.savefig(saida, dpi=110)
    print("sem problemas" if not problemas else f"{len(problemas)} problema(s):")
    for problema in problemas:
        print(" -", problema)


if __name__ == "__main__":
    main()