# <transparent> no .dae exportado (007h3).
#
# O exporter Collada do Blender 4.2 (C++) nao grava transparência a partir de
# uma textura ligada ao Alpha do Principled (medido em prova_transparencia.py:
# com a ligacao, 0 <transparent>; com o valor constante do alpha, 1). Aqui o
# elemento entra na mao, no effect da malha cuja difusa tem alfa, apontando para
# o sampler2D que o proprio exporter ja gravou. So depende de xml.etree.
#
# Estrutura medida no .dae: effect -> profile_COMMON -> technique -> lambert ->
# diffuse -> texture; e o sampler aponta para um <newparam>-surface cujo
# init_from e o id do <image> em library_images.
import os
import xml.etree.ElementTree as ElementTree

NS = "{http://www.collada.org/2005/11/COLLADASchema}"


def tem_alfa(caminho):
    """True se o PNG tem canal alfa (byte 25 do cabecalho IHDR == 6 = RGBA)."""
    try:
        with open(caminho, "rb") as arquivo:
            return arquivo.read(26)[25] == 6
    except OSError:
        return False


def fontes_de_imagens(raiz):
    """{id do <image>: caminho do arquivo} do <library_images>."""
    resultado = {}
    for imagem in raiz.iter(f"{NS}image"):
        fonte = imagem.find(f"{NS}init_from")
        resultado[imagem.get("id")] = fonte.text if fonte is not None else ""
    return resultado


def arvores_de_textura(raiz):
    """[(shader, sampler, texcoord, caminho do PNG)] de cada effect do .dae.

    Percorre a cadeia que o exporter grava e resolve o sampler ate o arquivo.
    O shader vai junto: sem ele nao da para inserir o <transparent> depois da
    difusa (o ElementTree padrao nao tem addnext).
    """
    amostras = {novo.get("sid"): novo.findtext(f"{NS}sampler2D/{NS}source")
                for novo in raiz.iter(f"{NS}newparam")
                if novo.find(f"{NS}sampler2D") is not None}
    faces = {novo.get("sid"): novo.findtext(f"{NS}surface/{NS}init_from")
             for novo in raiz.iter(f"{NS}newparam")
             if novo.find(f"{NS}surface") is not None}
    imagens = fontes_de_imagens(raiz)
    arvores = []
    for effect in raiz.iter(f"{NS}effect"):
        tecnica = effect.find(f"{NS}profile_COMMON/{NS}technique")
        shader = None if tecnica is None else next(
            (filho for filho in tecnica
             if filho.tag != f"{NS}emission" and filho.find(f"{NS}diffuse") is not None),
            None)
        difusa = None if shader is None else shader.find(f"{NS}diffuse")
        textura = None if difusa is None else difusa.find(f"{NS}texture")
        if textura is None:
            continue
        sampler = textura.get("texture") or ""
        imagem = imagens.get(faces.get(amostras.get(sampler, ""), ""), "")
        arvores.append((shader, sampler, textura.get("texcoord") or "UVMap", imagem))
    return arvores


def poe_transparencia(caminho):
    """Insere <transparent> nos effects cuja difusa tem alfa; devolve quantos."""
    ElementTree.register_namespace("", NS[1:-1])
    arvore = ElementTree.parse(caminho)
    raiz = arvore.getroot()
    puestos = 0
    for shader, sampler, texcoord, arquivo in arvores_de_textura(raiz):
        if not tem_alfa(arquivo):
            continue
        difusa = next(item for item in shader if item.find(f"{NS}texture") is not None)
        transparente = ElementTree.Element(f"{NS}transparent", {"opaque": "A_ONE"})
        ElementTree.SubElement(transparente, f"{NS}texture",
                               {"texture": sampler, "texcoord": texcoord})
        shader.insert(list(shader).index(difusa) + 1, transparente)
        puestos += 1
        print(f"  TRANSPARENCIA {sampler} <- {os.path.basename(arquivo)}")
    if puestos:
        arvore.write(caminho, xml_declaration=True, encoding="utf-8")
    return puestos