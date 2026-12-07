"""Kit cúbico autoral; fuentes Blender separadas y GLB optimizados por pivote.
Ejecutar con Blender 3.6 --background --python construir_assets.py.
No abre ni sobrescribe ningún modelo original del equipo.
"""
import bpy,math,json,sys
from pathlib import Path
from mathutils import Vector
ROOT=Path(__file__).resolve().parents[2]
DEST=ROOT/'Assets/RemodelacionDefinitiva';SRC=ROOT/'Art/RemodelacionDefinitiva'
PROOF=Path('C:/Users/allan/Downloads/Correccion_Definitiva_Mundos45_20261206/assets');PROOF.mkdir(parents=True,exist_ok=True)
DEST.mkdir(exist_ok=True,parents=True);SRC.mkdir(exist_ok=True,parents=True)
PA={'blanco':'ECF4F3','azul':'327FBC','cian':'40D5ED','metal':'4A5B70','oro':'F2BA42','madera':'C8914A','tabla':'E6B96E','arena':'E8CF91','verde':'80B540','hoja':'ACD84D','sombra':'58883A','roca':'747A91','roca2':'999EAF','negro':'273344','coral':'ED8B76','rosa':'EAA4C4','violeta':'8B549B','rojo':'C75047','amarillo':'FFE47B'}
REPORT=[];ROOTOBJ=None;MAT=None;GLOW={}
SELECTED=next((a.split('=',1)[1] for a in sys.argv if a.startswith('--solo=')),None)
def linear(v):return v/12.92 if v<=.04045 else ((v+.055)/1.055)**2.4
def color(c):
 h=PA.get(c,c).lstrip('#');return tuple(linear(int(h[i:i+2],16)/255) for i in (0,2,4))+(1,)
def new(name):
 global ROOTOBJ,MAT,GLOW
 bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
 ROOTOBJ=bpy.data.objects.new(name,None);bpy.context.collection.objects.link(ROOTOBJ)
 MAT=bpy.data.materials.new(name+'_ColorVertice');MAT.use_nodes=True
 p=MAT.node_tree.nodes.get('Principled BSDF');p.inputs['Roughness'].default_value=.82
 v=MAT.node_tree.nodes.new('ShaderNodeVertexColor');v.layer_name='Color'
 MAT.node_tree.links.new(v.outputs['Color'],p.inputs['Base Color']);GLOW={}
 return ROOTOBJ
def pivot(name,pos):
 o=bpy.data.objects.new(name,None);bpy.context.collection.objects.link(o);o.parent=ROOTOBJ;o.location=pos;return o
def box(name,pos,size,c='blanco',parent=None,bevel=.025,rot=(0,0,0),glow=False):
 bpy.ops.mesh.primitive_cube_add(size=1,location=pos,rotation=rot);o=bpy.context.object;o.name=name;o.scale=size
 bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
 if bevel and min(size)>.04:
  m=o.modifiers.new('Chaflan_cubico','BEVEL');m.width=min(bevel,min(size)*.18);m.segments=1
  bpy.ops.object.modifier_apply(modifier=m.name)
 if glow:
  if c not in GLOW:
   ma=bpy.data.materials.new('Luz_'+c);ma.use_nodes=True;p=ma.node_tree.nodes.get('Principled BSDF')
   p.inputs['Base Color'].default_value=color(c);p.inputs['Emission'].default_value=color(c);p.inputs['Roughness'].default_value=.5
   GLOW[c]=ma
  ma=GLOW[c]
 else:ma=MAT
 o.data.materials.append(ma)
 attr=o.data.color_attributes.new(name='Color',type='FLOAT_COLOR',domain='CORNER')
 rgba=color(c)
 for x in attr.data:x.color=rgba
 mw=o.matrix_world.copy();o.parent=parent or ROOTOBJ;o.matrix_world=mw
 return o
def bar(name,a,b,width,c='metal',parent=None):
 a,b=Vector(a),Vector(b);o=box(name,(a+b)/2,(width,width,(b-a).length),c,parent,bevel=.01)
 o.rotation_euler=(b-a).to_track_quat('Z','Y').to_euler();return o
