"""Registra las cifras del contenido publicado, sin utilizar objetivos de reducción."""
import json,sys,hashlib,csv
from pathlib import Path
from collections import Counter
P=Path(sys.argv[1]).resolve();W=Path(sys.argv[2]).resolve();O=P/'Docs/Optimizacion'
def read(p):return json.loads(p.read_text(encoding='utf-8'))
rows=read(O/'all.json');summary=read(O/'RESUMEN.json');audit=read(O/'audit.json')
a=sum(r['original']['triangles'] for r in rows);b=sum(r['final']['triangles'] for r in rows);m=sum(r['original']['meshes'] for r in rows);n=sum(r['final']['meshes'] for r in rows)
s=sum(r['bytes_original'] for r in rows);t=sum((P/r['path']).stat().st_size for r in rows)
assert all(hashlib.sha256((P/r['path']).read_bytes()).hexdigest()==r['sha256'] for r in rows if r['status']!='optimizado')
text=f'''# Estado parcial de la optimización

Primera publicación parcial, anterior a la revisión final del Mundo 3. Rama exclusiva: `optimizacion/assets-mundos-2-5`; destino del PR en borrador: `integracion/juego-completo`. Sin merge. Base: `43d4972afb20526ad1351dc2ada39896101a6c70`. Este documento es una fotografía del primer respaldo; las conclusiones posteriores se registrarán mediante commits adicionales.

## Biblioteca publicada

- {len(audit)} FBX auditados: 281 oficiales de los mundos 2–5, 32 referencias del Mundo 1 y seis auxiliares del personaje/animaciones.
- {sum(r['status']=='optimizado' for r in rows)} modelos optimizados con comprobación geométrica, importación y revisión visual isométrica; piloto de 18 con cinco vistas.
- {sum(r['status']!='optimizado' for r in rows)} modelos conservados o revertidos, idénticos a los originales por SHA-256.
- Nueve candidatos del Mundo 3 pendientes de cierre visual/funcional: se publican sus **originales**, sin las versiones experimentales.
- Ocho borradores históricos sin aprobación artística siguen excluidos: M2 O13/O14/O15; M3 O18; M4 O17; M5 N15/O18/O19.
- Estados: {json.dumps(summary['statuses'],ensure_ascii=False)}.

| Medida del alcance M2–M5 | Original | Publicado | Reducción |
|---|---:|---:|---:|
| Triángulos | {a:,} | {b:,} | {(1-b/a)*100:.2f}% |
| Mallas | {m:,} | {n:,} | {(1-n/m)*100:.2f}% |
| Bytes FBX | {s:,} | {t:,} | {(1-t/s)*100:.2f}% |

Las cifras se calculan sobre `all.json` y los archivos reales de esta publicación, después de aplicar todas las excepciones. Los inventarios CSV identifican cada modelo.

| Mundo | Modelos | Triángulos originales | Publicados | Mallas originales | Publicadas |
|---|---:|---:|---:|---:|---:|
'''
for r in summary['worlds']:text+=f"| {r['world']} | {r['assets']} | {r['before']['triangles']} | {r['after']['triangles']} | {r['before']['meshes']} | {r['after']['meshes']} |\n"
text+='''
## Excepciones y protecciones

Se conservan partes articulables, pivotes y jerarquías funcionales; no se fusionan enemigos, animales ni máquinas. Se protegen fronteras de materiales y detalles mínimos. La consolidación estática excluye nombres referenciados por escenas y scripts.

M2 N14 se restaura por visibilidad de las capas coplanares de césped. M5 N51 se conserva por su futura apertura. M3 N21/N22/N23/N24/O02/O03 se conservan porque sus triángulos generan colisiones cóncavas; el juego ya fusiona sus mallas durante la carga.

M3 N27/N28/N32/N33/N50/N52/O04/O12/O13 se conservan temporalmente: el juego deriva cajas, ajuste de tamaño y radios desde sus límites visuales. El nuevo candidato protege las piezas que definen esos límites, pero su publicación se pospone. `bounds_m3.json` y `CONTRATOS_COLISION_M3*.json` son registros experimentales, no inventarios del contenido publicado.

## Pruebas disponibles

'''
v=read(O/'VALIDACION_GODOT_FINAL.json');text+=f"Importación y comparación actual de FBX: {sum(r['status']=='PASS' for r in v)}/{len(v)} PASS. Integridad: {read(O/'INTEGRIDAD_FINAL.json')['status']}; Mundo 1, scripts/escenas del juego, importadores, texturas y maestros originales intactos.\n\n"
text+='| Prueba | Base original | Última ejecución disponible |\n|---|---|---|\n'
qa0={r['label']:r for r in read(W/'qa_base/resultados.json')};qa1={r['label']:r for r in read(W/'qa_final/resultados.json')}
for label,r in qa0.items():
 def result(x):return '; '.join(s for s in x['errors'] if 'RESULTADO' in s) or 'Consultar registro'
 text+=f"| {label} | {result(r)} | {result(qa1[label])} |\n"
