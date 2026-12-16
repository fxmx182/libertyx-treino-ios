#!/usr/bin/env python3
"""Procura por bissecao o peso de cada alvo de medida (tarefa 007d). Nao salva nada.

Uso: ferramentas/blender.sh ferramentas/avatar/buscar_pesos.py mulher
     (imprime os pesos achados e as medidas antes/depois; so roda no Blender)
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
if AQUI not in sys.path:
    sys.path.insert(0, AQUI)

import bpy
from bl_ext.user_default.mpfb.services.humanservice import HumanService as H

from medidas_humanos import MEDIDAS, TOLERANCIA, carrega_alvos, mede, aplica
from util_humanos import ALTURA_ALVO, CORPOS, depois_de, limites, limites_com_alvos, macro_de

PASSOS = 12  # maximo de bissecoes por medida


def busca(corpo, pares, pesos, nome, alvo):
    """Bissecao do peso que por a medida perto do alvo.

    Devolve (sufixo, peso, completa, medida final). `incr` se falta, `decr` se
    sobra. Vai ate o fim dos passos e fica com o peso mais perto do alvo; se nem
    o peso 1 chega, para nele e marca `completa = False`.
    """
    atual = mede(corpo, pares, pesos)[nome]
    if abs(atual - alvo) <= TOLERANCIA:
        return "incr", 0.0, True, atual
    sufixo = "incr" if atual < alvo else "decr"
    pesos[nome] = (sufixo, 1.0)
    inteiro = mede(corpo, pares, pesos)[nome]
    if (inteiro - alvo) * (atual - alvo) > 0:  # peso 1 tambem falha: nada alcanca
        return sufixo, 1.0, False, inteiro
    melhor = (0.0, atual)
    baixo, alto = 0.0, 1.0  # baixo e o lado que falha; alto, o lado que passa
    for _ in range(PASSOS):
        meio = (baixo + alto) / 2.0
        pesos[nome] = (sufixo, meio)
        valor = mede(corpo, pares, pesos)[nome]
        if abs(valor - alvo) < abs(melhor[1] - alvo):
            melhor = (meio, valor)
        # o peso cresce a medida: `incr` aumenta, `decr` diminui
        falta = valor < alvo if sufixo == "incr" else valor > alvo
        baixo, alto = (meio, alto) if falta else (baixo, meio)
    peso, valor = melhor
    pesos[nome] = (sufixo, peso)
    return sufixo, peso, abs(valor - alvo) <= TOLERANCIA, valor


def imprime(titulo, valores, pesos=None):
    """Como a de medidas_humanos, mas com o titulo na mesma linha."""
    for nome, _, _, alvo, _ in MEDIDAS:
        valor = valores[nome]
        marca = "ok" if abs(valor - alvo) <= TOLERANCIA else "FORA"
        peso = "" if not pesos or nome not in pesos else f" peso={pesos[nome][1]:+.3f}{pesos[nome][0]}"
        print(f"{titulo:18s} {nome:16s} alvo={alvo:.3f} medido={valor:.4f}{peso} {marca}")


RODADAS = 5  # ate isso de vezes que a busca repete as medidas que ficaram fora


def main():
    sexo = sys.argv[sys.argv.index("--") + 1]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    corpo, _ = depois_de(H.create_human, macro_detail_dict=macro_de(CORPOS[sexo]))
    pares = carrega_alvos(corpo)
    pesos = {}

    imprime("ANTES (peso 0)", mede(corpo, pares, pesos))
    # Arrumar uma medida mexe nas outras (o rig reposiciona as juntas), entao a
    # busca repete as rodadas so com o que ainda esta fora da tolerancia.
    for rodada in range(1, RODADAS + 1):
        fora = [m for m in MEDIDAS
                if abs(mede(corpo, pares, pesos)[m[0]] - m[3]) > TOLERANCIA]
        if not fora:
            break
        print(f"RODADA {rodada}: {len(fora)} fora -> " + " ".join(m[0] for m in fora))
        for nome, _, _, alvo, _ in fora:
            sufixo, peso, completa, valor = busca(corpo, pares, pesos, nome, alvo)
            marca = "ok" if completa else "NAO CHEGOU (peso 1)"
            print(f"BUSCA {nome:16s} {sufixo} peso={peso:.4f} medida={valor:.4f} "
                  f"alvo={alvo:.3f} {marca}")

    valores = mede(corpo, pares, pesos)
    imprime("DEPOIS", valores, pesos)
    completa = all(abs(valores[m[0]] - m[3]) <= TOLERANCIA for m in MEDIDAS)
    print(f"COMPLETO={completa} rodadas={min(RODADAS, rodada)}")
    base = limites(corpo)
    forma_min, forma_max = limites_com_alvos(corpo)
    escala = ALTURA_ALVO / (forma_max - forma_min)  # a que o pipeline usa (ajustar_rig)
    print(f"ALTURA base={base[1] - base[0]:.4f} com os alvos={forma_max - forma_min:.4f} "
          f"escala={escala:.4f} corpo final={(forma_max - forma_min) * escala:.4f} m")
    dictico = {nome: (pesos[nome][0], round(pesos[nome][1], 3)) for nome in pesos}
    print(f'PESOS["{sexo}"] = {dictico}')


main()