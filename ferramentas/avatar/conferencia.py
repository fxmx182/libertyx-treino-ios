#!/usr/bin/env python3
"""Conferencia da animacao do humano (tarefa 007f).

Uma tabela por exercicio/sexo (os quadros vao do CORE DO CORPO,
`.cache-avatar/quadros/<id>-<sexo>.json`):
- cada junta humana ate o ponto do Core (pedido: <= 0,015 m);
- ancora `pes`: z minimo da sola (`shoes02`) em todos os quadros (pedido 0,000);
- banco (supino): as costas nao afundam E nao flutam (pedido: <= 0,02 m);
- contatos na malha (adendo): supino barra ate o peito <= 0,04; remada barra
  ate a barriga <= 0,08; terra anilhas no chao entre -0,01 e 0,02.

Cada trecho do humano tem dois ossos (coxa = upperleg01+upperleg02), entao a
junta fica na cabeca do osso de baixo do trecho. `mao` = `wrist` + 5 cm e
`pontaPe` = ponta do sapato (o osso `foot` e so 6,5 cm).

Uso: ferramentas/blender.sh ferramentas/avatar/conferencia.py <exercicio> <sexo> [quadro]
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
if AQUI not in sys.path:
    sys.path.insert(0, AQUI)

import bpy
from mathutils import Vector

from anim_core import exercicio, quadros
from animar import ponta_do_sapato
from conferir_contatos import mede_contato
from renderizar_animacao import cria_objetos, posicionar
from util_humanos import CACHE

LIMITE = 0.015  # junta ate o ponto do Core (pedido da 007f)
CHAO = 0.005  # z minimo da sola em todos os quadros (pedido da 007f)
BANCO = 0.02  # quanto as costas podem afundar ou flutar no tampo
MAO = 0.09  # a mao humana e a cabeca do `wrist` mais 9 cm (o trecho do Core)
SOLAS = "Human.shoes02"
CAIXA_PADRAO = (0.30, 1.20)  # largura e comprimento do banco (sem `tamanho` no JSON)

# junta do Core -> (osso do humano, medir na cauda?)
# Casado por medida (casamento.py): o `quadril` do Core fica na cauda do `root`
# (que e a cabeca do `spine05`, 1,2 cm) e o `coluna` na cauda do `spine05`
# (0,8 cm) — nao na cabeca do `root`, que fica 8 cm atras.
OSSO = {"quadril": ("root", True), "coluna": ("spine05", True),
        "peito": ("spine02", True), "pescoco": ("neck01", False),
        "cabeca": ("head", False), "topoCabeca": ("head", True)}
for lado, sufixo in (("E", ".L"), ("D", ".R")):
    OSSO.update({f"ombro{lado}": (f"upperarm01{sufixo}", False),
                 f"cotovelo{lado}": (f"lowerarm01{sufixo}", False),
                 f"punho{lado}": (f"wrist{sufixo}", False),
                 f"coxa{lado}": (f"upperleg01{sufixo}", False),
                 f"joelho{lado}": (f"lowerleg01{sufixo}", False),
                 f"tornozelo{lado}": (f"foot{sufixo}", False)})
JUNTAS = list(OSSO) + ["maoE", "maoD", "pontaPeE", "pontaPeD"]
SUFIXO = {"E": ".L", "D": ".R"}  # lado do nome da junta -> sufixo do rig
CONTATO = ("supino-reto", "remada-curvada", "levantamento-terra")  # do adendo


def pos_junta(rig, nome, pontas, mundo):
    """Posicao da junta `nome` no mundo, depois da animacao.

    `pose_bones[n].matrix` esta no espaco do ARMATURE (conferido em sonda.py:
    vale o que `anim_rig` calcula), e o rig esta escalado 0,9615 e levantado
    0,116 — entao o mundo sai por `mundo @ ponto`.
    """
    if nome.startswith("mao"):
        matriz = rig.pose.bones[f"wrist{SUFIXO[nome[-1]]}"].matrix
        direcao = (matriz @ Vector((0.0, MAO, 0.0)) - matriz.translation).normalized()
        return mundo @ (matriz.translation + direcao * MAO)
    if nome.startswith("pontaPe"):
        # a ponta do sapato e um ponto fixo do rig: vai pelo `foot` posido
        return mundo @ (rig.pose.bones[f"foot{SUFIXO[nome[-1]]}"].matrix @ pontas[nome[-1]])
    nome_osso, na_cauda = OSSO[nome]
    matriz = rig.pose.bones[nome_osso].matrix
    return mundo @ (matriz.translation if not na_cauda
                    else matriz @ Vector((0.0, rig.data.bones[nome_osso].length, 0.0)))


def sola(rig, depsgraph):
    """z minimo (mundo) da malha do sapato avaliada (a sola)."""
    obj = bpy.data.objects[SOLAS]
    return min((obj.matrix_world @ v.co).z
               for v in obj.evaluated_get(depsgraph).data.vertices)


def caixa_do_banco(dados, animacao):
    """(centro x/y, metades, tampo z) da caixa do banco, em Blender."""
    posicao, tamanho = None, (None, None)
    for objeto in dados[0].get("objetos", []):
        if objeto.get("tipo") == "banco":
            posicao = objeto.get("pontos", [[None, None, None]])[0]
    for objeto in animacao.get("objetos", []):
        if objeto.get("tipo") == "banco" and objeto.get("tamanho"):
            tamanho = (objeto["tamanho"][0], objeto["tamanho"][2])
    if posicao is None:
        return None
    largura, comprimento = tamanho[0] or CAIXA_PADRAO[0], tamanho[1] or CAIXA_PADRAO[1]
    return (Vector((posicao[0], -posicao[2], 0.0)), largura / 2.0, comprimento / 2.0, posicao[1])


def mede_banco(depsgraph, caixa, corpo, rig):
    """(afundo, flutuacao) do tronco e dos gluteos em relacao ao tampo do banco.

    So os vertices dentro da caixa do banco e perto do tronco (ate 25 cm do
    trecho quadril -> pescoco) ou dos gluteos (ate 20 cm do quadril): pernas e
    pes tambem ficam dentro da caixa e nao tem relacao com o tampo.
    """
    centro, meia_largura, meia_comprimento, tampo = caixa
    obj = bpy.data.objects[corpo]
    mundo = rig.matrix_world
    quadril = mundo @ rig.pose.bones["root"].matrix.translation
    pescoco = mundo @ rig.pose.bones["neck01"].matrix.translation
    minimo = None
    for vertice in obj.evaluated_get(depsgraph).data.vertices:
        ponto = obj.matrix_world @ vertice.co
        if not (abs(ponto.x - centro.x) <= meia_largura
                and abs(ponto.y - centro.y) <= meia_comprimento):
            continue
        perto = (dist_quadril_pescoco(ponto, quadril, pescoco) <= 0.25
                 or (ponto - quadril).length <= 0.20)
        if not perto:
            continue
        minimo = ponto.z if minimo is None else min(minimo, ponto.z)
    if minimo is None:
        return None
    return max(0.0, tampo - minimo), max(0.0, minimo - tampo)


def dist_quadril_pescoco(ponto, quadril, pescoco):
    """Distancia de `ponto` ao trecho quadril -> pescoco (mundo)."""
    trecho = pescoco - quadril
    t = max(0.0, min(1.0, (ponto - quadril).dot(trecho) / trecho.length_squared))
    return (ponto - (quadril + trecho * t)).length


def desliga_masks():
    """Os MASK do MPFB apagam pe e roupa da malha avaliada; para medir o corpo
    inteiro eles vao fora (so aqui: o .blend da animacao nao e salvo de volta)."""
    for obj in bpy.data.objects:
        for modificador in obj.modifiers:
            if modificador.type == "MASK":
                modificador.show_viewport = False


def detalhe(rig, indice, dados, pontas):
    """Onde cada junta fica no quadro `indice`: humano e Core, lado a lado."""
    pontos, mundo = dados[indice]["pontos"], rig.matrix_world
    for nome in JUNTAS:
        real = pos_junta(rig, nome, pontas, mundo)
        print(f"  {nome:14s} humano={tuple(round(v, 4) for v in real)} "
              f"core={tuple(round(v, 4) for v in pontos[nome])} "
              f"dif={round((real - pontos[nome]).length, 4)}")


def main():
    argumentos = sys.argv[sys.argv.index("--") + 1:]
    identidade, sexo = argumentos[0], argumentos[1]
    bpy.ops.wm.open_mainfile(filepath=os.path.join(CACHE, f"anim-{identidade}-{sexo}.blend"))
    rig = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
    dados = quadros(identidade, sexo)
    animacao = exercicio(identidade)["animacao"]
    objetos = cria_objetos(animacao.get("objetos", []))
    desliga_masks()
    tipo = animacao.get("ancora", "livre")
    caixa = caixa_do_banco(dados, animacao) if tipo == "livre" else None
    pontas = {lado: rig.data.bones[f"foot{SUFIXO[lado]}"].matrix_local.inverted()
              @ ponta_do_sapato(rig, SUFIXO[lado])[1] for lado in ("E", "D")}
    if len(argumentos) > 2:
        indice = int(argumentos[2])
        bpy.context.scene.frame_set(indice + 1)
        bpy.context.view_layer.update()
        print(f"QUADRO {indice} {identidade}/{sexo}")
        detalhe(rig, indice, dados, pontas)
        return

    corpo = "Human" if "Human" in bpy.data.objects else next(
        obj.name for obj in bpy.data.objects if obj.type == "MESH")
    mundo = rig.matrix_world
    pior = {nome: (0.0, 0) for nome in JUNTAS}
    soles, bancos, alturas = [], [], []
    barra = next((obj for obj, dado in zip(objetos, animacao.get("objetos", []))
                  if dado.get("tipo") == "barra"), None)
    for indice in range(len(dados)):
        bpy.context.scene.frame_set(indice + 1)
        bpy.context.view_layer.update()
        depsgraph = bpy.context.evaluated_depsgraph_get()
        posicionar(objetos, animacao.get("objetos", []), rig)
        # A barra ganha `location` novo em `posicionar`; sem atualizar a view
        # layer o `matrix_world` dela fica com a posicao do quadro anterior
        # (007g: a contato saia com a barra de 35 cm do tronco, quadro errado).
        bpy.context.view_layer.update()
        pontos = dados[indice]["pontos"]
        for nome in JUNTAS:
            distancia = (pos_junta(rig, nome, pontas, mundo) - pontos[nome]).length
            if distancia > pior[nome][0]:
                pior[nome] = (distancia, indice)
        if tipo == "pes":
            soles.append(sola(rig, depsgraph))
        if caixa is not None:
            bancos.append(mede_banco(depsgraph, caixa, corpo, rig))
        if barra is not None:
            alturas.append((barra.matrix_world.translation.z, indice))

    print(f"CONFERENCIA {identidade}/{sexo} ANCOR={tipo} QUADROS={len(dados)} CORPO={corpo}")
    print(f"  junta            max(m)  quadro  pedido<= {LIMITE:.3f}")
    acima = 0
    for nome, (distancia, quadro) in sorted(pior.items(), key=lambda par: -par[1][0]):
        acima += distancia > LIMITE
        print(f"  {nome:16s} {distancia:.4f}  {quadro:>4}  {'OK' if distancia <= LIMITE else 'FORA'}")
    print(f"  JUNTAS fora do pedido: {acima}/{len(JUNTAS)}")
    if soles:
        fora = sum(1 for z in soles if abs(z) > CHAO)
        print(f"  PES sola z: min={min(soles):.4f} max={max(soles):.4f} "
              f"fora de +-{CHAO:.3f}: {fora}/{len(soles)}")
    if bancos:
        afundo = max(par[0] for par in bancos)
        flutuacao = max(par[1] for par in bancos)
        print(f"  BANCO afunda={afundo:.4f} flutua={flutuacao:.4f} (pedido <= {BANCO:.2f})")
    if alturas and identidade in CONTATO:  # contato no quadro mais baixo/alto da barra
        escolha = max(alturas) if identidade == "remada-curvada" else min(alturas)
        bpy.context.scene.frame_set(escolha[1] + 1)
        bpy.context.view_layer.update()
        depsgraph = bpy.context.evaluated_depsgraph_get()
        posicionar(objetos, animacao.get("objetos", []), rig)
        bpy.context.view_layer.update()
        depsgraph = bpy.context.evaluated_depsgraph_get()
        contato = mede_contato(identidade, depsgraph, corpo, rig,
                               objetos, animacao.get("objetos", []))
        if contato:
            rotulo, valor, limite = contato
            print(f"  CONTATO {identidade} quadro={escolha[1]} {rotulo}={valor:.4f} "
                  f"limite={limite} {'OK' if limite[0] <= valor <= limite[1] else 'FORA'}")


main()