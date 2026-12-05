"""Build delivery documentation from measured artifacts, never from target ratios."""
import json,sys,csv,re,subprocess,statistics
from pathlib import Path
from collections import Counter
PROJECT=Path(sys.argv[1]).resolve();WORK=Path(sys.argv[2]).resolve();OUT=PROJECT/'Docs/Optimizacion'
def read(p):return json.loads(p.read_text(encoding='utf-8'))
def write(name,text): (OUT/name).write_text(text,encoding='utf-8')
rows=read(OUT/'all.json');summary=read(OUT/'RESUMEN.json');validation=read(OUT/'VALIDACION_GODOT_FINAL.json');integrity=read(OUT/'INTEGRIDAD_FINAL.json')
original=sum(r['original']['triangles'] for r in rows);final=sum(r['final']['triangles'] for r in rows);meshes0=sum(r['original']['meshes'] for r in rows);meshes1=sum(r['final']['meshes'] for r in rows)
size0=sum(r['bytes_original'] for r in rows);size1=sum(r['bytes_final'] for r in rows)
optimized_count=sum(r['status']=='optimizado' for r in rows)
reverted_count=sum(r['status'].startswith('revertido') for r in rows)
kept_count=len(rows)-optimized_count-reverted_count
table='| Mundo | Assets | Triángulos originales | Finales | Reducción | Mallas originales | Finales |\n|---|---:|---:|---:|---:|---:|---:|\n'
for w in summary['worlds']:
    table+=f"| {w['world']} | {w['assets']} | {w['before']['triangles']:,} | {w['after']['triangles']:,} | {w['reduction_percent']:.2f}% | {w['before']['meshes']:,} | {w['after']['meshes']:,} |\n"
qa='# Pruebas de Godot\n\nImportación completa en Godot 4.7.2, Compatibility. Consultar JSON y registros adjuntos para comandos y códigos de salida. Los perfiles personales no se utilizaron.\n\n| Prueba | Original | Optimizado |\n|---|---|---|\n'
for version in ['base','final']:
    path=WORK/('qa_'+version)/'resultados.json'
    if not path.exists():raise RuntimeError('QA incompleta: '+str(path))
qa0={r['label']:r for r in read(WORK/'qa_base/resultados.json')};qa1={r['label']:r for r in read(WORK/'qa_final/resultados.json')}
for label in qa0:
    def result(r):
        lines=[s for s in r['errors'] if 'RESULTADO' in s]
        return '; '.join(lines) if lines else str(r['exit_code'])
    qa+=f'| {label} | {result(qa0[label])} | {result(qa1[label])} |\n'
qa+='\nLas pruebas de los mundos 2, 4 y 5 comprueban objetivos, dependencias, herramientas, balizas, persistencia y victoria. Las pruebas del Mundo 3 ya fallan en el commit original: su código de salida es 0 aunque reporten fallas, por lo que se registran también sus resultados de texto. No se modificó la lógica para hacerlas pasar.\n\n'
qa_changes=[]
for label in qa0:
    def failed_checks(record):
        return {re.sub(r'\s*\([^)]*\)','',line.strip()).strip() for line in record['errors'] if 'FALLA ' in line or 'FAIL ' in line or 'SCRIPT ERROR' in line}
    before,after=failed_checks(qa0[label]),failed_checks(qa1[label])
    qa_changes.append(dict(test=label,new_fail_messages=sorted(after-before),resolved_fail_messages=sorted(before-after)))
(OUT/'COMPARACION_QA.json').write_text(json.dumps(qa_changes,ensure_ascii=False,indent=2),encoding='utf-8')
if any(x['new_fail_messages'] for x in qa_changes):
    qa+='La comparación semántica detectó mensajes de fallo adicionales en la ejecución optimizada. `COMPARACION_QA.json` conserva las diferencias; los checks de interacción que dependen de temporización requieren revisión manual. No se declara que todas las pruebas del Mundo 3 estén validadas.\n\n'
