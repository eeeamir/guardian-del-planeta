"""Check M3's existing assertions with viewport-local mouse injection, without game edits."""
import json,re,sys,time,subprocess
from pathlib import Path
PROJECT=Path(sys.argv[1]).resolve();WORK=Path(sys.argv[2]).resolve();HERE=Path(__file__).resolve().parent
while not (WORK/'final/benchmark_m3_ejecucion.json').exists():time.sleep(2)
def run(project,folder,selection):
    subprocess.run([sys.executable,str(HERE/'ejecutar_pruebas.py'),str(project),str(WORK/folder),selection],cwd=PROJECT,check=True)
base=PROJECT.parent/'guardian-optimizacion-base'
run(base,'qa_viewport_base','m31_viewport')
first=json.loads((WORK/'qa_viewport_base/qa_m3_1.json').read_text(encoding='utf-8'))
failures=[s for s in first['errors'] if 'FALLA ' in s or 'SCRIPT ERROR' in s]
print('DIAGNOSTICO COORDENADAS M3-1:',len(failures),'fallas',flush=True)
if not failures:
    run(base,'qa_viewport_base','m32_viewport')
    run(base,'qa_viewport_base','m33_viewport')
    run(PROJECT,'qa_viewport_final','m3_viewport')
else:print('Se conserva la limitacion de la QA original; no se modifico la jugabilidad.',flush=True)
