#!/usr/bin/env python3
"""Exporta o humano para o app (007h): .dae + texturas em Avatar.scnassets.

Abre .cache-avatar/humano-<sexo>.blend, grava nos vertices a mistura dos shape
keys (007h3), apaga a geometria auxiliar do MPFB e todo modificador que nao seja
Armature, copia as texturas reduzidas (<= 1024) para
App/Resources/Avatar.scnassets/texturas/ (nomes sem espaco), liga a textura ao
Base Color e ao Alpha (007h3) e exporta Collada (rig + malhas, skin preservado,
sem animacao, so ossos que deformam).

Uso: ferramentas/blender.sh ferramentas/avatar/exportar_humano.py <sexo>
"""
import os
import re
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
if AQUI not in sys.path:
    sys.path.insert(0, AQUI)

import bpy

from dae_transparencia import poe_transparencia, tem_alfa
from limpa_geometria import GRUPO_CORPO, apaga_helpers, limpa_modificadores, limpa_vertices
from util_humanos import CACHE, RAIZ, caixa, pontos_com_alvos

TEX = 1024  # limite de lado das texturas (pedido da tarefa)
PASTA_ASSETS = os.path.join(RAIZ, "App", "Resources", "Avatar.scnassets")


def texto(ponto):
    """(x, y, z) em 4 casas, para as linhas de conferencia."""
    return f"({ponto[0]:.4f},{ponto[1]:.4f},{ponto[2]:.4f})"


def pura_formas(objetos):
    """Grava nos vertices a mistura dos shape keys (007h3).

    O Collada nao exporta shape key: sem isso sai a malha BASE, enquanto o rig
    e as roupas foram ajustados ao corpo modificado (rosto no peito, cabelo e
    olhos flutuando). `TargetService.bake_targets` poe a mistura como base e
    apaga as keys. Roda ANTES de apagar vertices.
    """
    from bl_ext.user_default.mpfb.services.targetservice import TargetService as T
    for obj in objetos:
        if obj.data.shape_keys is None or not obj.data.vertices:
            continue  # malha sem key, ou vazia (sobra da limpeza de helpers)
        antes = caixa(ponto for _, ponto in pontos_com_alvos(obj))
        keys = len(obj.data.shape_keys.key_blocks)
        T.bake_targets(obj)
        depois = caixa(ponto for _, ponto in pontos_com_alvos(obj))
        pior = max(abs(antes[1][eixo] - depois[1][eixo]) for eixo in range(3))
        print(f"FORMAS {obj.name}: keys={keys} antes={texto(antes[0])}..{texto(antes[1])} "
              f"depois={texto(depois[0])}..{texto(depois[1])} pior={pior:.4f} m")


def imprime_forma(corpo):
    """Referencia para a verificacao: vertices e caixa do corpo que vai ao .dae."""
    minimo, maximo = caixa(ponto for _, ponto in pontos_com_alvos(corpo))
    print(f"FORMA-CORPO {corpo.name}: vertices={len(corpo.data.vertices)} "
          f"caixa={texto(minimo)}..{texto(maximo)}")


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


def caminho_da_imagem(imagem):
    """O PNG ja gravado em texturas/ (o que vai para o .dae)."""
    return getattr(imagem, "filepath_raw", "") or bpy.path.abspath(imagem.filepath)


def liga_textura(objetos):
    """A 1a imagem vai ao Base Color e, se tem alfa, tambem ao Alpha.

    O exporter Collada novo do Blender 4.2 (C++) so grava no .dae a imagem
    ligada ao Base Color (medido em prova_dae.py: 1 sem ligacao, 6 com); o
    <transparent> do .dae sai do Alpha com o material em blend.
    """
    for obj in objetos:
        for material in obj.data.materials:
            arvore = material.node_tree if material else None
            if arvore is None:
                continue
            bsdf = next((no for no in arvore.nodes if no.type == "BSDF_PRINCIPLED"), None)
            difusa = next((no for no in arvore.nodes
                            if no.type == "TEX_IMAGE" and no.image), None)
            if bsdf is None or difusa is None:
                continue
            arvore.links.new(difusa.outputs["Color"], bsdf.inputs["Base Color"])
            if tem_alfa(caminho_da_imagem(difusa.image)):
                arvore.links.new(difusa.outputs["Alpha"], bsdf.inputs["Alpha"])
                for nome, valor in (("surface_render_method", "BLENDED"),
                                    ("blend_method", "BLEND")):
                    try:
                        setattr(material, nome, valor)
                    except (AttributeError, TypeError) as erro:
                        print(f"  {nome} nao aceitou {valor} ({erro})")
                print(f"ALFA {material.name} ({difusa.image.name}) "
                      f"render={getattr(material, 'surface_render_method', '-')} "
                      f"blend={getattr(material, 'blend_method', '-')}")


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
    print(f"DAE {caminho} OSSOS={len(rig.data.bones)} "
          f"TRANSPARENCIA={poe_transparencia(caminho)} effect(s)")


def corpo_de(objetos):
    """A malha do corpo: a que tem o grupo `body` (o `Human` do MPFB)."""
    corpo = next((obj for obj in objetos
                  if any(g.name == GRUPO_CORPO for g in obj.vertex_groups)), None)
    if corpo is None:
        raise SystemExit("nenhuma malha com o grupo 'body'")
    return corpo


def main():
    argumentos = sys.argv[sys.argv.index("--") + 1:]
    sexo = argumentos[0]
    bpy.ops.wm.open_mainfile(filepath=os.path.join(CACHE, f"humano-{sexo}.blend"))
    apaga_helpers()
    objetos = [obj for obj in bpy.data.objects if obj.type == "MESH"]
    pura_formas(objetos)
    limpa_vertices(corpo_de(objetos))
    limpa_modificadores()
    objetos = [obj for obj in bpy.data.objects if obj.type == "MESH"]
    rig = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
    rig["sexo"] = sexo
    exporta_texturas(imagens_usadas(objetos))
    liga_textura(objetos)
    imprime_forma(corpo_de(objetos))
    exporta_dae(rig, objetos)


main()