else:qa+='No aparecen mensajes de fallo adicionales en la comparación semántica antes/después (`COMPARACION_QA.json`). Esto no convierte las pruebas del Mundo 3 en aprobadas.\n\n'
probe0=read(WORK/'base/probe.json');probe1=read(WORK/'final/probe.json')
qa+=f"Prueba aislada de la terminal E1: selección del interactuable y entrada real de la acción E desde tres posiciones, con movimiento físico del personaje desactivado para fijar la posición. Original: {sum(x['status']=='PASS' for x in probe0)}/3 PASS; optimizado: {sum(x['status']=='PASS' for x in probe1)}/3 PASS. Este control no sustituye la secuencia larga que sigue pendiente.\n\n"
qa+=f"Lectura y comparación de los 313 FBX de los cinco mundos: {sum(r['status']=='PASS' for r in validation)}/313 PASS. Se comprueban materiales externos, jerarquías, pivotes, dimensiones, superficies y triángulos efectivos importados. Los nodos eliminados corresponden solamente a hojas estáticas no referenciadas registradas en `all.json`. Los originales de Mundo 1 permanecen idénticos por SHA-256.\n\n"
if (OUT/'VALIDACION_NIVELES.json').exists():
    levels=read(OUT/'VALIDACION_NIVELES.json')
    qa+=f"Instanciación de {len(levels)} niveles y comparación de {sum(x['collision_count'] for x in levels)} CollisionShape3D tras _ready: {sum(x['status']=='PASS' for x in levels)} niveles PASS. Se comparan posiciones, escalas, tipos y límites, además de las colisiones serializadas. Para estabilizar esta comparación se desactiva el procesamiento del nivel antes de añadirlo al árbol; no se declara una revisión manual completa de todos los movimientos o recorridos. Los nombres automáticos del motor se comparan por clase y ordinal entre hermanos.\n\n"
qa+='Los registros de referencia incluyen advertencias del controlador Intel/ANGLE y errores de Jolt por escalas no uniformes de cuerpos existentes. Deben distinguirse de problemas nuevos de los modelos. La aprobación artística definitiva y una partida manual completa de los quince niveles corresponden a la revisión del equipo.\n'
write('PRUEBAS_GODOT.md',qa)
exceptions='# Excepciones y protección de funcionalidad\n\nLos ratios son objetivos por pieza, no porcentajes globales obligatorios. `COMPARACION_GEOMETRIA.csv` registra todos los ratios realmente aceptados y sus frecuencias por modelo.\n\n- Piezas de 24 triángulos o menos: se conservan para no colapsar cubos, placas y detalles mínimos.\n- Piezas con varios materiales: simplificación planar a 0.1 grados, con fronteras protegidas; se conservan los patrones de color.\n- Collapse: aumenta desde el objetivo de categoría a 0.5, 0.6, 0.75 o 0.9 si fallan los controles de superficie o límites. Sin candidato seguro, conserva el original.\n- Enemigos, fauna, funciones, contaminación y obstáculos: no se consolidan sus piezas, pivotes ni jerarquías.\n- Consolidación estática: solamente hojas hermanas no referenciadas; los nombres eliminados quedan registrados individualmente.\n- Shade Flat: se aplica a las piezas reducidas con Collapse; las piezas preservadas y las simplificaciones planares mantienen sus normales.\n- M2 N14 Borde de acantilado: revertido al FBX original porque la unión altera la prioridad visual de sus capas coplanares de césped y tierra.\n- M5 N51 Caja de suministros abrible: conservada íntegramente para proteger sus piezas y futura apertura; el ahorro no compensa el riesgo funcional.\n\n| Asset conservado/revertido | Estado | Detalle |\n|---|---|---|\n'
for r in rows:
    if r['status']!='optimizado':exceptions+=f"| {r['path']} | {r['status']} | {json.dumps(r.get('methods',{}),ensure_ascii=False)} |\n"
