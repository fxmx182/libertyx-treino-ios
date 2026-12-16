#!/usr/bin/env python3
"""Prova da 007h: o exporter leva as imagens ligadas ao Base Color?"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
if AQUI not in sys.path:
    sys.path.insert(0, AQUI)

import bpy

from util_humanos import CACHE

argumentos = sys.argv[sys.argv.index("--") + 1:]
bpy.ops.wm.open_mainfile(filepath=os.path.join(CACHE, f"humano-{argumentos[0]}.blend"))
rig = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
objetos = [obj for obj in bpy.data.objects if obj.type == "MESH"]
for material in bpy.data.materials:
    arvore = material.node_tree
    if arvore is None:
        continue
    bsdf = next(no for no in arvore.nodes if no.type == "BSDF_PRINCIPLED")
    imagens = [no for no in arvore.nodes if no.type == "TEX_IMAGE" and no.image]
    if imagens:
        arvore.links.new(imagens[0].outputs["Color"], bsdf.inputs["Base Color"])
        normal = next((no for no in imagens if "normal" in no.name.lower()), None)
        if normal:
            mapa = arvore.nodes.new("ShaderNodeNormalMap")
            arvore.links.new(normal.outputs["Color"], mapa.inputs["Color"])
            arvore.links.new(mapa.outputs["Normal"], bsdf.inputs["Normal"])
bpy.ops.object.select_all(action="DESELECT")
for obj in [rig] + objetos:
    obj.select_set(True)
caminho = "/tmp/prova-mulher.dae"
bpy.ops.wm.collada_export(filepath=caminho, selected=True,
                          include_animations=False, deform_bones_only=True)
with open(caminho) as arquivo:
    conteudo = arquivo.read()
print(f"IMAGENS no dae: {conteudo.count('<image ')}")