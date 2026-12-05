"""Package raw evidence without caches, save games, temporary projects or redundant large JSON."""
import json,gzip,sys,shutil,hashlib
from pathlib import Path
PROJECT=Path(sys.argv[1]).resolve();WORK=Path(sys.argv[2]).resolve();OUT=PROJECT/'Docs/Optimizacion';LOGS=OUT/'Registros';LOGS.mkdir(exist_ok=True)
manifest=[]
for folder in ['base','final','qa_base','qa_final']:
    source=WORK/folder;target=LOGS/folder;target.mkdir(exist_ok=True)
    for p in source.iterdir():
        if p.suffix not in {'.json','.log'} or p.name.startswith('render'):continue
        # The exploratory benchmark is replaced by the final sequential measurements.
        if p.suffix=='.json' and p.stat().st_size>200000:
            destination=target/(p.name+'.gz')
            with gzip.open(destination,'wb',compresslevel=9) as f:f.write(p.read_bytes())
        else:
            destination=target/p.name;shutil.copy2(p,destination)
        manifest.append(dict(source=folder+'/'+p.name,evidence=destination.relative_to(OUT).as_posix(),sha256=hashlib.sha256(p.read_bytes()).hexdigest()))
details={}
for stage in ['audit','pilot','all']:
    p=OUT/(stage+'.json');rows=json.loads(p.read_text(encoding='utf-8'));detail=[]
    for row in rows:
        entry={'path':row['path']}
        for version in ['original','final']:
            if version in row and 'objects' in row[version]:
                objects=row[version].pop('objects');entry[version]=objects;row[version]['object_count']=len(objects);row[version]['hierarchy_details']='GEOMETRIA_DETALLADA.json.gz'
        if len(entry)>1:detail.append(entry)
    if detail:
        details[stage]=detail;p.write_text(json.dumps(rows,ensure_ascii=False,indent=2),encoding='utf-8')
if details:
    archive=OUT/'GEOMETRIA_DETALLADA.json.gz'
    if archive.exists():
        with gzip.open(archive,'rt',encoding='utf-8') as f:old=json.load(f)
        old.update(details);details=old
    with gzip.open(archive,'wt',encoding='utf-8',compresslevel=9) as f:json.dump(details,f,ensure_ascii=False,separators=(',',':'))
(OUT/'EVIDENCIAS_MANIFIESTO.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2),encoding='utf-8')
print('Evidencias empaquetadas',len(manifest))
