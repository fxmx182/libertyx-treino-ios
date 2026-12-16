#!/usr/bin/env python3
"""Gera e confere a animacao de varios exercicios num mesmo Blender (007h).

Reaproveita o .blend de origem sem recarregar a cada par. Registra a cabeca de
`wrist.L` e `foot.L` no quadro do meio ANTES do tremorzim (a pose original do
exercicio), exporta o rig com o tremorzim (exportar_animacao.py) e confere num
Blender limpo que os ossos tem keyframes e que a cabeca bate com a registrada
(<= 1 cm).

Uso: ferramentas/blender.sh ferramentas/avatar/exportar_e_conferir.py <id>/<sexo> [...]
"""
import math
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
if AQUI not in sys.path:
    sys.path.insert(0, AQUI)

import bpy
from mathutils import Quaternion

from anim_core import quadros
from util_humanos import CACHE, RAIZ

FPS = 24  # o frame rate do .blend de origem
TREMOR = 0.001  # rad; o suficiente para o exporter guardar o osso parado
OSSOS = ("wrist.L", "foot.L")
LIMITE = 0.01  # 1 cm (pedido da tarefa)
PASTA = os.path.join(RAIZ, "App", "Resources", "Avatar.scnassets")


def assa_tremor(rig, dados):
    for indice in range(len(dados)):
        quadro = indice + 1  # os quadros do .blend comecam em 1
        bpy.context.scene.frame_set(quadro)
        tremor = Quaternion((0.0, 0.0, 1.0), TREMOR * math.sin(indice))
        for osso in rig.data.bones:
            pb = rig.pose.bones[osso.name]
            pb.rotation_mode = "QUATERNION"
            pb.rotation_quaternion = pb.rotation_quaternion @ tremor
            pb.keyframe_insert("rotation_quaternion", frame=quadro)


def cabecas(rig, quadro):
    """Cabecas na espaco do armature (o rig exportado tem transformacao propria)."""
    bpy.context.scene.frame_set(quadro)
    bpy.context.view_layer.update()
    return {nome: rig.pose.bones[nome].matrix.translation.copy() for nome in OSSOS}


def keyframes(rig):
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
    for par in argumentos:
        identidade, sexo = par.split("/")
        origem_blend = os.path.join(CACHE, f"anim-{identidade}-{sexo}.blend")
        bpy.ops.wm.open_mainfile(filepath=origem_blend)
        rig = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
        dados = quadros(identidade, sexo)
        meio = len(dados) // 2 + 1
        esperado = cabecas(rig, meio)  # a pose original, antes do tremorzim
        bpy.context.scene.render.fps = FPS
        bpy.context.scene.frame_start = 1
        bpy.context.scene.frame_end = len(dados)
        assa_tremor(rig, dados)
        bpy.ops.object.select_all(action="DESELECT")
        rig.select_set(True)
        bpy.context.view_layer.objects.active = rig
        caminho = os.path.join(PASTA, f"anim-{identidade}-{sexo}.dae")
        bpy.ops.wm.collada_export(filepath=caminho, selected=True,
                                  include_animations=True, deform_bones_only=True)
        bpy.ops.wm.read_homefile(use_empty=True)
        bpy.ops.wm.collada_import(filepath=caminho)
        rig = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
        curvas, frames = keyframes(rig)
        real = cabecas(rig, meio)
        pior = max((real[nome] - esperado[nome]).length for nome in OSSOS)
        status = "OK" if pior <= LIMITE else "FORA"
        print(f"VERIFICACAO {identidade}/{sexo}: fcurves={curvas} frames={len(frames)}/{len(dados)} "
              f"meio={meio} pior={pior:.4f} m (pedido <= {LIMITE}) {status}")


main()