def tire(name,pos,r=.22):
 bpy.ops.mesh.primitive_torus_add(major_segments=12,minor_segments=4,location=pos,major_radius=r,minor_radius=r*.32,rotation=(math.pi/2,0,0))
 o=bpy.context.object;o.name=name;o.data.materials.append(MAT);at=o.data.color_attributes.new(name='Color',type='FLOAT_COLOR',domain='CORNER')
 for x in at.data:x.color=color('negro')
 o.parent=ROOTOBJ
 return o
def stats():
 meshes=[o for o in bpy.context.scene.objects if o.type=='MESH'];tris=0
 for o in meshes:o.data.calc_loop_triangles();tris+=len(o.data.loop_triangles)
 return {'triangulos':tris,'mallas':len(meshes),'materiales':len({m.name for o in meshes for m in o.data.materials})}
def export(path):
 bpy.ops.object.select_all(action='SELECT')
 bpy.ops.export_scene.gltf(filepath=str(path),export_format='GLB',use_selection=True,export_yup=True,export_apply=True,export_colors=True,export_animations=False)
def finish(name):
 if SELECTED and name!=SELECTED:return
 before=stats();bpy.ops.wm.save_as_mainfile(filepath=str(SRC/(name+'_fuente.blend')))
 export(PROOF/(name+'_antes.glb'))
 # Join static pieces only within their original pivot; keep every animated hinge.
 groups={}
 for o in list(bpy.context.scene.objects):
  if o.type=='MESH':groups.setdefault(o.parent,[]).append(o)
 for par,obs in groups.items():
  if len(obs)<2:continue
  bpy.ops.object.select_all(action='DESELECT')
  for ob in obs:ob.select_set(True)
  bpy.context.view_layer.objects.active=obs[0];bpy.ops.object.join();obs[0].name=(par.name if par else name)+'_Malla'
 after=stats();bpy.ops.wm.save_as_mainfile(filepath=str(SRC/(name+'_optimizado.blend')));export(DEST/(name+'.glb'))
 bpy.context.view_layer.update()
 pts=[o.matrix_world@Vector(v) for o in bpy.context.scene.objects if o.type=='MESH' for v in o.bound_box]
 dims=[max(p[i] for p in pts)-min(p[i] for p in pts) for i in range(3)]
 REPORT.append({'asset':name,'origen':'Creado para la corrección definitiva; originales del equipo intactos','antes':before,'despues':after,'dimensiones_blender':dims,'fuente':str((SRC/(name+'_fuente.blend')).relative_to(ROOT)),'optimizado':str((DEST/(name+'.glb')).relative_to(ROOT))})
 print('ASSET_TERMINADO',name,before,after,flush=True)
# Maritime railing, blue and white. Not a stretched urban fence.
new('valla_marina')
for x in [-1,1]:
 box('Pilar',(x,0,.65),(.22,.30,1.30),'blanco');box('Tapa',(x,0,1.35),(.30,.38,.12),'blanco')
for z in [.22,1.12]:box('Pasamanos',(0,0,z),(2,.16,.14),'azul')
for x in [-.75,-.5,-.25,0,.25,.5,.75]:box('Barrote',(x,0,.65),(.075,.08,.86),'azul',bevel=.008)
finish('valla_marina')
new('valla_celeste')
for x in [-1,1]:box('Pilar',(x,0,.72),(.24,.32,1.44),'blanco');box('Tapa',(x,0,1.48),(.30,.38,.10),'cian')
for z in [.20,1.25]:box('Travesano',(0,0,z),(2,.13,.12),'blanco')
for x in [-.7,-.35,0,.35,.7]:box('Lama',(x,0,.72),(.085,.07,1.0),'metal',bevel=.008)
finish('valla_celeste')
new('muelle_modular')
for i in range(8):box('Tablon',(0,-.875+i*.25,.0),(2,.235,.12),'tabla' if i%3 else 'madera',bevel=.012)
for x in [-.78,.78]:box('Viga',(x,0,-.14),(.17,2,.20),'madera')
finish('muelle_modular')
new('poste_muelle')
box('Pilote',(0,0,.30),(.25,.25,1.3),'madera');box('Sombrerete',(0,0,.99),(.30,.30,.14),'oro')
for z in [.60,.68]:box('Cabo',(0,0,z),(.29,.29,.045),'arena',bevel=.01)
finish('poste_muelle')
new('palmera_costera')
for i in range(5):box('Tronco',(i*.055,0,.28+i*.52),(.36,.38,.57),'madera',bevel=.015)
for x,y,z,s in [(0,0,2.8,1.25),(-.8,0,2.65,1),(1,0,2.75,1),(0,.85,2.7,1),(0,-.85,2.8,1),(-.5,-.5,3.25,.9),(.55,.45,3.3,.9)]:
 box('Copa',(x+.22,y,z),(s,s,.75),'hoja' if z>2.8 else 'verde',bevel=.06)
