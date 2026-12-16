#!/usr/bin/env python3
"""Desenha a prévia PNG de uma animação (JSON da ferramenta previa na entrada padrão).

Uso: previa.py [saida.png]
"""
import json
import sys

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.ticker import MultipleLocator

TRONCO = {"quadril", "coluna", "peito", "pescoco", "cabeca", "topoCabeca"}
CINZA, AZUL, VERMELHO, PRETO = "#333333", "#1f77b4", "#d62728", "black"
VERDE, RAIO_CABECA = "green", 0.11
LARGURA, MARGEM = 3, 0.15          # espessura das linhas (px) e margem da caixa (m)
BARRA_MEIO, ANILHA_RAIO = 1.8, 0.22
HALTER_MEIO, HALTER_RAIO = 0.40, 0.13
BANCO_MEIO, BANCO_ESPESSURA = 1.2, 0.08
BARRA_FIXA_MEIO, BARRA_FIXA_RAIO = 1.2, 0.03
TRAÇO_CABECA = 0.20


def cor_ponto(nome):
    if nome in TRONCO:
        return CINZA
    return AZUL if nome.endswith("E") else VERMELHO


def meios(dados):
    """(centro, meio-lado) de cada vista: caixa de todos os pontos e objetos
    de todos os quadros, com MARGEM de folga, e o chão (y = 0) sempre dentro."""
    resultado = {}
    for nome, indice in (("lado", 2), ("frente", 0)):
        h_min = v_min = float("inf")
        h_max = v_max = float("-inf")
        for quadro in dados["quadros"]:
            for pos in quadro["pontos"].values():
                h_min, h_max = min(h_min, pos[indice]), max(h_max, pos[indice])
                v_min, v_max = min(v_min, pos[1]), max(v_max, pos[1])
            for obj in quadro["objetos"]:
                for ponto, meio, raio in alcance(obj, indice):
                    h_min, h_max = min(h_min, ponto[indice] - meio), max(h_max, ponto[indice] + meio)
                    v_min, v_max = min(v_min, ponto[1] - raio), max(v_max, ponto[1] + raio)
        h_min, h_max = min(h_min, 0.0), max(h_max, 0.0)  # o chão entra na caixa
        v_min, v_max = min(v_min, 0.0), max(v_max, 0.0)
        resultado[nome] = ((h_min + h_max) / 2, (v_min + v_max) / 2,
                           max(h_max - h_min, v_max - v_min) / 2 + MARGEM)
    return resultado


def alcance(obj, indice):
    """Pontos do objeto com o alcance desenhado ao redor: (ponto, meio-horizontal, raio)."""
    tipo, alvos = obj["tipo"], obj["pontos"]
    if tipo == "banco" and alvos:
        return [(alvos[0], BANCO_MEIO / 2 if indice == 2 else 0.20, BANCO_ESPESSURA)]
    if tipo == "barraFixa" and alvos:
        return [(alvos[0], BARRA_FIXA_MEIO / 2 if indice == 0 else BARRA_FIXA_RAIO, BARRA_FIXA_RAIO)]
    if len(alvos) >= 2 and tipo != "halter":
        meio = [(alvos[0][k] + alvos[1][k]) / 2 for k in range(3)]
        return [(meio, BARRA_MEIO / 2 if indice == 0 else ANILHA_RAIO, ANILHA_RAIO)]
    return [(p, HALTER_MEIO / 2 if indice == 0 else HALTER_RAIO, HALTER_RAIO) for p in alvos]


def direcao_rosto(pontos):
    """Para onde o rosto olha: (eixo do corpo) x (direcao dos ombros), normalizado."""
    cima = subtrai(pontos["peito"], pontos["quadril"])
    direita = subtrai(pontos["ombroD"], pontos["ombroE"])
    frente = cruzar(direita, normalizar(cima))
    return normalizar(frente) if frente != (0.0, 0.0, 0.0) else (0.0, 0.0, 1.0)


def subtrai(a, b):
    return tuple(a[k] - b[k] for k in range(3))


def cruzar(a, b):
    return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])


def normalizar(v):
    modulo = sum(c * c for c in v) ** 0.5
    return tuple(c / modulo for c in v) if modulo else v


def desenha(quadro, segmentos, ax_lado, ax_frente):
    pontos = quadro["pontos"]
    for a, b in segmentos:
        pa, pb = pontos[a], pontos[b]
        cor = cor_ponto(a) if cor_ponto(a) != CINZA else cor_ponto(b)
        ax_lado.plot([pa[2], pb[2]], [pa[1], pb[1]], color=cor, lw=LARGURA, solid_capstyle="round")
        ax_frente.plot([pa[0], pb[0]], [pa[1], pb[1]], color=cor, lw=LARGURA, solid_capstyle="round")
    for nome, pos in pontos.items():
        ax_lado.plot([pos[2]], [pos[1]], "o", color=cor_ponto(nome), ms=3)
        ax_frente.plot([pos[0]], [pos[1]], "o", color=cor_ponto(nome), ms=3)
    if "cabeca" in pontos:
        frente = direcao_rosto(pontos)
        for ax, (h, v) in ((ax_lado, (2, 1)), (ax_frente, (0, 1))):
            cabeca = pontos["cabeca"]
            ax.add_patch(plt.Circle((cabeca[h], cabeca[v]), RAIO_CABECA, color=CINZA))
            ax.plot([cabeca[h], cabeca[h] + TRAÇO_CABECA * frente[h]],
                    [cabeca[v], cabeca[v] + TRAÇO_CABECA * frente[v]], color=CINZA, lw=LARGURA)
    for obj in quadro["objetos"]:
        desenha_objeto(obj, ax_lado, ax_frente)