text+='''
Las QA de M2/M4/M5 son aplicables a los modelos publicados. Las secuencias largas M3 son resultados de diagnóstico anteriores al cierre de sus excepciones; no certifican sus interacciones actuales. La terminal E1 pasó 3/3 posiciones en ambas versiones en una prueba aislada. La comparación previa de 15 niveles/939 colisiones y los nueve contratos de límites pasó después de proteger los candidatos; se repetirá sobre el estado definitivo. Los originales publicados de esas nueve máquinas eliminan el riesgo de su simplificación mientras tanto.

## Rendimiento disponible

`COMPARACION_RENDIMIENTO.csv` contiene mediciones reales, 1280×720, Godot 4.7.2 Compatibility/ANGLE, dos repeticiones, 45 fotogramas de calentamiento y 90 muestras por nivel. M2: aproximadamente 5.2–6.6 → 10.7–15.4 FPS; M5: 12.6–13.7 → 19.2–21.2 FPS. No se garantiza una mejora general: M4 tiene regresiones con simulación activa pese a reducir draw calls. El diagnóstico congelado de dos niveles M4 mejora de 16.39→19.30 y 12.47→15.97 FPS.

Las filas M3 del CSV y sus capturas corresponden a los nueve **candidatos protegidos**, anteriores a esta publicación conservadora: sirven de diagnóstico, no de certificación de la versión parcial. Se repetirán antes del informe definitivo. Los registros conservan la procedencia; RAM corresponde a asignaciones estáticas de Godot, no memoria total del proceso. Las vistas iniciales no sustituyen un recorrido completo.

## Problemas preexistentes del Mundo 3

Las tres secuencias QA fallan también en el commit original, con 22, 13 y 28 fallos respectivamente en la ejecución de referencia. El proceso devuelve código cero incluso al reportar fallos; se examina su salida textual. Los registros incluyen problemas de selección/interacción y advertencias de física por escalas no uniformes. Una prueba experimental de entrada mediante Viewport tampoco resolvió la primera secuencia original (22 fallos). No se modificó la lógica del juego para ocultarlos.

## Riesgos relacionados con la optimización y trabajo pendiente

La simplificación de edificios alteraba las caras utilizadas en colisiones cóncavas: corregido conservando sus seis FBX originales. Los límites de algunas máquinas cambiaban cajas y posiblemente radios: originales restaurados para esta publicación. No se atribuyen automáticamente a los assets todos los fallos QA: existen mensajes adicionales/variables que requieren aislar temporización y selección.

Continúan la revisión funcional de interacciones/radios de M3, la comparación de límites y colisiones, las mediciones actualizadas, regresiones y revisión del impacto sobre referencias de cinemáticas. La fase 10 de regenerar cinemáticas/tutoriales sigue omitida. El informe definitivo distinguirá lo comprobado automáticamente de los recorridos manuales que no se hayan ejecutado.

## Archivos y recuperación

Se incluyen automatización, inventarios, métricas, hojas comparativas y registros comprimidos. `.gdignore` evita importar/exportar documentación como recursos del juego. Se excluyen perfiles, partidas guardadas, cachés `.godot`, temporales y respaldos binarios: los originales se recuperan desde Git y sus SHA figuran en `BASE_Y_RESPALDO.json`. Los scripts de diagnóstico no forman parte de la lógica del juego.
'''
(O/'ESTADO_PARCIAL.md').write_text(text,encoding='utf-8')
pilot=read(O/'pilot.json');(O/'PILOTO_VALIDADO.json').write_text(json.dumps(dict(assets=len(pilot),triangles_original=sum(r['original']['triangles'] for r in pilot),triangles_final=sum(r['final']['triangles'] for r in pilot),godot_validation='313/313 PASS',visual='Cinco vistas; excepciones posteriores reflejadas en inventario e imagenes.',technical_approval=True,artistic_team_approval=False,phase10='omitida',scope='Estado parcial conservador; ver ESTADO_PARCIAL.md'),ensure_ascii=False,indent=2),encoding='utf-8')
print('Estado parcial',a,b,m,n,Counter(r['status'] for r in rows))
