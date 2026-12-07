"""Compone escenas editables desde los contratos conservados en 302a895.
Uso: python Tools/Remodelacion/generar_nivel.py 4-1
No exporta ni modifica modelos. Las posiciones quedan escritas en el .tscn.
"""
from pathlib import Path
import re,json,subprocess,sys,math
ROOT=Path(__file__).resolve().parents[2]
CATALOGO=Path(__file__).with_name('catalogo.json')
CAT={a['id']:a['path'] for a in json.loads(CATALOGO.read_text(encoding='utf-8'))}
RUTAS={'4-1':'Mundo4/nivel_1_costa.tscn','4-2':'Mundo4/nivel_2_amenazas.tscn','4-3':'Mundo4/nivel_3_kraken.tscn','5-1':'Mundo5/nivel_1_vuelo.tscn','5-2':'Mundo5/nivel_2_escudos.tscn','5-3':'Mundo5/nivel_3_solaris.tscn'}
def vec(v):return 'Vector3('+', '.join(f'{x:.5f}'.rstrip('0').rstrip('.') if x else '0' for x in v)+')'
def quoted(t):return json.dumps(t,ensure_ascii=False)
class Escena:
 def __init__(self,ident):
  self.id=ident;self.w=int(ident[0]);self.n=int(ident[-1]);self.path='Scenes/'+RUTAS[ident]
  text=subprocess.check_output(['git','show','302a895:'+self.path],cwd=ROOT).decode('utf-8')
  self.ext=dict((i,(ty,p)) for ty,p,i in re.findall(r'\[ext_resource type="([^"]+)".*?path="([^"]+)" id="([^"]+)"',text))
  self.ext['tema']=('Script','res://Scripts/Sistemas/Avanzados/decoracion_tematica.gd')
  self.ext['station']=('Script','res://Scripts/Nivel/estacion_reciclaje.gd')
  self.ext['gate']=('Script','res://Scripts/Sistemas/Avanzados/compuerta.gd')
  self.ext['font']=('FontFile','res://Assets/Fonts/Fredoka/Fredoka-Medium.ttf')
  self.ext['fence']=('PackedScene','res://Assets/Mundo 1/Decoracion/Valla de Metal.fbx')
  self.sub=[];self.nodes=[];self.manifest=[];self.assets={}
  blocks=re.findall(r'^\[node (.*?)\]\s*\n(.*?)(?=^\[node |\Z)',text,re.M|re.S)
  self.game=[]
  for hdr,body in blocks:
   fields=dict(re.findall(r'(\w+)="([^"]*)"',hdr));parent=fields.get('parent','');name=fields['name'];path=name if parent=='.' else parent+'/'+name
   if parent=='07_Juego' or parent.startswith('07_Juego/'):
    if path.startswith(('07_Juego/BarreraAcceso','07_Juego/BarreraFinal')):continue
    self.game.append([hdr,body,path])
  self.material('sand',(0.77,.64,.35));self.material('edge',(.14,.35,.48));self.material('deck',(.46,.30,.15));self.material('tile',(.48,.59,.63));self.material('cyan',(.12,.62,.72));self.material('gold',(.92,.64,.14))
  self.node('Nivel','Node3D',None,{'script':'ExtResource("level")','numero':str(self.n),'fase_final':str(3 if ident=='4-3' else 4 if ident=='5-3' else 2),'distancia_camara':str(1.4 if self.n==3 else 1.25)})
  self.sub.append('[sub_resource type="Environment" id="env"]\nbackground_mode = 1\nbackground_color = Color(0.20, 0.47, 0.65, 1)\nambient_light_source = 3\nambient_light_color = Color(0.8, 0.9, 1, 1)\nambient_light_energy = 0.5')
  self.node('Ambiente','WorldEnvironment','.',{'environment':'SubResource("env")'})
  self.node('Sol','DirectionalLight3D','.',{'rotation_degrees':'Vector3(-55, -25, 0)','light_energy':'0.65','shadow_enabled':'true','directional_shadow_max_distance':'32.0','directional_shadow_mode':'0'})
  self.nodes.append('[node name="JugadorGuia" parent="." instance=ExtResource("guardian")]\nposition = Vector3(0, 0.94, 2)\nscript = ExtResource("player")\ncollision_mask = 1')
  self.nodes.append('[node name="HUD" parent="." instance=ExtResource("hud")]')
  self.node('Decoracion','Node3D','.');self.node('Arquitectura','Node3D','Decoracion');self.node('Restaurado','Node3D','Decoracion',{'visible':'false'})
  self.node('07_Juego','Node3D','.');self.node('Objetivos','Node3D','07_Juego')
 def node(self,name,typ,parent,props=None,groups=None):
  s=f'[node name="{name}" type="{typ}"'+(f' parent="{parent}"' if parent else '')+(f' groups={json.dumps(groups)}' if groups else '')+']'
  self.nodes.append(s+'\n'+'\n'.join(k+' = '+v for k,v in (props or {}).items()))
 def material(self,name,color):
  self.sub.append(f'[sub_resource type="StandardMaterial3D" id="m_{name}"]\nalbedo_color = Color({color[0]}, {color[1]}, {color[2]}, 1)\nroughness = 0.9')
 def box(self,name,pos,size,mat,parent='Decoracion/Arquitectura',solid=True):
  self.sub.append(f'[sub_resource type="BoxMesh" id="v_{name}"]\nsize = {vec(size)}\nmaterial = SubResource("m_{mat}")')
  self.node(name,'StaticBody3D' if solid else 'Node3D',parent,{'position':vec(pos)},['no_transparentar'] if mat in ['sand','deck','tile'] else None)
  self.node('Superficie','MeshInstance3D',parent+'/'+name,{'mesh':f'SubResource("v_{name}")'})
  if solid:
   self.sub.append(f'[sub_resource type="BoxShape3D" id="c_{name}"]\nsize = {vec(size)}')
   self.node('Colision','CollisionShape3D',parent+'/'+name,{'shape':f'SubResource("c_{name}")'})
 def floor(self,name,cx,cz,width,length,mat):
  # Chamfered plan, extrusion upwards: base -0.9, top exactly zero.
  x=width/2;z=length/2;c=.7
  poly=[(-x+c,-z),(x-c,-z),(x,-z+c),(x,z-c),(x-c,z),(-x+c,z),(-x,z-c),(-x,-z+c)]
  self.node(name,'CSGPolygon3D','Decoracion/Arquitectura',{'position':vec((cx,-.9,cz)),'rotation':'Vector3(1.5707963, 0, 0)','polygon':'PackedVector2Array('+', '.join(str(a) for pair in poly for a in pair)+')','depth':'0.9','material':f'SubResource("m_{mat}")','use_collision':'true','cast_shadow':'0'},['no_transparentar'])
  self.box(name+'Zocalo',(cx,-.72,cz),(width,.25,length),'edge',solid=False)
 def asset(self,name,aid,pos,size,rot=0,parent='Decoracion/Arquitectura',solid=False,blue=False,exact=False):
  key='r_'+aid.replace('-','_')
  if aid=='valla':path=self.ext['fence'][1];key='fence'
  else:path=CAT[aid];self.ext[key]=('PackedScene',path)
  props={'position':vec(pos),'rotation_degrees':vec((0,rot,0)),'script':'ExtResource("tema")','dimensiones':vec(size),'exacto':'true' if exact else 'false'}
  if name.startswith(('Perimetro','Nube','Tormenta','Pavimento','Placa','JuntaMuelle')) or aid in ['M4-A087','M4-A092']:props['proyecta_sombra']='false'
  if blue:props['tinte']='Color(0.16, 0.42, 0.68, 1)'
  self.node(name,'StaticBody3D' if solid else 'Node3D',parent,props)
  pp=parent+'/'+name
  self.node('ModeloAsset','Node3D',pp)
  self.nodes.append(f'[node name="Asset" parent="{pp}/ModeloAsset" instance=ExtResource("{key}")]')
  if solid:
   self.sub.append(f'[sub_resource type="BoxShape3D" id="c_{name}"]\nsize = {vec(size)}')
   self.node('Colision','CollisionShape3D',pp,{'position':vec((0,size[1]/2,0)),'shape':f'SubResource("c_{name}")'})
  self.manifest.append({'nodo':pp,'id':aid,'ruta':path,'posicion':pos,'dimensiones':size,'giro_y':rot,'colision':solid,'variante':'valla oficial azul local' if blue else 'instancia oficial','proposito':name})
 def sign(self,name,pos,text):
  self.asset(name+'Base',f'M{self.w}-'+('A084' if self.w==4 else 'A009'),pos,(1.7,1.7,1.2))
  self.node(name,'Label3D','Decoracion',{'position':vec((pos[0],pos[1]+1.8,pos[2])),'font':'ExtResource("font")','font_size':'30','pixel_size':'0.006','text':quoted(text),'billboard':'1','outline_size':'6'})
 def fence(self):
  for side,x in [('O',-13),('E',13)]:
   for i in range(14):self.asset(f'Perimetro{side}{i}','valla' if self.w==4 else 'M5-A005',(x,0,4-i*4),(4.05,3.5,.38),90,solid=True,blue=self.w==4,exact=True)
  for side,z in [('S',6),('N',-50)]:
   for i,x in enumerate([-10.8,-6.5,6.5,10.8]):self.asset(f'Perimetro{side}{i}','valla' if self.w==4 else 'M5-A005',(x,0,z),(4.4,3.5,.38),solid=True,blue=self.w==4,exact=True)
   self.asset(f'Perimetro{side}Centro','valla' if self.w==4 else 'M5-A005',(0,0,z),(8.7,3.5,.38),solid=True,blue=self.w==4,exact=True)
 def gate(self,name,z,phase=0,ids=None):
  self.sub.append(f'[sub_resource type="BoxShape3D" id="c_{name}"]\nsize = Vector3(25.6, 4, 0.5)')
  props={'position':vec((0,0,z))}
  if phase:props.update({'script':'ExtResource("gate")','fase_minima':str(phase),'objetivos_requeridos':'PackedStringArray('+','.join(quoted(a) for a in (ids or []))+')'})
  self.node(name,'StaticBody3D','07_Juego',props)
  self.node('Colision','CollisionShape3D','07_Juego/'+name,{'position':'Vector3(0, 2, 0)','shape':f'SubResource("c_{name}")'})
  self.node('Visual','Node3D','07_Juego/'+name)
  for i,x in enumerate([-10,-5,0,5,10]):self.asset(f'Modulo{i}',f'M{self.w}-'+('A025' if self.w==4 else 'A040'),(x,0,0),(5.1,4,.5),parent='07_Juego/'+name+'/Visual',exact=True)
  self.node('Aviso','Label3D','07_Juego/'+name,{'position':'Vector3(0, 3, 0)','font':'ExtResource("font")','font_size':'30','pixel_size':'0.006','text':quoted('Recupera la zona para abrir el acceso'),'billboard':'1'})
 def editgame(self,positions,ice=None):
  for hdr,body,path in self.game:
   name=path.split('/')[-1]
   if path.count('/')==1 and name.startswith('Reciclaje'):
    hdr=re.sub(r' instance=ExtResource\("[^"]+"\)', '',hdr).replace('name="'+name+'"','name="'+name+'" type="Node3D"')
    body+='\nscript = ExtResource("station")\n'
    before=len(self.nodes)
    self.asset(name+'Equipo',('M4-A031' if self.w==4 and 'Flotante' in name else 'M4-A017'),(0,0,0),(3.0,2.0,2.0),parent=path)
    station_children=self.nodes[before:];self.nodes=self.nodes[:before]
   else:station_children=[]
   if path=='07_Juego/Objetivos' or path=='07_Juego':continue
   if path in positions or name in positions and path.count('/')<=2:
    value=vec(positions.get(path,positions.get(name)))
    body=re.sub(r'^position = .*$', 'position = '+value,body,flags=re.M) if re.search(r'^position = ',body,re.M) else 'position = '+value+'\n'+body
   if ice and path.startswith('07_Juego/Objetivos/H'):
    center,length=ice['01' if '01' in name else '02']
    origen=positions[name]
    center=tuple(a-b for a,b in zip(center,origen))
    center=(center[0],-.14-origen[1],center[2])
    for k,v in [('centro_hielo',vec(center)),('longitud_hielo',str(length))]:
     body=re.sub(r'^'+k+r' = .*$',k+' = '+v,body,flags=re.M) if re.search(r'^'+k+' = ',body,re.M) else body+'\n'+k+' = '+v+'\n'
   if path=='07_Juego/Jefe/Estado':body=re.sub(r'^font_size = .*$', 'font_size = 32',body,flags=re.M)
   if path.count('/')==1 and ('dispensador.gd' in self.ext.get(re.search(r'ExtResource\("([^"]+)"\)',body).group(1) if re.search(r'ExtResource\("([^"]+)"\)',body) else '',('',''))[1]):
    body+='\nrecursos = PackedStringArray('+','.join(quoted(v) for v in (['criogenia','red','energia'] if self.w==4 else ['estabilizacion','energia','filtro','semillas','red'] if self.n==3 else ['estabilizacion','energia']))+')\n'
   self.nodes.append('[node '+hdr+']\n'+body.strip())
   self.nodes.extend(station_children)
 def sea(self):
  self.ext['water_shader']=('Shader','res://Assets/Mundo 4/Terreno/oceano.gdshader')
  self.sub.append('[sub_resource type="ShaderMaterial" id="water"]\nresource_local_to_scene = true\nshader = ExtResource("water_shader")')
  self.sub.append('[sub_resource type="BoxMesh" id="water_mesh"]\nsize = Vector3(100, 0.1, 120)')
  self.node('AmbienteVisual','MeshInstance3D','.',{'position':'Vector3(0, -0.48, -22)','mesh':'SubResource("water_mesh")','material_override':'SubResource("water")'},['no_transparentar'])
 def ocean(self):
  self.sea();self.fence()
  if self.n==1:
   self.floor('CostaAprendizaje',0,.5,25.8,11,'sand');self.floor('MuelleServicio',0,-20,24,7,'deck');self.floor('CostaRecuperacion',0,-40,25,19,'sand')
   # Caletas as deliberate small islands, never a permanent bridge across water.
   self.floor('CaletaOeste',-9,-11,4,5,'sand');self.floor('CaletaEste',9,-12,4,4,'sand')
   pos={'R01':(-2,0,-2),'R02':(-6,0,-9),'R03':(6,0,-12),'B01':(-7,-.2,-25),'R04':(6,0,-28),'F01':(-6,0,-28),'R05':(-6,0,-44)}
   self.gate('CompuertaCosta',-24,2)
   self.sign('AprendizajeBotas',(-6,0,2),'Camina sobre agua: botas criogénicas');self.sign('AprendizajeRed',(6,0,2),'Q: Red · clic: recoge y rescata')
  elif self.n==2:
   self.floor('CostaInicial',0,.5,25.8,11,'sand');self.floor('MuelleDescanso',0,-22.5,22,11,'deck');self.floor('EstacionFinal',0,-43.5,25.8,13,'sand')
   pos={'F01':(4,0,-5),'R01':(-4,0,-4),'F02':(-6,0,-29.8),'S01':(6,-.25,-31.5),'R02':(-4,0,-41),'R03':(4,0,-44),'F03':(8,0,-34),'H01':(0,0,-4.5),'H01R':(2,0,-18),'H02':(0,0,-27.5),'H02R':(2,0,-37.5)}
   self.sign('UsoHielo',(-6,0,2),'E: hielo renovable · vuelve antes de 24 s')
  else:
   self.floor('Antesala',0,.5,25.8,11,'sand');self.floor('UmbralArena',0,-17,24,3,'deck');self.floor('FondoArena',0,-34,24,3,'deck')
   self.floor('PasoOeste',-10.8,-25.5,4,20,'deck');self.floor('PasoEste',10.8,-25.5,4,20,'deck');self.floor('EstacionNucleo',0,-44,25,12,'sand')
   pos={'ResiduoAcceso':(0,0,-3),'Jefe':(0,-.1,-25),'F01':(-6,0,-21),'F02':(6,0,-26),'F03':(-5,0,-31),'R01':(-6,0,-44),'BalizaArena':(-10,0,-20),'BalizaFinal':(-5,0,-40),'ReciclajeFlotante':(6,0,-42),'H01':(0,0,-4.5),'H01R':(2,0,-16.2),'H02':(0,0,-34.5),'H02R':(2,0,-38.5),'DispensadorArena':(10,0,-24),'OleajeCruce':(0,0,-12),'GolpesKraken':(0,0,-25),'OleajeNucleo':(0,0,-35)}
   self.gate('BarreraAcceso',-6)
   self.sign('RetoKraken',(-6,0,2),'Retira el plástico para entrar')
  common={'BalizaEntrada':(-4,0,2),'ReciclajeEntrada':(7,0,1),'Dispensador':(10,0,-1),'CapsulaEntrada':(-8,0,0),'Ficha1':(-2,0,0),'Ficha2':(2,0,-2),'EcoDato1':(-8,0,-2),'EcoDato2':(-8,0,-21),'EcoDato3':(8,0,-46),'Salida':(0,0,-47),'BalizaMedia':(-7,0,-19),'BalizaFinal':(-5,0,-40),'ReciclajeFlotante':(6,0,-42),'CapsulaArena':(9,0,-20)}
  common.update({'BalizaCentral':(-6,0,-20),'ReciclajeFinal':(6,0,-41),'ReservaMuelle':(-9,0,-20),'CapsulaFinal':(5,0,-19),'DispensadorMar':(-10,0,-22),'ReservaFlotante':(9,0,-41),'ReciclajeIsla':(10,0,-18),'CapsulaMar':(-10,0,-29),'BalizaArena':(-7,0,-20),'Ficha3':(-3,0,-3),'Ficha4':(4,0,-20),'Ficha5':(-4,0,-42)})
  if self.n==3:common.update({'EcoDato2':(-10.5,0,-27),'ReciclajeIsla':(10.5,0,-19),'DispensadorMar':(-10.5,0,-23),'CapsulaMar':(10.5,0,-30)})
  common.update(pos)
  ice={'01':((0,0,-11),13),'02':((0,0,-32.4),10.2)} if self.n==2 else {'01':((0,0,-10.5),12),'02':((0,0,-36.5),5)}
  self.editgame(common,ice)
  # Purposeful coastal clusters outside the 4m central lane. No invented palms.
  for j,(x,z) in enumerate([(-10,2),(10,3),(-11,-42),(11,-47)]):
   self.asset(f'RocaCostera{j}','M4-A104',(x,0,z),(2.3,2.8,2.3),j*90,solid=True)
  self.asset('FaroEntrada','M4-A083',(-10,0,-2),(2,4.5,2),solid=True)
  self.asset('GruaServicio','M4-A021',(9,0,-20 if self.n<3 else -44),(2.4,4.2,2.4),180,solid=True)
  for j,z in enumerate([-7,-13,-29,-35]):
   for x in [-11.6,11.6]:self.asset(f'Boya{j}{"O" if x<0 else "E"}','M4-A087',(x,-.2,z),(.7,1.0,.7))
  for i,(x,z) in enumerate([(-8,-8),(8,-10),(-7,-14),(7,-29),(-8,-32),(8,-35),(-6,-39)]):
   self.asset(f'Coral{i}','M4-A119',(x,-.5,z),(1.8,1.2,1.8),parent='Decoracion')
   self.asset(f'CoralSano{i}','M4-A120',(x,-.5,z),(1.8,1.2,1.8),parent='Decoracion/Restaurado')
  for j,(x,z) in enumerate([(-11,-9),(11,-13),(-11,-30),(11,-34)]):self.asset(f'Arrecife{j}','M4-A111',(x,-.4,z),(2,1.6,2))
  if self.n<3:self.asset('MuelleOriginal','M4-A092',(0,-.13,-20 if self.n==1 else -22.5),(22,.15,6.8 if self.n==1 else 10.8),exact=True)
  self.asset('RecuperacionMarina','M4-A022',(-6,0,-38 if self.n==1 else -46),(3.5,2.8,3.5),parent='Decoracion/Restaurado')
  for j,z in enumerate([-18,-20,-22] if self.n==1 else [-19,-22,-25] if self.n==2 else [-17,-34]):
   self.box('JuntaMuelle'+str(j),(0,.006,z),(21,.012,.035),'gold',solid=False)
  for j,(x,z) in enumerate([(-10,-38),(10,-39),(-10,-46),(10,-44)]):self.asset('CostaRocosa'+str(j),'M4-A116',(x,0,z),(2.5,2,2.5))
  self.sign('SalidaVisible',(9,0,-47),'Restauración · salida al norte')
 def sky(self):
  self.fence()
  self.floor('EstacionEntrada',0,-1.5,25.8,15,'tile')
  self.floor('DistribuidorCentral',0,-23,10,12,'tile')
  for name,x,z,w,l in [('Entrada',0,-2,24.6,13.5),('Centro',0,-23,9.6,11.6),('Final',0,-43.5,24.6,12.5)]:self.asset('Pavimento'+name,'M5-A094',(x,-.13,z),(w,.15,l),exact=True)
  self.floor('EstacionFinal',0,-43.5,25.8,13,'tile')
  for lado,x in [('O',-9),('E',9)]:
   self.floor('Isla'+lado,x,-23,6,9,'tile')
   self.floor('Conexion'+lado,(-5.5 if x<0 else 5.5),-23,2.5,2.2,'tile')
   self.asset('Placa'+lado,'M5-A094',(x,-.78,-23),(5.8,.8,8.5),exact=True)
  common={'BalizaEntrada':(-3.5,0,1),'BalizaArena':(3,0,-19),'BalizaFinal':(-3,0,-39),'ReciclajeEntrada':(8,0,1),'ReciclajeCentral':(9,0,-25),'ReciclajeFinal':(8,0,-46),'SuministrosEntrada':(-8,0,-6),'SuministrosCentro':(-9,0,-25),'ReservaFinal':(-9,0,-42),'Capsula1':(6,0,-6),'Capsula2':(3,0,-26),'EcoDato1':(-6,0,0),'EcoDato2':(-9,0,-20),'EcoDato3':(9,0,-48),'Salida':(0,0,-48),'Ficha1':(-2,0,-2),'Ficha2':(2,0,-4),'Ficha3':(-3,0,-7),'Ficha4':(3,0,-22),'Ficha5':(-4,0,-44),'V01':(0,0,-8),'V01R':(-2,0,-18),'V02':(0,0,-28),'V02R':(-2,0,-38)}
  if self.n==1:
   common.update({'N01':(-4,0,-5),'N02':(-8,0,-22),'N03':(8,0,-22),'N04':(-5,0,-42),'E01':(5,1.3,-44),'N05':(-3,0,-47),'PulsoNodo':(0,0,-23)})
  elif self.n==2:
   common.update({'S01':(4,0,-5),'N01':(-8,0,-22),'S02':(8,0,-22),'E01':(-5,1.3,-43),'S03':(4,0,-43),'N02':(-3,0,-47),'ZonaUVEntrada':(0,0,-5),'ZonaUVCentro':(0,0,-23),'ZonaUVFinal':(0,0,-43)})
   self.gate('CompuertaEscudos',-34,2)
  else:
   common.update({'R01':(-4,0,-5),'R02':(-3,0,-19),'R03':(3,0,-25),'P01':(-8,0,-21),'P02':(8,0,-21),'N01':(0,0,-23),'A01':(-8,0,-25),'A02':(8,0,-25),'W01':(-3,0,-26),'W02':(3,0,-20),'N02':(-6,0,-41),'N03':(6,0,-43),'N04':(-5,0,-47),'Jefe':(0,0,-44),'PulsoEscudo':(0,0,-23),'PulsoRestauracion':(0,0,-23),'PulsoPurificacion':(0,0,-23),'PulsoSolaris':(0,0,-43)})
   self.gate('BarreraAcceso',-10.5);self.gate('BarreraFinal',-31.5)
  # Preserve objective IDs, tools, flight costs and phase dependencies.
  for hdr,body,path in self.game:
   if path.startswith('07_Juego/Objetivos/V'):
    name=path.split('/')[-1]
    dest={'V01':(0,1.2,-18),'V01R':(0,1.2,-8),'V02':(0,1.2,-38),'V02R':(0,1.2,-27)}[name]
    i=self.game.index([hdr,body,path]);self.game[i][1]=re.sub(r'^destino = .*$', 'destino = '+vec(dest),body,flags=re.M)
  self.editgame(common)
  for lado,x in [('O',-9),('E',9)]:
   self.asset('Edificio'+lado,'M5-A016' if x<0 else 'M5-A017',(x,0,-3),(3.4,4.5,3.4),solid=True)
   self.asset('Torre'+lado,'M5-A020',(x,0,-40),(2.7,4.5,2.7),solid=True)
   for j,z in enumerate([2,-7,-38,-48]):self.asset('Jardin'+lado+str(j),'M5-A008',(x,0,z),(1.8,1.1,1.4))
  for j,(x,z) in enumerate([(-17,2),(17,-5),(-17,-15),(17,-23),(-17,-33),(17,-44),(-10,-53),(8,10)]):
   self.asset('NubeExterior'+str(j),'M5-A003',(x,-3,z),(7,3.5,6),j*45)
  for j,z in enumerate([-13,-33]):
   for x in [-7,7]:self.asset('NubeCruce'+str(j)+('O' if x<0 else 'E'),'M5-A001',(x,-3,z),(3.4,2,3))
  if self.n>=2:
   requisitos=[['S01'],['N01','S02'],['E01','S03','N02']] if self.n==2 else [['R01'],['A01','A02'],['N02','N03','S01']]
   for sector,z in enumerate([-5,-23,-44]):
    parent='Decoracion/Contaminacion'+str(sector)
    self.node('Contaminacion'+str(sector),'Node3D','Decoracion',{'metadata/objetivos':'PackedStringArray('+','.join(quoted(a) for a in requisitos[sector])+')'})
    for lado,x in [('O',-10),('E',10)]:self.asset('Tormenta'+lado,'M5-A004',(x,1.2,z),(3.5,2,3),parent=parent)
  for j,z in enumerate([1,-3,-6,-20,-26,-39,-47]):self.box('GuiaSuelo'+str(j),(0,.009,z),(1.3,.018,.18),'gold',solid=False)
  self.sign('AprendizajeVuelo',(-5.5,0,2),'E: despegue · 30 energía · recarga al aterrizar')
  self.sign('AprendizajeHerramienta',(5.5,0,2),'Q: herramienta · clic: estabiliza' if self.n<3 else 'Limpia, recoge y clasifica el escudo')
  self.sign('Llegada',(9,0,-48),'Salida · completa la restauración')
 def write(self):
  body='\n\n'.join(self.nodes)
  ids=set(re.findall(r'ExtResource\("([^"]+)"\)',body))
  ids.update(re.findall(r'ExtResource\("([^"]+)"\)','\n'.join(self.sub)))
  header='[gd_scene format=3]\n\n'+'\n'.join(f'[ext_resource type="{self.ext[i][0]}" path="{self.ext[i][1]}" id="{i}"]' for i in sorted(ids))
  (ROOT/self.path).write_text(header+'\n\n'+'\n\n'.join(self.sub)+'\n\n'+body+'\n',encoding='utf-8')
  out=ROOT/'Docs/Remodelacion/Mundos4y5';out.mkdir(parents=True,exist_ok=True)
  (out/(self.id+'_assets.json')).write_text(json.dumps(self.manifest,indent=2,ensure_ascii=False),encoding='utf-8')
  contratos=[]
  for hdr,props in re.findall(r'^\[node (.*?)\]\n(.*?)(?=^\[node |\Z)',body,re.M|re.S):
   campos=dict(re.findall(r'(\w+)=\"([^\"]*)\"',hdr));parent=campos.get('parent','')
   if not parent.startswith('07_Juego'):continue
   contratos.append({'nodo':parent+'/'+campos['name'],'declaracion':hdr,'propiedades':dict(re.findall(r'^([a-zA-Z_/]+) = (.*)$',props,re.M))})
  (out/(self.id+'_contratos.json')).write_text(json.dumps(contratos,indent=2,ensure_ascii=False),encoding='utf-8')
  print(self.id,self.path,len(self.manifest),'instancias oficiales explícitas')
if __name__=='__main__':
 e=Escena(sys.argv[1])
 if e.w==4:e.ocean()
 else:e.sky()
 e.write()
