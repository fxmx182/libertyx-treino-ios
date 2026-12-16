#!/usr/bin/env python3
"""Sonda: nomes e valores default das propriedades do collada_export."""
import bpy

props = bpy.ops.wm.collada_export.get_rna_type().properties
for nome in sorted(props.keys()):
    prop = props[nome]
    if nome == "rna_type":
        continue
    print(f"PROP {nome} tipo={prop.type} default={getattr(prop, 'default', None)}")