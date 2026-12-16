#!/usr/bin/env python3
"""Sonda: operadores collada disponíveis no Blender 4.2."""
import bpy

for modulo in ("wm", "export_scene", "import_scene"):
    ops = getattr(bpy.ops, modulo)
    nomes = [nome for nome in dir(ops) if "collada" in nome.lower()]
    print(f"OPS {modulo} collada={nomes}")
import addon_utils
print("ADDONS collada:", [m.__name__ for m in addon_utils.modules()
                          if "collada" in m.__name__.lower()])