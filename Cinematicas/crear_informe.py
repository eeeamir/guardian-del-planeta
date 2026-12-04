"""Build an honest delivery inventory from files, capture receipts and QA results."""
import json,pathlib,platform,re,subprocess
from montaje import probe
ROOT=pathlib.Path(__file__).resolve().parent

def read_json(path,default):
    return json.loads(path.read_text(encoding='utf-8')) if path.exists() else default

def duration_text(seconds):
    minutes,seconds=divmod(seconds,60)
    return f'{int(minutes):02}:{seconds:05.2f}'

def size(directory):
    return sum(p.stat().st_size for p in directory.rglob('*') if p.is_file()) if directory.exists() else 0

def main():
    manifest=read_json(ROOT/'manifest.json',{})
    qa=read_json(ROOT/'Evidencias/qa_completa.json',{})
    qa_by_id={e['id']:e for e in qa.get('entries',[])}
    player=read_json(ROOT/'Evidencias/pruebas_reproductor.json',{})
    captures=[]
    for world in range(1,6):captures+=read_json(ROOT/f'Evidencias/capturas_M{world}.json',[])
    assets=sorted({p for row in captures for p in row.get('resources',[]) if p.startswith('res://Assets/')})
    inventory=[]
    for entry in manifest['entries']:
        id=entry['id'];video=ROOT/f'Exportados/{id}.mp4'
        actual=float(probe(video)['format']['duration']) if video.exists() else 0
        if id=='C01':integration='Jugar, primera vez; probado hasta el mapa'
        elif id in ['J01','C02']:integration='Jefe M1 / victoria M1; disparador instalado'
        elif entry['world']==1:integration='Pasos/señales/pausa de M1 y catálogo de Ayuda'
        else:integration='Ayuda; disparador preparado para la rama del mundo'
        inventory.append({'id':id,'title':entry['title'],'video':str(video),'video_exists':video.exists(),'duration':actual,'panels':sum((ROOT/s['image']).exists() for s in entry['shots']),'voices':sum((ROOT/s['voice']).exists() for s in entry['shots']),'srt':(ROOT/f'Exportados/{id}.srt').exists(),'art_status':entry.get('art_status'),'integration':integration,'technical_qa':id in qa_by_id and not qa_by_id[id].get('errors',[])})
    total=sum(e['duration'] for e in inventory)
    count=sum(e['video_exists'] for e in inventory)
    panels=sum(e['panels'] for e in inventory)
    provisional=[e['id'] for e in inventory if e['art_status']=='provisional']
    source_qa=[]
    for world in [2,4,5]:
        path=ROOT/f'Evidencias/qa_fuente_M{world}.log'
        text=path.read_text(encoding='utf-8') if path.exists() else ''
        match=re.search(r'RESULTADO M\d: (\d+)/(\d+) PASS; fallos=(\d+)',text)
        source_qa.append(f'Mundo {world}: '+(f'{match[1]}/{match[2]} PASS, {match[3]} fallas.' if match else 'pendiente de resultado concluyente.'))
    sizes={name:size(ROOT/name) for name in ['Capturas','Voces','Efectos','Exportados','Evidencias']}
    tools=f"Python {platform.python_version()}; "+subprocess.check_output(['ffmpeg','-version'],text=True,encoding='utf-8').splitlines()[0]+'; Godot 4.7.2 Compatibility; Piper 1.9.0; Pillow.'
    commits=subprocess.check_output(['git','log','-4','--format=%h %s'],cwd=ROOT.parent,text=True,encoding='utf-8').strip()
    branches=read_json(ROOT/'Evidencias/ramas.json',[])
    lines=[
        '# Informe de entrega audiovisual — Guardián del Planeta','',
        f'Fecha: 4 de diciembre de 2026. Rama exclusiva: `desarrollo/cinematicas-tutoriales`. No se fusionó `main`.','',
        f'Exportados: **{count}/37 MP4**, **{panels}/118 viñetas**, 118 voces españolas. Duración real sumada: **{duration_text(total)}** ({total:.3f} s).',
        '',
        '**Alcance de aceptación:** exportación técnica y aceptación artística se registran por separado. La existencia de un MP4 no certifica que un modelo provisional sea definitivo. No se declara terminada la aceptación integral de los 37 contenidos mientras permanezcan los bloqueadores indicados abajo.','',
        '## Ubicación y formato','',
        f'Carpeta exacta de los MP4 y SRT: `{ROOT / "Exportados"}`.',
        '1920 × 1080, 16:9, 30 FPS, H.264 y AAC estéreo a 48 kHz. Subtítulos incrustados en la imagen y SRT independientes. El montaje utiliza viñetas estáticas con acercamientos, alejamientos, desplazamientos, bordes y fundidos; no se renderizó una animación 3D ni se utilizó Blender.',
        'Los MP4 y sus recibos de render se conservan localmente y se excluyen de Git. Los PNG, WAV, SRT, manifiesto y herramientas permiten reproducir y regenerar el contenido.','',
        '## Matriz individual','',
        '| ID | Contenido | Viñetas | Duración real | MP4/SRT | QA técnica | Arte | Integración |',
        '|---|---|---:|---:|---|---|---|---|'
    ]
    for e in inventory:
        lines.append(f"| {e['id']} | {e['title']} | {e['panels']} | {duration_text(e['duration'])} | {'sí' if e['video_exists'] and e['srt'] else 'pendiente'} | {'verificada' if e['technical_qa'] else 'pendiente'} | {'provisional' if e['art_status']=='provisional' else 'recursos oficiales'} | {e['integration']} |")
    lines += ['', '## Verificación de imagen y fidelidad', '',
        'Se revisaron hojas de contacto y encuadres de captura. La verificación automatizada comprueba 1920 × 1080, variación de imagen y recursos presentes. Las tomas vacías se rechazan; el personaje conserva su modelo, materiales y proporciones oficiales. Se corrigió el ajuste incorrecto de límites de mallas con esqueleto; se usa su escala del juego.',
        f'Hay {len(assets)} escenas/modelos de Assets registrados directamente en las capturas; sus materiales y texturas son dependencias oficiales. La relación está en `Evidencias/assets_utilizados.json`. El catálogo de 281 FBX se comprobó físicamente; no se inventaron archivos faltantes.',
        'C01 usa la azotea, ciudad, Guardián, EcoBláster y selección de mundos oficiales. Al no existir un telescopio utilizable, se ajustó la frase para observar el cielo y se documentó la excepción. No se creó una variante civil del protagonista.', '',
        '## Verificación de voz, mezcla y subtítulos','',
        '118 WAV con una voz neuronal consistente, generada localmente con Piper `es_MX-ald-medium`. La ficha de voz y los hashes se conservan en `Evidencias/modelo_voz.json` y `Evidencias/LICENCIA_VOZ.txt`. [Ficha oficial de la voz](https://huggingface.co/rhasspy/piper-voices/blob/main/es/es_MX/ald/medium/MODEL_CARD).',
        'Se ajustaron las duraciones a la voz, se normalizó la locución y se limitó el pico. La música continúa durante cada video, sin reiniciarse en cada viñeta. La corrección final de audio conservó los paquetes H.264 sin recodificación, comprobados mediante SHA-256. Los SRT se dividen en bloques de hasta dos líneas y se relacionan con la duración real de cada toma. La QA completa registra duración de WAV, decodificación del MP4, pico de audio y límites de texto.',
        'La revisión auditiva editorial de pronunciación y expresividad de todas las tomas no se declara certificada por estas comprobaciones automáticas.',
        'Música: `Audio/musica_menu.wav`. Efectos: archivos oficiales de `Audio/Efectos/`, detallados por toma en `Evidencias/audio.json`. No se descargó música externa.', '',
        '## Verificación del reproductor y guardado','',
        f"Pruebas del reproductor: {len(player.get('results',[]))} comprobaciones; {player.get('failures','pendiente')} fallas. Evidencia: `Evidencias/pruebas_reproductor.json`.",
        'Incluyen catálogo, recurso ausente, pausa, continuar, anterior, siguiente desde pausa, reinicio, omisión, repetición, retorno al mapa y conservación de pausa previa. Se compararon el progreso en memoria y el archivo de guardado. El historial audiovisual usa un CFG independiente; las pruebas escriben un CFG temporal.',
        'La campaña consolidada contiene M1. Los disparadores de los otros mundos quedan preparados, sin importar sus ramas completas ni modificar XP, desbloqueos o balizas. El catálogo de Ayuda permite repetir y desactivar tutoriales automáticos. La reproducción usa PNG/WAV, sin MP4 nativo.', '',
        '## Verificación Web','',
        'Exportación release completada con Godot estándar 4.7.2 y plantilla Web oficial privada. El editor .NET rechazaba Web y las plantillas preexistentes contenían archivos Android; no se sustituyeron. Se verificó el SHA-256 de la distribución oficial antes de extraer la plantilla necesaria. Procedencia: `Evidencias/plantilla_web.json`.',
        'Prueba en Chrome headless con perfil temporal aislado: menú → Jugar → C01 con imagen y subtítulos → selección de mundos al finalizar. Cero errores de consola JavaScript registrados durante ese recorrido. Capturas: `web_menu.png`, `web_intro.png` y `web_mapa.png`; alcance: `Evidencias/qa_web.json`. El navegador estaba silenciado: esta prueba no certifica la escucha de audio ni toda la campaña Web.',
        f'Build local de prueba: `{ROOT.parent.parent / "Cinematicas_Entrega_Web"}`. No se publicó un sitio externo. El conector de navegador no respondió; la prueba se hizo mediante el protocolo público DevTools de una instancia propia de Chrome.', '',
        '## Verificación de mecánicas de las ramas fuente','', *source_qa,
        'Estas suites ejercitan lógica y progresión mediante métodos del juego; no sustituyen una partida manual completa, ni certifican todas las trayectorias y colisiones. Para M3 se inspeccionó el código y se capturaron sus escenas y herramientas reales; los resultados históricos de sus autores están en la rama, y no se contabilizan como pruebas ejecutadas por esta entrega.', '',
        '## Ramas y procedencia','', '| Rama consultada | Commit |', '|---|---|']
    lines += [f"| `{b['branch']}` | `{b['commit']}` |" for b in branches]
    lines += ['', 'Las versiones elegidas de M2–M5 fueron trabajo/m2-daniel, trabajo/m3-ismael, trabajo/m4-daniel y trabajo/m5-daniel. main, desarrollo/mundo-2, desarrollo/mundo-3, integracion/mundos-2-3, trabajo/m2-edgar y trabajo/m3-madeleine coincidían con la base 65f1160a al auditar. Los worktrees se mantuvieron detached y con nombres de aplicación de QA separados.', '',
        '## Problemas corregidos y bloqueadores','',
        'Se añadieron subtítulos incrustados, control de duración, mezcla protegida, cómputo de formato y hashes, retorno desde C01, historial independiente, reproducción modal, recuperación al avanzar desde pausa y catálogo de Ayuda. Se corrigieron selección de cámara en lugar de jefe, captura del salto/carrera fuera del instante útil y preparación de resultados mediante los objetivos reales.',
        'Las primeras sesiones del capturador registraron avisos del motor al descargar HUD entre viewports; los registros conservan esa evidencia. El capturador final asigna el viewport antes de entrar al árbol. Los PNG se validan de manera independiente y el reproductor se verifica por separado.',
        f'Contenidos identificados como arte provisional: **{", ".join(provisional)}**. Se muestran con rótulo de desarrollo en video y reproductor.',
        'Faltan diseños definitivos publicados de maquinaria/Tronchador (M2 O13/O14/O15), Señor Smog (M3 O18), Kraken (M4 O17) y Solaris y componentes relacionados (M5 N15/O18/O19), según la trazabilidad y las entregas de esas ramas. Las capturas muestran las implementaciones publicadas, no modelos nuevos inventados. Estos planos necesitan sustitución y nueva revisión cuando existan los recursos aprobados.',
        'El informe local `Assets_Procesados/Informes/PENDIENTES_ARTISTICOS.md` identifica esos ocho FBX en `Assets_Procesados/FBX/No_Aprobados/`. Existen borradores locales, pero están expresamente sin aprobar; no se importaron ni se presentaron como diseños definitivos. El inventario local de 289 códigos y el catálogo publicado de 281 FBX tienen alcances distintos.',
        'Quedan pendientes la aceptación artística y auditiva integral, una partida manual de regresión completa y la incorporación de M2–M5 a la campaña por sus responsables. No se desbloquearon esos mundos artificialmente.', '',
        '## Herramientas y espacio','', tools, '', '| Carpeta | MiB |', '|---|---:|']
    lines += [f'| {name} | {value/1048576:.2f} |' for name,value in sizes.items()]
    lines += ['', 'Los modelos de voz están en caché fuera del repositorio. Los worktrees de consulta también están fuera de esta rama. No se incluyeron exportaciones que excedieran límites de GitHub.', '',
        '## Commits','', 'Historial disponible al generar este informe (el commit del propio informe se consulta en HEAD de la rama):', '', '```text', commits, '```','',
        'Regeneración y comandos completos: [README_PRODUCCION.md](README_PRODUCCION.md).']
    (ROOT/'INFORME_FINAL.md').write_text('\n'.join(lines)+'\n',encoding='utf-8')
    (ROOT/'Evidencias/assets_utilizados.json').write_text(json.dumps(assets,ensure_ascii=False,indent=2),encoding='utf-8')
    (ROOT/'Evidencias/entrega.json').write_text(json.dumps({'videos':count,'panels':panels,'duration':total,'sizes':sizes,'entries':inventory},ensure_ascii=False,indent=2),encoding='utf-8')
    print(f'Informe: {count}/37 MP4; {panels}/118 viñetas; {duration_text(total)}')

if __name__=='__main__':main()
