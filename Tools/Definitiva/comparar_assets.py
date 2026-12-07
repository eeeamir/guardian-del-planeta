"""Renders ortográficos comparables de las fuentes nuevas, sin modificarlas."""
import bpy,json,math
from pathlib import Path
from mathutils import Vector
ROOT=Path(__file__).resolve().parents[2]
OUT=ROOT/'Docs/Definitiva/Mundos4y5/ComparacionAssets'
OUT.mkdir(parents=True,exist_ok=True)
inventory=json.loads((ROOT/'Assets/RemodelacionDefinitiva/inventario_optimizacion.json').read_text(encoding='utf8'))
for entry in inventory:
 for version,suffix in [('antes','fuente'),('despues','optimizado')]:
  src=ROOT/'Art/RemodelacionDefinitiva'/(entry['asset']+'_'+suffix+'.blend')
  target=OUT/(entry['asset']+'_'+version+'.png')
  if target.exists() and target.stat().st_mtime>=src.stat().st_mtime:continue
  bpy.ops.wm.open_mainfile(filepath=str(src))
  scene=bpy.context.scene
  bpy.context.view_layer.update()
  # Exact vertices avoid bounding-box inflation after joining rotated parts.
  points=[o.matrix_world@v.co for o in scene.objects if o.type=='MESH' for v in o.data.vertices]
  lo=Vector(tuple(min(p[i] for p in points) for i in range(3)))
  hi=Vector(tuple(max(p[i] for p in points) for i in range(3)))
  center=(lo+hi)/2;extent=max(hi-lo)
  camera=bpy.data.objects.new('CamaraEvidencia',bpy.data.cameras.new('CamaraEvidencia'))
  scene.collection.objects.link(camera);scene.camera=camera
  camera.location=center+Vector((3,-5,3.6)).normalized()*extent*3
  camera.rotation_euler=(center-camera.location).to_track_quat('-Z','Y').to_euler()
  camera.data.type='ORTHO';camera.data.ortho_scale=extent*1.65
  scene.render.engine='BLENDER_WORKBENCH'
  shading=scene.display.shading
  shading.light='STUDIO';shading.color_type='VERTEX';shading.show_shadows=True
  shading.show_cavity=True;shading.cavity_type='BOTH';shading.background_type='WORLD'
  scene.world.color=(.06,.08,.11)
  scene.render.resolution_x=480;scene.render.resolution_y=480;scene.render.resolution_percentage=100
  scene.view_settings.view_transform='Standard';scene.view_settings.look='Medium High Contrast'
  scene.render.image_settings.file_format='PNG';scene.render.filepath=str(OUT/(entry['asset']+'_'+version+'.png'))
  bpy.ops.render.render(write_still=True)
  print('COMPARADO',entry['asset'],version,flush=True)
rows=[]
for e in inventory:
 a=e['antes'];d=e['despues'];name=e['asset']
 rows.append(f'<article><h2>{name}</h2><div><figure><img src="{name}_antes.png"><figcaption>Antes: {a["mallas"]} mallas · {a["triangulos"]} triángulos · {a["materiales"]} materiales</figcaption></figure><figure><img src="{name}_despues.png"><figcaption>Después: {d["mallas"]} mallas · {d["triangulos"]} triángulos · {d["materiales"]} materiales</figcaption></figure></div></article>')
(OUT/'index.html').write_text('<!doctype html><meta charset="utf-8"><title>Comparación de assets</title><style>body{background:#172332;color:#eef5ff;font:16px system-ui;margin:30px}article{max-width:1000px;margin:35px auto}article div{display:flex;gap:16px}figure{margin:0;flex:1}img{width:100%;border-radius:10px}figcaption{padding:10px}</style><h1>Fuentes y versiones optimizadas</h1><p>Misma cámara y escala por modelo. Render de inspección en Blender Workbench con colores de vértices. Las fuentes no se sobrescriben. Las uniones conservan la geometría y los pivotes animables; no se declara una reducción de triángulos cuando estos permanecen iguales.</p>'+''.join(rows),encoding='utf8')
