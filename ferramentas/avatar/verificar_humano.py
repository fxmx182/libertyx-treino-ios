#!/usr/bin/env python3
"""Verificacao do .dae exportado (007h): Blender limpo, sem MPFB.

Importa App/Resources/Avatar.scnassets/humano-<sexo>.dae, conta malhas e
vertices, confere se as texturas foram achadas, gira upperarm01.L 90 graus e
compara um vertice do braco antes/depois (deve mexer), e renderiza
previas/avatar/importado-<sexo>.png (Workbench com textura).

Uso: ferramentas/blender.sh ferramentas/avatar/verificar_humano.py <sexo>
"""
import math
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
if AQUI not in sys.path:
    sys.path.insert(0, AQUI)

import bpy
from mathutils import Quaternion, Vector

from util_humanos import PREVIAS, RAIZ

PASTA = os.path.join(RAIZ, "App", "Resources", "Avatar.scnassets")


def conta():
    """(malhas, vertices) da cena importada."""
    malhas = [obj for obj in bpy.data.objects if obj.type == "MESH"]
    return malhas, sum(len(obj.data.vertices) for obj in malhas)


def texturas():
    """(achadas, faltando) das imagens da cena importada."""
    achadas, faltando = 0, []
    for imagem in bpy.data.images:
        caminho = bpy.path.abspath(imagem.filepath)
        if imagem.packed_file or os.path.exists(caminho):
            achadas += 1
        else:
            faltando.append(f"{imagem.name}({imagem.filepath})")
    return achadas, faltando


def braco_mexe(rig):
    """Gira upperarm01.L 90 graus e mede o deslocamento de um vertice do braco."""
    malha = next(obj for obj in bpy.data.objects
                 if obj.type == "MESH" and "upperarm01.L" in obj.vertex_groups)
    indice = malha.vertex_groups["upperarm01.L"].index
    vertice = max(malha.data.vertices,
                  key=lambda vertice: next(
                      (grupo.weight for grupo in vertice.groups if grupo.group == indice),
                      0.0))
    antes = malha.matrix_world @ vertice.co
    print(f"  imagens importadas: {[im.name for im in bpy.data.images]}")
    rig.pose.bones["upperarm01.L"].rotation_mode = "QUATERNION"
    rig.pose.bones["upperarm01.L"].rotation_quaternion = Quaternion((0.0, 0.0, 1.0),
                                                                    math.pi / 2)
    bpy.context.view_layer.update()
    aval = malha.evaluated_get(bpy.context.evaluated_depsgraph_get())
    depois = malha.matrix_world @ aval.data.vertices[vertice.index].co
    return (depois - antes).length, malha.name


def renderiza():
    """Workbench com textura, camera de frente no corpo."""
    cena = bpy.context.scene
    cena.render.engine = "BLENDER_WORKBENCH"
    cena.render.resolution_x = cena.render.resolution_y = 512
    cena.render.resolution_percentage = 100
    cena.display.shading.color_type = "TEXTURE"
    dados = bpy.data.cameras.new("cam")
    dados.type = "ORTHO"
    dados.ortho_scale = 2.0
    camera = bpy.data.objects.new("cam", dados)
    camera.location = (0.0, -4.0, 0.9)
    camera.rotation_euler = (math.pi / 2, 0.0, 0.0)
    cena.collection.objects.link(camera)
    cena.camera = camera
    os.makedirs(PREVIAS, exist_ok=True)


def main():
    argumento = sys.argv[sys.argv.index("--") + 1]
    bpy.ops.wm.read_homefile(use_empty=True)
    bpy.ops.wm.collada_import(filepath=os.path.join(PASTA, f"humano-{argumento}.dae"))
    malhas, vertices = conta()
    achadas, faltando = texturas()
    rig = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
    mexeu, malha = braco_mexe(rig)
    print(f"VERIFICACAO {argumento}: malhas={len(malhas)} vertices={vertices} "
          f"ossos={len(rig.data.bones)} texturas={achadas} faltando={faltando}")
    print(f"  BRACO upperarm01.L 90deg: vertice de {malha} mexeu {mexeu:.4f} m "
          f"{'OK' if mexeu > 0.05 else 'FORA'}")
    renderiza()
    saida = os.path.join(PREVIAS, f"importado-{argumento}.png")
    bpy.context.scene.render.filepath = saida
    bpy.ops.render.render(write_still=True)
    print(f"  PNG {saida}")


main()