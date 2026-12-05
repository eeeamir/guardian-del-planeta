"""Blender 3.6: audit, conservative collapse, static sibling consolidation, FBX round trip.
Run: blender -b --disable-autoexec --python this.py -- audit|pilot|all PROJECT BASE
Originals are read only from BASE, never from a previous optimization pass.
"""
import bpy, bmesh, sys, json, math, hashlib, traceback, collections
from pathlib import Path
from mathutils import Vector
from mathutils.bvhtree import BVHTree
sys.path.insert(0, str(Path(__file__).parent))
from fbx_rotaciones_estables import install
install()
MODE, PROJECT, BASE = sys.argv[sys.argv.index('--')+1:]
PROJECT, BASE = Path(PROJECT), Path(BASE)
OUT = PROJECT/'Docs/Optimizacion'; OUT.mkdir(parents=True, exist_ok=True)
PILOT = {2:{'N08','O04','N01','O01','O10'},3:{'O16','O17','O03','N32','O12'},4:{'O15','O09','N16','N33'},5:{'O14','O17','N01','O16'}}
COLLISION_BOUNDS_M3={'N27','N28','N32','N33','N50','N52','O04','O12','O13'}
SOURCES = {str(p.relative_to(BASE)).replace('\\','/'): p.read_text(encoding='utf-8', errors='replace') for folder in ['Scripts','Scenes','Tests'] for p in (BASE/folder).rglob('*') if p.suffix in {'.gd','.tscn'}}
TEXT = '\n'.join(SOURCES.values())

def dump(p, value): p.write_text(json.dumps(value,ensure_ascii=False,indent=2),encoding='utf-8')
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def load(p):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=str(p),use_anim=True)
    bpy.context.view_layer.update()
def stats():
    meshes=[o for o in bpy.context.scene.objects if o.type=='MESH']; pts=[]; mats=set(); surfaces=0
    for o in meshes:
        o.data.calc_loop_triangles()
        pts.extend(o.matrix_world@v.co for v in o.data.vertices)
        used={p.material_index for p in o.data.polygons}; surfaces+=len(used)
        mats.update(o.data.materials[i].name for i in used if i<len(o.data.materials) and o.data.materials[i])
    bounds=[[min(v[i] for v in pts) for i in range(3)],[max(v[i] for v in pts) for i in range(3)]] if pts else [[0]*3]*2
    return dict(vertices=sum(len(o.data.vertices) for o in meshes),edges=sum(len(o.data.edges) for o in meshes),faces=sum(len(o.data.polygons) for o in meshes),triangles=sum(len(o.data.loop_triangles) for o in meshes),meshes=len(meshes),surfaces=surfaces,materials=sorted(mats),bounds=bounds,dimensions=[bounds[1][i]-bounds[0][i] for i in range(3)],objects={o.name:dict(type=o.type,parent=o.parent.name if o.parent else None,matrix=[list(r) for r in o.matrix_world],groups=len(o.vertex_groups) if o.type=='MESH' else 0) for o in bpy.context.scene.objects},armatures=sum(o.type=='ARMATURE' for o in bpy.context.scene.objects),actions=sorted(a.name for a in bpy.data.actions),shape_keys=sum(bool(o.data.shape_keys) for o in meshes),textures=[dict(name=i.name,path=i.filepath,packed=bool(i.packed_file)) for i in bpy.data.images])
def ratio(p):
    if p.parent.name in {'Enemigos','Jefes','Fauna'}: return .4434
    return {'Terreno':.2,'Pisos modulares':.2,'Vegetacion':.3,'Edificios':.3,'Decoracion':.25,'Obstaculos':.25}.get(p.parent.name,.35)
