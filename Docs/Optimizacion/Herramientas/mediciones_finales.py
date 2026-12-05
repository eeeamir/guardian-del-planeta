"""Serialize remaining QA, runtime collision checks and both performance runs."""
import subprocess,sys,time
from pathlib import Path
PROJECT=Path(sys.argv[1]).resolve();WORK=Path(sys.argv[2]).resolve();HERE=Path(__file__).resolve().parent
deadline=time.monotonic()+3600
while not (WORK/'qa_final/resultados.json').exists():
    if time.monotonic()>deadline:raise TimeoutError('La QA final no termino')
    time.sleep(2)
def run(script,*args):
    subprocess.run([sys.executable,str(HERE/script),*[str(a) for a in args]],cwd=PROJECT,check=True)
run('ejecutar_pruebas.py',PROJECT,WORK/'qa_final','m2m5')
for version,project in [('base',PROJECT.parent/'guardian-optimizacion-base'),('final',PROJECT)]:
    run('ejecutar_godot.py',project,WORK/version,'runtime_collisions')
# From this point, no Blender, QA or other rendering jobs run alongside the benchmarks.
for version,project in [('base',PROJECT.parent/'guardian-optimizacion-base'),('final',PROJECT)]:
    run('ejecutar_godot.py',project,WORK/version,'benchmark')
run('comparar_rendimiento.py',PROJECT,WORK)
print('MEDICIONES FINALES TERMINADAS',flush=True)
