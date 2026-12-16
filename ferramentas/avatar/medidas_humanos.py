# Medidas-alvo dos humanos (tarefa 007d): alvos do MakeHuman e como medilos.
# So roda dentro do Blender (ferramentas/blender.sh).
import os

import bpy
from bl_ext.user_default.mpfb.entities.rig import Rig
from bl_ext.user_default.mpfb.services.targetservice import TargetService as T
from mathutils import Vector

from util_humanos import ALTURA_ALVO, RAIZ, limites_com_alvos

MPFB = os.path.join(RAIZ, "externos", "home", ".config", "blender", "4.2",
                    "extensions", "user_default", "mpfb", "data")
ALVOS = os.path.join(MPFB, "targets")
RIG_PADRAO = os.path.join(MPFB, "rigs", "standard", "rig.default.json")
TOLERANCIA = 0.001  # metros: aceita so isso de erro em cada medida
TOLERANCIA_TRONCO = 0.015  # a tarefa 007e pede so isso para o tronco


def tolera(nome):
    """A tolerancia (m) de cada medida."""
    return TOLERANCIA_TRONCO if nome == "tronco" else TOLERANCIA


# (medida, pasta dos alvos, nome do alvo sem o sufixo, alvo em m, ossos)
# A distancia vai da CABECA do primeiro osso ate a cabeca do ultimo (ou a
# MEDIA das cabecas quando ha mais de um depois do primeiro, como a linha dos
# ombros no tronco). A ordem importa: as pernas e o tronco mudam a escala.
MEDIDAS = (
    ("coxa-joelho", "legs", "measure-upperleg-height", 0.42, ("upperleg01.L", "lowerleg01.L")),
    ("joelho-tornozelo", "legs", "measure-lowerleg-height", 0.40, ("lowerleg01.L", "foot.L")),
    ("ombro-cotovelo", "arms", "measure-upperarm-length", 0.29, ("upperarm01.L", "lowerarm01.L")),
    ("cotovelo-punho", "arms", "measure-lowerarm-length", 0.26, ("lowerarm01.L", "wrist.L")),
    ("tronco", "torso", "torso-scale-vert", 0.49, ("root", ("upperarm01.L", "upperarm01.R"))),
)


def caminho(pasta, nome, sufixo):
    return os.path.join(ALVOS, pasta, f"{nome}-{sufixo}.target.gz")


def carrega_alvos(corpo):
    """Cria os shape keys (incr e decr de cada medida), todos com peso 0."""
    pares = {}
    for nome, pasta, alvo, _, _ in MEDIDAS:
        pares[nome] = {s: T.load_target(corpo, caminho(pasta, alvo, s), weight=0.0)
                       for s in ("incr", "decr")}
    return pares


def aplica(corpo, pares, pesos):
    """Poe os pesos: `pesos` = {medida: (sufixo, peso)}, o outro sufixo va a 0."""
    for nome, par in pares.items():
        sufixo, peso = pesos.get(nome, ("incr", 0.0))
        for outro, key in par.items():
            key.value = peso if outro == sufixo else 0.0


def escala_do_corpo(corpo):
    """(escala, z_min) para o corpo ficar com ALTURA_ALVO, como em ajustar_rig.

    Usa a malha com os alvos aplicados (a que aparece na tela), nao a base.
    """
    minimo, maximo = limites_com_alvos(corpo)
    return ALTURA_ALVO / (maximo - minimo), minimo


def mede_tudo(rig):
    """{medida: metros} entre as cabecas dos ossos, no mundo (com a escala).
    Com varios ossos de chegada (tronco: a linha dos ombros), usa a MEDIA."""
    matriz = rig.matrix_world
    resultado = {}
    for nome, _, _, _, (de, para) in MEDIDAS:
        cabeca_de = matriz @ rig.pose.bones[de].matrix
        ossos = [para] if isinstance(para, str) else list(para)
        cabecas = [matriz @ rig.pose.bones[o].matrix for o in ossos]
        media = sum((c.translation for c in cabecas), Vector()) / len(cabecas)
        resultado[nome] = (media - cabeca_de.translation).length
    return resultado


def apaga_rig(rig):
    dados = rig.data
    bpy.data.objects.remove(rig)
    if dados.users == 0:
        bpy.data.armatures.remove(dados)


def mede(corpo, pares, pesos):
    """Aplica os pesos, monta um rig temporario, escala e mede as 4 medidas."""
    aplica(corpo, pares, pesos)
    rig = Rig.from_json_file_and_basemesh(RIG_PADRAO, corpo)
    rig = rig.create_armature_and_fit_to_basemesh(add_modifier=False)
    escala, minimo = escala_do_corpo(corpo)
    rig.scale = (escala, escala, escala)
    rig.location.z = -escala * minimo
    bpy.context.view_layer.update()
    resultado = mede_tudo(rig)
    apaga_rig(rig)
    return resultado


def imprime(titulo, valores, pesos=None):
    print(titulo)
    for nome, _, _, alvo, _ in MEDIDAS:
        valor = valores[nome]
        marca = "ok" if abs(valor - alvo) <= tolera(nome) else "FORA"
        peso = "" if not pesos or nome not in pesos else f" peso={pesos[nome][1]:+.3f}{pesos[nome][0]}"
        print(f"  {nome:16s} alvo={alvo:.3f} medido={valor:.4f}{peso} {marca}")