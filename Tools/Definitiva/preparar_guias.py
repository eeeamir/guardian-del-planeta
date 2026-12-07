"""Copias de iconos existentes con perfil de importación propio para carteles 3D.
Ejecutar antes y después de la primera importación de Godot.
"""
from pathlib import Path
import shutil,re
ROOT=Path(__file__).resolve().parents[2]
out=ROOT/'Assets/RemodelacionDefinitiva/Guias';out.mkdir(exist_ok=True)
for name,source in {'red.png':'Assets/UI/Herramientas/red.png','botas.png':'Assets/UI/HUD/botas.png','estabilizar.png':'Assets/UI/Herramientas/estabilizar.png'}.items():
 target=out/name
 if not target.exists():shutil.copy2(ROOT/source,target)
 meta=target.with_suffix('.png.import')
 if meta.exists():
  text=meta.read_text(encoding='utf8')
  for k,v in {'compress/mode':'0','process/size_limit':'256','mipmaps/generate':'true','detect_3d/compress_to':'0'}.items():text=re.sub(r'(?m)^'+re.escape(k)+r'=.*$',k+'='+v,text)
  if text!=meta.read_text(encoding='utf8'):meta.write_text(text,encoding='utf8')
for meta in (ROOT/'Assets/RemodelacionDefinitiva').glob('*.glb.import'):
 text=meta.read_text(encoding='utf8')
 updated=re.sub(r'(?m)^import_script/path=.*$','import_script/path="res://Tools/Definitiva/importar_kit.gd"',text)
 if text!=updated:meta.write_text(updated,encoding='utf8')
print('Iconos fuente preservados; carteles 3D con importación independiente y límite 256 px.')