def optimize_mesh(o, target):
    original=o.data; original.calc_loop_triangles()
    if len(original.loop_triangles)<=24 or original.shape_keys or o.vertex_groups or o.animation_data or o.modifiers: return 'protected_or_minimal'
    verts=[v.co.copy() for v in original.vertices]; lo=Vector(tuple(min(v[i] for v in verts) for i in range(3))); hi=Vector(tuple(max(v[i] for v in verts) for i in range(3))); diag=(hi-lo).length
    if diag<1e-8:return 'degenerate_preserved'
    tree=BVHTree.FromPolygons(verts,[tuple(p.vertices) for p in original.polygons])
    used={p.material_index for p in original.polygons}
    # Collapse's delimit flags do not protect material borders. Preserve the original
    # tessellated colour regions with planar dissolve on multi-material components.
    if len(used)>1:
        o.data=original.copy();bpy.context.view_layer.objects.active=o
        mod=o.modifiers.new('Planos_y_materiales','DECIMATE');mod.decimate_type='DISSOLVE';mod.angle_limit=math.radians(.1);mod.delimit={'MATERIAL','UV','SEAM','SHARP','NORMAL'};mod.use_dissolve_boundaries=False
        bpy.ops.object.modifier_apply(modifier=mod.name);o.data.calc_loop_triangles()
        if len(o.data.loop_triangles)<len(original.loop_triangles) and used=={p.material_index for p in o.data.polygons}:
            return 'planar_material_boundaries'
        failed=o.data;o.data=original;bpy.data.meshes.remove(failed)
        return 'preserved_material_boundaries'
    for r in sorted({target,.5,.6,.75,.9}):
        if r<target:continue
        o.data=original.copy(); bpy.context.view_layer.objects.active=o
        mod=o.modifiers.new('Optimizacion','DECIMATE');mod.decimate_type='COLLAPSE';mod.ratio=r;mod.delimit={'MATERIAL','UV','SEAM','SHARP','NORMAL'}
        bpy.ops.object.modifier_apply(modifier=mod.name); me=o.data;me.calc_loop_triangles()
        vv=[v.co for v in me.vertices]
        if not vv:continue
        bb=[Vector(tuple(min(v[i] for v in vv) for i in range(3))),Vector(tuple(max(v[i] for v in vv) for i in range(3)))]
        # Keep component bounds and every material. Surface error is checked in both directions.
        good=len(me.loop_triangles)<len(original.loop_triangles) and used=={p.material_index for p in me.polygons} and max((bb[0]-lo).length,(bb[1]-hi).length)<diag*.005
        if good:
            candidate=BVHTree.FromPolygons([v.copy() for v in vv],[tuple(p.vertices) for p in me.polygons])
            samples=verts+[p.center.copy() for p in original.polygons]
            good=all(candidate.find_nearest(v)[3] is not None and candidate.find_nearest(v)[3]<diag*.012 for v in samples)
            good=good and all(tree.find_nearest(p.center)[3]<diag*.012 for p in me.polygons)
        if good:
            for poly in me.polygons:poly.use_smooth=False
            return 'collapse:'+str(r)
        failed=o.data;o.data=original;bpy.data.meshes.remove(failed)
    o.data=original
    return 'preserved_quality'
def bounding_contributors():
    """Keep extremal pieces intact: both actual vertices and transformed mesh AABBs
    feed UtilM3's normalization, collision size, and interaction radius."""
    records=[]
    for o in bpy.context.scene.objects:
        if o.type!='MESH' or not o.data.vertices:continue
        sets=[[o.matrix_world@v.co for v in o.data.vertices],[o.matrix_world@Vector(c) for c in o.bound_box]]
        records.append((o.name,[[[min(v[i] for v in points) for i in range(3)],[max(v[i] for v in points) for i in range(3)]] for points in sets]))
    protected=set()
    for kind in range(2):
        bounds=[[min(r[1][kind][0][i] for r in records) for i in range(3)],[max(r[1][kind][1][i] for r in records) for i in range(3)]]
        for name,boxes in records:
            if any(abs(boxes[kind][side][i]-bounds[side][i])<1e-5 for side in range(2) for i in range(3)):protected.add(name)
    return protected
def consolidate(p):
    # Only static leaf siblings, never interactive/dynamic categories. No referenced node removed.
    if p.parent.name not in {'Vegetacion','Edificios','Terreno','Pisos modulares','Decoracion'}:return []
    if any(x in p.stem.lower() for x in ['puerta','abrible','activable','temporal','movil','giratori']):return []
    groups=collections.defaultdict(list)
    for o in list(bpy.context.scene.objects):
        if o.type=='MESH' and not o.children and not o.modifiers and not o.vertex_groups and not o.animation_data and not o.data.shape_keys and o.name not in TEXT:
            groups[o.parent.name if o.parent else ''].append(o)
    removed=[]
    for group in groups.values():
        if len(group)<2:continue
        # Joining preserves world geometry and pivot of the active object. Other static leaves are removed.
        bpy.ops.object.select_all(action='DESELECT')
        for o in group:o.select_set(True)
        active=sorted(group,key=lambda o:o.name)[0];bpy.context.view_layer.objects.active=active
        removed.extend(o.name for o in group if o!=active)
        bpy.ops.object.join()
    return removed
def verify(before,after,removed):
    errors=[]
    if not after['triangles']:errors.append('empty')
    if before['materials']!=after['materials']:errors.append('materials')
    if max(abs(before['bounds'][j][i]-after['bounds'][j][i]) for j in range(2) for i in range(3))>max(before['dimensions'])*.005+1e-5:errors.append('bounds')
    if set(before['objects'])-set(after['objects'])!=set(removed):errors.append('object_names')
    for name,b in after['objects'].items():
        a=before['objects'].get(name)
        if not a or a['type']!=b['type'] or a['parent']!=b['parent']:errors.append('hierarchy:'+name);continue
        if max(abs(a['matrix'][i][j]-b['matrix'][i][j]) for i in range(4) for j in range(4))>5e-5:errors.append('transform:'+name)
    if before['actions']!=after['actions'] or before['armatures']!=after['armatures']:errors.append('animation')
    return errors
