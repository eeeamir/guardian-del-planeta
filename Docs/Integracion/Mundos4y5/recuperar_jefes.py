"""Blender 3.6: exportación de lectura de los originales; nunca guarda un blend."""
import bpy
from pathlib import Path
import hashlib
import json
from collections import defaultdict
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[3]
SOURCE = Path('C:/Users/allan/OneDrive/Documents/GODOT/Proyectos/Guardian_del_Planeta_3D')
records = []

def medidas(objects):
    points = []
    triangles = 0
    for obj in objects:
        if obj.type != 'MESH':
            continue
        obj.data.calc_loop_triangles()
        triangles += len(obj.data.loop_triangles)
        points.extend(obj.matrix_world @ vertex.co for vertex in obj.data.vertices)
    return {'triangles': triangles, 'bounds': [[min(v[i] for v in points) for i in range(3)], [max(v[i] for v in points) for i in range(3)]]}
for world, code, filename in [(4, 'O17', 'Mundo_4_Oceanos_en_Peligro.blend'), (5, 'O19', 'Mundo_5_Crisis_Atmosferica.blend')]:
    source = SOURCE / f'mundo_{world}' / filename
    before = hashlib.sha256(source.read_bytes()).hexdigest()
    bpy.ops.wm.open_mainfile(filepath=str(source), load_ui=False, use_scripts=False)
    collection = next(c for c in bpy.data.collections if c.name.startswith(code + '_'))
    objects = list(collection.all_objects)
    root = bpy.data.objects[code + '_PIVOTE']
    root.location = (0, 0, 0)
    bpy.context.view_layer.update()
    original_meshes = sum(o.type == 'MESH' for o in objects)
    pivots = [{'name': o.name, 'parent': o.parent.name if o.parent else None, 'position': list(o.matrix_world.translation)} for o in objects if o.type == 'EMPTY']
    # Aplicar modificadores en memoria y unir solo piezas estáticas hermanas.
    # Todos los pivotes articulados permanecen como nodos independientes.
    bpy.ops.object.select_all(action='DESELECT')
    for o in objects:
        if o.type == 'MESH':
            o.hide_set(False)
            o.select_set(True)
            bpy.context.view_layer.objects.active = o
    bpy.ops.object.convert(target='MESH')
    groups = defaultdict(list)
    for o in list(collection.all_objects):
        if o.type == 'MESH':
            residuos = any(token in o.name.lower() for token in ['botella', 'bolsa', 'lata', 'red_', 'neumatico', 'fragmento_plastico'])
            groups[(o.parent, residuos)].append(o)
    for (parent, residuos), meshes in groups.items():
        bpy.ops.object.select_all(action='DESELECT')
        for mesh in meshes:
            mesh.select_set(True)
        bpy.context.view_layer.objects.active = meshes[0]
        if len(meshes) > 1:
            bpy.ops.object.join()
        meshes[0].name = (parent.name if parent else code) + ('_Residuos' if residuos else '_Malla')
    objects = list(collection.all_objects)
    bpy.ops.object.select_all(action='DESELECT')
    for o in objects:
        o.select_set(True)
    bpy.context.view_layer.objects.active = root
    expected = medidas(objects)
    out = ROOT / 'Assets' / f'Mundo {world}' / 'Jefes' / (code + '_Original.glb')
    out.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=str(out), export_format='GLB', use_selection=True, export_apply=True, export_extras=True, export_animations=False, export_yup=True)
    after = hashlib.sha256(source.read_bytes()).hexdigest()
    assert before == after, 'El original cambió'
    mesh_count = sum(o.type == 'MESH' for o in objects)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(out))
    bpy.context.view_layer.update()
    imported = medidas(list(bpy.context.scene.objects))
    error = max(abs(expected['bounds'][side][i] - imported['bounds'][side][i]) for side in range(2) for i in range(3))
    assert error < 0.0001 and imported['triangles'] == expected['triangles'], 'La exportación cambió geometría'
    assert all(bpy.data.objects.get(pivot['name']) is not None for pivot in pivots), 'Falta un pivote original'
    records.append({'world': world, 'code': code, 'source': str(source), 'source_sha256_before': before, 'source_sha256_after': after, 'output': str(out.relative_to(ROOT)), 'output_sha256': hashlib.sha256(out.read_bytes()).hexdigest(), 'meshes_before': original_meshes, 'meshes_after': mesh_count, 'pivots': pivots, 'geometry_decimated': False, 'roundtrip': {'expected': expected, 'imported': imported, 'max_bounds_error_m': error, 'pivots_preserved': True}, 'art_approval': 'Pendiente; recupera la biblioteca original, no certifica identidad exacta con la lámina'})
    print('RECUPERADO', code, original_meshes, mesh_count, 'ROUNDTRIP PASS', flush=True)
(ROOT / 'Docs/Integracion/Mundos4y5/Evidencias/recuperacion_jefes.json').write_text(json.dumps(records, indent=2, ensure_ascii=False), encoding='utf-8')
