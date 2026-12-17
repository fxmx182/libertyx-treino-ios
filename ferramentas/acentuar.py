#!/usr/bin/env python3
"""Põe os acentos que faltam nos textos dos exercícios (Dados/exercicios/*.json).

Só troca uma palavra quando ela NÃO existe no dicionário do jeito que está e
existe exatamente UMA forma com acento que, sem acento, fica igual a ela
(ex.: "bracos" -> "braços"). Palavras ambíguas que existem dos dois jeitos
("e"/"é", "esta"/"está", "as"/"às") não são trocadas: saem numa lista para
revisão. Usa /usr/share/dict/brazilian.

    ferramentas/acentuar.py            # mostra o que mudaria
    ferramentas/acentuar.py --gravar   # grava
"""
import glob
import json
import re
import sys
import unicodedata
from collections import Counter, defaultdict

DICIONARIO = "/usr/share/dict/brazilian"
CAMPOS = ("nome", "execucao", "dicas", "errosComuns", "respiracao", "repeticoes")
# Termos de academia que não estão no dicionário e não devem ser mexidos.
MANTER = {"crossover", "pullover", "smith", "scott", "arnold", "kettlebell", "hack",
          "stiff", "deck", "peck", "pull", "face", "dead", "bug", "bird", "dog",
          "superman", "burpee", "hip", "thrust", "step", "up", "swing", "close",
          "grip", "skull", "crusher", "goblet", "mountain", "climber", "russian",
          "twist", "good", "morning", "pulldown", "rpe", "kg", "s", "m",
          "apoie", "apoio", "aguenta"}  # grafia nova (o dicionário é anterior a 2009)
# Correções de palavras que o dicionário não resolve sozinho.
EXTRA = {"forza": "força", "so": "só", "pe": "pé", "pes": "pés", "ate": "até",
         "tras": "trás", "apos": "após", "voce": "você", "ja": "já", "la": "lá",
         "tambem": "também", "alem": "além", "atras": "atrás", "chao": "chão",
         "mao": "mão", "maos": "mãos", "nao": "não", "triceps": "tríceps",
         "biceps": "bíceps", "gluteo": "glúteo", "gluteos": "glúteos",
         "abdomen": "abdômen", "repeticao": "repetição", "repeticoes": "repetições",
         "faca": "faça", "facca": "faça", "forca": "força", "serie": "série", "series": "séries",
         "distancia": "distância", "aducao": "adução", "hiperextensao": "hiperextensão",
         "supinacao": "supinação", "sequencia": "sequência", "contratacao": "contração"}
AMBIGUAS = {"e", "esta", "as", "a", "da", "de", "para", "por", "pode", "pois",
            "nos", "se", "sai", "esse"}


def sem_acento(palavra):
    return "".join(c for c in unicodedata.normalize("NFD", palavra)
                   if unicodedata.category(c) != "Mn")


def carregar_dicionario():
    palavras = set()
    por_base = defaultdict(set)
    with open(DICIONARIO, encoding="utf-8", errors="ignore") as arq:
        for linha in arq:
            p = linha.strip().lower()
            if p:
                palavras.add(p)
                if p != sem_acento(p):
                    por_base[sem_acento(p)].add(p)
    return palavras, por_base


def mesma_caixa(modelo, nova):
    if modelo.isupper() and len(modelo) > 1:
        return nova.upper()
    if modelo[0].isupper():
        return nova[0].upper() + nova[1:]
    return nova


def main():
    gravar = "--gravar" in sys.argv
    palavras, por_base = carregar_dicionario()
    trocas, desconhecidas, ambiguas = Counter(), Counter(), Counter()

    def corrigir(texto):
        def troca(m):
            w = m.group(0)
            low = w.lower()
            if low in MANTER or any(ord(c) > 127 for c in w):
                return w
            if low in EXTRA:
                nova = EXTRA[low]
            elif low in palavras:
                if low in por_base and low not in AMBIGUAS:
                    ambiguas[f"{low}->{'/'.join(sorted(por_base[low]))}"] += 1
                return w
            elif len(por_base.get(low, ())) == 1:
                nova = next(iter(por_base[low]))
            else:
                desconhecidas[low] += 1
                return w
            trocas[f"{low}->{nova}"] += 1
            return mesma_caixa(w, nova)
        return re.sub(r"[A-Za-zÀ-ÿ]+", troca, texto)

    for caminho in sorted(glob.glob("Dados/exercicios/*.json")):
        with open(caminho, encoding="utf-8") as arq:
            dados = json.load(arq)
        for campo in CAMPOS:
            valor = dados.get(campo)
            if isinstance(valor, str):
                dados[campo] = corrigir(valor)
            elif isinstance(valor, list):
                dados[campo] = [corrigir(v) for v in valor]
        if gravar:
            with open(caminho, "w", encoding="utf-8") as arq:
                json.dump(dados, arq, ensure_ascii=False, indent=2)
                arq.write("\n")

    print("TROCAS:", sum(trocas.values()))
    for k, n in trocas.most_common():
        print(f"  {n:4} {k}")
    print("\nDESCONHECIDAS (não mexi):", ", ".join(f"{k}({n})" for k, n in desconhecidas.most_common()))
    print("\nEXISTEM DOS DOIS JEITOS (revise):", ", ".join(f"{k}({n})" for k, n in ambiguas.most_common(40)))


if __name__ == "__main__":
    main()
