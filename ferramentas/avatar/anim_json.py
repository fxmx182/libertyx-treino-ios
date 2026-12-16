# Leitura dos .dae (Collada) para os JSON de animacao da 007h2.
#
# O .dae de animacao guarda, por osso, as matrizes 4x4 LOCAIS (relativas ao no
# pai) de cada quadro; o .dae do modelo guarda as matrizes de repouso no MESMO
# espaco. Aqui a gente le esse XML, decompoe cada matriz em translacao +
# quaternion e reconstruoi a cadeia de ossos para conferir com o .blend.
# So depende de mathutils (roda dentro do Blender).
import xml.etree.ElementTree as ElementTree

from mathutils import Matrix, Quaternion

NS = "{http://www.collada.org/2005/11/COLLADASchema}"
IGUAL_T = 1e-6      # translacoes "iguais" entre quadros (osso constante)
IGUAL_Q = 1e-9      # 1 - dot dos quaternions "iguais" entre quadros
CASAS = 5           # casas decimais do JSON (pedido da tarefa)


def matriz_de(valores):
    """Os 16 numeros de um <matrix>/<float_array> do .dae -> Matrix.

    O Blender grava o .dae com a translacao na 4a coluna (posicoes 3, 7 e 11),
    isto e, linha por linha: `Matrix(linhas)` com 4 linhas de 4 numeros.
    """
    return Matrix([list(valores[i * 4:i * 4 + 4]) for i in range(4)])


def ossos_de(caminho):
    """[(id, nome, matriz de repouso, id do pai)] dos nos JOINT, em ordem de cadeia.

    O pai vem antes do filho (percura em profundidade), entao da para multiplicar
    a cadeia na ordem da lista. O no do rig (type NODE) fica de fora: as matrizes
    valem no espaco do rig, igual ao `pose.bones[].matrix` do Blender.
    """
    raiz = ElementTree.parse(caminho).getroot()
    cena = raiz.find(f"{NS}library_visual_scenes/{NS}visual_scene")
    resultado = []

    def visita(no, pai):
        if no.get("type") == "JOINT":
            matriz = matriz_de([float(v) for v in no.find(f"{NS}matrix").text.split()])
            resultado.append((no.get("id"), no.get("name"), matriz, pai))
        for filho in no:
            visita(filho, no.get("id"))

    for no in cena:
        visita(no, None)
    return resultado


def animacoes_de(caminho):
    """{id do no: [Matrix por quadro]} do <animation> do .dae de animacao."""
    raiz = ElementTree.parse(caminho).getroot()
    fontes = {}
    for fonte in raiz.iter(f"{NS}source"):
        identificador = fonte.get("id", "")
        array = fonte.find(f"{NS}float_array")
        if array is not None and identificador.endswith("-output"):
            fontes[identificador] = [float(v) for v in array.text.split()]
    resultado = {}
    for animacao in raiz.iter(f"{NS}animation"):
        canal, amostra = animacao.find(f"{NS}channel"), animacao.find(f"{NS}sampler")
        if canal is None or amostra is None:
            continue  # o animation de embrulho (action_container) nao tem canal
        saida = amostra.find(f"{NS}input[@semantic='OUTPUT']")
        valores = fontes[saida.get("source").lstrip("#")]
        no = canal.get("target").split("/")[0]
        resultado[no] = [matriz_de(valores[i * 16:(i + 1) * 16])
                         for i in range(len(valores) // 16)]
    return resultado


def decompor(matriz, anterior=None):
    """([x,y,z], [x,y,z,w]) com 5 casas; o quaternion leva o sinal do quadro anterior."""
    quaternion = matriz.to_quaternion()
    if anterior is not None and quaternion.dot(anterior) < 0.0:
        quaternion = Quaternion((-quaternion.x, -quaternion.y, -quaternion.z, -quaternion.w))
    valores = [round(v, CASAS) for v in matriz.translation]
    return valores, [round(v, CASAS) for v in quaternion]


def entrada_de(id_no, nome, matrizes):
    """Um item do JSON; osso com a mesma matriz em todo o quadro vale 1 so."""
    primeira = matrizes[0]
    constante = all((m.translation - primeira.translation).length < IGUAL_T
                    and m.to_quaternion().dot(primeira.to_quaternion()) > 1.0 - IGUAL_Q
                    for m in matrizes[1:])
    itens = [primeira] if constante else matrizes
    anterior, tempos, giros = None, [], []
    for matriz in itens:
        translacao, quaternion = decompor(matriz, anterior)
        anterior = matriz.to_quaternion()
        tempos.append(translacao)
        giros.append(quaternion)
    return {"nome": nome, "id": id_no, "constante": constante, "t": tempos, "q": giros}


def reconstrui(cadeia, locais, quadro):
    """{nome: Matrix} no espaco do rig, multiplicando a cadeia do modelo.

    `locais` e {nome: [Matrix locais por quadro]}; osso sem local (nao muda em
    relacao ao repouso) fica no repouso do modelo. O mundo e guardado pelo NOME
    do osso; o pai vem como id do no, por isso a traducao id -> nome.
    """
    nomes = {id_no: nome for id_no, nome, _, _ in cadeia}
    mundo = {}
    for id_no, nome, repouso, pai in cadeia:
        quadros = locais.get(nome)
        matriz = quadros[quadro] if quadros else repouso
        anterior = mundo.get(nomes.get(pai))
        mundo[nome] = matriz if anterior is None else anterior @ matriz
    return mundo