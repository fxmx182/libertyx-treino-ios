#!/usr/bin/env python3
"""Sonda: a animacao importada e aplicada? (frame_set na action do rig)."""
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
meio = len(dados) // 2 + 1


def cabecas(rig):
    bpy.context.scene.frame_set(meio)
    bpy.context.view_layer.update()
    return {nome: tuple(round(c, 4) for c in rig.pose.bones[nome].matrix.translation)
            for nome in ("wrist.L", "foot.L")}


bpy.ops.wm.open_mainfile(filepath=os.path.join(CACHE, f"anim-{identidade}-{sexo}.blend"))
rig = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
print(f"ORIGEM {cabecas(rig)}")

bpy.ops.wm.read_homefile(use_empty=True)
bpy.ops.wm.collada_import(filepath=os.path.join(RAIZ, "App", "Resources",
                                               "Avatar.scnassets",
                                               f"anim-{identidade}-{sexo}.dae"))
rig = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
anim = rig.animation_data
print(f"anim.action={anim.action.name if anim and anim.action else None} "
      f"slots={[s.name for s in anim.slots] if hasattr(anim, 'slots') else '?'}")
if hasattr(anim, "action_slot") and anim.action_slot:
    print(f"action_slot={anim.action_slot.name}")
print(f"DAE frame_set {cabecas(rig)}")
pb = rig.pose.bones["upperarm01.L"]
print(f"rotation_mode={pb.rotation_mode} quat={tuple(round(c, 3) for c in pb.rotation_quaternion)}")
pb.rotation_mode = "QUATERNION"
for quadro in (1, 46, 90):
    bpy.context.scene.frame_set(quadro)
    bpy.context.view_layer.update()
    print(f"DAE quadro {quadro} {cabecas(rig)}")