#!/usr/bin/env python3
"""Sonda: camadas UV das malhas do humano."""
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
        uvs = [uv.name for uv in obj.data.uv_layers]
        print(f"UV {obj.name} layers={uvs} active={obj.data.uv_layers.active.name if obj.data.uv_layers.active else None}")