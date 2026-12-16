#!/usr/bin/env python3
"""Confere a navegacao do XML do .dae (ajuda do conserto da transparencia)."""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
if AQUI not in sys.path:
    sys.path.insert(0, AQUI)

import xml.etree.ElementTree as ElementTree

from dae_transparencia import NS, arvores_de_textura, tem_alfa
from util_humanos import RAIZ

caminho = os.path.join(RAIZ, "App", "Resources", "Avatar.scnassets", "humano-mulher.dae")
raiz = ElementTree.parse(caminho).getroot()
print(f"raiz={raiz.tag} efeitos={len(list(raiz.iter(f'{NS}effect')))}")
for effect in raiz.iter(f"{NS}effect"):
    comum = effect.find(f"{NS}profile_COMMON")
    tecnica = effect.find(f"{NS}profile_COMMON/{NS}technique")
    print(f"  {effect.get('id')} comum={comum is not None} tecnica={tecnica is not None} "
          f"filhos={[filho.tag.split('}')[1] for filho in (comum or [])]}")
print(arvores_de_textura(raiz))
print({chave: tem_alfa(valor) for chave, valor in arvores_de_textura(raiz).items()})