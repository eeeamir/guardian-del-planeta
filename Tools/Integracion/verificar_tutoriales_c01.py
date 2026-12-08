"""Solo comprueba tutoriales, botones y reproducción C01; nunca abre niveles."""
from pathlib import Path
import argparse,os,subprocess
p=argparse.ArgumentParser();p.add_argument('--godot',required=True);p.add_argument('--salida',required=True);p.add_argument('--solo-audio',action='store_true');p.add_argument('--video-completo',action='store_true');a=p.parse_args()
root=Path(__file__).resolve().parents[2];salida=Path(a.salida).resolve();salida.mkdir(parents=True,exist_ok=True)
override=root/'override.cfg'
if override.exists():raise SystemExit('Se conserva override.cfg existente: no se ejecuta la prueba.')
contenido='[application]\nconfig/use_custom_user_dir=true\nconfig/custom_user_dir="GuardianCodexQA/CierreTutorialesC01"\n'
env=os.environ.copy();env.setdefault('APPDATA',str(Path.home()/'AppData/Roaming'));env['QA_CIERRE_DIR']=str(salida)
try:
 override.write_text(contenido,encoding='utf8')
 with (salida/'integracion.log').open('w',encoding='utf8') as log:
  r=subprocess.run([a.godot,'--path',str(root),'res://Tests/Integracion/qa_tutoriales_c01.tscn']+(['--','--solo-audio']+(['--video-completo'] if a.video_completo else []) if a.solo_audio else []),cwd=root,env=env,stdout=log,stderr=subprocess.STDOUT,timeout=240)
finally:
 if override.exists() and override.read_text(encoding='utf8')==contenido:override.unlink()
raise SystemExit(r.returncode)
