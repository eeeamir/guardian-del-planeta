"""Run existing QA in disposable profiles, restoring project.godot even on failures."""
import os, sys, subprocess, json, re, shutil
from pathlib import Path
PROJECT=Path(sys.argv[1]).resolve(); OUT=Path(sys.argv[2]).resolve();OUT.mkdir(parents=True,exist_ok=True)
GODOT=Path('C:/Users/allan/OneDrive/Documents/GODOT/Godot_v4.7.2-stable_mono_win64_console.exe')
def run(args,label,timeout=600):
    env=os.environ.copy();env['APPDATA']=str(OUT/'profile/Roaming');env['LOCALAPPDATA']=str(OUT/'profile/Local')
    for key in ['APPDATA','LOCALAPPDATA']:Path(env[key]).mkdir(parents=True,exist_ok=True)
    cmd=[str(GODOT),'--path',str(PROJECT),*args]
    try:
        with (OUT/(label+'.log')).open('w',encoding='utf-8') as f:r=subprocess.run(cmd,stdout=f,stderr=subprocess.STDOUT,env=env,timeout=timeout)
        code=r.returncode
    except subprocess.TimeoutExpired:code='timeout'
    text=(OUT/(label+'.log')).read_text(encoding='utf-8',errors='replace')
    result=dict(label=label,command=cmd,exit_code=code,errors=[l for l in text.splitlines() if any(s in l for s in ['SCRIPT ERROR','FAIL ','FALLA','RESULTADO','RESUMEN','pruebas,','fallos'])])
    (OUT/(label+'.json')).write_text(json.dumps(result,ensure_ascii=False,indent=2),encoding='utf-8');print(label,code,flush=True)
    return result
if __name__=='__main__':
    config=PROJECT/'project.godot';original=config.read_bytes(); results=[]; temp=PROJECT/'_optimizacion_qa';temp.mkdir(exist_ok=True)
    try:
        for world,scene in [(2,'res://Tests/Mundo2/qa_bosque.tscn'),(4,'res://Tests/Mundo4/qa.tscn'),(5,'res://Tests/Mundo5/qa.tscn')]:
            config.write_text(re.sub(r'config/name="[^"]+"',f'config/name="Guardian M{world} QA Optimizacion"',original.decode('utf-8')),encoding='utf-8')
            results.append(run(['--headless',scene],f'qa_m{world}'))
        config.write_bytes(original)
        common=(PROJECT/'Docs/Mundo3/herramientas/prueba_m3_comun.gd').read_text(encoding='utf-8')
        capture=(OUT/'capturas').as_posix();Path(capture).mkdir(exist_ok=True)
        common=common.replace('/tmp/',capture+'/')
        for n in [1,2,3]:
            body=(PROJECT/f'Docs/Mundo3/herramientas/prueba_m3_{n}.gd').read_text(encoding='utf-8').replace('#COMUN',common)
            (temp/'prueba.gd').write_text(body,encoding='utf-8')
            (temp/'ejecutor.tscn').write_text('[gd_scene format=3]\n[ext_resource type="Script" path="res://_optimizacion_qa/prueba.gd" id="1"]\n[node name="Prueba" type="Node"]\nscript = ExtResource("1")\n',encoding='utf-8')
            results.append(run(['--rendering-method','gl_compatibility','--rendering-driver','opengl3','--resolution','1600x900','res://_optimizacion_qa/ejecutor.tscn'],f'qa_m3_{n}',900))
    finally:
        config.write_bytes(original)
        shutil.rmtree(temp)
        (OUT/'resultados.json').write_text(json.dumps(results,ensure_ascii=False,indent=2),encoding='utf-8')
