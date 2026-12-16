#!/usr/bin/env python3
"""Exporta o humano para o app (007h): .dae + texturas em Avatar.scnassets.

Abre .cache-avatar/humano-<sexo>.blend, apaga a geometria auxiliar do MPFB e
todo modificador que nao seja Armature, copia as texturas reduzidas (<= 1024)
para App/Resources/Avatar.scnassets/texturas/ (nomes sem espaco) com os
materiais apontando por caminho RELATIVO, e exporta Collada (rig + malhas,
skin preservado, sem animacao, so ossos que deformam).

Uso: ferramentas/blender.sh ferramentas/avatar/exportar_humano.py <sexo>
"""
import os
import re
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
if AQUI not in sys.path:
    sys.path.insert(0, AQUI)

import bpy

from util_humanos import CACHE, RAIZ

TEX = 1024  # limite de lado das texturas (pedido da tarefa)
PASTA_ASSETS = os.path.join(RAIZ, "App", "Resources", "Avatar.scnassets")


def apaga_helpers():
    """A geometria auxiliar do MPFB (que os MASK escondem no Blender)."""
    try:
        bpy.ops.mpfb.delete_helpers()
        print("HELPERS bpy.ops.mpfb.delete_helpers executado")
    except Exception as erro:  # noqa: BLE001 - fallback abaixo
        print(f"HELPERS op falhou ({erro}); procurando objetos sueltos")
    for obj in list(bpy.data.objects):
        if obj.type != "MESH" or any(m.type == "ARMATURE" for m in obj.modifiers):
            continue
        if not obj.parent or obj.parent.type != "ARMATURE":
            bpy.data.objects.remove(obj)
            print(f"HELPERS apagado {obj.name}")


def limpa_modificadores():
    """Só o Armature fica: MASK e SUBSURF vao fora (o dae nao leva modifier)."""
    for obj in bpy.data.objects:
        for modificador in list(obj.modifiers):
            if modificador.type != "ARMATURE":
                obj.modifiers.remove(modificador)


def imagens_usadas(objetos):
    """{imagem: [no, material]} de cada TEXT_IMAGE dos materiais das malhas."""
    pares = []
    for obj in objetos:
        for material in obj.data.materials:
            arvore = material.node_tree if material else None
            if arvore is None:
                continue
            for no in arvore.nodes:
                if no.type == "TEX_IMAGE" and no.image is not None:
                    pares.append((no.image, no, material))
    return pares


def nome_seguro(nome):
    """Nome de arquivo sem espaco nem acento: <base>_1024.png."""
    base = re.sub(r"[^A-Za-z0-9._-]+", "_", os.path.splitext(nome)[0])
    return f"{base}_1024.png"


def exporta_texturas(pares):
    """Copia cada imagem usada para texturas/ reduzida e religa os nos."""
    pasta = os.path.join(PASTA_ASSETS, "texturas")
    os.makedirs(pasta, exist_ok=True)
    copiadas = {}
    for imagem, no, material in pares:
        if imagem.name in copiadas:
            no.image = copiadas[imagem.name]
            continue
        if max(imagem.size) > TEX:
            imagem.scale(TEX, TEX)
        caminho = os.path.join(pasta, nome_seguro(imagem.name))
        imagem.filepath_raw = caminho
        imagem.file_format = "PNG"
        imagem.save()
        copiadas[imagem.name] = imagem
        print(f"TEXTURA {imagem.name} -> {os.path.relpath(caminho, PASTA_ASSETS)}")
    return len(copiadas)


def liga_diffuse(objetos):
    """Cada material leva a 1a imagem ao Base Color do BSDF.

    O exporter Collada novo do Blender 4.2 (C++) so grava no .dae a imagem
    ligada ao Base Color (medido em prova_dae.py: 1 sem ligacao, 6 com).
    """
    for obj in objetos:
        for material in obj.data.materials:
            arvore = material.node_tree if material else None
            if arvore is None:
                continue
            bsdf = next((no for no in arvore.nodes if no.type == "BSDF_PRINCIPLED"), None)
            diffuse = next((no for no in arvore.nodes
                            if no.type == "TEX_IMAGE" and no.image), None)
            if bsdf and diffuse:
                arvore.links.new(diffuse.outputs["Color"], bsdf.inputs["Base Color"])


def exporta_dae(rig, objetos):
    """Collada com o rig, as malhas e o skin; sem animacao, so ossos deform."""
    caminho = os.path.join(PASTA_ASSETS, f"humano-{rig.get('sexo', 'x')}.dae")
    bpy.ops.object.select_all(action="DESELECT")
    for obj in [rig] + objetos:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = rig
    bpy.ops.wm.collada_export(filepath=caminho, selected=True,
                              include_animations=False, deform_bones_only=True,
                              use_texture_copies=False)
    print(f"DAE {caminho} OSSOS={len(rig.data.bones)}")


def main():
    argumentos = sys.argv[sys.argv.index("--") + 1:]
    sexo = argumentos[0]
    bpy.ops.wm.open_mainfile(filepath=os.path.join(CACHE, f"humano-{sexo}.blend"))
    apaga_helpers()
    limpa_modificadores()
    objetos = [obj for obj in bpy.data.objects if obj.type == "MESH"]
    rig = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
    rig["sexo"] = sexo
    exporta_texturas(imagens_usadas(objetos))
    liga_diffuse(objetos)
    exporta_dae(rig, objetos)


main()