for x,y in [(-.2,-.16),(.23,.15)]:box('Coco',(x+.22,y,2.35),(.20,.20,.22),'madera',bevel=.02)
finish('palmera_costera')
new('rocas_costera')
for i,(x,y,z,s) in enumerate([(-.45,0,.35,.8),(.3,.2,.55,1.05),(.2,-.5,.23,.52)]):box('Roca',(x,y,z),(s,s*.9,s*.85),'roca' if i%2 else 'roca2',bevel=.16,rot=(0,.1*i,.24*i))
finish('rocas_costera')
new('vegetacion_floral')
for x,y,s in [(-.35,0,.5),(.15,.23,.65),(.4,-.2,.4)]:
 box('Hojas',(x,y,s/2),(.28,.22,s),'verde',rot=(0,.25*x,x*.4),bevel=.02)
for x,y in [(-.2,-.3),(.25,.3)]:
 bar('Tallo',(x,y,0),(x,y,.55),.06,'sombra')
 for a,b in [(0,0),(.12,0),(-.12,0),(0,.12),(0,-.12)]:box('Petalo',(x+a,y+b,.55),(.14,.14,.1),'rosa' if x<0 else 'blanco',bevel=.02)
 box('Centro',(x,y,.6),(.08,.08,.08),'amarillo')
finish('vegetacion_floral')
new('borde_costero')
for i in range(4):box('Bloque',(i*.5-.75,0,-.15+(i%2)*.06),(.49,.38,.38),'blanco' if i%2 else 'roca2',bevel=.045)
finish('borde_costero')
new('plataforma_celeste')
box('Canto',(0,0,-.30),(2,2,.5),'metal',bevel=.11)
box('Losa',(0,0,-.025),(1.98,1.98,.10),'blanco',bevel=.045)
for x in [-.92,.92]:box('Borde',(x,0,.02),(.07,1.80,.045),'oro',bevel=.008)
for y in [-.92,.92]:box('Linea',(0,y,-.02),(1.72,.055,.06),'cian',bevel=.004)
finish('plataforma_celeste')
new('levitador')
box('Motor',(0,0,0),(.65,.65,.4),'metal');box('Luz',(0,0,-.21),(.43,.43,.12),'cian',glow=True)
bpy.ops.mesh.primitive_cone_add(vertices=4,radius1=.0,radius2=.27,depth=.6,location=(0,0,-.54),rotation=(0,0,math.pi/4));o=bpy.context.object;o.name='Propulsion';o.data.materials.append(GLOW['cian']);o.parent=ROOTOBJ
finish('levitador')
new('nube_cubica')
for x,y,z,s in [(0,0,0,1.5),(-.9,.2,-.12,1.1),(.85,.1,.0,1.25),(.2,.8,-.2,1),(-.3,-.7,-.25,1.1),(0,.1,.7,1.0)]:box('Vapor',(x,y,z),(s,s*.9,s*.8),'blanco',bevel=.14)
finish('nube_cubica')
new('portal_marino')
for x in [-1.8,1.8]:
 box('Columna',(x,0,1.45),(.56,.65,2.9),'roca');box('Franja',(x,-.34,1.3),(.20,.07,2.2),'azul');box('Luz',(x,-.38,2.5),(.25,.08,.35),'amarillo',glow=True)