def desenha_objeto(obj, ax_lado, ax_frente):
    tipo, alvos = obj["tipo"], obj["pontos"]
    if tipo == "banco" and alvos:
        p = alvos[0]
        for ax, (h, comprimento) in ((ax_lado, (2, BANCO_MEIO)), (ax_frente, (0, 0.35))):
            ax.plot([p[h] - comprimento / 2, p[h] + comprimento / 2], [p[1], p[1]],
                    color=PRETO, lw=LARGURA + 2)
            for ponta in (-1, 1):
                ax.plot([p[h] + ponta * comprimento / 3] * 2, [0, p[1] - BANCO_ESPESSURA / 2],
                        color=PRETO, lw=LARGURA)
    elif tipo == "barraFixa" and alvos:
        p = alvos[0]
        ax_frente.plot([p[0] - BARRA_FIXA_MEIO / 2, p[0] + BARRA_FIXA_MEIO / 2], [p[1], p[1]],
                       color=PRETO, lw=LARGURA + 2)
        ax_lado.add_patch(plt.Circle((p[2], p[1]), BARRA_FIXA_RAIO, fill=False,
                                     color=PRETO, lw=LARGURA))
    elif tipo == "halter" and alvos:
        for p in alvos:
            ax_frente.plot([p[0] - HALTER_MEIO / 2, p[0] + HALTER_MEIO / 2], [p[1], p[1]],
                           color=PRETO, lw=LARGURA + 2)
            ax_lado.add_patch(plt.Circle((p[2], p[1]), HALTER_RAIO, fill=False, color=PRETO, lw=LARGURA))
    elif len(alvos) >= 2:
        meio = [(alvos[0][k] + alvos[1][k]) / 2 for k in range(3)]
        ax_frente.plot([meio[0] - BARRA_MEIO / 2, meio[0] + BARRA_MEIO / 2], [meio[1], meio[1]],
                       color=PRETO, lw=LARGURA + 2)
        for ponta in (-1, 1):
            ax_frente.add_patch(plt.Circle((meio[0] + ponta * (BARRA_MEIO / 2 - ANILHA_RAIO), meio[1]),
                                           ANILHA_RAIO, color=PRETO))
        ax_lado.add_patch(plt.Circle((meio[2], meio[1]), ANILHA_RAIO, fill=False,
                                     color=PRETO, lw=LARGURA))
    elif alvos:
        p = alvos[0]
        ax_lado.plot([p[2] - BARRA_MEIO / 2, p[2] + BARRA_MEIO / 2], [p[1], p[1]],
                     color=PRETO, lw=LARGURA + 2)
        ax_lado.add_patch(plt.Circle((p[2], p[1]), ANILHA_RAIO, fill=False, color=PRETO, lw=LARGURA))
        ax_frente.plot([p[0]], [p[1]], "o", color=PRETO, ms=6)


def main():
    dados = json.load(sys.stdin)
    saida = sys.argv[1] if len(sys.argv) > 1 else None
    quadros = dados["quadros"]
    caixas = meios(dados)
    n = len(quadros)
    fig, eixos = plt.subplots(2, n, figsize=(3 * n, 6.6), squeeze=False)
    for col, quadro in enumerate(quadros, start=1):
        desenha(quadro, dados["segmentos"], eixos[0][col - 1], eixos[1][col - 1])
        for linha, rotulo, chave in ((0, "LADO (Z/Y)", "lado"), (1, "FRENTE (X/Y)", "frente")):
            ax = eixos[linha][col - 1]
            centro, vertical, meio = caixas[chave]
            ax.set_title(f"t={quadro['t']:.2f}", fontsize=9)
            ax.set(xlim=(centro - meio, centro + meio), ylim=(vertical - meio, vertical + meio),
                   aspect="equal")
            ax.xaxis.set_major_locator(MultipleLocator(0.5))
            ax.yaxis.set_major_locator(MultipleLocator(0.5))
            ax.tick_params(labelsize=6)
            ax.axhline(0, color="gray", lw=0.8, ls="--")
            ax.grid(alpha=0.25)
            if col == 1:
                ax.set_xlabel(rotulo, fontsize=7, labelpad=10)
            else:
                ax.set_xticks([])
    problemas = dados["problemas"]
    fig.suptitle(f"{dados['nome']} ({dados['id']})")
    fig.text(0.01, 0.01, " | ".join(problemas) if problemas else "sem problemas",
             color="red" if problemas else VERDE, fontsize=8)
    fig.tight_layout(rect=(0, 0.04, 1, 0.95))
    if saida:
        fig.savefig(saida, dpi=110)
    print("sem problemas" if not problemas else f"{len(problemas)} problema(s):")
    for problema in problemas:
        print(" -", problema)


if __name__ == "__main__":
    main()
