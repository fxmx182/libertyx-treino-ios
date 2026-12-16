#!/usr/bin/env python3
"""Sonda: o que o .dae de animacao realmente contem (tags e tempos)."""
import re

caminho = ("/DATA/Claudinho/LibertyX/treino-ios/App/Resources/Avatar.scnassets/"
           "anim-supino-reto-mulher.dae")
with open(caminho) as arquivo:
    conteudo = arquivo.read()

print(f"tamanho={len(conteudo)} bytes")
for tag in ("<animation ", "<sampler", "<channel", "<joint", "<node ",
             "pose_matrix", "skin ", "<controller"):
    print(f"{tag.strip()}={conteudo.count(tag)}")
alvos = re.findall(r'<channel[^>]*source="([^"]+)"[^>]*target="([^"]+)"', conteudo)
print(f"alvos={alvos[:12]}")
tempos = re.findall(r'<float_array id="[^"]*time[^"]*"[^>]*>([^<]+)</float_array>',
                    conteudo)
print(f"blocos de tempo={len(tempos)}")
for bloco in tempos[:2]:
    pontos = bloco.split()
    print(f"  tempo: n={len(pontos)} primeiro={pontos[0]} ultimo={pontos[-1]}")