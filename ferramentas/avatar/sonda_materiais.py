#!/usr/bin/env python3
"""Sonda: image dos nos TEX_IMAGE dos materiais do humano."""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
if AQUI not in sys.path:
    sys.path.insert(0, AQUI)

import bpy

from util_humanos import CACHE

argumentos = sys.argv[sys.argv.index("--") + 1:]
bpy.ops.wm.open_mainfile(filepath=os.path.join(CACHE, f"humano-{argumentos[0]}.blend"))
for material in bpy.data.materials:
    arvore = material.node_tree
    if arvore is None:
        continue
    for no in arvore.nodes:
        if no.type == "TEX_IMAGE":
            ligacoes = [(l.from_node.name, l.from_socket.name, l.to_node.name,
                         l.to_socket.name) for l in arvore.links if l.to_node == no]
            print(f"NO {material.name}.{no.name} image={no.image.name if no.image else None} "
                  f"links={ligacoes}")