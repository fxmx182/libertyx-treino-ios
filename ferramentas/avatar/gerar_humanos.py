#!/usr/bin/env python3
"""Gera um corpo humano do MPFB e salva em .cache-avatar/humano-<sexo>.blend.

Uso: ferramentas/blender.sh ferramentas/avatar/gerar_humanos.py mulher
     ferramentas/blender.sh ferramentas/avatar/gerar_humanos.py homem
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
if AQUI not in sys.path:
    sys.path.insert(0, AQUI)

import bpy
from bl_ext.user_default.mpfb.services.humanservice import HumanService as H
from bl_ext.user_default.mpfb.services.targetservice import TargetService as T

from util_humanos import (ALTURA_ALVO, CACHE, asset, ajustar_rig, depois_de,
                          fica_com_parte, limites_de_tudo, separa_em_partes,
                          z_maximo, z_minimo, centro_z)

# Cada corpo: genero (0 mulher, 1 homem), macro, pele, cabelo e roupas.
# Em "roupas", a 2a posicao dice qual parte da peca ficar ("todo", "cima", "baixo").
CORPOS = {
    "mulher": dict(genero=0.0, muscle=0.55, weight=0.48,
                   pele="young_caucasian_female", cabelo="ponytail01",
                   roupas=[("female_sportsuit01", "todo")]),
    "homem": dict(genero=1.0, muscle=0.72, weight=0.55,
                  pele="young_caucasian_male", cabelo="short02",
                  roupas=[("male_casualsuit06", "cima"), ("female_sportsuit01", "baixo")]),
}


def criar_macro(info):
    macro = T.get_default_macro_info_dict()
    macro["gender"] = info["genero"]
    macro["muscle"] = info["muscle"]
    macro["weight"] = info["weight"]
    return macro


def pega_rig(retorno):
    """O armature do rig: o que add_builtin_rig devolve, ou o da cena."""
    if retorno is not None and getattr(retorno, "type", "") == "ARMATURE":
        return retorno
    for obj in bpy.data.objects:
        if obj.type == "ARMATURE":
            return obj
    raise RuntimeError("nenhum armature na cena")


def monta(sexo):
    """Corpo + rig + pele + olhos + sobrancelhas + cabelo + roupas."""
    info = CORPOS[sexo]
    corpo, _ = depois_de(H.create_human, macro_detail_dict=criar_macro(info))
    rig, _ = depois_de(H.add_builtin_rig, corpo, "default")
    rig = pega_rig(rig)

    H.set_character_skin(asset("skins", info["pele"]), corpo, skin_type="GAMEENGINE")
    H.add_mhclo_asset(asset("eyes", "high-poly"), corpo, asset_type="Eyes")
    H.add_mhclo_asset(asset("eyebrows", "eyebrow001"), corpo, asset_type="Eyebrows")
    H.add_mhclo_asset(asset("hair", info["cabelo"]), corpo, asset_type="Hair")
    H.add_mhclo_asset(asset("clothes", "shoes02"), corpo, asset_type="Clothes")
    monta_roupas(corpo, info)
    return corpo, rig


def monta_roupas(corpo, info):
    """Carrega as roupas; "cima"/"baixo" separa a peca em partes soltas."""
    for nome, parte in info["roupas"]:
        _, novos = depois_de(H.add_mhclo_asset, asset("clothes", nome),
                             corpo, asset_type="Clothes")
        for obj in [n for n in novos if n.type == "MESH"]:
            if parte == "todo":
                print(f"  roupa {nome}: inteira ({obj.name})")
                continue
            partes = separa_em_partes(obj)
            guarda = fica_com_parte(partes, mais_alto=parte == "cima")
            print(f"  roupa {nome}: {len(partes)} parte(s), ficou a "
                  f"{'de cima' if parte == 'cima' else 'de baixo'} "
                  f"({guarda.name}, z medio {centro_z(guarda):.2f})")


def imprimir(rig, corpo, escala):
    print(f"OSSOS ({len(rig.data.bones)}): " + " ".join(b.name for b in rig.data.bones))
    limites = limites_de_tudo()
    for nome in sorted(limites):
        minimo, maximo = limites[nome]
        vertices = bpy.data.objects[nome].data.vertices
        print(f"  {nome}: vertices={len(vertices)} z=[{minimo:.4f}, {maximo:.4f}]")
    print(f"ESCALA={escala:.4f} CABECA_TOPO_Z={limites[corpo.name][1]:.4f} "
          f"CABELA_TOPO_Z={z_maximo(limites):.4f} PE_Z={z_minimo(limites):.4f}")


def salvar(sexo):
    os.makedirs(CACHE, exist_ok=True)
    caminho = os.path.join(CACHE, f"humano-{sexo}.blend")
    bpy.ops.wm.save_as_mainfile(filepath=caminho)
    print("SALVO", caminho)


def main():
    sexo = sys.argv[sys.argv.index("--") + 1]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    corpo, rig = monta(sexo)
    imprimir(rig, corpo, ajustar_rig(rig, corpo))
    salvar(sexo)


main()