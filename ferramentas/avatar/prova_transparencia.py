#!/usr/bin/env python3
"""Sonda da 007h3: o que faz o exporter Collada gravar <transparent>.

Cena minima (um cubo com a textura do ponytail) exportada com variacoes da
ligacao ao Alpha do Principled; conta <transparent> no .dae de cada uma.

Uso: ferramentas/blender.sh ferramentas/avatar/prova_transparencia.py
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
if AQUI not in sys.path:
    sys.path.insert(0, AQUI)

import bpy

from util_humanos import CACHE, RAIZ

PNG = os.path.join(RAIZ, "App", "Resources", "Avatar.scnassets",
                   "texturas", "ponytail01_diffuse_1024.png")
DAE = os.path.join(CACHE, "prova-transparencia.dae")

VARIAÇÕES = ("alfa", "cor", "valor", "alfa-sem-blend")


def monta(ligacao):
    """Cubo com a textura; a ligacao muda o que vai para o Alpha do BSDF."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.mesh.primitive_cube_add()
    obj = bpy.context.active_object
    material = bpy.data.materials.new("prova")
    obj.data.materials.append(material)
    material.use_nodes = True
    arvore = material.node_tree
    bsdf = next(no for no in arvore.nodes if no.type == "BSDF_PRINCIPLED")
    no = arvore.nodes.new("ShaderNodeTexImage")
    no.image = bpy.data.images.load(PNG)
    arvore.links.new(no.outputs["Color"], bsdf.inputs["Base Color"])
    if ligacao == "alfa":
        arvore.links.new(no.outputs["Alpha"], bsdf.inputs["Alpha"])
    elif ligacao == "cor":
        arvore.links.new(no.outputs["Color"], bsdf.inputs["Alpha"])
    elif ligacao == "valor":
        bsdf.inputs["Alpha"].default_value = 0.5
    if ligacao != "alfa-sem-blend":
        for nome, valor in (("surface_render_method", "BLENDED"), ("blend_method", "BLEND")):
            try:
                setattr(material, nome, valor)
            except (AttributeError, TypeError) as erro:
                print(f"  {nome} = {valor} falhou ({erro})")
    print(f"  estado: surface_render_method={getattr(material, 'surface_render_method', '-')} "
          f"blend_method={getattr(material, 'blend_method', '-')} "
          f"alpha_ligado={any(l.to_socket.name == 'Alpha' for l in arvore.links)}")


def exporta(ligacao):
    caminho = DAE if ligacao == VARIAÇÕES[0] else DAE.replace(".dae", f"-{ligacao}.dae")
    bpy.ops.wm.collada_export(filepath=caminho, selected=True,
                              include_animations=False, deform_bones_only=True,
                              use_texture_copies=False)
    with open(caminho, encoding="utf-8", errors="replace") as arquivo:
        xml = arquivo.read()
    print(f"PROVA {ligacao}: transparent={xml.count('<transparent')} "
          f"alpha={xml.count('alpha')} em {os.path.basename(caminho)}")


for ligacao in VARIAÇÕES:
    monta(ligacao)
    exporta(ligacao)