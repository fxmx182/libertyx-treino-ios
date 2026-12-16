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
TOLERANCIA_TRONCO = 0.01  # a tarefa 007e3 pede +-0,01 para o tronco


def tolera(nome):
    """A tolerancia (m) de cada medida."""
    return TOLERANCIA_TRONCO if nome == "tronco" else TOLERANCIA


# Ponto NOVO do quadril (007e2): meio das articulacoes + 0,05 m para cima.
# A cabeca do `root` fica ~8 cm atras das articulacoes e nao serve de origem.
QUADRIL = "quadril"
QUADRIL_SUBIDA = 0.05

# (medida, pasta dos alvos, nome do alvo sem o sufixo, alvo em m, ossos, forma)
# A distancia vai da CABECA do primeiro osso ate a cabeca do ultimo (ou a
# MEDIA das cabecas quando ha mais de um depois do primeiro, como a linha dos
# ombros no tronco). `de` = QUADRIL mede do ponto novo das articulacoes.
# `forma`: "distancia" (reta entre as cabecas) ou "altura" (so o componente z,
# que e o que o Core ve quando o humano esta em pe).
MEDIDAS = (
    ("coxa-joelho", "legs", "measure-upperleg-height", 0.42,
     ("upperleg01.L", "lowerleg01.L"), "distancia"),
    ("joelho-tornozelo", "legs", "measure-lowerleg-height", 0.40,
     ("lowerleg01.L", "foot.L"), "distancia"),
    ("ombro-cotovelo", "arms", "measure-upperarm-length", 0.29,
     ("upperarm01.L", "lowerarm01.L"), "distancia"),
    ("cotovelo-punho", "arms", "measure-lowerarm-length", 0.26,
     ("lowerarm01.L", "wrist.L"), "distancia"),
    ("tronco", "torso", "torso-scale-vert", 0.49,
     (QUADRIL, ("upperarm01.L", "upperarm01.R")), "altura"),
)


def ponto_quadril(rig):
    """O ponto do quadril (mundo): meio das cabecas de upperleg01.L/.R + 0,05 m.

    E o MESMO ponto que `medir_proporcoes.py` grava no `quadril` do Core
    (tarefa 007e2), para a busca de pesos medir de onde o Core de fato comecou.
    """
    matriz = rig.matrix_world
    cabecas = [(matriz @ rig.pose.bones[nome + sufixo].matrix).translation
               for nome, sufixo in (("upperleg01", ".L"), ("upperleg01", ".R"))]
    medio = sum(cabecas, Vector()) / 2
    medio.z += QUADRIL_SUBIDA
    return medio


def caminho(pasta, nome, sufixo):
    return os.path.join(ALVOS, pasta, f"{nome}-{sufixo}.target.gz")


def par_de(corpo, pasta, alvo):
    """O par (incr/decr) de shape keys de um alvo de medida, com peso 0."""
    return {s: T.load_target(corpo, caminho(pasta, alvo, s), weight=0.0)
            for s in ("incr", "decr")}


def carrega_alvos(corpo, com_pescoco=False):
    """Cria os shape keys (incr e decr de cada medida), todos com peso 0.

    `com_pescoco` leva tambem o par do pescoco (`neck/measure-neck-height`), a
    rede de secours quando o `torso-scale-vert` bate em 1 e ainda falta tronco
    (tarefa 007e3). Nao e uma medida-alvo: so um peso que encurta o pescoco.
    """
    pares = {nome: par_de(corpo, pasta, alvo) for nome, pasta, alvo, _, _, _ in MEDIDAS}
    if com_pescoco:
        pares["pescoco"] = par_de(corpo, "neck", "measure-neck-height")
    return pares


def alvo_de(nome):
    """O alvo (em m) de uma medida."""
    return next(m[3] for m in MEDIDAS if m[0] == nome)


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
    """{medida: metros} no mundo (com a escala), na forma de cada medida.

    Com varios ossos de chegada (tronco: a linha dos ombros), usa a MEDIA;
    com `de` = QUADRIL, usa o ponto novo das articulacoes; com "altura", so o
    componente z (o que o Core ve com o humano em pe).
    """
    matriz = rig.matrix_world
    resultado = {}
    for nome, _, _, _, (de, para), forma in MEDIDAS:
        origem = (ponto_quadril(rig) if de == QUADRIL
                  else (matriz @ rig.pose.bones[de].matrix).translation)
        ossos = [para] if isinstance(para, str) else list(para)
        cabecas = [matriz @ rig.pose.bones[o].matrix for o in ossos]
        media = sum((c.translation for c in cabecas), Vector()) / len(cabecas)
        resultado[nome] = abs(media.z - origem.z) if forma == "altura" else (media - origem).length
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
    for nome, _, _, alvo, _, _ in MEDIDAS:
        valor = valores[nome]
        marca = "ok" if abs(valor - alvo) <= tolera(nome) else "FORA"
        peso = "" if not pesos or nome not in pesos else f" peso={pesos[nome][1]:+.3f}{pesos[nome][0]}"
        print(f"  {nome:16s} alvo={alvo:.3f} medido={valor:.4f}{peso} {marca}")