"""Explicit shot/action plans tied to the actual source branches, not random screenshots."""
import json, pathlib, subprocess
ROOT=pathlib.Path(__file__).resolve().parent
SCENES={1:['Scenes/Mundo1/nivel_1_comunidad.tscn','Scenes/Mundo1/nivel_2_aire.tscn','Scenes/Mundo1/nivel_3_rey_basuron.tscn'],2:['Scenes/Mundo2/nivel_1_raices.tscn','Scenes/Mundo2/nivel_2_incendios.tscn','Scenes/Mundo2/nivel_3_tronchador.tscn'],3:['Scenes/Mundo3/nivel_3_1_ciudad_humo.tscn','Scenes/Mundo3/nivel_3_2_filtros.tscn','Scenes/Mundo3/nivel_3_3_senor_smog.tscn'],4:['Scenes/Mundo4/nivel_1_costa.tscn','Scenes/Mundo4/nivel_2_amenazas.tscn','Scenes/Mundo4/nivel_3_kraken.tscn'],5:['Scenes/Mundo5/nivel_1_vuelo.tscn','Scenes/Mundo5/nivel_2_escudos.tscn','Scenes/Mundo5/nivel_3_solaris.tscn']}
BRANCH={1:'desarrollo/cinematicas-tutoriales',2:'trabajo/m2-daniel',3:'trabajo/m3-ismael',4:'trabajo/m4-daniel',5:'trabajo/m5-daniel'}
# Text explicitly reflects the implemented actions, including the guided M5 flight.
TEXT={
'TG01':['W, A, S y D, o las flechas, mueven al Guardián por la comunidad.','Mantén una dirección para caminar. La cámara isométrica acompaña al personaje.','No necesitas girar la cámara: sigue la flecha amarilla hasta el siguiente objetivo.'],
'TG02':['Corre con Mayús mientras mantienes una dirección.','La resistencia disminuye al correr. Si se agota, el Guardián necesita recuperarse.','Suelta Mayús y camina para recuperar resistencia antes de continuar.'],
'TG03':['Pulsa Espacio para saltar sobre los obstáculos bajos.','Vuelve a pulsar Espacio en el aire para un segundo impulso. Las botas consumen energía.','Mantén Espacio durante el descenso para frenar la caída; aterriza en una zona segura.'],
'TG04':['Acércate al foco de basura y apunta con el cursor.','Clic izquierdo o J dispara el EcoBláster. Durante el disparo no puedes caminar ni saltar.','Los impactos limpian el foco y dejan materiales. Recarga la herramienta en estaciones o balizas.'],
'TG05':['Tras limpiar, los residuos quedan en el suelo.','Acércate y pulsa E para recogerlos. La mochila admite seis residuos.','Consulta el inventario y lleva los materiales a una estación antes de que se llene.'],
'TG06':['Acércate a una estación de reciclaje y pulsa E.','Selecciona un residuo y el compartimiento adecuado. Puedes usar los números del uno al cinco.','La clasificación correcta entrega experiencia. Si te equivocas, revisa la ayuda y vuelve a intentarlo.'],
'TG07':['Los cinco corazones representan la vida del Guardián.','Los ataques y las caídas peligrosas pueden quitar vida. Aléjate de las señales de impacto.','Las cápsulas de reparación recuperan vida. Continúa cuando estés preparado.'],
'TG08':['Las balizas son puntos de control. Acércate a una y pulsa E.','La baliza guarda tu avance y recarga el equipo. El indicador encendido confirma la activación.','Si pierdes, puedes reaparecer en la última baliza. No necesitas comenzar toda la misión de nuevo.'],
'TG09':['Limpiar, clasificar y completar objetivos entrega experiencia.','La experiencia desbloquea niveles. Las monedas permiten obtener recursos en los dispensadores.','Al terminar una misión, revisa las EcoMedallas: registran tus logros de restauración.'],
'TG10':['Esc o P abre la pausa. Desde allí puedes revisar la misión y el volumen.','Pulsa H para consultar la ayuda. Puedes volver a leer los controles antes de continuar.','Q cambia entre las herramientas disponibles. En Mundo uno solo está habilitada Limpieza.'],
'TE01':['El Mugrín avisa antes de lanzar basura. Observa la señal y prepara una esquiva.','Muévete fuera de su ataque y apunta al enemigo con el EcoBláster.','Tras tres impactos efectivos, se convierte en materiales reciclables. Recógelos con E.'],
'TE02':['Ala Sucia amenaza desde el aire y avisa antes de atacar.','Sigue moviéndote cuando aparezca el aviso; aprovecha su recuperación para apuntar.','Límpiala con el EcoBláster y recoge los materiales que deja al ser neutralizada.'],
'TE03':['Primero, apunta a las placas y limpia la armadura de Rey Basurón.','Cuando active el escudo, clasifica seis residuos y utiliza la compactadora con E.','Después, limpia el núcleo y clasifica sus residuos en tres ciclos para restaurar la arena.'],
'TE04':['Busca un punto de plantación y selecciona Sembrador con Q o con el botón.','Apunta al punto y aplica Sembrador. La semilla queda plantada.','Cambia a Riego y úsalo sobre la semilla. El árbol crece y el objetivo queda restaurado.'],
'TE05':['Las cortadoras amenazan a los árboles. Acércate sin entrar en su zona de ataque.','Selecciona Riego para enfriar la máquina. El aviso te indica el siguiente paso.','Cambia a Desarmador y apunta de nuevo. La cortadora queda desactivada.'],
'TE06':['Los focos de incendio y las máquinas incendiarias exigen atención.','Usa Riego para apagar el foco y enfriar la máquina cuando esté disponible.','Aplica Desarmador sobre la máquina enfriada. Sigue los objetivos para reforestar el sector.'],
'TE07':['En la primera fase de Tronchador, protege los árboles y enfría y desarma los brazos.','Después, apaga los incendios y desactiva los lanzadores con las herramientas indicadas.','Finalmente, siembra y riega los puntos de la arena. Desarma el núcleo cuando quede disponible.'],
'TE08':['El agua no limpia el aire. Cambia al Purificador con Q.','Apunta a la nube y dispara para absorber el smog. Vigila el filtro: también se consume al respirar humo.','Recarga el filtro en una estación de filtrado y recupera visibilidad para seguir avanzando.'],
'TE09':['Los emisores siguen creando nubes mientras estén activos.','Acércate a su terminal y pulsa E para detener la emisión. Después, purifica las nubes restantes.','Vigila a los saboteadores: pueden atacar los filtros. Neutralízalos con la herramienta disponible.'],
'TE10':['Señor Smog se fortalece con los generadores de su arena.','Purifica las nubes y detén los generadores. Activa las torres cuando la fase lo permita.','Recupera aire limpio y apunta al núcleo expuesto con el Purificador para terminar la restauración.'],
'TE11':['Desde la costa, selecciona Red con Q o con el botón de herramientas.','Apunta al residuo acuático y utiliza clic izquierdo o J. La red lo incorpora al inventario.','Clasifica los residuos antes de llenar la mochila. Mantente sobre una superficie segura.'],
'TE12':['Los puntos de hielo permiten cruzar sin nadar. Selecciona Hielo o interactúa con E.','La ruta consume quince suministros criogénicos y dura veinticuatro segundos. Puedes renovarla.','Usa Red para liberar la fauna atrapada. Regresa por los puntos de hielo señalados.'],
'TE13':['Retira con Red los residuos de los brazos del Kraken y esquiva las señales de golpe.','En la siguiente fase, libera a la fauna atrapada. La restauración abre el acceso al núcleo.','Recoge el núcleo con Red y clasifícalo en la estación flotante, cruzando por la ruta de hielo.'],
'TE14':['En esta versión, el vuelo sigue una ruta entre plataformas señaladas. Acércate y pulsa E.','Necesitas treinta puntos de energía para iniciar el vuelo. Observa el trayecto hasta la otra plataforma.','Al aterrizar recuperas energía. Usa las rutas de retorno y evita caer fuera de las plataformas.'],
'TE15':['Selecciona Estabilizador y apunta al nodo inestable.','Aplica la herramienta indicada y evita los pulsos señalados. Algunos escudos necesitan dos aplicaciones.','El nodo cambia a su estado estabilizado. Continúa hacia el siguiente objetivo de la fase.'],
'TE16':['Solaris combina lo aprendido: primero limpia, recoge y clasifica los residuos del escudo.','Después siembra, riega, estabiliza, purifica el aire y recoge los residuos del agua según cada fase.','En la última fase, usa la ruta de vuelo y estabiliza los nodos finales antes de actuar sobre el núcleo.']}

