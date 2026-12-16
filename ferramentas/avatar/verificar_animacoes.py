#!/usr/bin/env python3
"""Confere os 16 JSON de animacao contra o modelo NOVO (007h3).

Le App/Resources/Animacoes/anim-<id>-<sexo>.json, refaz as matrizes locais de
cada osso e reconstrui a cadeia usando o repouso do modelo exportado
(Avatar.scnassets/humano-<sexo>.dae, o .dae da 007h3), e compara com a pose do
.blend de origem no quadro do meio (<= 1 cm). Nao regera nada: so confere.

Tambem conta osso do JSON que nao existe no modelo novo — se o rig tivesse
mudado, apareceria aqui.

Uso: ferramentas/blender.sh ferramentas/avatar/verificar_animacoes.py
"""
import json
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
if AQUI not in sys.path:
    sys.path.insert(0, AQUI)

import bpy
from mathutils import Matrix, Quaternion, Vector

from anim_json import ossos_de, reconstrui
from util_humanos import CACHE, RAIZ

LIMITE = 0.01   # 1 cm (pedido da 007h2)
DETALHES = 3    # quantos ossos worst-case imprimir por par
ANIMACOES = os.path.join(RAIZ, "App", "Resources", "Animacoes")
MODELO = os.path.join(RAIZ, "App", "Resources", "Avatar.scnassets")
PULSO = ("wrist.L", "foot.L")


def matriz_de(t, q):
    """A matriz local que o JSON guarda: translacao + quaternion (5 casas)."""
    return Matrix.Translation(Vector(t)) @ Quaternion(q).to_matrix().to_4x4()


def locais_do_json(item, quadros):
    """[Matrix] local por quadro; constante vale a mesma em todo o quadro."""
    todas = [matriz_de(t, q) for t, q in zip(item["t"], item["q"])]
    return todas if not item["constante"] else [todas[0]] * quadros


def pose_do_blend(rig):
    """A pose AVALIADA do rig no quadro atual: (locais, mundos).

    Le do rig avaliado pelo depsgraph, nao do rig original: o `frame_set` marca
    a cena para avaliacao e, sem isso, alguns ossos devolvem matriz suja (ja vi
    `pior=inf` e `foot.L=8191` ao ler do rig original, de forma irregular entre
    pares). `locais` e pai.invertida @ osso, igual ao gerador dos JSON.
    """
    depsgraph = bpy.context.evaluated_depsgraph_get()
    locais, mundos = {}, {}
    for osso in rig.evaluated_get(depsgraph).pose.bones:
        anterior = osso.parent.matrix if osso.parent else Matrix.Identity(4)
        locais[osso.name] = anterior.inverted() @ osso.matrix
        mundos[osso.name] = osso.matrix.translation
    return locais, mundos


def confere(identidade, sexo):
    """(pior erro, ossos fora do limite, bones faltando no modelo) de um par."""
    caminho = os.path.join(ANIMACOES, f"anim-{identidade}-{sexo}.json")
    with open(caminho) as arquivo:
        dados = json.load(arquivo)
    bpy.ops.wm.open_mainfile(filepath=os.path.join(CACHE, f"anim-{identidade}-{sexo}.blend"))
    meio = dados["quadros"] // 2  # indice 0-based do quadro do meio
    bpy.context.scene.frame_set(meio + 1)
    bpy.context.view_layer.update()
    rig = next(obj for obj in bpy.data.objects if obj.type == "ARMATURE")
    print(f"    cena objetos={len(bpy.data.objects)} rig={rig.name} ossos={len(rig.data.bones)} "
          f"quadro={bpy.context.scene.frame_current}")
    real, mundo_real = pose_do_blend(rig)
    bpy.ops.wm.read_homefile(use_empty=True)

    cadeia = ossos_de(os.path.join(MODELO, f"humano-{sexo}.dae"))
    nomes = {nome for _, nome, _, _ in cadeia}
    locais = {item["nome"]: locais_do_json(item, dados["quadros"]) for item in dados["ossos"]}
    faltando = sorted(set(locais) - nomes)
    mundo = reconstrui(cadeia, locais, meio)
    erros = {nome: (matriz.translation - mundo_real[nome]).length
             for nome, matriz in mundo.items() if nome in mundo_real}
    pior = max(erros.items(), key=lambda par: par[1]) if erros else ("-", 0.0)
    fora = sum(1 for erro in erros.values() if erro > LIMITE)
    pulso = {nome: round(erros.get(nome, 0.0), 4) for nome in PULSO}
    print(f"JSON {identidade}/{sexo}: ossos={len(locais)} quadros={dados['quadros']} "
          f"meio={meio} confere={len(erros)}/{len(cadeia)} pior={pior[1]:.4f} ({pior[0]}) "
          f"fora_de_{LIMITE}={fora} pulso={pulso} fora_do_modelo={faltando} "
          f"{'OK' if fora == 0 and not faltando else 'FORA'}")
    for nome, _ in sorted(erros.items(), key=lambda par: -par[1])[:DETALHES]:
        do_blend = real[nome]
        do_json = locais.get(nome, [None] * dados["quadros"])[meio]
        if do_json is None:
            print(f"    {nome}: no JSON (fica no repouso do modelo), "
                  f"blend t={[round(v, 4) for v in do_blend.translation]}")
            continue
        print(f"    {nome}: json t={[round(v, 4) for v in do_json.translation]} "
              f"blend t={[round(v, 4) for v in do_blend.translation]} "
              f"giro={do_json.to_quaternion().rotation_difference(do_blend.to_quaternion()).angle:.4f}")


identidades = sorted(arquivo[:-len(".json")]
                     for arquivo in os.listdir(os.path.join(RAIZ, "Dados", "exercicios"))
                     if arquivo.endswith(".json"))
argumentos = sys.argv[sys.argv.index("--") + 1:]
pares = ([(argumentos[0], argumentos[1])] if len(argumentos) == 2
         else [(identidade, sexo) for identidade in identidades for sexo in ("homem", "mulher")])
for identidade, sexo in pares:
    confere(identidade, sexo)