"""Run capture jobs in isolated, detached source worktrees (requires a GPU window)."""
import argparse,json,pathlib,shutil,subprocess
ROOT=pathlib.Path(__file__).resolve().parent

def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--godot',required=True);ap.add_argument('--world',type=int,required=True);ap.add_argument('--id',action='append');ap.add_argument('--force',action='store_true')
    args=ap.parse_args();world=args.world
    source=ROOT.parent.parent/f'Cinematicas_Fuentes/M{world}'
    target=source/'Cinematicas';target.mkdir(exist_ok=True)
    shutil.copy2(ROOT/'capturar.gd',target/'capturar.gd')
    jobs=json.loads((ROOT/f'Evidencias/plan_M{world}.json').read_text(encoding='utf-8'))
    if args.id:jobs=[j for j in jobs if j['id'] in args.id]
    if not jobs:return
    # Re-capture a complete sequence, keeping before/action/after dependencies.
    complete={j['id'] for j in jobs if (ROOT/f"Capturas/{j['id']}/{j['shot']}.png").exists()}
    if not args.force:
        complete={id for id in complete if all((ROOT/f"Capturas/{j['id']}/{j['shot']}.png").exists() for j in jobs if j['id']==id)}
        jobs=[j for j in jobs if j['id'] not in complete]
    if not jobs:return
    jobfile=ROOT/f'Evidencias/ejecucion_M{world}.json'
    jobfile.write_text(json.dumps(jobs,ensure_ascii=False,indent=2),encoding='utf-8')
    with (ROOT/f'Evidencias/captura_M{world}.log').open('w',encoding='utf-8') as log:
        result=subprocess.run([args.godot,'--path',str(source),'--rendering-method','gl_compatibility','--rendering-driver','opengl3','--audio-driver','Dummy','--resolution','1920x1080','--script','res://Cinematicas/capturar.gd','--',str(jobfile),str(ROOT)],stdout=log,stderr=subprocess.STDOUT)
    print('Captura M',world,'exit',result.returncode,flush=True)
    if result.returncode:raise SystemExit(result.returncode)

if __name__=='__main__':main()
