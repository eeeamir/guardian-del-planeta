"""Require unchanged results from UtilM3.modelo/colision_de; restore unsafe assets."""
import json,copy,sys
from pathlib import Path
PROJECT=Path(sys.argv[1]).resolve();BASE=Path(sys.argv[2]).resolve();WORK=Path(sys.argv[3]).resolve();OUT=PROJECT/'Docs/Optimizacion'
def read(p):return json.loads(p.read_text(encoding='utf-8'))
original={r['path']:r for r in read(WORK/'base/box_contracts_m3.json')};current=read(WORK/'final/box_contracts_m3.json');rows=read(OUT/'all.json');by_path={r['path']:r for r in rows};results=[]
for r in current:
    a=original[r['path']];delta=0.0
    for before,after in zip(a['contracts'],r['contracts']):
        for key in ['size','position','model_scale','model_position']:
            delta=max(delta,max(abs(x-y) for x,y in zip(before[key],after[key])))
    rel=r['path'].removeprefix('res://');asset=by_path[rel]
    if delta>2e-6:
        (PROJECT/rel).write_bytes((BASE/rel).read_bytes())
        asset.update(status='revertido_limites_colision',final=copy.deepcopy(asset['original']),bytes_final=asset['bytes_original'],methods={'preservado_contrato_colision':asset['original']['meshes']},removed_static_leaves=[],visual_note=f'UtilM3 deriva colision e interaccion de estos limites; original conservado (delta de contrato {delta:.8f}).')
    results.append(dict(path=rel,delta=delta,status='REVERTIDO' if delta>2e-6 else 'PASS'))
(OUT/'all.json').write_text(json.dumps(rows,ensure_ascii=False,indent=2),encoding='utf-8')
(OUT/'CONTRATOS_COLISION_M3.json').write_text(json.dumps(results,ensure_ascii=False,indent=2),encoding='utf-8')
(WORK/'plan_limites_m3.json').write_text(json.dumps([by_path[r['path']] for r in results]),encoding='utf-8')
print('Contratos M3',results)
