"""Ejecutor reproducible con perfiles aislados; rechaza overrides ajenos."""
from pathlib import Path
import argparse,subprocess,os,json,time
p=argparse.ArgumentParser();p.add_argument('--godot',required=True);p.add_argument('--salida',required=True);a=p.parse_args()
root=Path(__file__).resolve().parents[2];out=Path(a.salida);out.mkdir(parents=True,exist_ok=True)
override=root/'override.cfg'
if override.exists():raise SystemExit('Existe override.cfg: no se modifica.')
env=os.environ.copy();env.setdefault('APPDATA',str(Path.home()/'AppData/Roaming'))
suites=[('ui','Tests/Integracion/qa_interfaz.tscn','Guardian UI QA integracion'),('consolidacion','Tests/Definitiva/qa_consolidacion.tscn','Guardian UI QA consolidacion'),('m2','Tests/Mundo2/qa_bosque.tscn','Guardian M2 QA integracion'),('m4','Tests/Mundo4/qa.tscn','Guardian M4 QA integracion'),('m5','Tests/Mundo5/qa.tscn','Guardian M5 QA integracion')]
resultados=[]
try:
 for nombre,escena,titulo in suites:
  texto='[application]\nconfig/name="'+titulo+'"\nconfig/use_custom_user_dir=true\nconfig/custom_user_dir="GuardianCodexQA/IntegracionFinal/'+nombre+'"\n'
  override.write_text(texto,encoding='utf8')
  entorno=env.copy();entorno['QA_RESULT']=str(out/(nombre+'.json'));entorno['QA_UI_RESULT']=str(out/(nombre+'.json'));entorno['QA_EVIDENCE_DIR']='Docs/IntegracionFinal/Evidencias'
  inicio=time.monotonic()
  with (out/(nombre+'.log')).open('w',encoding='utf8') as log:
   r=subprocess.run([a.godot,'--headless','--path',str(root),'res://'+escena],env=entorno,cwd=root,stdout=log,stderr=subprocess.STDOUT,timeout=1200)
  resultados.append({'suite':nombre,'exit':r.returncode,'segundos':time.monotonic()-inicio})
  (out/'resumen.json').write_text(json.dumps(resultados,indent=2),encoding='utf8')
finally:
 if override.exists() and 'GuardianCodexQA/IntegracionFinal/' in override.read_text(encoding='utf8'):override.unlink()
raise SystemExit(0 if all(r['exit']==0 for r in resultados) else 1)
