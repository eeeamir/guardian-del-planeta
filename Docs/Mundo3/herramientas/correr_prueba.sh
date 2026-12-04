#!/bin/bash
# Corre una prueba de aceptación del Mundo 3 con ventana (necesita render).
# Uso (desde la raíz del proyecto):
#   GODOT=/ruta/a/godot Docs/Mundo3/herramientas/correr_prueba.sh prueba_m3_1.gd
# En Linux sin pantalla: anteponer "xvfb-run -a -s '-screen 0 1600x900x24'".
# Borra el guardado del usuario de Godot para este proyecto al empezar.
set -e
H="$(cd "$(dirname "$0")" && pwd)"
G="${GODOT:-godot}"
mkdir -p _construccion
python3 - "$H/prueba_m3_comun.gd" "$H/$1" _construccion/prueba.gd <<'P'
import sys
c=open(sys.argv[1]).read(); t=open(sys.argv[2]).read()
open(sys.argv[3],'w').write(t.replace('#COMUN', c))
P
cat > _construccion/ejecutor.tscn <<'T'
[gd_scene format=3]
[ext_resource type="Script" path="res://_construccion/prueba.gd" id="1"]
[node name="Prueba" type="Node"]
script = ExtResource("1")
T
"$G" --path . --rendering-driver opengl3 --resolution 1600x900 res://_construccion/ejecutor.tscn 2>&1 | grep -E "OK|FALLA|RESULTADO|^==|^   |SCRIPT ERROR"
rm -rf _construccion
