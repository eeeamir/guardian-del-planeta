"""Limpieza conservadora: dependencias importadas, literales y cargas dinámicas.

python Tools/Optimizacion/limpiar_recursos.py --grafo ARCHIVO [--aplicar]
No borra fuentes de autoría, pruebas, licencias, audio ni recursos ambiguos.
Cada eliminación exige un blob idéntico recuperable en Git.
"""
from pathlib import Path
import argparse,collections,hashlib,json,re,subprocess

ROOT=Path(__file__).resolve().parents[2]
FORMATOS={'.fbx','.glb','.gltf','.obj','.png','.jpg','.jpeg','.webp','.svg','.tres','.material'}

def main():
 parser=argparse.ArgumentParser(description=__doc__);parser.add_argument('--grafo',type=Path,required=True);parser.add_argument('--aplicar',action='store_true');args=parser.parse_args()
 tracked=subprocess.check_output(['git','ls-files','-z'],cwd=ROOT).decode().split('\0');tracked=[p for p in tracked if p and (ROOT/p).is_file()]
 head=subprocess.check_output(['git','rev-parse','HEAD'],cwd=ROOT,text=True).strip()
 graph=json.loads(args.grafo.read_text(encoding='utf-8'));edges=collections.defaultdict(set)
 for src,deps in graph.items():
  for dep in deps:
   if dep.startswith('res://'):edges[src].add(dep[6:].split('::')[0])
 sources=[];roots={'project.godot','export_presets.cfg'};alltext=''
 for folder in ['Scripts','Scenes','Tests','Tools','Cinematicas','Art']:
  for p in (ROOT/folder).rglob('*'):
   if p.is_file() and p.suffix in {'.gd','.tscn','.py','.gdshader','.json'} and '__pycache__' not in p.parts:
    rel=p.relative_to(ROOT).as_posix()
    if rel=='Tools/Remodelacion/catalogo.json':continue
    text=p.read_text(encoding='utf-8',errors='replace');sources.append((rel,text));roots.add(rel);alltext+='\n'+text
 for p in [ROOT/'project.godot',ROOT/'export_presets.cfg']:
  text=p.read_text(encoding='utf-8');sources.append((p.name,text));alltext+='\n'+text
 # Los nombres relativos son los argumentos de los cargadores de M2/M3;
 # sus llamadas y las de herramientas se revisan incluso en fases diferidas.
 resources=[p for p in tracked if p.startswith('Assets/') and Path(p).suffix.lower() in FORMATOS]
 for resource in resources:
  name=Path(resource).name;stem=Path(resource).stem
  if name in alltext or re.search(r'["\']'+re.escape(stem)+r'["\']',alltext):roots.add(resource)
 for src,text in sources:
  for match in re.findall(r'res://[^"\'\s\r\n)\]]+',text):
   path=match[6:].rstrip(',;')
   if (ROOT/path).is_file():edges[src].add(path)
 # Catálogo del generador: conservar todos los IDs usados por sus recetas,
 # sin mantener cientos de modelos descartados sólo por estar catalogados.
 catalogpath=ROOT/'Tools/Remodelacion/catalogo.json';catalog=json.loads(catalogpath.read_text(encoding='utf-8'))
 ids=set(re.findall(r'M[1-5]-A\d+',alltext))
 for item in catalog:
  if item['id'] in ids:roots.add(item['path'].removeprefix('res://'))
 # Inventario del kit y sus herramientas siguen siendo mantenibles.
 kit=json.loads((ROOT/'Assets/RemodelacionDefinitiva/inventario_optimizacion.json').read_text(encoding='utf-8'))
 for item in kit:roots.add(item['optimizado'].replace('\\','/'))
 for p in resources:
  sidecar=ROOT/(p+'.import')
  if sidecar.is_file():
   for ref in re.findall(r'res://[^"\r\n]+',sidecar.read_text(encoding='utf-8',errors='replace')):
    q=ref[6:]
    if (ROOT/q).is_file() and not q.startswith('.godot/'):edges[p].add(q)
 # Recurso .tres: sus dependencias importadas también incluyen las texturas
 # de materiales embebidos de FBX, no visibles en un simple grep de escenas.
 visited=set();todo=list(roots)
 while todo:
  path=todo.pop()
  if path in visited:continue
  visited.add(path);todo.extend(edges[path]-visited)
 candidates=[]
 for path in resources:
  if path in visited:continue
  # Los skyboxes y texturas de M1 pueden ser asignados por el importador FBX
  # según nombres externos: conservar cualquier ambigüedad de esa familia.
  if Path(path).suffix.lower() not in {'.fbx','.glb','.gltf','.obj','.tres','.material'}:continue
  file=ROOT/path
  if not file.resolve().is_relative_to(ROOT.resolve()):continue
  blob=subprocess.run(['git','show',head+':'+path],cwd=ROOT,stdout=subprocess.PIPE,stderr=subprocess.DEVNULL)
  if blob.returncode or hashlib.sha256(blob.stdout).digest()!=hashlib.sha256(file.read_bytes()).digest():continue
  candidates.append({'archivo':path,'bytes':file.stat().st_size,'sha256':hashlib.sha256(file.read_bytes()).hexdigest(),'respaldo':'git:'+head+':'+path,'motivo':'Sin aristas desde código, escenas, pruebas, recetas, kit ni cierre transitivo importado; sin nombre literal dinámico.'})
 deleted=[]
 if args.aplicar:
  for item in candidates:
   file=ROOT/item['archivo'];assert file.resolve().is_relative_to(ROOT.resolve());assert hashlib.sha256(file.read_bytes()).hexdigest()==item['sha256'];file.unlink();deleted.append(item)
   for suffix in ['.import','.uid']:
    sidecar=ROOT/(item['archivo']+suffix)
    if sidecar.is_file():
     rel=sidecar.relative_to(ROOT).as_posix();blob=subprocess.run(['git','show',head+':'+rel],cwd=ROOT,stdout=subprocess.PIPE,stderr=subprocess.DEVNULL)
     if blob.returncode==0 and blob.stdout==sidecar.read_bytes():
      info={'archivo':rel,'bytes':sidecar.stat().st_size,'sha256':hashlib.sha256(sidecar.read_bytes()).hexdigest(),'respaldo':'git:'+head+':'+rel,'motivo':'Metadato del recurso retirado'};sidecar.unlink();deleted.append(info)
  retained=[row for row in catalog if (ROOT/row['path'].removeprefix('res://')).is_file()]
  catalogpath.write_text(json.dumps(retained,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
 report={'aplicado':args.aplicar,'commit_respaldo':head,'recursos_analizados':len(resources),'raices_protegidas':len(roots),'cierre_protegido':len(visited),'candidatos':candidates,'eliminados':deleted,'bytes_recuperados':sum(x['bytes'] for x in deleted),'catalogo_antes':len(catalog),'catalogo_despues':sum((ROOT/row['path'].removeprefix('res://')).is_file() for row in catalog),'conservados_por_politica':'Fuentes Blender, audio, imágenes ambiguas, licencias, pruebas, herramientas y recursos de recetas.'}
 output=ROOT/'Docs/OptimizacionFinal/Evidencias'/('limpieza.json' if args.aplicar else 'candidatos_limpieza.json');output.write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
 print('Candidatos',len(candidates),'eliminados',len(deleted),'bytes',report['bytes_recuperados'])
if __name__=='__main__':main()
