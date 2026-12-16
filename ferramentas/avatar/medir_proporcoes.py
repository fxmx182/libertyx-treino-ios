#!/usr/bin/env python3
"""Mede as proporcoes do corpo humano e salva em Dados/avatar/proporcoes-<sexo>.json.

Uso: ferramentas/blender.sh ferramentas/avatar/medir_proporcoes.py <sexo>

Cada ponto do Core recebe UM deslocamento (do pai para o filho, em coordenadas
do Core: core = (x, z, -y) a partir do Blender), medido na pose de descanso do
rig `default` do humano (trabalho 007a), que ja esta em pe com a curva natural
da coluna. Tronco: vetores medidos (com z). Membros: [0, -comprimento, 0]
(esticados para baixo). O lado D e o espelho do E (x trocado de sinal).

Na tarefa 007g o `quadril` mudou de novo (o Core segue o rig): e o ponto
medio das cabecas de `upperleg01.L/.R` + h para cima, com h = altura da
cabeca de `spine05` acima desse medio (antes eram +0,05 m fixos, 007e2). A
`coluna` e medida a partir dele.
"""
import json
import math
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
if AQUI not in sys.path:
    sys.path.insert(0, AQUI)

import bpy
from mathutils import Vector

from util_humanos import CACHE, RAIZ

SAPATO = "Human.shoes02"  # nome na cena (o MHCL "shoes02" sobre o corpo)
# Vertices do sapato perto do chao. A tarefa pede z < 0.02, mas o pe do humano
# tem sola "rocker": abaixo de 2 cm so a ponta toca o chao (26 vertices) e o
# calcanhar nao aparece. Com 6 cm a faixa tem a sola inteira (295 vertices).
Z_SOLE = 0.06

# Ponto do Core -> (osso do rig, usar a cauda?). None = raiz (quadril).
TRONCO = {"coluna": ("spine04", True), "peito": ("spine02", True),
          "pescoco": ("neck01", False), "cabeca": ("head", False)}
MEMBRO = {"ombro": ("upperarm01", False), "cotovelo": ("lowerarm01", False),
          "punho": ("wrist", False), "mao": ("finger3-1", False),
          "coxa": ("upperleg01", False), "joelho": ("lowerleg01", False),
          "tornozelo": ("foot", False)}

# Pontos guardados como comprimento (o membro esta esticado para baixo).
COMPRIMENTO = ("cotovelo", "punho", "mao", "joelho", "tornozelo")


def para_core(ponto):
    """Um ponto do Blender (x, y, z) para o Core (x, y=altura, z=frente)."""
    return (ponto.x, ponto.z, -ponto.y)


def menos(de, para):
    return tuple(b - a for a, b in zip(de, para))


def para_baixo(de, para):
    """Deslocamento de um membro esticado para baixo: [0, -distancia, 0]."""
    return (0.0, -math.dist(de, para), 0.0)


def rig_da_cena():
    return next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")


def corpo_da_cena():
    nomes = [o.name for o in bpy.data.objects if o.type == "MESH"]
    return "Human" if "Human" in nomes else nomes[0]


def posicoes(rig):
    """Ponto do Core de cada âncora medida (lado E), na pose de descanso."""
    mundo = rig.matrix_world
    ossos = rig.data.bones

    def ponta(nome, cauda, sufixo=".L"):
        matriz = mundo @ rig.pose.bones[nome + sufixo].matrix
        return para_core(matriz @ Vector((0.0, ossos[nome + sufixo].length if cauda else 0.0, 0.0)))

    def quadril():
        """Ponto novo do quadril (tarefa 007g): o Core segue o rig.

        E o ponto medio das cabecas de `upperleg01.L/.R` + (0, h, 0), com h =
        altura da cabeca de `spine05` acima desse medio (z = 0, nada para a
        frente). Antes eram +0,05 fixos (007e2) e a coluna ficava ~4 cm fora
        do rig; agora o `quadril` bate com a base da coluna do rig.
        """
        matriz = rig.matrix_world
        cabecas = [(matriz @ rig.pose.bones[nome + s].matrix).translation
                   for nome, s in (("upperleg01", ".L"), ("upperleg01", ".R"))]
        medio = sum(cabecas, Vector()) / 2.0
        medio.z = (matriz @ rig.pose.bones["spine05"].matrix).translation.z
        return para_core(medio)

    pontos = {"quadril": quadril()}
    for nome, par in TRONCO.items():
        pontos[nome] = ponta(par[0], par[1], "")
    for nome, (osso, cauda) in MEMBRO.items():
        pontos[nome] = ponta(osso, cauda)
    return pontos


