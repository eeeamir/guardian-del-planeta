#!/bin/bash
# Regenera escenas del Mundo 3 (SOBRESCRIBE los .tscn de Scenes/Mundo3).
# Uso desde la raíz: GODOT=/ruta/godot Docs/Mundo3/herramientas/construir.sh [objetos|1|2|3|todo]
set -e
H="$(cd "$(dirname "$0")" && pwd)"
G="${GODOT:-godot}"
mkdir -p _construccion
sed -e 's/^extends SceneTree/extends Node/' -e 's/^func _init() -> void:/func _ready() -> void:/' -e 's/^\tquit()/\tget_tree().quit()/' "$H/construir_mundo3.gd" > _construccion/constructor.gd
cat > _construccion/ejecutor.tscn <<'T'
[gd_scene format=3]
[ext_resource type="Script" path="res://_construccion/constructor.gd" id="1"]
[node name="Ejecutor" type="Node"]
script = ExtResource("1")
T
"$G" --headless --path . res://_construccion/ejecutor.tscn -- "${1:-todo}"
rm -rf _construccion
