#!/usr/bin/env python3
"""Sonda: quantas actions e quais ossos animados tem o .blend de origem."""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
if AQUI not in sys.path:
    sys.path.insert(0, AQUI)

import bpy

from util_humanos import CACHE

bpy.ops.wm.open_mainfile(filepath=os.path.join(CACHE, "anim-supino-reto-mulher.blend"))
rig = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
dados = rig.animation_data
print(f"actions_blender={[a.name for a in bpy.data.actions]}")
print(f"action_ativa={dados.action.name if dados.action else None}")
print(f"nla=[{[(fa.name, fa.action.name if fa.action else None) for fa in dados.nla_tracks]}]")
curvas = dados.action.fcurves if dados.action else []
ossos = sorted({c.data_path.split('"')[1] for c in curvas if c.data_path.startswith('pose.bones["')})
print(f"fcurves={len(curvas)} ossos={len(ossos)}")
print(f"todos_ossos={ossos}")