def z_maximo_do_corpo(nome):
    corpo = bpy.data.objects[nome]
    return max((corpo.matrix_world @ v.co).z for v in corpo.data.vertices)


def sapato(rig):
    """(altura do tornozelo ao chao, calcanhar, pontaPe) em deslocamentos do Core.

    Tudo em coordenadas do MUNDO (o osso `foot` esta girado, entao o espaco
    local do osso nao serve). Y do Blender: negativo = para a frente (onde o
    humano olha); o Core troca y por z = -y.
    """
    tornozelo = (rig.matrix_world @ rig.pose.bones["foot.L"].matrix).translation
    altura = tornozelo.z
    objetos = bpy.data.objects[SAPATO]
    vertices = [objetos.matrix_world @ v.co for v in objetos.data.vertices]
    so = [v for v in vertices if v.z < Z_SOLE and v.x > 0]
    if not so:
        raise RuntimeError(f"nenhum vertice de {SAPATO} abaixo de z={Z_SOLE} no pe esquerdo")
    y_min, y_max = min(v.y for v in so), max(v.y for v in so)
    print(f"  sapato (pe esquerdo): {len(so)} vertices abaixo de z={Z_SOLE}, "
          f"y [{y_min:+.4f}, {y_max:+.4f}], tornozelo y = {tornozelo.y:+.4f} z = {altura:.4f}")
    return altura, (0.0, -altura, tornozelo.y - y_max), (0.0, -altura, tornozelo.y - y_min)


def monta(sexo):
    """{ponto: [x, y, z]} em coordenadas do Core (o lado D espelhado do E)."""
    rig = rig_da_cena()
    pontos = posicoes(rig)
    altura, calcanhar, ponta_pe = sapato(rig)
    topo = z_maximo_do_corpo(corpo_da_cena())  # z maximo da malha do corpo

    deslocamentos = {"quadril": [0.0, 0.0, 0.0]}
    for nome in ("coluna", "peito", "pescoco", "cabeca"):
        anterior = "quadril" if nome == "coluna" else {"peito": "coluna", "pescoco": "peito",
                                                      "cabeca": "pescoco"}[nome]
        deslocamentos[nome] = list(menos(pontos[anterior], pontos[nome]))
    deslocamentos["topoCabeca"] = [0.0, topo - pontos["cabeca"][1], 0.0]

    # Cada membro e medido a partir do ponto do Core que e seu pai.
    PAI = {"ombro": "peito", "cotovelo": "ombro", "punho": "cotovelo", "mao": "punho",
           "coxa": "quadril", "joelho": "coxa", "tornozelo": "joelho"}
    for lado, sufixo in (("E", 1.0), ("D", -1.0)):
        for nome, pai in PAI.items():
            vetor = menos(pontos[pai], pontos[nome])
            vetor = para_baixo(pontos[pai], pontos[nome]) if nome in COMPRIMENTO else vetor
            deslocamentos[nome + lado] = [vetor[0] * sufixo, vetor[1], vetor[2]]
        # O pe e simetrico (x = 0): o mesmo para os dois lados.
        deslocamentos[f"calcanhar{lado}"] = list(calcanhar)
        deslocamentos[f"pontaPe{lado}"] = list(ponta_pe)
    return deslocamentos


def imprime(deslocamentos):
    for ponto in ("quadril", "coluna", "peito", "pescoco", "cabeca", "topoCabeca",
                  "ombroE", "cotoveloE", "punhoE", "maoE", "coxaE", "joelhoE",
                  "tornozeloE", "calcanharE", "pontaPeE", "ombroD", "coxaD"):
        valor = deslocamentos[ponto]
        print(f"  {ponto:12s} ({valor[0]:+.4f}, {valor[1]:+.4f}, {valor[2]:+.4f})")


def main():
    sexo = sys.argv[sys.argv.index("--") + 1]
    bpy.ops.wm.open_mainfile(filepath=os.path.join(CACHE, f"humano-{sexo}.blend"))
    deslocamentos = monta(sexo)
    pasta = os.path.join(RAIZ, "Dados", "avatar")
    os.makedirs(pasta, exist_ok=True)
    caminho = os.path.join(pasta, f"proporcoes-{sexo}.json")
    with open(caminho, "w") as arquivo:
        json.dump({"corpo": sexo, "deslocamentos": deslocamentos}, arquivo, indent=2)
    print(f"PROPORCOES {sexo} -> {caminho}")
    imprime(deslocamentos)


main()