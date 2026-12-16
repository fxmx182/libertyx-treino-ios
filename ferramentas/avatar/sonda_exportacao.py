#!/usr/bin/env python3
"""Sonda da 007h: nos e imagens dos materiais, vertices por malha e ossos.

Uso: ferramentas/blender.sh ferramentas/avatar/sonda_exportacao.py <sexo>
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
if AQUI not in sys.path:
    sys.path.insert(0, AQUI)

import bpy

from util_humanos import CACHE

argumentos = sys.argv[sys.argv.index("--") + 1:]
bpy.ops.wm.open_mainfile(filepath=os.path.join(CACHE, f"humano-{argumentos[0]}.blend"))
for obj in bpy.data.objects:
    if obj.type == "MESH":
        slots = [m.name if m else None for m in obj.data.materials]
        print(f"MALHA {obj.name} vertices={len(obj.data.vertices)} slots={slots}")
for material in bpy.data.materials:
    if not material.node_tree:
        continue
    for no in material.node_tree.nodes:
        if no.type == "IMAGE":
            print(f"NO {material.name}.{no.name} image={no.image.name if no.image else None}")
        elif no.type == "GROUP":
            print(f"GRUPO {material.name}.{no.name} node_tree={no.node_tree.name}")
rig = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
deformam = [osso.name for osso in rig.data.bones if osso.use_deform]
print(f"OSSOS deformam={len(deformam)}/{len(rig.data.bones)}: {deformam[:8]} ...")