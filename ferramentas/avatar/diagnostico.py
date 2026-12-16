# Script temporario: close-up da cabeca (para conferir olhos/cabelo no lugar).
# Uso: ferramentas/blender.sh ferramentas/avatar/diagnostico.py homem
import os
import sys

import bpy

RAIZ = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
sexo = sys.argv[sys.argv.index("--") + 1]
bpy.ops.wm.open_mainfile(filepath=os.path.join(RAIZ, ".cache-avatar", f"humano-{sexo}.blend"))

cena = bpy.context.scene
cena.render.engine = "BLENDER_WORKBENCH"
cena.render.resolution_x = 400
cena.render.resolution_y = 400
cena.render.resolution_percentage = 100
cena.display.shading.color_type = "TEXTURE"
dados = bpy.data.cameras.new("Close")
dados.type = "ORTHO"
dados.ortho_scale = 0.55
camera = bpy.data.objects.new("Close", dados)
cena.collection.objects.link(camera)
camera.location = (0.0, -2.0, 1.62)
camera.rotation_euler = (1.5708, 0.0, 0.0)
cena.camera = camera
saida = os.path.join(RAIZ, ".cache-avatar", f"close-{sexo}.png")
cena.render.filepath = saida
bpy.ops.render.render(write_still=True)
print("PNG", saida)