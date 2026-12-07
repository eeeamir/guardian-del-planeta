"""Composición explícita basada en las seis láminas aprobadas.
Conserva los contratos del estado local anterior en Art/.../contratos_originales.json.
"""
from pathlib import Path
import sys,re,json,math
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'Remodelacion'))
from generar_nivel import Escena,vec,quoted,CAT,RUTAS,ROOT
ORIG=json.loads((ROOT/'Art/RemodelacionDefinitiva/contratos_originales.json').read_text(encoding='utf8'))
for p in (ROOT/'Assets/RemodelacionDefinitiva').glob('*.glb'):CAT['RD-'+p.stem]='res://'+p.relative_to(ROOT).as_posix()
def rgb(h):
 a=[int(h[i:i+2],16)/255 for i in (0,2,4)]
 return tuple(x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4 for x in a)
class Definitiva(Escena):
 def __init__(self,id):
  super().__init__(id)
  src=ORIG[id]
  self.ext.update({i:(ty,p) for ty,p,i in re.findall(r'\[ext_resource type="([^"]+)".*?path="([^"]+)" id="([^"]+)"',src)})
  self.ext['aux']=('Script','res://Scripts/Sistemas/Avanzados/enemigo_auxiliar.gd')
  self.ext['preview']=('Script','res://Scripts/Sistemas/Avanzados/solo_editor.gd')
  self.ext['wind_anim']=('Script','res://Scripts/Sistemas/Avanzados/aerogenerador.gd')
  self.game=[]
  for hdr,body in re.findall(r'^\[node (.*?)\]\s*\n(.*?)(?=^\[node |\Z)',src,re.M|re.S):
   f=dict(re.findall(r'(\w+)="([^"]*)"',hdr));par=f.get('parent','');name=f['name'];path=par+'/'+name
   if not par.startswith('07_Juego'):continue
   if path.startswith(('07_Juego/Barrera','07_Juego/Compuerta')):continue
   self.game.append([hdr,body,path])
  for k,h in {'sand':'E5C27D','edge':'D3AF64','deck':'BA884B','tile':'DBE6ED','cyan':'31D0EA','gold':'E9B94C'}.items():
   self.sub=[x for x in self.sub if not x.startswith('[sub_resource type="StandardMaterial3D" id="m_'+k+'"]')];self.material(k,(.76,.70,.51) if k=='sand' else rgb(h))
  # Clear, sunny ocean / blue aerial depth. Restoration is in the scenery, not a neon filter.
  self.sub=[x.replace('Color(0.20, 0.47, 0.65, 1)','Color(0.11, 0.39, 0.70, 1)').replace('ambient_light_energy = 0.5','ambient_light_energy = 0.25') for x in self.sub]
  self.nodes=[x.replace('light_energy = 0.65','light_energy = 0.60').replace('distancia_camara = 1.4','distancia_camara = 1.3').replace('distancia_camara = 1.25','distancia_camara = 1.15') for x in self.nodes]
  if self.w==5:
   for k,h in {'slab':'6D7F9A','junta':'B7CADB','jardin':'83B956'}.items():self.material(k,rgb(h))
  self.node('Vegetacion','Node3D','Decoracion');self.node('Detalles','Node3D','Decoracion')
  if self.w==5:self.node('Animados','Node3D','Decoracion')
  self.extras=[];self.pos={};self.ice={};self.flight={};self.deps={}
 def kit(self,name,model,p,size,rot=0,parent='Decoracion/Arquitectura',solid=False,exact=False,trunk=None):
  self.asset(name,'RD-'+model,p,size,rot,parent=parent,solid=solid,exact=exact)
  # Per-instance shadow and trunk limits preserve the silhouette and camera occlusion.
  idx=next(i for i in range(len(self.nodes)-1,-1,-1) if self.nodes[i].startswith('[node name="'+name+'" '))
  if model in ['valla_marina','valla_celeste','nube_cubica','levitador','plataforma_celeste','muelle_modular']:
   self.nodes[idx]=re.sub(r'\nproyecta_sombra = false','',self.nodes[idx])+'\nproyecta_sombra = false'
  if trunk:self.nodes[idx]+='\ndimensiones_colision = '+vec(trunk)
 def ground(self,name,x,z,w,l,kind='sand'):
  self.floor(name,x,z,w,l,'slab' if kind=='tile' else kind)
  if kind=='tile':
   # One chamfered top follows the physical footprint; subtle seams replace repeated gold strips.
   xx=w/2;zz=l/2;c=.7
   poly=[(-xx+c,-zz),(xx-c,-zz),(xx,-zz+c),(xx,zz-c),(xx-c,zz),(-xx+c,zz),(-xx,zz-c),(-xx,-zz+c)]
   self.node(name+'Losa','CSGPolygon3D','Decoracion/Arquitectura',{'position':vec((x,-.025,z)),'rotation':'Vector3(1.5707963,0,0)','polygon':'PackedVector2Array('+','.join(str(a) for pair in poly for a in pair)+')','depth':'0.045','material':'SubResource("m_tile")','cast_shadow':'0'})
   for i in range(1,math.ceil(w/2)):
    dx=-w/2+i*w/math.ceil(w/2)
    self.box(name+'JuntaX'+str(i),(x+dx,.023,z),(.018,.006,l-1.45),'junta',solid=False)
   for j in range(1,math.ceil(l/2)):
    dz=-l/2+j*l/math.ceil(l/2)
    self.box(name+'JuntaZ'+str(j),(x,.023,z+dz),(w-1.45,.006,.018),'junta',solid=False)
  if kind=='deck':
   # Tiled wood or white/cyan manufactured surfaces follow the collision footprint.
   modelo='muelle_modular' if kind=='deck' else 'plataforma_celeste'
   nx=math.ceil(w/2);nz=math.ceil(l/2);tw=w/nx;tl=l/nz
   for i in range(nx):
    for j in range(nz):
     self.kit(name+'Baldosa%d_%d'%(i,j),modelo,(x-w/2+(i+.5)*tw,-.49 if kind=='tile' else -.31,z-l/2+(j+.5)*tl),(tw,.51 if kind=='tile' else .33,tl),exact=True)
  if self.w==5:
   for j,(dx,dz) in enumerate([(-w*.32,-l*.3),(w*.32,-l*.3),(-w*.32,l*.3),(w*.32,l*.3)]):
    self.kit(name+'Levitador'+str(j),'levitador',(x+dx,-1.2,z+dz),(1.1,1.2,1.1))
 def fence(self):
  model='valla_marina' if self.w==4 else 'valla_celeste'
  for lado,x in [('O',-14),('E',14)]:
   for i in range(20):self.kit('Valla'+lado+str(i),model,(x,0,4-i*2),(2.03,1.5,.35),90,solid=True,exact=True)
  for lado,z in [('Entrada',5),('Salida',-36)]:
   for i,x in enumerate([-13,-11,-9,-7,-5,5,7,9,11,13]):self.kit('Valla'+lado+str(i),model,(x,0,z),(2.04,1.5,.35),solid=True,exact=True)
  self.kit('ArcoSalida','portal_marino',(0,0,-35.5),(4.8,3.4,1.0),solid=False)
  # Entrance side leaves an intentional doorway on solid land, with a lower safety curb.
  self.box('UmbralEntrada',(0,-.15,5),(7,.3,.5),'edge')
 def gate(self,name,z,phase=1,ids=None,width=24):
  self.sub.append(f'[sub_resource type="BoxShape3D" id="c_{name}"]\nsize = Vector3(3.5, 2.3, 0.32)')
  self.node(name,'StaticBody3D','07_Juego',{'position':vec((0,0,z)),'script':'ExtResource("gate")','fase_minima':str(phase),'objetivos_requeridos':'PackedStringArray('+','.join(quoted(a) for a in (ids or []))+')'})
  p='07_Juego/'+name
  self.node('Colision','CollisionShape3D',p,{'position':'Vector3(0,1.15,0)','shape':f'SubResource("c_{name}")'})
  self.node('Visual','Node3D',p);self.node('Hoja','Node3D',p+'/Visual')
  self.kit('Puerta','barrera_hoja',(0,0,0),(3.6,2.2,.35),parent=p+'/Visual/Hoja',exact=True)
  self.kit('Arco','portal_marino',(0,0,0),(4.8,3.2,.9),parent=p+'/Visual')
  for lado in [-1,1]:
   for i in range(int((width/2-2.3)/2)):
    self.kit('Baranda'+str(lado)+'_'+str(i),'valla_marina' if self.w==4 else 'valla_celeste',(lado*(3.3+2*i),0,0),(2.05,1.5,.35),parent=p+'/Visual',solid=True,exact=True)
  self.node('Aviso','Label3D',p,{'position':'Vector3(0,2.35,0)','font':'ExtResource("font")','font_size':'30','pixel_size':'0.006','text':quoted('Acceso condicionado · recupera la zona'),'billboard':'1'})
 def sign(self,name,p,text,icon=None):
  self.kit(name+'Panel','cartel_tutorial',p,(3.1,2.0,.45),rot=0,parent='Decoracion/Detalles')
  self.node(name,'Label3D','Decoracion/Detalles',{'position':vec((p[0],p[1]+2.25,p[2])),'text':quoted(text),'font':'ExtResource("font")','font_size':'30','pixel_size':'0.006','billboard':'1','outline_size':'7'})
  if icon:
   if icon in ['res://Assets/UI/HUD/botas.png','res://Assets/UI/Herramientas/red.png','res://Assets/UI/Herramientas/estabilizar.png']:
    icon='res://Assets/RemodelacionDefinitiva/Guias/'+icon.rsplit('/',1)[1]
   key='ico_'+name;self.ext[key]=('Texture2D',icon)
   width=96
   if not icon.endswith('.svg'):
    data=(ROOT/icon.removeprefix('res://')).read_bytes();width=int.from_bytes(data[16:20],'big');height=int.from_bytes(data[20:24],'big')
    if '/Guias/' in icon:width*=min(1,256/max(width,height))
   self.node(name+'Icono','Sprite3D','Decoracion/Detalles',{'position':vec((p[0],p[1]+1.35,p[2]+.26)),'texture':f'ExtResource("{key}")','pixel_size':str(1.25/width),'billboard':'1','shaded':'false'})
 def garden(self,x,z,index,palm=True):
  self.kit('Jardin'+str(index),'vegetacion_floral',(x,0,z),(1.7,1.1,1.5),index*73,parent='Decoracion/Vegetacion')
  if palm:self.kit('Palmera'+str(index),'palmera_costera',(x,0,z),(3.4,4.3,3.4),index*43,parent='Decoracion/Vegetacion',solid=True,trunk=(.55,2.8,.55))
 def shore(self,z,depth=11):
  self.ground('CostaFinal',0,z,27,depth,'sand')
  # White coastal blocks make the transition readable, not a rectangle floating on water.
  front=z+depth/2
  for i,x in enumerate([-12,-10,-8,-6,-4,4,6,8,10,12]):self.kit('BordeFinal'+str(i),'borde_costero',(x,-.18,front),(2.02,.55,.65))
  for j,(x,zz) in enumerate([(-11.5,z+2.1),(11.5,z+2.0),(-11.5,z-2.5),(11.5,z-2.6)]):
   self.garden(x,zz,40+j,palm=True);self.kit('RocaFinal'+str(j),'rocas_costera',(x+(.8 if x<0 else -.8),0,zz-.7),(2.3,1.8,2.0),j*60,solid=True)
 def pollution(self,zone,p,ids,r=2):
  par='Decoracion/Contaminacion'+str(zone)
  if not any(n.startswith('[node name="Contaminacion'+str(zone)+'"') for n in self.nodes):self.node('Contaminacion'+str(zone),'Node3D','Decoracion',{'metadata/objetivos':'PackedStringArray('+','.join(quoted(a) for a in ids)+')'})
  if self.w==5:self.asset('NubeToxica'+str(len(self.nodes)),'M5-A004',(p[0],1.1,p[1]),(3.3,2.0,2.8),parent=par)
  else:
   name='Mancha'+str(len(self.nodes));poly=[]
   for i in range(12):
    a=i*math.tau/12;s=r*(.85+.13*math.sin(i*4.5));poly.extend([round(math.cos(a)*s,3),round(math.sin(a)*s*.7,3)])
   if not any('id="m_suciedad"' in s for s in self.sub):self.material('suciedad',rgb('68416D'))
   self.node(name,'CSGPolygon3D',par,{'position':vec((p[0],-.43,p[1])),'rotation':'Vector3(1.5707963,0,0)','polygon':'PackedVector2Array('+','.join(map(str,poly))+')','depth':'0.015','material':'SubResource("m_suciedad")','cast_shadow':'0'})
 def extra(self,code,tipo,pos,model,seq=None,phase=1,optional=True,res='botella_plastico',family=None):
  key='modelo_'+code;self.ext[key]=('PackedScene',CAT[model] if model in CAT else 'res://Assets/RemodelacionDefinitiva/'+model+'.glb')
  props={'position':vec(pos),'script':'ExtResource("aux")' if family else 'ExtResource("obj")','codigo':quoted(code),'tipo':quoted(tipo),'fase':str(phase),'opcional':'true' if optional else 'false','modelo':f'ExtResource("{key}")','residuo_tipo':quoted(res),'tamano':vec((1.45,1.35,1.3) if family else (.34,.42,.34))}
  if family:props.update({'familia':quoted(family),'herramientas':'PackedStringArray('+','.join(quoted(s) for s in seq)+')','amplitud':'1.25','intervalo':str(6.0 if family in ['costero','aereo'] else 5.2)})
  self.extras.append((code,props))
 def enemies(self):
  if self.w==4:
   datos={1:[('costero',(-6,0,-1),1,False),('costero',(7,0,-28),2,False)],2:[('costero',(-6,0,-1),1,False),('marino',(7,.1,-8),1,False),('marino',(-7,.1,-20),2,False),('costero',(7,0,-29),2,True)],3:[('costero',(-5.8,0,-1.5),1,False),('costero',(5.8,0,-2),1,False)]}[self.n]
  else:
   datos={1:[('aereo',(-6,1.0,-1.8),1,False),('aereo',(8,1.0,-15),2,False)],2:[('aereo',(-6,1.0,-1.8),1,False),('tormenta',(8,1.0,-15),1,False),('tormenta',(-7,1.0,-29),2,False)],3:[('aereo',(-6,1,-1.5),1,False),('tormenta',(6,1,-2),1,False),('aereo',(-7,1,-28),4,True),('tormenta',(7,1,-29),4,True)]}[self.n]
  for i,(family,p,phase,opt) in enumerate(datos):
   model={'costero':'cangrejo_contaminante','marino':'dron_marino','aereo':'dron_atmosferico','tormenta':'dron_tormenta'}[family]
   seq=['Red','Desarmador'] if self.w==4 else ['Estabilizador','Desarmador']
   self.extra('AX%02d'%(i+1),'auxiliar',p,model,seq,phase,opt,'lata',family)
 def ocean(self):
  self.sea();self.fence()
  self.ground('PlayaAprendizaje',0,0,27,9.6,'sand')
  for j,(x,z) in enumerate([(-11.8,2.3),(11.8,2.3),(-10.5,-6.8),(10.5,-7.8)]):
   if j>1:self.ground('Caleta'+str(j),x,z,4.3,4.3,'sand')
   self.garden(x,z,j)
   self.kit('RocaCaleta'+str(j),'rocas_costera',(x+(.8 if x<0 else -.8),0,z-.8),(2.0,1.7,2),j*43,solid=True)
  if self.n<3:
   self.ground('MuelleTransversal',0,-14.3,23,4.8,'deck');self.ground('Embarcadero',0,-11.5,3.8,5.4,'deck');self.shore(-29.5,11)
   if self.n==1:
    self.ground('PuenteServicio',0,-20,2.8,8.0,'deck');self.gate('CompuertaCosta',-15.0,2,width=23)
    self.pos.update({'R01':(-3,0,-2.2),'R02':(-5,0,-6.6),'R03':(5,0,-8.3),'B01':(-8,-.2,-19.8),'R04':(4,0,-20.7),'F01':(8,0,-20),'R05':(-5.5,0,-29.8)})
   else:
    self.pos.update({'F01':(4,0,-6.2),'R01':(-4,0,-2.5),'F02':(-6,0,-18.2),'S01':(7,-.25,-20.8),'R02':(-4,0,-27),'R03':(4,0,-31),'F03':(7,0,-23),'H01':(0,0,-4.4),'H01R':(2,0,-12),'H02':(0,0,-16.0),'H02R':(2,0,-25)})
    self.ice={'01':((0,-.14,-7.8),7.4),'02':((0,-.14,-20.0),9.4)}
    self.extra('BN01','barco',(-8,-.2,-20.2),'M4-A011',phase=2,optional=False,res='lata')
    for j,(x,z) in enumerate([(-8,-10.4),(8,-17.5),(-8,-23)]):self.kit('MuelleRoto'+str(j),'muelle_modular',(x,-.2,z),(3,.5,2.2),j*26+20)
  else:
   self.ground('IsletaReciclajeO',-7.6,-8.6,5.2,4.4,'deck');self.ground('IsletaReciclajeE',7.6,-8.6,5.2,4.4,'deck')
   self.ground('VestibuloKraken',0,-13.4,25,3.0,'deck');self.shore(-32,7.0)
   self.ground('PasoOeste',-11.5,-21,3.4,13.0,'deck');self.ground('PasoEste',11.5,-21,3.4,13.0,'deck')
   self.gate('BarreraAcceso',-12.0,1,['ACCESO','AX01','AX02'],width=25)
   self.pos.update({'ResiduoAcceso':(0,0,-3),'Jefe':(0,-.1,-21),'F01':(-5.8,0,-17),'F02':(6,0,-21),'F03':(-5,0,-25.5),'R01':(-5,0,-32),'H01':(0,0,-4.4),'H01R':(2,0,-12.5),'H02':(0,0,-27),'H02R':(2,0,-30)})
   self.ice={'01':((0,-.14,-8.1),8.0),'02':((0,-.14,-28.2),4.8)}
   for code in ['H01','B01','B02','B03']:self.deps[code]=['ACCESO','AX01','AX02']
  self.pos.update({'BalizaEntrada':(-3.8,0,2.4),'ReciclajeEntrada':(-9,0,1.5),'Dispensador':(9,0,1.6),'CapsulaEntrada':(-6.5,0,1.4),'Ficha1':(-2,0,1),'Ficha2':(2,0,-1),'Ficha3':(5,0,-2.5),'EcoDato1':(-10,0,-2.5),'EcoDato2':(-10,0,-14) if self.n<3 else (-8.5,0,-8),'EcoDato3':(10,0,-32.7),'Salida':(0,0,-34.0),'BalizaCentral':(-6,0,-13.8),'BalizaArena':(-10.5,0,-14),'BalizaFinal':(-4.3,0,-30.7),'ReciclajeFinal':(-8,0,-29),'ReciclajeFlotante':(7,0,-31),'ReciclajeIsla':(7.6,0,-8.5) if self.n==3 else (8,0,-14),'DispensadorMar':(-10.7,0,-17) if self.n==3 else (-7,0,-13.8),'ReservaMuelle':(-7,0,-13.8),'ReservaFlotante':(9,0,-30),'CapsulaFinal':(6,0,-13),'CapsulaMar':(10.8,0,-24) if self.n==3 else (6,0,-13),'OleajeMuelle':(0,0,-18),'OleajeCruce':(0,0,-8),'GolpesKraken':(0,0,-21),'OleajeNucleo':(0,0,-27)})
  if self.n==3:
   self.pos['ReciclajeEntrada']=(-7.6,0,-8);self.pos['Dispensador']=(8,0,1.2)
  self.pos['EcoDato3']=(8,0,-32.7) # Outside the coastal rock cluster, visible and collectible.
  if self.n==2:self.pos['EcoDato2']=(-9,0,-13)
  if self.n==3:self.pos['EcoDato2']=(-6,0,-10)
  # Coast is framed by palms, white stones, piers and pilings as in the approved boards.
  self.asset('Faro','M4-A083',(-12,0,-.5),(1.2,2.5,1.2),solid=True)
  self.asset('Grua','M4-A021',(9.7,0,-14 if self.n<3 else -31.6),(1.8,2.8,1.8),180,solid=True)
  for j,z in enumerate([-5.7,-10,-17.8,-23.2]):
   for lado in [-1,1]:self.asset('Boya'+str(j)+str(lado),'M4-A087',(lado*12.6,-.25,z),(.45,.7,.45))
  for j,(x,z) in enumerate([(-9,-18),(9,-23),(-8,-26.5),(8,-18.5)]):
   self.asset('Arrecife'+str(j),'M4-A116',(x,-.5,z),(2.4,1.5,2.4),j*70)
  for j,(x,z) in enumerate([(-7,-5.8),(7,-8.8),(-10,-17.5),(10,-22),(-6,-23),(6,-26),(-7,-28)]):
   self.asset('Coral'+str(j),'M4-A119',(x,-.45,z),(1.1,.65,1.1),parent='Decoracion')
   self.asset('CoralSano'+str(j),'M4-A120',(x,-.45,z),(1.1,.65,1.1),parent='Decoracion/Restaurado')
  self.kit('CentroRestauracion','jardin_restauracion',(0,0,-28.8 if self.n<3 else -31),(3.3,1.1,3.3),solid=True)
  self.asset('RecuperacionMarina','M4-A022',(0,.2,-28.8 if self.n<3 else -31),(1.1,1.0,1.1),parent='Decoracion/Restaurado')
  for j,(x,z) in enumerate([(-7,2.8),(7,2.8),(-5.5,-32),(5.5,-32)]):self.kit('PalletServicio'+str(j),'muelle_modular',(x,-.09,z),(2.0,.11,1.6),exact=True)
  for j,(x,z) in enumerate([(-7,-6.3),(7.5,-9.4),(-5.7,-10.4),(5.8,-17.7),(-4.4,-22.6),(9,-25)]):
   if self.n==3 and j<3:x,z=[(-6,-7.4),(6,-7.4),(0,-10)][j]
   self.extra('BX%02d'%j,'residuo',(x,.05,z),'M4-A002' if j%2 else 'M4-A001',res='lata' if j%2 else 'botella_plastico')
  if self.n>=2:
   for j,(x,z) in enumerate([(-6,-7.5),(6,-8.8),(-8,-20),(7,-22)]):self.pollution(j,(x,z),['R01'] if j<2 and self.n==2 else ['S01'] if self.n==2 else ['B01','B02','B03'],2.4)
  for i,z in enumerate([-10,-13,-16] if self.n<3 else [-12.5,-14]):
   for x in [-1.7,1.7]:self.kit('Pilote'+str(i)+str(x),'poste_muelle',(x,-.65,z),(.3,1.3,.3))
  self.sign('TutorialBotas',(-4.2,0,2.0),'Botas → hielo temporal sobre el agua','res://Assets/UI/HUD/botas.png')
  self.sign('TutorialRed',(4.2,0,2.0),'Red: recoge y libera fauna','res://Assets/UI/Herramientas/red.png')
  self.enemies();self.emit_game()
 def sky(self):
  self.fence()
  self.ground('EstacionEntrada',0,0,27,9.6,'tile')
  self.ground('NodoDistribuidor',0,-15.2,8.4,8.0,'tile')
  for lado,x in [('O',-8.8),('E',8.8)]:
   self.ground('Pod'+lado,x,-15.2,5.6,5.8,'tile');self.ground('Conexion'+lado,x*.61,-15.2,3.0,1.6,'tile')
  self.ground('ArenaFinal' if self.n==3 else 'EstacionFinal',0,-29.6,26,12.0,'tile')
  self.pos.update({'V01':(0,0,-4.2),'V01R':(-1.8,0,-12.1),'V02':(0,0,-18.8),'V02R':(-1.8,0,-24.5),'BalizaEntrada':(-3.4,0,2.5),'ReciclajeEntrada':(-9,0,1.8),'SuministrosEntrada':(9,0,1.8),'Capsula1':(-6.8,0,-1.5),'EcoDato1':(-10,0,-2.5),'EcoDato2':(-10,0,-15.2),'EcoDato3':(10,0,-32),'BalizaArena':(2.5,0,-12.5),'SuministrosCentro':(-9.4,0,-16.4),'ReciclajeCentral':(9.4,0,-16.4),'Capsula2':(2.5,0,-17.6),'BalizaFinal':(-3.4,0,-25.1),'ReciclajeFinal':(-9,0,-30.2),'ReservaFinal':(9,0,-30.5),'Salida':(0,0,-34.1),'Ficha1':(-2,0,1),'Ficha2':(2,0,-1),'Ficha3':(3.5,0,-2.5),'Ficha4':(-2.5,0,-16),'Ficha5':(4,0,-28.5)})
  self.flight={'V01':(0,1.2,-12.3),'V01R':(0,1.2,-3.7),'V02':(0,1.2,-24.6),'V02R':(0,1.2,-18.4)}
  self.pos.update({'EcoDato1':(-6.5,0,-3.5),'EcoDato2':(-10.6,0,-13),'Ficha3':(2.5,0,-2.5)})
  if self.n==1:self.pos.update({'N01':(-4.4,0,-2.3),'N02':(-8.8,0,-14.3),'N03':(8.8,0,-14.3),'N04':(-4.6,0,-28),'E01':(4.5,1.1,-29),'N05':(0,0,-31.8),'PulsoNodo':(0,0,-15)})
  elif self.n==2:
   self.pos.update({'S01':(4.2,0,-2.3),'N01':(-8.8,0,-14.3),'S02':(8.8,0,-14.3),'E01':(-4.7,1.1,-28.3),'S03':(4.7,0,-28.3),'N02':(0,0,-31.8),'ZonaUVEntrada':(0,0,-3),'ZonaUVCentro':(0,0,-15),'ZonaUVFinal':(0,0,-29.5)})
   self.gate('CompuertaEscudos',-23.5,2,width=25)
  else:
   self.pos.update({'R01':(-4.5,0,-2.4),'R02':(-2.5,0,-13),'R03':(2.5,0,-16.3),'P01':(-8.8,0,-13.8),'P02':(8.8,0,-13.8),'N01':(0,0,-15.3),'A01':(-8.8,0,-16.5),'A02':(8.8,0,-16.5),'W01':(-2.4,0,-17),'W02':(2.4,0,-13),'N02':(-6,0,-27.1),'N03':(6,0,-27.1),'N04':(-4,0,-32.5),'Jefe':(0,0,-29.2),'PulsoEscudo':(0,0,-15.2),'PulsoRestauracion':(0,0,-15.2),'PulsoPurificacion':(0,0,-15.2),'PulsoSolaris':(0,0,-29)})
   self.deps['V01']=['R01','AX01','AX02'];self.gate('BarreraAcceso',-5.3,1,['R01','AX01','AX02'],width=25);self.gate('BarreraFinal',-23.5,4,width=25)
  # Purpose-built airborne machinery replaces all previous common buildings.
  for lado,x in [('O',-9.3),('E',9.3)]:
   self.box('JardinEntrada'+lado,(x,.035,-.7),(6.5,.04,5.3),'jardin',solid=False)
   self.box('JardinFinal'+lado,(x,.035,-31.0),(5.1,.04,5.5),'jardin',solid=False)
   self.kit('ControlAereo'+lado,'estacion_aerea',(x,0,-1.7),(3.0,3.1,3.0),180 if x>0 else 0,solid=True)
   for j,z in enumerate([2.5,-3.4,-26,-33]):self.garden(x+(-2 if x<0 else 2),z,70+j+(10 if x>0 else 0),palm=j in [0,3])
   self.asset('GeneradorArena'+lado,'M5-A037' if self.n==3 else 'M5-A026',(x,0,-29.0),(2.2,3.1,2.2),solid=True)
  for lado,x in [('O',-7.2 if self.n==3 else -11.0),('E',7.2 if self.n==3 else 11.0)]:
   nombre='Aerogenerador'+lado
   self.kit(nombre,'aerogenerador',(x,0,2.4 if self.n==3 else -26),(2.8,3.6,1.2),parent='Decoracion/Animados',solid=True,trunk=(.4,2.5,.4))
   idx=next(i for i in range(len(self.nodes)-1,-1,-1) if self.nodes[i].startswith('[node name="'+nombre+'" '))
   self.nodes[idx]=self.nodes[idx].replace('script = ExtResource("tema")','script = ExtResource("wind_anim")')
  for j,(x,z) in enumerate([(-17,3),(17,-4),(-16,-10),(17,-15),(-17,-21),(17,-29),(-8,-39),(8,10)]):self.kit('NubeExterior'+str(j),'nube_cubica',(x,-2.5,z),(6.5,3.2,5.5),j*39)
  for j,(x,z) in enumerate([(-5,-8),(5,-8),(-5,-21),(5,-21)]):self.kit('NubeCruce'+str(j),'nube_cubica',(x,-2.5,z),(3,1.8,2.7),j*45)
  if self.n>=2:
   requirements=[['S01'],['N01','S02'],['E01','S03']] if self.n==2 else [['R01'],['A01','A02'],['N02','N03','S01']]
   for k,z in enumerate([-2,-15,-29]):
    for x in [-11,11]:self.pollution(k,(x,z),requirements[k],2)
  for j,(x,z) in enumerate([(-6,-2.5),(6,-2.5),(-6,-31),(6,-31)]):self.extra('BX%02d'%j,'residuo',(x,.05,z),'M4-A002' if j%2 else 'M4-A001',res='lata' if j%2 else 'botella_plastico')
  for j,z in enumerate([1,-2,-13,-17,-25,-32]):self.box('GuiaSuelo'+str(j),(0,.025,z),(1,.025,.17),'gold',solid=False)
  self.sign('TutorialVuelo',(-4.1,0,2.0),'E: despegue · 30 energía','res://Assets/UI/Herramientas/estabilizar.png')
  self.sign('PeligroVacio',(4.1,0,2.0),'Vacío: pierdes el intento. Usa el vuelo.')
  # Landing is a real progression requirement; double jumping cannot skip the flight lesson.
  flights={1:{'V01':['N02','N03'],'V02':['N04','E01','N05']},2:{'V01':['N01','S02'],'V02':['E01','S03','N02']},3:{'V01':['R02','R03','P01','P02','N01','A01','A02','W01','W02'],'V02':['N02','N03','S01','N04']}}[self.n]
  for flight,codes in flights.items():
   for code in codes:
    original=next((body for hdr,body,path in self.game if re.search(r'^codigo = "'+code+'"$',body,re.M)), '')
    match=re.search(r'dependencias = Array\[String\]\(\[(.*?)\]\)',original)
    deps=re.findall(r'"([^"]+)"',match[1]) if match else []
    self.deps[code]=list(dict.fromkeys(self.deps.get(code,deps)+[flight]))
  self.enemies();self.emit_game()
 def emit_game(self):
  for hdr,body,path in self.game:
   name=path.rsplit('/',1)[1]
   if path=='07_Juego/Objetivos':continue
   # First compress retained positions, then apply exact authored anchors.
   m=re.search(r'^position = Vector3\(([^)]+)\)',body,re.M)
   if m and path.count('/')<=2:
    old=tuple(float(v) for v in m[1].split(','));p=self.pos.get(name,(old[0],old[1],old[2]*.68))
    body=re.sub(r'^position = .*$', 'position = '+vec(p),body,flags=re.M)
   if name in self.pos and not m and path.count('/')<=2:body='position = '+vec(self.pos[name])+'\n'+body
   props=dict(re.findall(r'^([a-zA-Z_]+) = (.*)$',body,re.M))
   code=props.get('codigo','').strip('"');typ=props.get('tipo','').strip('"')
   def setprop(k,v):
    nonlocal body
    body=re.sub(r'^'+k+r' = .*$',k+' = '+v,body,flags=re.M) if re.search(r'^'+k+' = ',body,re.M) else body+'\n'+k+' = '+v+'\n'
   if typ in ['residuo','agua']:setprop('tamano',vec((.34,.42,.34)))
   elif typ in ['residuo_limpio','residuo_escudo']:setprop('tamano',vec((.65,.6,.65)))
   elif typ=='fauna':setprop('tamano',vec((.9,.7,.85)))
   elif typ in ['barco','submarino']:setprop('tamano',vec((3.2,2.0,3.2)))
   elif typ in ['nodo','escudo']:setprop('tamano',vec((1.65,1.9,1.65)))
   elif typ=='volador':setprop('tamano',vec((1.6,1.6,1.6)))
   if typ=='hielo':
    center,length=self.ice['01' if '01' in code else '02'];origin=self.pos[name]
    setprop('centro_hielo',vec(tuple(a-b for a,b in zip(center,origin))));setprop('longitud_hielo',str(length))
   if code in self.flight:setprop('destino',vec(self.flight[code]))
   if code in self.deps:setprop('dependencias','Array[String](['+','.join(quoted(a) for a in self.deps[code])+'])')
   if name=='Equipo' and any(x in path for x in ['Reciclaje','Suministros','Dispensador','Reserva']):setprop('dimensiones',vec((1.8,1.6,1.7)))
   if path.count('/')==2 and 'Reciclaje' in path and 'Equipo' in name:setprop('dimensiones',vec((1.8,1.6,1.7)))
   if path.count('/')==1 and 'recursos = ' in body:setprop('recursos','PackedStringArray('+','.join(quoted(a) for a in (['criogenia','red','energia'] if self.w==4 else ['estabilizacion','energia','red','filtro','semillas']))+')')
   self.nodes.append('[node '+hdr+']\n'+body.strip())
  for code,p in self.extras:self.node(code,'Node3D','07_Juego/Objetivos',p)
  # Editor-only previews of objectives; runtime remains governed by the shared systems.
  for hdr,body,path in self.game:
   if path.count('/')!=2 or not path.startswith('07_Juego/Objetivos/'):continue
   props=dict(re.findall(r'^([a-zA-Z_]+) = (.*)$',body,re.M));model=props.get('modelo')
   if not model or props.get('visual_integrado')=='true':continue
   typ=props.get('tipo','').strip('"');size=(.34,.42,.34) if typ in ['residuo','agua'] else (.9,.7,.85) if typ=='fauna' else (1.6,1.9,1.6)
   self.node('VisualEditor','Node3D',path,{'script':'ExtResource("preview")','dimensiones':vec(size)})
   self.node('ModeloAsset','Node3D',path+'/VisualEditor');self.nodes.append(f'[node name="Modelo" parent="{path}/VisualEditor/ModeloAsset" instance={model}]')
  for code,p in self.extras:
   self.node('VisualEditor','Node3D','07_Juego/Objetivos/'+code,{'script':'ExtResource("preview")','dimensiones':p['tamano']})
   self.node('ModeloAsset','Node3D','07_Juego/Objetivos/'+code+'/VisualEditor');self.nodes.append(f'[node name="Modelo" parent="07_Juego/Objetivos/{code}/VisualEditor/ModeloAsset" instance={p["modelo"]}]')
 def write(self):
  # Retained contracts carry obsolete decoration resources. Do not load unused FBX/GLB.
  used=set(re.findall(r'ExtResource\("([^"]+)"\)', '\n'.join(self.nodes+self.sub)))
  missing=used-set(self.ext)
  assert not missing, 'Recursos externos sin definición: '+str(missing)
  self.ext={k:v for k,v in self.ext.items() if k in used}
  for sub in list(self.sub):
   m=re.search(r'id="([^"]+)"',sub)
   if m:
    old=m[1];new=re.sub(r'[^A-Za-z0-9_]','_',old)
    if old!=new:
     self.sub=[a.replace('"'+old+'"','"'+new+'"') for a in self.sub]
     self.nodes=[a.replace('"'+old+'"','"'+new+'"') for a in self.nodes]
  super().write()
  out=ROOT/'Docs/Definitiva/Mundos4y5';out.mkdir(exist_ok=True,parents=True)
  (out/(self.id+'_instancias.json')).write_text(json.dumps(self.manifest,indent=2,ensure_ascii=False),encoding='utf8')
if __name__=='__main__':
 e=Definitiva(sys.argv[1]);e.ocean() if e.w==4 else e.sky();e.write()
