"""Isolated Godot runner. Usage: PROJECT OUTPUT_FOLDER import|snapshot|render|benchmark [args]."""
import sys, os, subprocess, json
from pathlib import Path
PROJECT=Path(sys.argv[1]).resolve();OUT=Path(sys.argv[2]).resolve();OUT.mkdir(parents=True,exist_ok=True);MODE=sys.argv[3]
GODOT='C:/Users/allan/OneDrive/Documents/GODOT/Godot_v4.7.2-stable_mono_win64_console.exe'
env=os.environ.copy()
for key,sub in [('APPDATA','Roaming'),('LOCALAPPDATA','Local')]:
    env[key]=str(OUT/'profile'/sub);Path(env[key]).mkdir(parents=True,exist_ok=True)
SCRIPT=Path(__file__).with_name('validar_assets.gd').resolve()
cmd=[GODOT,'--path',str(PROJECT),'--rendering-method','gl_compatibility']
if MODE=='import':cmd+=['--headless','--editor','--import']
else:
    if MODE in {'snapshot','probe','runtime_collisions','box_contracts_m3'}:cmd+=['--headless']
    else:cmd+=['--rendering-driver','opengl3','--resolution','1280x720','--disable-vsync','--max-fps','0']
    if MODE in {'render','render_all'}:
        destination=OUT/('renders' if MODE=='render' else 'renders_all');destination.mkdir(exist_ok=True)
    else:destination=OUT/(MODE+'.json')
    cmd+=['--script',str(SCRIPT),'--',MODE,str(destination),*[str(Path(s).resolve()) for s in sys.argv[4:]]]
with (OUT/(MODE+'.log')).open('w',encoding='utf-8') as f:
    try:result=subprocess.run(cmd,env=env,stdout=f,stderr=subprocess.STDOUT,timeout=1800);code=result.returncode
    except subprocess.TimeoutExpired:code='timeout'
(OUT/(MODE+'_ejecucion.json')).write_text(json.dumps(dict(command=cmd,exit_code=code),ensure_ascii=False,indent=2),encoding='utf-8')
print(MODE,code,flush=True)
sys.exit(0 if code==0 else 1)
