#!/usr/bin/env python3
"""Verificacao do anim-<id>-<sexo>.dae (007h): Blender limpo.

Importa o .dae, confere que os ossos tem keyframes (fcurves cobrindo os
quadros) e que o quadro do meio bate com o .blend de origem: a cabeca de
`wrist.L` e de `foot.L` a <= 1 cm (pedido da tarefa).

Uso: ferramentas/blender.sh ferramentas/avatar/verificar_animacao.py <id> <sexo>
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
if AQUI not in sys.path:
    sys.path.insert(0, AQUI)

import bpy

from anim_core import quadros
from util_humanos import CACHE, RAIZ

OSSOS = ("wrist.L", "foot.L")
LIMITE = 0.01  # 1 cm (pedido da tarefa)
PASTA = os.path.join(RAIZ, "App", "Resources", "Avatar.scnassets")


def cabecas(rig, quadro):
    """Cabecas na espaco do armature (o rig exportado tem transformacao propria)."""
    bpy.context.scene.frame_set(quadro)
    bpy.context.view_layer.update()
    return {nome: rig.pose.bones[nome].matrix.translation for nome in OSSOS}


def origem(identidade, sexo, meio):
    """Cabecas no .blend de origem (antes do Blender limpo)."""
    bpy.ops.wm.open_mainfile(filepath=os.path.join(CACHE, f"anim-{identidade}-{sexo}.blend"))
    rig = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
    return cabecas(rig, meio)


def keyframes(rig):
    """(fcurves, quadros cobertos) da animacao importada (action ou NLA)."""
    dados_anim = rig.animation_data
    if dados_anim is None:
        return 0, set()
    acoes = [dados_anim.action] if dados_anim.action else []
    acoes += [fa.action for fa in dados_anim.nla_tracks if fa.action]
    fcurves = [curva for acao in acoes for curva in acao.fcurves]
    frames = {round(ponto.co[0]) for curva in fcurves for ponto in curva.keyframe_points}
    return len(fcurves), frames


def main():
    argumentos = sys.argv[sys.argv.index("--") + 1:]
    identidade, sexo = argumentos[0], argumentos[1]
    dados = quadros(identidade, sexo)
    meio = len(dados) // 2 + 1  # quadro do meio (1-based, como no .blend)
    esperado = origem(identidade, sexo, meio)
    bpy.ops.wm.read_homefile(use_empty=True)
    bpy.ops.wm.collada_import(filepath=os.path.join(PASTA, f"anim-{identidade}-{sexo}.dae"))
    rig = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
    curvas, frames = keyframes(rig)
    real = cabecas(rig, meio)
    erros = {nome: (real[nome] - esperado[nome]).length for nome in OSSOS}
    pior = max(erros.values())
    print(f"VERIFICACAO {identidade}/{sexo}: fcurves={curvas} frames={frames}/{len(dados)} "
          f"meio={meio} pior={pior:.4f} m (pedido <= {LIMITE}) "
          f"{'OK' if pior <= LIMITE else 'FORA'}")
    for nome, erro in erros.items():
        print(f"  {nome}: {esperado[nome].x:.4f},{esperado[nome].y:.4f},"
              f"{esperado[nome].z:.4f} -> dif {erro:.4f}")


main()