def main():
    paths=sorted((BASE/'Assets').rglob('*.fbx')); rows=[]
    if MODE!='audit':paths=[p for p in paths if p.relative_to(BASE).parts[1] in {f'Mundo {i}' for i in range(2,6)}]
    if MODE=='bounds_m3':paths=[p for p in paths if p.relative_to(BASE).parts[1]=='Mundo 3' and p.stem[:3] in COLLISION_BOUNDS_M3]
    for p in paths:
        rel=p.relative_to(BASE);world=int(rel.parts[1][-1]) if rel.parts[1].startswith('Mundo ') else 0
        if MODE=='pilot' and p.stem[:3] not in PILOT.get(world,set()):continue
        try:
            load(p); before=stats(); row=dict(path=rel.as_posix(),world=world,code=p.stem[:3],category=p.parent.name,sha256=sha(p),bytes_original=p.stat().st_size,original=before,dependencies=[name for name,text in SOURCES.items() if rel.as_posix() in text])
            if MODE!='audit':
                methods=collections.Counter(); removed=[]
                if world==2 and row['code']=='N14':
                    (PROJECT/rel).write_bytes(p.read_bytes());methods['preservado_por_capas_coplanares']=before['meshes']
                    row.update(status='revertido_calidad_visual',final=before,bytes_final=p.stat().st_size,visual_note='La consolidacion altera la visibilidad del cesped coplanar. Original conservado tras revisar la hoja de contacto completa.')
                elif world==5 and row['code']=='N51':
                    (PROJECT/rel).write_bytes(p.read_bytes());methods['preservado_caja_abrible']=before['meshes']
                    row.update(status='conservado_articulacion_futura',final=before,bytes_final=p.stat().st_size,visual_note='Conservar las piezas de la caja abrible para su futura apertura; recurso pequeno, sin consolidacion destructiva.')
                elif world==3 and row['code'] in {'N21','N22','N23','N24','O02','O03'}:
                    (PROJECT/rel).write_bytes(p.read_bytes());methods['preservado_colision_derivada']=before['meshes']
                    row.update(status='revertido_colision_derivada',final=before,bytes_final=p.stat().st_size,visual_note='El Mundo 3 ya fusiona estos edificios al cargar y deriva sus colisiones de la geometria. Se conserva el original para mantener exactamente la fisica existente.')
                elif before['armatures'] or before['actions'] or before['shape_keys']:row.update(status='conservado_animado',final=before,bytes_final=p.stat().st_size)
                else:
                    protected=bounding_contributors() if world==3 and row['code'] in COLLISION_BOUNDS_M3 else set()
                    row['protected_collision_bounds']=sorted(protected)
                    for o in list(bpy.context.scene.objects):
                        if o.type=='MESH':methods['preserved_collision_bounds' if o.name in protected else optimize_mesh(o,ratio(p))]+=1
                    removed=consolidate(p); expected=stats();dest=PROJECT/rel;temp=dest.with_suffix('.optimized.fbx')
                    bpy.ops.object.select_all(action='SELECT')
                    bpy.ops.export_scene.fbx(filepath=str(temp),use_selection=True,object_types={'EMPTY','MESH','ARMATURE'},global_scale=1.,apply_unit_scale=True,apply_scale_options='FBX_SCALE_UNITS',axis_forward='-Z',axis_up='Y',use_space_transform=True,bake_space_transform=False,mesh_smooth_type='FACE',use_tspace=True,add_leaf_bones=False,bake_anim=False,use_custom_props=True,path_mode='AUTO')
                    load(temp);after=stats();errors=verify(before,after,removed)
                    if errors:temp.unlink();row.update(status='revertido_validacion',errors=errors,final=before,bytes_final=p.stat().st_size)
                    elif after['triangles']==before['triangles'] and after['meshes']==before['meshes']:
                        temp.unlink();dest.write_bytes(p.read_bytes());row.update(status='conservado_suficientemente_optimizado',final=before,bytes_final=p.stat().st_size)
                    else:temp.replace(dest);row.update(status='optimizado',final=after,bytes_final=dest.stat().st_size)
                row.update(methods=dict(methods),removed_static_leaves=removed,ratio_initial=ratio(p))
            rows.append(row)
            if len(rows)%10==0:dump(OUT/f'{MODE}.json',rows)
            print('ASSET',MODE,rel, row.get('status','audit'),before['triangles'],row.get('final',before)['triangles'],flush=True)
        except Exception:
            rows.append(dict(path=rel.as_posix(),error=traceback.format_exc()));dump(OUT/f'{MODE}.json',rows);print(traceback.format_exc(),flush=True)
    dump(OUT/f'{MODE}.json',rows)
if __name__=='__main__':main()