box('Dintel',(0,0,3.0),(4.2,.72,.4),'blanco')
for z in [2.65,2.9]:
 for x,sgn in [(-.24,-1),(.24,1)]:box('Flecha',(x,-.42,z),(.56,.10,.12),'verde',rot=(0,sgn*.45,0),glow=True)
finish('portal_marino')
new('barrera_hoja')
box('Marco',(0,0,1.0),(3.2,.20,1.8),'madera')
for x in [-1.2,-.8,-.4,0,.4,.8,1.2]:box('Barrote',(x,-.13,1.05),(.13,.11,1.5),'azul')
for z in [.48,1.65]:box('Cinta',(0,-.22,z),(3.25,.12,.15),'oro')
box('Cerradura',(0,-.28,1.07),(.45,.12,.55),'amarillo')
finish('barrera_hoja')
new('cartel_tutorial')
for x in [-.75,.75]:box('Pie',(x,0,.65),(.13,.16,1.3),'madera')
box('Panel',(0,0,1.25),(2.0,.18,1.1),'tabla');box('Papel',(0,-.105,1.25),(1.80,.035,.87),'arena')
finish('cartel_tutorial')
# Purpose-built airborne station, not an urban facade.
new('estacion_aerea')
box('Base',(0,0,.15),(2.3,2.1,.30),'metal',bevel=.1)
box('Modulo',(0,0,.88),(2.0,1.8,1.25),'blanco',bevel=.08)
for x in [-.5,.5]:
 box('Pantalla',(x,-.92,.95),(.72,.07,.66),'azul')
 box('Datos',(x,-.97,1.0),(.5,.035,.07),'cian',glow=True)
box('Techo',(0,0,1.57),(2.2,2.0,.17),'blanco')
for x in [-.48,.48]:
 tire('Turbina',(x,-.13,1.74),.27)
 for a in [0,math.pi/2]:box('Aspa',(x,-.13,1.77),(.45,.07,.04),'roca2',rot=(0,0,a))
box('Antena',(.75,.65,2.02),(.055,.055,1.05),'metal')
box('Receptor',(.75,.65,2.38),(.5,.22,.4),'cian',rot=(.35,0,0))
finish('estacion_aerea')

new('jardin_restauracion')
for i in range(12):
 a=i*math.tau/12
 box('Piedra',(math.cos(a)*1.0,math.sin(a)*1.0,.22),(.48,.43,.38),'blanco' if i%3 else 'roca2',rot=(0,0,a),bevel=.06)
bpy.ops.mesh.primitive_cylinder_add(vertices=12,radius=.89,depth=.13,location=(0,0,.20));o=bpy.context.object;o.data.materials.append(MAT);o.parent=ROOTOBJ
at=o.data.color_attributes.new(name='Color',type='FLOAT_COLOR',domain='CORNER')
for x in at.data:x.color=color('cian')
for x,y in [(-.55,.2),(.45,.35),(.1,-.6)]:
 bar('Tallo',(x,y,.2),(x,y,.9),.07,'verde')
 for dx,dz in [(-.2,.7),(.2,.55)]:box('Brote',(x+dx,y,dz),(.35,.18,.18),'hoja',rot=(0,dx,0))
 box('Flor',(x,y,.94),(.23,.24,.12),'rosa',bevel=.03)
finish('jardin_restauracion')

