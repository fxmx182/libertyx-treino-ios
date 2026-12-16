#!/usr/bin/env python3
"""Sonda: o que o fps faz no .dae (tempo em segundos) e no keyframe ao importar.

Exporta o mesmo rig com fps 24 e 30 e compara o primeiro tempo do .dae e o
quadro de importacao que bate com a posicao do meio no .blend.
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
if AQUI not in sys.path:
    sys.path.insert(0, AQUI)

import bpy

from anim_core import quadros
from util_humanos import CACHE, RAIZ

IDENTIDADE, SEXO = "supino-reto", "mulher"
MEIO = len(quadros(IDENTIDADE, SEXO)) // 2 + 1


def cabeca(rig):
    bpy.context.scene.frame_set(MEIO)
    bpy.context.view_layer.update()
    return rig.pose.bones["wrist.L"].matrix.translation


def tempo_dae(fps):
    caminho = os.path.join(RAIZ, ".cache-avatar", f"fps{fps}.dae")
    bpy.ops.wm.open_mainfile(filepath=os.path.join(CACHE, f"anim-{IDENTIDADE}-{SEXO}.blend"))
    rig = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
    bpy.context.scene.render.fps = fps
    bpy.ops.object.select_all(action="DESELECT")
    rig.select_set(True)
    bpy.context.view_layer.objects.active = rig
    bpy.ops.wm.collada_export(filepath=caminho, selected=True,
                              include_animations=True, deform_bones_only=True)
    with open(caminho) as arquivo:
        conteudo = arquivo.read()
    import re
    achados = re.findall(r"count=\"(\d+)\">([\d. ]+)", conteudo)
    primeiro = float(achados[0][1].split()[0])
    return caminho, primeiro, achados[0][0]


def tempo_importado(fps):
    caminho = os.path.join(RAIZ, ".cache-avatar", f"fps{fps}.dae")
    bpy.ops.wm.read_homefile(use_empty=True)
    bpy.ops.wm.collada_import(filepath=caminho)
    rig = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
    return rig, cabeca(rig)


origem = None
for fps in (24, 30):
    caminho, primeiro, conta = tempo_dae(fps)
    rig, cabeca_dae = tempo_importado(fps)
    if origem is None:
        origem = cabeca_dae  # o fps 24 como referencia de tempo (ja verificado OK)
    print(f"fps={fps} conta={conta} tempo1={primeiro:.6f} "
          f"cabeca_meio={tuple(round(c, 4) for c in cabeca_dae)}")