def main():
    m=json.loads((ROOT/'manifest.json').read_text(encoding='utf-8'))
    jobs={w:[] for w in range(1,6)}
    commits={w:subprocess.check_output(['git','rev-parse','origin/'+r],cwd=ROOT.parent,text=True).strip() for w,r in BRANCH.items()}
    def add(e,shot,w,level=0,target='',actions=(),**kw):
        scene=kw.pop('scene','res://'+SCENES[w][level])
        jobs[w].append(dict(id=e['id'],shot=shot['id'],world=w,commit=commits[w],scene=scene,target=target,actions=list(actions),**kw))
        shot['capture_source']={'branch':BRANCH[w],'commit':commits[w],'scene':scene,'actions':list(actions)}
    for e in m['entries']:
        id=e['id'];shots=e['shots'];w=e['world']; e['art_status']='official'
        if id in TEXT:
            for s,t in zip(shots,TEXT[id]):s['narration']=t
        if id in ['C02','C03','C06','J02','J03','J04','J05','TE05','TE06','TE07','TE10','TE13','TE16']:
            e['art_status']='provisional'
            e['art_note']='Captura de la implementación publicada; faltan modelos definitivos aprobados. No sustituirlos con diseños nuevos.'
        if id=='C01':
            shots[1]['camera']='pan_up'
            shots[1]['narration']='Aquella noche, desde la azotea de su casa, miraba el cielo e imaginaba el futuro.'
            shots[1]['frame']='Guardián oficial sobre azotea oficial. El telescopio no está disponible; se omite sin fabricar uno.'
            for s in shots:
                n=int(s['id'])
                if n==3:add(e,s,1,target='foco',narrative=True,offset=[17,14,18],reset=True)
                elif n==7:add(e,s,1,scene='res://Scenes/seleccion_mundos.tscn',approach=False,reset=True)
                else:add(e,s,1,scene='stage',reset=True,approach=False)
        elif id.startswith('C') and id!='C06':
            if id=='C05':shots[1]['camera']='pan_up'
            add(e,shots[0],w-1,actions=['restore'],narrative=True,reset=True,offset=[16,14,18])
            add(e,shots[1],w,target={2:'type:cortadora',3:'nube_smog',4:'type:fauna',5:'type:nodo'}[w],narrative=True,reset=True,offset=[15,12,16])
            add(e,shots[2],w,target={2:'type:plantar',3:'purificador',4:'type:hielo',5:'type:nodo'}[w],narrative=True,actions=['restore'],offset=[10,9,12])
        elif id=='C06':
            for i,s in enumerate(shots):
                world=min(i+1,5)
                add(e,s,world,actions=['restore'],narrative=True,reset=True,offset=[15-i,11,17])
        elif id.startswith('J'):
            w=int(id[-1]);target={1:'jefe',2:'Tronchador',3:'SenorSmog',4:'Jefe',5:'Jefe'}[w]
            for i,s in enumerate(shots):add(e,s,w,2,target,actions=[f'boss:{min(i+1,3)}'] if w in [1,3] else (['restore'] if i==2 else []),narrative=True,reset=i==0,offset=[[17,8,20],[10,6,12],[20,14,22]][i])
        elif id.startswith('TG'):
            targets={'TG04':'foco','TG05':'foco','TG06':'estacion','TG07':'capsula','TG08':'baliza'}
            acts={
              'TG01':[[],['move'],['move']], 'TG02':[[],['run'],['move']], 'TG03':[[],['jump'],['jump']],
              'TG04':[[],['shot'],['clean']], 'TG05':[[],['clean','pickup'],[]],
              'TG06':[['prepare_inventory'],['classification_ui'],['classify_ui_correct']],
              'TG07':[[],['damage'],['heal']], 'TG08':[[],['checkpoint'],['respawn']],
              'TG09':[[],['reward'],['result']], 'TG10':[['pause'],['close_pause','help'],['close_pause']]}
            for i,s in enumerate(shots):add(e,s,1,target=targets.get(id,''),actions=acts[id][i],reset=i==0,approach=i==0)
        elif id.startswith('TE'):
            n=int(id[-2:]);level=0;target='';acts=[[],[],[]]
            if n==1:target='mugrin';acts=[['wake'],['shot'],['clean']]
            elif n==2:level=1;target='ala_sucia';acts=[[],['shot'],['clean']]
            elif n==3:level=2;target='jefe';acts=[['boss:1'],['boss:2'],['boss:3']]
            elif n==4:target='type:plantar';acts=[[],['tool:Sembrador'],['tool:Riego']]
            elif n==5:target='type:cortadora';acts=[['prepare_target'],['tool:Riego'],['tool:Desarmador']]
            elif n==6:level=1;target='type:fuego';acts=[[],['tool:Riego'],['restore']]
            elif n==7:level=2;target='Tronchador';acts=[['restore_phase:1'],['restore_phase:2'],['restore']]
            elif n==8:target='nube_smog';acts=[[],['tool:Purificador'],[]]
            elif n==9:level=1;target='emisor';acts=[[],['interact'],[]]
            elif n==10:level=2;target='SenorSmog';acts=[['boss:1'],['boss:2'],['boss:3']]
            elif n==11:target='type:residuo';acts=[[],['tool:Red'],[]]
            elif n==12:level=1;target='type:hielo';acts=[[],['interact'],['restore']]
            elif n==13:level=2;target='Jefe';acts=[[],['restore_phase:2'],['restore']]
            elif n==14:target='type:vuelo';acts=[[],['flight'],['land']]
            elif n==15:level=1;target='type:nodo';acts=[[],['tool:Estabilizador'],['tool:Estabilizador']]
            elif n==16:level=2;target='Jefe';acts=[[],['restore_phase:3'],['restore']]
            for i,s in enumerate(shots):
                shot_target={8:'filtrado',9:'Saboteador',12:'type:fauna'}.get(n,target) if i==2 else target
                shot_actions={8:['filter_refill'],9:['tool:Desarmador'],12:['tool:Red']}.get(n,acts[i]) if i==2 else acts[i]
                add(e,s,w,level,shot_target,shot_actions,reset=i==0,approach=i==0 or n in [8,9,12] and i==2)
    (ROOT/'manifest.json').write_text(json.dumps(m,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    for w,rows in jobs.items():
        (ROOT/f'Evidencias/plan_M{w}.json').write_text(json.dumps(rows,ensure_ascii=False,indent=2),encoding='utf-8')
    print({w:len(rows) for w,rows in jobs.items()})

if __name__=='__main__':main()
