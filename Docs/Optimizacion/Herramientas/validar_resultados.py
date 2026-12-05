"""Compare independently imported Godot assets and verify the permitted Git scope."""
import sys,json,hashlib,re,subprocess,csv,statistics
from pathlib import Path
PROJECT=Path(sys.argv[1]).resolve();WORK=Path(sys.argv[2]).resolve();VERSION=sys.argv[3];OUT=PROJECT/'Docs/Optimizacion'
def read(p):return json.loads(p.read_text(encoding='utf-8'))
def numbers(s):return [float(x) for x in re.findall(r'[-+]?(?:\d*\.\d+|\d+)(?:[eE][-+]?\d+)?',s)]
def close(a,b,tol=0.0001):
    aa,bb=numbers(a),numbers(b)
    return len(aa)==len(bb) and all(abs(x-y)<tol for x,y in zip(aa,bb))
def assets():
    originals={x['path']:x for x in read(WORK/'base/snapshot.json')}; current=read(WORK/VERSION/'snapshot.json')
    records={x['path']:x for x in read(OUT/('pilot.json' if VERSION=='pilot' else 'all.json'))}
    results=[]
    for b in current:
        a=originals[b['path']];r=records.get(b['path'].removeprefix('res://'),{}); errors=list(b['errors']);removed=set(r.get('removed_static_leaves',[])) if r.get('status')=='optimizado' else set()
        if set(a['materials'])!=set(b['materials']):errors.append('material_resource_paths')
        if a['animations']!=b['animations']:errors.append('animations')
        if b['triangles']>a['triangles']:errors.append('triangle_increase')
        if b['surfaces']>a['surfaces']:errors.append('surface_increase')
        for name,node in a['nodes'].items():
            if name not in b['nodes']:
                if name.rsplit('/',1)[-1] not in removed:errors.append('missing_node:'+name)
            elif not close(node['transform'],b['nodes'][name]['transform']):errors.append('transform:'+name)
        for name in set(b['nodes'])-set(a['nodes']):errors.append('unexpected_node:'+name)
        diag=sum((a['bounds'][1][i]-a['bounds'][0][i])**2 for i in range(3))**.5
        bounds_delta=max(abs(a['bounds'][j][i]-b['bounds'][j][i]) for j in range(2) for i in range(3))
        if bounds_delta>diag*.005+1e-4:errors.append('bounds')
        if r and b['triangles']!=r['final']['triangles']:errors.append('godot_vs_fbx_triangle_count')
        results.append(dict(path=b['path'],status='PASS' if not errors else 'FAIL',errors=errors,bounds_delta=bounds_delta,triangles_before=a['triangles'],triangles_after=b['triangles'],vertices_before=a['vertices'],vertices_after=b['vertices'],meshes_before=a['meshes'],meshes_after=b['meshes'],surfaces_before=a['surfaces'],surfaces_after=b['surfaces']))
    if len(current)!=len(originals):results.append(dict(status='FAIL',errors=['asset_count']))
    (OUT/('VALIDACION_GODOT_'+VERSION.upper()+'.json')).write_text(json.dumps(results,ensure_ascii=False,indent=2),encoding='utf-8')
    print('Godot',len(results),'PASS',sum(x['status']=='PASS' for x in results),'FAIL',sum(x['status']!='PASS' for x in results))
    for x in results:
        if x['status']!='PASS':print(x.get('path'),x['errors'][:10])
    return results
def integrity():
    base=read(OUT/'BASE_Y_RESPALDO.json');changes=[];errors=[]
    for name,expected in base['tracked_sha256'].items():
        p=PROJECT/name; actual=hashlib.sha256(p.read_bytes()).hexdigest() if p.exists() else 'missing'
        if actual!=expected:
            changes.append(name)
            if not (re.match(r'Assets/Mundo [2-5]/.*\.fbx$',name) or name in {'Assets/LEEME_MUNDOS_2_5.md','Assets/TRAZABILIDAD_MUNDOS_2_5.md'}):errors.append(name)
    for name,expected in base['blender_masters_sha256'].items():
        if hashlib.sha256(Path(name).read_bytes()).hexdigest()!=expected:errors.append(name)
    result=dict(status='PASS' if not errors else 'FAIL',changed_original_files=changes,unexpected_changes=errors,world1_intact=not any(x.startswith('Assets/Mundo 1/') for x in changes),base=base['base_commit'])
    (OUT/'INTEGRIDAD_FINAL.json').write_text(json.dumps(result,ensure_ascii=False,indent=2),encoding='utf-8');print('Integridad',result['status'],'FBX modificados',sum(n.endswith('.fbx') for n in changes));return result
if __name__=='__main__':
    if VERSION=='integrity':integrity()
    else:assets()