exceptions+='\nM3 N21/N22/N23/N24/O02/O03 se revierten al original: `UtilM3.fusionar()` ya elimina su fragmentación durante la carga, y `NivelBase._colision_del_modelo()` utiliza sus triángulos como colisión cóncava. Se prioriza conservar la geometría física exacta, sin modificar los scripts del juego ni añadir copias de colisiones.\n'
write('EXCEPCIONES.md',exceptions)
write('ASSETS_PENDIENTES.md','# Recursos históricos sin aprobación\n\nLos 281 modelos oficiales de la rama base se procesaron. Los ocho recursos siguientes siguen fuera de esa biblioteca; sus borradores externos no se incorporaron ni se presentaron como definitivos.\n\n| Mundo | Códigos | Estado |\n|---|---|---|\n| 2 | O13, O14, O15 | Pendientes artísticos |\n| 3 | O18 | Pendiente artístico |\n| 4 | O17 | Pendiente artístico |\n| 5 | N15, O18, O19 | Pendientes artísticos |\n\nNo se modificaron los archivos maestros de Blender ni los borradores de `Assets_Procesados/FBX/No_Aprobados/`. Los ocho pendientes no se suman a los 281 assets oficiales optimizables.\n')
perf='Las mediciones de rendimiento están en `COMPARACION_RENDIMIENTO.csv`. Se comparan las vistas iniciales de los 15 niveles en la misma computadora y versión, 1280×720, Compatibility/ANGLE, dos repeticiones por nivel. Cada repetición utiliza 45 fotogramas de calentamiento y 90 muestras, con semilla fija y panel de misión oculto. Las ejecuciones finales original/optimizada se realizan secuencialmente, sin Blender, renders ni QA en paralelo.\n\nFPS p01 se calcula como 1000 dividido por el percentil 99 del tiempo por fotograma. El contador de nodos corresponde a Node3D de cada escena, sin sumar los controles de interfaz. RAM corresponde al contador de asignaciones estáticas de Godot, no al Working Set total del proceso; memoria gráfica corresponde al contador que expone el renderer y un valor cero no prueba ausencia de consumo. La carga incluye instanciación y recursos y está afectada por las cachés de la segunda repetición. Las primitivas y draw calls son contadores reales del motor, diferentes de la geometría única del inventario. Estas medidas breves no garantizan un FPS en recorridos completos.\n'
write('RENDIMIENTO.md','# Mediciones y límites\n\n'+perf)
with (OUT/'COMPARACION_RENDIMIENTO.csv').open(encoding='utf-8-sig') as f:measured=list(csv.DictReader(f))
perf_table='\n| Mundo | FPS original | FPS optimizado | Draw calls originales | Optimizados |\n|---|---:|---:|---:|---:|\n'
for world in range(1,6):
    group=[r for r in measured if f'/Mundo{world}/' in r['nivel']]
    fps0=1000/statistics.mean(float(r['frame_ms_original']) for r in group);fps1=1000/statistics.mean(float(r['frame_ms_optimizado']) for r in group)
    draws0=statistics.mean(float(r['draw_calls_original']) for r in group);draws1=statistics.mean(float(r['draw_calls_optimizado']) for r in group)
    perf_table+=f'| {world} | {fps0:.2f} | {fps1:.2f} | {draws0:.1f} | {draws1:.1f} |\n'
