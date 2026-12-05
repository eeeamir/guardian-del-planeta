"""Summarize raw, repeated measurements. Does not infer FPS from triangle reduction."""
import json,sys,statistics,csv,re
from pathlib import Path
PROJECT=Path(sys.argv[1]).resolve();WORK=Path(sys.argv[2]).resolve();OUT=PROJECT/'Docs/Optimizacion'
def read(p):return json.loads(p.read_text(encoding='utf-8'))
def percentile(data,p):
    d=sorted(data);return d[min(len(d)-1,int((len(d)-1)*p))]
def summarize(rows,path):
    r=[x for x in rows if x['path']==path and 'frame_ms' in x];frames=[s for x in r for s in x['frame_ms']]
    return dict(fps_promedio=1000/statistics.mean(frames),fps_p01=1000/percentile(frames,.99),frame_ms=statistics.mean(frames),draw_calls=statistics.mean(s for x in r for s in x['draw_calls']),primitivas_renderizadas=statistics.mean(s for x in r for s in x['rendered_primitives']),nodos=statistics.mean(len(x['scene']['nodes']) for x in r),ram_bytes=statistics.mean(x['ram_bytes'] for x in r),video_bytes=statistics.mean(x['video_bytes'] for x in r),carga_ms=statistics.mean(x['load_ms'] for x in r))
def numbers(s):return [float(x) for x in re.findall(r'[-+]?(?:\d*\.\d+|\d+)(?:[eE][-+]?\d+)?',s)]
a=read(WORK/'base/benchmark.json');b=read(WORK/'final/benchmark.json');rows=[];validation=[]
for path in sorted({r['path'] for r in a}):
    aa=summarize(a,path);bb=summarize(b,path);row=dict(nivel=path)
    for k in aa:row[k+'_original']=round(aa[k],4);row[k+'_optimizado']=round(bb[k],4)
    row['fps_cambio_pct']=round((bb['fps_promedio']/aa['fps_promedio']-1)*100,3)
    row['draw_calls_reduccion_pct']=round((1-bb['draw_calls']/aa['draw_calls'])*100,3) if aa['draw_calls'] else 0
    rows.append(row)
    old=next(x['static_scene'] for x in a if x['path']==path);new=next(x['static_scene'] for x in b if x['path']==path);errors=[]
    if old['collisions'].keys()!=new['collisions'].keys():errors.append('collision_nodes')
    for n,x in old['collisions'].items():
        y=new['collisions'].get(n,{})
        for k in ['aabb','transform']:
            xx,yy=numbers(x.get(k,'')),numbers(y.get(k,''))
            if len(xx)!=len(yy) or any(abs(v-w)>1e-4 for v,w in zip(xx,yy)):errors.append(n+':'+k)
    if old['animations']!=new['animations']:errors.append('animations')
    validation.append(dict(path=path,collision_count=len(old['collisions']),status='PASS' if not errors else 'FAIL',errors=errors))
with (OUT/'COMPARACION_RENDIMIENTO.csv').open('w',encoding='utf-8-sig',newline='') as f:
    writer=csv.DictWriter(f,fieldnames=list(rows[0]));writer.writeheader();writer.writerows(rows)
(OUT/'VALIDACION_NIVELES.json').write_text(json.dumps(validation,ensure_ascii=False,indent=2),encoding='utf-8')
print('Niveles',len(rows),'Colisiones',sum(x['collision_count'] for x in validation),'Fallos',sum(x['status']=='FAIL' for x in validation))
for r in rows:print(r['nivel'],r['fps_promedio_original'],r['fps_promedio_optimizado'],r['draw_calls_original'],r['draw_calls_optimizado'])
