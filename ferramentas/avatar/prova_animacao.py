#!/usr/bin/env python3
"""Prova da 007h: exportar rig+malha e comparar espaco do armature."""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
if AQUI not in sys.path:
    sys.path.insert(0, AQUI)

import bpy

from anim_core import quadros
from util_humanos import CACHE, RAIZ

identidade, sexo = "supino-reto", "mulher"
dados = quadros(identidade, sexo)


def cabecas(rig, quadro):
    bpy.context.scene.frame_set(quadro)
    bpy.context.view_layer.update()
    return {nome: rig.pose.bones[nome].matrix.translation
            for nome in ("wrist.L", "foot.L")}


bpy.ops.wm.open_mainfile(filepath=os.path.join(CACHE, f"anim-{identidade}-{sexo}.blend"))
rig = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
bpy.context.scene.frame_start = 1
bpy.context.scene.frame_end = len(dados)
esperado = {q: cabecas(rig, q) for q in (1, len(dados) // 2 + 1, len(dados))}
caminho = os.path.join(RAIZ, ".cache-avatar", "prova-anim-malha.dae")
bpy.ops.object.select_all(action="SELECT")
bpy.context.view_layer.objects.active = rig
bpy.ops.wm.collada_export(filepath=caminho, selected=True,
                          include_animations=True, deform_bones_only=True)

bpy.ops.wm.read_homefile(use_empty=True)
bpy.ops.wm.collada_import(filepath=caminho)
rig = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
anim = rig.animation_data
curvas = [c for acao in ([anim.action] if anim and anim.action else []) +
          [fa.action for fa in anim.nla_tracks if fa.action] for c in acao.fcurves]
ossos = sorted({c.data_path.split('"')[1] for c in curvas})
print(f"IMPORT ossos={len(ossos)}")
for quadro in (1, len(dados) // 2 + 1, len(dados)):
    real = cabecas(rig, quadro)
    for nome in ("wrist.L", "foot.L"):
        print(f"  quadro {quadro} {nome} dif={(real[nome] - esperado[quadro][nome]).length:.4f}")