# Enemies: articulated pivot groups retain their mobility after consolidation.
for name,air,advanced in [('cangrejo_contaminante',False,False),('dron_marino',True,True),('dron_atmosferico',True,False),('dron_tormenta',True,True)]:
 new(name);base='metal' if not air else 'blanco';accent='rojo' if not air else 'violeta' if advanced else 'azul'
 box('Cuerpo',(0,0,.65),(.85,.7,.68),base,bevel=.055)
 box('Visor',(0,-.37,.72),(.68,.08,.26),'negro')
 for x in [-.2,.2]:box('Ojo',(x,-.425,.74),(.12,.035,.09),'amarillo',glow=True)
 box('Tapa',(0,0,1.02),(.94,.77,.12),accent,bevel=.02)
 if air:
  for x in [-.7,.7]:
   p=pivot('Ala_'+('I' if x<0 else 'D'),(x*.65,0,.72))
   box('Ala',(x,0,.78),(.65,.65,.12),accent,p,bevel=.04)
   box('Motor',(x,0,.69),(.28,.28,.15),'metal',p)
   box('Chorro',(x,0,.55),(.18,.18,.18),'cian',p,glow=True)
  box('Aleta',(0,.38,.95),(.25,.1,.45),accent,rot=(.25,0,0))
 else:
  for x in [-.55,.55]:
   for y in [-.24,.24]:
    p=pivot('Pata_'+str(x)+'_'+str(y),(x*.7,y,.44))
    bar('Articulacion',(x*.7,y,.44),(x,y,.18),.12,'metal',p)
    box('Pie',(x,y-.04,.14),(.27,.26,.15),accent,p)
  for x in [-.7,.7]:
   p=pivot('Pinza_'+str(x),(x*.65,-.3,.7))
   bar('Brazo',(x*.65,-.3,.7),(x,-.65,.64),.13,'metal',p)
   for dx in [-.09,.09]:box('Dedo',(x+dx,-.75,.67),(.11,.32,.16),accent,p)
 finish(name)
# Garbage mantle augments O17 without replacing any original pivot or mesh.
new('kraken_residuos')
for i in range(12):
 a=i*2.399;x=math.cos(a)*(1.0+(i%2)*.35);y=math.sin(a)*.9
 box('Botella',(x,y,2.3+(i%3)*.18),(.25,.25,.65),'cian' if i%3 else 'blanco',rot=(.15*i,.15,-a))
 box('Tapon',(x,y,2.7+(i%3)*.18),(.12,.12,.15),'rojo')
for x,y in [(-.7,.6),(.7,.6)]:tire('Neumatico',(x,y,2.9),.30)
for j in range(7):
 x=-1.3+j*.43
 bar('Red',(x,-1.0,1.6),(x,1.0,2.7),.035,'tabla')
for j in range(6):
 y=-1+j*.4
 bar('Red',(-1.3,y,1.6+(y+1)*.55),(1.3,y,1.6+(y+1)*.55),.035,'tabla')
finish('kraken_residuos')
new('halo_solaris')
for i in range(20):
 a=i*math.tau/20
 # Upright ring in X/Z plane becomes Godot X/Y after export.
 box('Segmento',(math.sin(a)*2.2,.45,3.2+math.cos(a)*2.2),(.55,.10,.10),'oro',rot=(0,a,0),glow=True)
 if i%2==0:box('Rayo',(math.sin(a)*2.55,.45,3.2+math.cos(a)*2.55),(.22,.12,.35),'amarillo',rot=(0,a,0),glow=True)
finish('halo_solaris')
new('aerogenerador')
box('Pedestal',(0,0,.12),(.85,.85,.24),'oro',bevel=.08)
box('Torre',(0,0,1.38),(.22,.25,2.6),'blanco')
box('Generador',(0,0,2.65),(.43,.55,.42),'azul',bevel=.06)
rotor=pivot('Rotor',(0,-.35,2.65))
box('Eje',(0,-.38,2.65),(.24,.18,.24),'oro',parent=rotor,bevel=.04)
for i in range(3):
 a=i*math.tau/3
 direction=Vector((math.sin(a),0,math.cos(a)))
 start=Vector((0,-.40,2.65))+direction*.14
 end=Vector((0,-.40,2.65))+direction*1.15
 bar('Aspa_'+str(i),start,end,.17,'blanco',parent=rotor)
finish('aerogenerador')
if SELECTED and (DEST/'inventario_optimizacion.json').exists():
 previous=json.loads((DEST/'inventario_optimizacion.json').read_text(encoding='utf8'))
 REPORT=[e for e in previous if e['asset'] not in {n['asset'] for n in REPORT}]+REPORT
(DEST/'inventario_optimizacion.json').write_text(json.dumps(REPORT,ensure_ascii=False,indent=2),encoding='utf8')
print('KIT_COMPLETO',len(REPORT),flush=True)
