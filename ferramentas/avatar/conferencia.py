#!/usr/bin/env python3
"""Conferencia da animacao do humano (tarefa 007b).

Uma tabela por exercicio/sexo:
- maior distancia de cada junta humana ate o ponto do Core (depois da ancora);
- ancora `pes`: z minimo dos vertices da MALHA deformada em cada quadro;
- supino: quantos vertices do corpo entram na caixa do banco.

O humano tem cada trecho partido em DOIS ossos (coxa = upperleg01+upperleg02),
entao a junta fica na CAUDA do segundo osso do trecho. O tronco tem cinco ossos
espinhais para quatro pontos do Core, entao `coluna` e `peito` sao aproximações.

Uso: ferramentas/blender.sh ferramentas/avatar/conferencia.py <exercicio> <sexo>
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
if AQUI not in sys.path:
    sys.path.insert(0, AQUI)

import bpy
from mathutils import Vector

from anim_core import exercicio, quadros
from util_humanos import CACHE

MAO = 0.05  # a mao humana e a cabeca do `wrist` mais 5 cm na direcao do osso
CHAO = (-0.02, 0.03)  # z minimo aceitado para o pe (ancora `pes`)
RAIO_TRONCO = 0.25  # vertices do tronco: ate 25 cm do trecho quadril -> pescoco
AFUNDO = 0.02  # quanto o tronco pode afundar no banco (pedido da tarefa)

# (ponto do Core, osso, usar a cauda?) — osso None significa mao (IK na ancora).
JUNTAS = (("quadril", "root", False), ("coluna", "spine04", True),
          ("peito", "spine02", True), ("pescoco", "neck01", False),
          ("cabeca", "head", False), ("topoCabeca", "head", True))
for lado, sufixo in (("E", ".L"), ("D", ".R")):
    JUNTAS += (("ombro" + lado, f"upperarm01{sufixo}", False),
               ("cotovelo" + lado, f"upperarm02{sufixo}", True),
               ("punho" + lado, f"lowerarm02{sufixo}", True),
               ("mao" + lado, None, False),
               ("coxa" + lado, f"upperleg01{sufixo}", False),
               ("joelho" + lado, f"upperleg02{sufixo}", True),
               ("tornozelo" + lado, f"lowerleg02{sufixo}", True),
               ("pontaPe" + lado, f"foot{sufixo}", True))
CAIXA_PADRAO = (0.30, 1.20)  # largura e comprimento do banco (sem `tamanho` no JSON)


def mao(rig, mundo, sufixo):
    """Ponto da mao humana: `wrist` + 5 cm na direcao do osso (mundo)."""
    matriz = mundo @ rig.pose.bones[f"wrist{sufixo}"].matrix
    direcao = (matriz @ Vector((0.0, MAO, 0.0)) - matriz.translation).normalized()
    return matriz.translation + direcao * MAO


def junta(rig, mundo, osso, cauda):
    """Cabeca (ou cauda) do osso no mundo, apos a animacao."""
    matriz = mundo @ rig.pose.bones[osso].matrix
    if not cauda:
        return matriz.translation
    return matriz @ Vector((0.0, rig.data.bones[osso].length, 0.0))


def caixa_do_banco(dados, exercicio_do_json):
    """(centro x/y, metade largura/comprimento, tampo z) da caixa em Blender."""
    posicao, tamanho = None, (None, None)
    for objeto in dados[0].get("objetos", []):
        if objeto.get("tipo") == "banco":
            posicao = objeto.get("pontos", [[None, None, None]])[0]
    for objeto in exercicio_do_json["animacao"].get("objetos", []):
        if objeto.get("tipo") == "banco" and objeto.get("tamanho"):
            tamanho = (objeto["tamanho"][0], objeto["tamanho"][2])
    if posicao is None:
        return None
    largura, comprimento = tamanho[0] or CAIXA_PADRAO[0], tamanho[1] or CAIXA_PADRAO[1]
    return (Vector((posicao[0], -posicao[2], 0.0)), largura / 2.0, comprimento / 2.0, posicao[1])


def desliga_masks():
    """Os MASK do MPFB apagam pe e roupa da malha avaliada; para medir o corpo
    inteiro eles vao fora (so aqui: o .blend da animacao nao e salvo de volta)."""
    for obj in bpy.data.objects:
        for modificador in obj.modifiers:
            if modificador.type == "MASK":
                modificador.show_viewport = False


def detalhe(rig, mundo, indice, dados):
    """Onde cada junta fica no quadro `indice`: humano e Core, lado a lado."""
    pontos = dados[indice]["pontos"]
    for nome, osso, cauda in JUNTAS:
        if osso is None:
            real = mao(rig, mundo, ".L" if nome == "maoE" else ".R")
        else:
            real = junta(rig, mundo, osso, cauda)
        print(f"  {nome:14s} humano={tuple(round(v, 4) for v in real)} "
              f"core={tuple(round(v, 4) for v in pontos[nome])} "
              f"dif={round((real - pontos[nome]).length, 4)}")


def mede_malha(depsgraph, corpo, indice=0):
    """(z minimo do corpo, ponto mais baixo, z minimo de tudo, vertices abaixo do cha)."""
    minimo, ponto, tudo, abaixo = None, None, None, 0
    for obj in bpy.data.objects:
        if obj.type != "MESH" or not obj.modifiers:
            continue
        avaliado = obj.evaluated_get(depsgraph)
        z_min, z_ponto, no_corpo = None, None, 0
        for vertice in avaliado.data.vertices:
            mundo = obj.matrix_world @ vertice.co
            if z_min is None or mundo.z < z_min:
                z_min, z_ponto = mundo.z, mundo
            if obj.name == corpo and mundo.z < CHAO[0]:
                no_corpo += 1
        if indice == 0:
            print(f"  MALHA {obj.name}: vertices={len(avaliado.data.vertices)} z_min={z_min:.4f}")
        tudo = z_min if tudo is None else min(tudo, z_min)
        if obj.name == corpo:
            minimo, ponto, abaixo = z_min, z_ponto, no_corpo
    return minimo, ponto, tudo, abaixo


def dist_trecho(ponto, a, b):
    """Distancia de `ponto` ao trecho `a`-`b` (mundo)."""
    trecho = b - a
    if trecho.length < 1e-9:
        return (ponto - a).length
    t = max(0.0, min(1.0, (ponto - a).dot(trecho) / trecho.length_squared))
    return (ponto - (a + trecho * t)).length


def mede_caixa(depsgraph, caixa, corpo, rig, mundo):
    """(vertices dentro da caixa, mais fundo do TRONCO abaixo do tampo).

    A caixa do banco e um bloco do cha ao tampo, entao pernas e pes tambem
    ficam dentro dela: para saber se o corpo afunda no banco, olhe so os
    vertices do tronco (ate RAIO_TRONCO do trecho quadril -> pescoco).
    """
    if caixa is None:
        return None
    centro, meia_largura, meia_comprimento, tampo = caixa
    obj = bpy.data.objects.get(corpo)
    if obj is None:
        return None
    quadril = mundo @ rig.pose.bones["root"].matrix
    pescoco = mundo @ rig.pose.bones["neck01"].matrix
    dentro, fundo = 0, 0.0
    for vertice in obj.evaluated_get(depsgraph).data.vertices:
        ponto = obj.matrix_world @ vertice.co
        if not (abs(ponto.x - centro.x) <= meia_largura and abs(ponto.y - centro.y) <= meia_comprimento
                and ponto.z <= tampo):
            continue
        dentro += 1
        if dist_trecho(ponto, quadril.translation, pescoco.translation) <= RAIO_TRONCO:
            fundo = max(fundo, tampo - ponto.z)
    return dentro, fundo


def proporcoes(rig, dados):
    """Comprimentos dos elcos do humano e os do Core no quadro 0 (para a tabela)."""
    ossos = rig.data.bones

    def soma(*nomes):
        return sum(ossos[nome].length for nome in nomes)

    humano = (soma("upperleg01.L", "upperleg02.L"), soma("lowerleg01.L", "lowerleg02.L"),
              soma("upperarm01.L", "upperarm02.L"), soma("lowerarm01.L", "lowerarm02.L"))
    pontos = dados[0]["pontos"]

    def trecho(de, para):
        return (pontos[para] - pontos[de]).length

    core = (trecho("coxaE", "joelhoE"), trecho("joelhoE", "tornozeloE"),
            trecho("ombroE", "cotoveloE"), trecho("cotoveloE", "punhoE"))
    print(f"  elcos humano (m): coxa={humano[0]:.4f} canela={humano[1]:.4f} "
          f"braco={humano[2]:.4f} ante={humano[3]:.4f}")
    print(f"  elcos Core   (m): coxa={core[0]:.4f} canela={core[1]:.4f} "
          f"braco={core[2]:.4f} ante={core[3]:.4f}")


def main():  # roda quando o Blender chama o script
    argumentos = sys.argv[sys.argv.index("--") + 1:]
    identidade, sexo = argumentos[0], argumentos[1]
    bpy.ops.wm.open_mainfile(filepath=os.path.join(CACHE, f"anim-{identidade}-{sexo}.blend"))
    rig = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
    nomes = [o.name for o in bpy.data.objects if o.type == "MESH"]
    corpo = "Human" if "Human" in nomes else nomes[0]
    dados = quadros(identidade)
    desliga_masks()
    if len(argumentos) > 2:  # quadro escolhido: onde cada junta fica
        indice = int(argumentos[2])
        bpy.context.scene.frame_set(indice + 1)
        bpy.context.view_layer.update()
        print(f"QUADRO {indice} {identidade}/{sexo}")
        detalhe(rig, rig.matrix_world, indice, dados)
        return
    tipo = exercicio(identidade)["animacao"].get("ancora", "livre")
    caixa = caixa_do_banco(dados, exercicio(identidade)) if tipo == "livre" else None
    pior = {nome: (0.0, 0) for nome, _, _ in JUNTAS}
    pes_corpo, pes_tudo, na_caixa = [], [], []

    for indice in range(len(dados)):
        bpy.context.scene.frame_set(indice + 1)
        bpy.context.view_layer.update()
        depsgraph = bpy.context.evaluated_depsgraph_get()
        pontos = dados[indice]["pontos"]
        for nome, osso, cauda in JUNTAS:
            if osso is None:
                real = mao(rig, rig.matrix_world, ".L" if nome == "maoE" else ".R")
            else:
                real = junta(rig, rig.matrix_world, osso, cauda)
            distancia = (real - pontos[nome]).length
            if distancia > pior[nome][0]:
                pior[nome] = (distancia, indice)
        if tipo == "pes":
            corpo_z, ponto, tudo_z, abaixo = mede_malha(depsgraph, corpo, indice)
            pes_corpo.append((indice, corpo_z, ponto, abaixo))
            pes_tudo.append((indice, tudo_z, ponto, abaixo))
        if caixa is not None:
            na_caixa.append(mede_caixa(depsgraph, caixa, corpo, rig, rig.matrix_world))

    print(f"CONFERENCIA {identidade}/{sexo} ANCOR={tipo} QUADROS={len(dados)} CORPO={corpo}")
    proporcoes(rig, dados)
    print(f"  junta          max(m)  quadro")
    for nome, (distancia, quadro) in sorted(pior.items(), key=lambda p: -p[1][0]):
        print(f"  {nome:14s}  {distancia:.4f}  {quadro}")
    if tipo == "pes":
        pe = max(pior[f"tornozelo{l}"][0] for l in ("E", "D"))
        print(f"  ANCOR pe: tornozelo max={pe:.4f} m (pedido: <=0.01)")
    if tipo == "maos":
        mao_pior = max(pior[f"mao{l}"][0] for l in ("E", "D"))
        print(f"  ANCOR mao: mao max={mao_pior:.4f} m (pedido: <=0.01)")
    if pes_corpo:
        for rotulo, amostra in (("corpo", pes_corpo), ("tudo", pes_tudo)):
            fora = sum(1 for _, z, _, _ in amostra if not CHAO[0] <= z <= CHAO[1])
            quadro, z, ponto, abaixo = min(amostra, key=lambda quarteto: quarteto[1])
            print(f"  PES z_minimo {rotulo}: min={z:.4f} no quadro {quadro} "
                  f"ponto={tuple(round(v, 3) for v in ponto)} "
                  f"max={max(t[1] for t in amostra):.4f} fora de {CHAO}: {fora}/{len(amostra)}")
            print(f"  PES vertices abaixo de {CHAO[0]} no corpo: max={max(t[3] for t in amostra)}")
    if na_caixa:
        com = sum(1 for dentro, _ in na_caixa if dentro)
        fundo = max(f for _, f in na_caixa)
        print(f"  BANCO vertices na caixa: max={max(d for d, _ in na_caixa)} "
              f"quadros com algum: {com}/{len(na_caixa)}")
        print(f"  BANCO tronco afunda: max={fundo:.4f} m (pedido: <= {AFUNDO:.2f})")


main()