perf_table+='\nFPS agregados de las tres vistas iniciales por mundo, con igual cantidad de muestras por nivel. Mundo 1 es un control sin cambios de modelos; sus variaciones reflejan variabilidad de medición. Mundo 3 se midió nuevamente en ambas copias después de conservar los seis edificios que generan colisiones. Las capturas de cámara de juego están en `Evidencias/Niveles_Mundo_*.jpg`; cada fila indica simulación activa o detenida.\n\nNo se certifica una mejora uniforme de FPS. Las mediciones con simulación activa incluyen IA, física y partículas; su variación debe evaluarse junto con draw calls y primitivas. El diagnóstico adicional `COMPARACION_RENDIMIENTO_CONGELADO.csv` detiene la simulación en dos casos del Mundo 4 y no reemplaza las mediciones activas. Los registros congelados de M3 son anteriores a la excepción de colisiones y no representan la entrega final.\n'
write('RENDIMIENTO.md','# Mediciones y límites\n\n'+perf+perf_table)
report=f'''# Resultado de optimización de assets

Base: `43d4972afb20526ad1351dc2ada39896101a6c70` (`integracion/juego-completo`). Rama de entrega: `optimizacion/assets-mundos-2-5`. Mundo 1 intacto. Fase 10 omitida por instrucción del usuario: no se regeneraron cinemáticas ni tutoriales.

## Resultados medidos de la biblioteca oficial

- 281 modelos de los mundos 2–5 auditados y procesados; 32 modelos del Mundo 1 como referencia. Se inspeccionaron además seis FBX auxiliares del personaje y animaciones, sin modificarlos.
- Estados: {json.dumps(summary['statuses'],ensure_ascii=False)}.
- {optimized_count} optimizados; {kept_count} conservados; {reverted_count} revertidos. Ningún modelo oficial bloqueado; los ocho pendientes artísticos están fuera de la biblioteca oficial.
- Triángulos: {original:,} → {final:,}, reducción {(1-final/original)*100:.2f}%.
- Mallas: {meshes0:,} → {meshes1:,}, reducción {(1-meshes1/meshes0)*100:.2f}%.
- Peso de los FBX oficiales del alcance: {size0:,} → {size1:,} bytes, reducción {(1-size1/size0)*100:.2f}%. No incluye caché ni documentación.
- Godot: {sum(r['status']=='PASS' for r in validation)}/313 modelos PASS. Integridad: {integrity['status']}.

{table}
Los totales anteriores son geometría única; no representan el total renderizado de todas las instancias del juego. Las cifras efectivas de Godot, incluidos vértices y superficies, se conservan en `VALIDACION_GODOT_FINAL.json`.

## Apariencia y calidad

El piloto de 18 modelos dispone de cinco vistas idénticas antes/después. La revisión visual detectó una pérdida de los patrones de color del terreno durante Collapse; se corrigió protegiendo las fronteras con simplificación planar y se repitió el piloto antes del procesamiento masivo. `PILOTO_VALIDADO.json` registra la revisión técnica; no equivale a aprobación artística del equipo.

Toda la biblioteca dispone además de comparaciones isométricas por mundo en `Evidencias/Biblioteca_*.jpg`. Los enemigos y animales conservan sus partes articulables. No se crearon sustitutos ni diseños nuevos. Las excepciones se documentan en `EXCEPCIONES.md` y por asset en el CSV.

La revisión completa conserva el FBX original de M2 N14 para evitar alteraciones del césped coplanar. M5 N51 también se conserva íntegramente por su futura apertura articulada. Estas excepciones tienen prioridad sobre el ahorro de geometría.

También se conservan los seis edificios de M3 que el código utiliza para generar colisiones cóncavas. El juego ya los une al cargar; conservarlos evita alterar la física sin introducir cambios en los scripts. Las colisiones cóncavas se comparan además mediante SHA-256 de sus vértices.

## Validación y rendimiento

Consultar `PRUEBAS_GODOT.md`, `VALIDACION_NIVELES.json`, registros y resultados JSON. No se declara una partida manual completa ni la corrección de los fallos preexistentes del Mundo 3. Los ocho pendientes artísticos se mantienen separados de los modelos oficiales.

{perf}
{perf_table}
## Integración y recuperación

Los cambios de modelos se limitan a los FBX de los mundos 2–5. Se conservan rutas, importadores, materiales nativos, texturas, escenas y scripts del juego. Los hashes originales y de los maestros externos figuran en `BASE_Y_RESPALDO.json`. Cada FBX puede recuperarse individualmente desde el commit base. La documentación y las evidencias están excluidas del escaneo de recursos del juego mediante `.gdignore`.

Los cambios se publican solamente en la rama asignada, con PR en borrador hacia `integracion/juego-completo`. No se fusiona con la rama común. Los commits y el estado remoto deben consultarse en el PR de entrega.
'''
write('INFORME_FINAL.md',report)
body=f'''Audita los 281 FBX oficiales de los mundos 2–5: optimiza {optimized_count}, conserva {kept_count} y revierte {reverted_count} por calidad o física. Conserva el Mundo 1, las rutas, materiales, importadores y partes articulables. Base: `43d4972afb20526ad1351dc2ada39896101a6c70`.

Triángulos: **{original:,} → {final:,} ({(1-final/original)*100:.2f}% menos)**. Mallas: **{meshes0:,} → {meshes1:,} ({(1-meshes1/meshes0)*100:.2f}% menos)**. Peso de los FBX: **{(1-size1/size0)*100:.2f}% menos**.

{table}
Validación: Blender 3.6.23 y Godot 4.7.2 Compatibility, inventario con hashes, piloto de 18 modelos, comparación de los 313 FBX de los cinco mundos, pruebas existentes antes/después y mediciones por nivel. Las QA originales del Mundo 3 presentan fallos previos; consultar `Docs/Optimizacion/PRUEBAS_GODOT.md`. No se declara completada una partida manual de los quince niveles.

Revisión: empezar por `Docs/Optimizacion/INFORME_FINAL.md`, `Evidencias/PILOTO_CONTACTO.jpg`, hojas de la biblioteca y CSV de geometría/rendimiento. Los ratios se elevan o se sustituyen por simplificación planar cuando hay riesgo visual. Los ocho recursos pendientes de aprobación artística permanecen excluidos. Fase 10 omitida por solicitud del usuario.

PR en borrador para revisión técnica y artística. No fusionar sin autorización.
'''
write('PR_DESCRIPCION.md',body)
print('Informes generados',original,final,meshes0,meshes1)
