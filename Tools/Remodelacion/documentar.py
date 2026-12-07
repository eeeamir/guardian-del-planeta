from pathlib import Path
import json,re,subprocess,hashlib
ROOT=Path(__file__).resolve().parents[2]
D=ROOT/'Docs/Remodelacion/Mundos4y5';E=D/'Evidencias'
def read(name):
 p=E/name
 return json.loads(p.read_text(encoding='utf8')) if p.exists() else {}
def resumen(nombre):
 p=E/nombre
 s=p.read_text(encoding='utf8',errors='replace') if p.exists() else ''
 return '\n'.join(re.findall(r'^RESULTADO.*$',s,re.M)) or 'Pendiente de terminar.'
head=subprocess.check_output(['git','rev-parse','HEAD'],cwd=ROOT).decode().strip()
perfil=read('perfil_solaris.json')
fps='\n'.join('| '+str(m['caso'])+' | '+str(round(m.get('fps_promedio',m.get('fps',0)),1))+' | '+str(round(m.get('frame_p95_ms',0),2))+' |' for m in perfil.get('muestras',[]))
filas=[]
for id in ['4-1','4-2','4-3','5-1','5-2','5-3']:
 assets=json.loads((D/(id+'_assets.json')).read_text(encoding='utf8'))
 filas.append(f'| {id} | {len(assets)} | {len(set(a["ruta"] for a in assets))} | [Inicial](Evidencias/{id}_revision_general.png) · [Restaurado](Evidencias/{id}_revision_restaurado.png) · [Jugador](Evidencias/{id}_revision_jugador.png) |')
texto=f'''# Remodelación implementada de los mundos 4 y 5

Los seis niveles están modificados en `integracion/juego-completo`, en la copia de trabajo `C:/Users/allan/.codex/worktrees/mundos45/guardian-del-planeta`. Se conservan los modelos, mecánicas y recuperación anteriores. No se ha realizado ningún commit nuevo, push, pull request ni merge.

La implementación está lista para revisión local. La aceptación artística, las partidas de dos jugadores y el rendimiento sostenido siguen pendientes; las pruebas automáticas no se presentan como esas aprobaciones.

## Qué cambió

| Nivel | Distribución y jugabilidad implementadas |
|---|---|
| 4-1 | Playa de aprendizaje, dos caletas, agua para las botas, muelle de servicio, compuerta de fase y litoral de recuperación. El barco y la fauna están en el agua. Red y desarmado conservan sus contratos. |
| 4-2 | Costa inicial, dos franjas acuáticas, muelle de descanso y estación final. Cuatro activadores permiten hielo de ida y vuelta. El submarino emerge en agua, fuera del muelle; hay rescates a ambos lados del segundo cruce. |
| 4-3 | Antesala con residuo ACCESO visible, barrera completa, cruce de entrada, arena acuática de Kraken con dos rutas laterales, cruce final y estación flotante para clasificar el núcleo. O17 conserva su geometría y sus tres blancos de brazo. |
| 5-1 | Estación de entrada, distribuidor central con islas laterales y estación final. Los huecos de vuelo permanecen abiertos; no hay pasarela que sustituya los viajes V01/V02. Cuatro vuelos incluyen los retornos. |
| 5-2 | Mismo lenguaje tecnológico, escudos en tres zonas, contaminación local, peligro UV y compuerta del sector final. Recuperar cada sector retira sus nubes contaminadas. |
| 5-3 | Preparación y reciclaje del escudo, restauración vegetal, purificación y vuelo a la arena final. Solaris O19 mantiene sus alas, brazos y núcleo originales; la arena deja acceso a los nodos y rutas de esquiva. |

Las escenas tienen nodos y modelos explícitos, editables desde Godot. Se retiró su decoración antigua. Las vallas y barreras corresponden a sólidos visibles; los apoyos de hielo quedan a la altura del suelo. Se añadieron suministros temáticos, guía filtrada por recurso, turnos de anticipación de ataques y una cámara local algo más abierta. Los costos, cinco corazones, inventario de seis residuos, velocidades y reglas de XP se conservan.

Kraken y Solaris articulan sus piezas originales en reposo, anticipación, impacto, recuperación, presentación y cierre. Las minicinemáticas ocultan HUD, guías y rótulos secundarios; recuperan cámara, control y una breve protección. Los videos narrativos generales continúan desactivados.

La restauración cambia el agua y los corales de M4, activa la recuperación marina y limpia las zonas contaminadas de M5. La saturación se limita localmente para evitar un salto excesivo de color al completar el mapa. Las sombras de nubes, vallas decorativas y elementos luminosos se reducen; el personaje, jefes y edificios principales conservan sus sombras. No se reexportó ningún modelo.

## Pruebas ejecutadas

Godot 4.7.2 Mono, Compatibility, Jolt; Windows con Intel UHD/N6000 y ANGLE D3D11. Todas las ejecuciones usan perfiles `GuardianCodexQA/...` mediante `override.cfg` temporal. No usan las partidas reales.

| Prueba | Resultado registrado |
|---|---|
| Importación final | Código {{}}; errores {{}}. Ver [log](Evidencias/qa_import.log). |
| Integración gráfica de los seis niveles | {resumen('qa_visual.log')} |
| Progresión y restauración M4 | {resumen('qa_4.log')} |
| Progresión y restauración M5 | {resumen('qa_5.log')} |
| Regresión funcional M2 | {resumen('qa_2.log')} |
| Retest físico Kraken | {resumen('qa_mapa4-3.log')} |
| Retest físico Solaris | {resumen('qa_mapa5-3.log')} |
| Reubicación marina 4-1 | {resumen('qa_blancos4-1.log')} |
| Reubicación marina 4-2 | {resumen('qa_blancos4-2.log')} |
| Galería con estado final preparado | {resumen('qa_galeria.log')} |

Los controles incluyen movimiento y pausa mediante entrada, Q y botones disponibles, consumo independiente, inventario lleno, clasificación incorrecta/correcta, uso único de balizas, suministros sin monedas y espera de recarga. Se ejecutaron los cruces físicos de hielo y vuelo en ambos sentidos, costos, derretimiento, recuperación por agotamiento, puntos débiles originales, bloqueo y retorno de cámara y cinco instancias nuevas por nivel.

Las suites lógicas alcanzan el 100 % con opcionales y clasificación en los seis niveles. La integración también dispara con clic real a cada blanco en escenarios preparados. **Esos escenarios posicionan al actor, preparan fases/dependencias y recargan recursos; el ensayo de acceso a blancos desactiva sus ataques para aislar el apuntado. No son una partida continua ni certifican el balance del combate.** Los logs iniciales fallidos se conservan junto a sus retests. Las reubicaciones marinas cuentan con sus retests dirigidos; las variantes finales de iluminación y atlas se verifican mediante importación, perfil y galería.

La regresión carga 106 scripts y 15 escenas. Termina con cero fallos de carga y **tres errores de escala de Jolt preexistentes en M1-2**, idénticos al registro anterior; por ello su ejecutor devuelve código 1. Las escenas y scripts de M1–3, el nivel base, `project.godot` y los modelos originales permanecen intactos frente a `{head}`.

## Rendimiento y límites

La comparación inicial de Solaris encontró coste de sombras: una muestra puntual pasó de 28 a 31 FPS al retirar sombras decorativas innecesarias. La fase 4 mostró muestras más bajas, por lo que se amplió la medición con calentamiento y ventanas de diez segundos. La configuración entregada usa atlas de sombras de 1024 mientras M4/M5 están cargados y restaura el valor configurado al salir. El control con el atlas original midió 25.9 FPS promedio; la variante 1024, 32.0. Las variantes sin HUD o sin sombras son únicamente controles de diagnóstico, no la configuración entregada.

| Escenario del último perfil | FPS promedio | Frame p95 ms |
|---|---|---|
{fps}

Ver [perfil completo](Evidencias/perfil_solaris.json), [perfil inicial](Evidencias/perfil_solaris_inicial.json) y [registros gráficos](Evidencias/integracion_visual.json). Estos resultados breves no certifican 20 minutos por nivel ni 60 FPS. La variante 1024 tuvo un frame p95 de 34.77 ms: todavía aparecen cuadros por debajo de 30 FPS. El criterio de rendimiento sostenido permanece sin aprobar.

## Capturas e inventario

Capturas reales a 1280 × 720. Las vistas `revision` preparan el estado restaurado para inspección de luz y composición; no se presentan como evidencia de una partida humana. Las capturas de jugador y minicinemáticas conservan el encuadre del juego. Las escenas de O17/O19 y sus materiales originales se mantienen.

| Nivel | Instancias decorativas explícitas | Recursos decorativos distintos | Capturas finales |
|---|---:|---:|---|
{chr(10).join(filas)}

Por nivel, `*_assets.json` registra ID del catálogo, recurso, propósito, posición, tamaño, giro y colisión de cada instancia decorativa. `*_contratos.json` registra los nodos de juego, IDs, modelos, fases, dependencias y transformaciones finales. Los suelos y sólidos están escritos en cada `.tscn`; las cajas decorativas se ajustan a los límites de la malla normalizada. El catálogo reducido reproducible está en `Tools/Remodelacion/catalogo.json`.

## Pruebas manuales pendientes

- Dos jugadores independientes deben completar cada nivel sin instrucciones externas, recoger opcionales y EcoDatos y alcanzar el 100 % con recursos reales. Registrar orientación, duración, dificultad y comprensión del mensaje ambiental.
- Jugar al menos 20 minutos por nivel, con HUD y sombras entregados, registrando FPS y acumulación de objetos. Repetir en el equipo de entrega; mínimo 30 sostenidos y objetivo de 60.
- Revisar todo el perímetro con carrera, salto, doble salto y planeo; pasar detrás de cada obstáculo. Los raycasts y recorridos automáticos cubren posiciones concretas, no todas las combinaciones.
- Morir en cada fase, volver desde cada baliza, agotar recursos durante el recorrido, repetir desde el menú cinco veces y comprobar transiciones de campaña, audio, selector y resoluciones inferiores.
- Aprobar composición, contraste, lectura de señales, dificultad, esquiva y coreografía de los dos jefes. Ver [180 casos](QA_180_REMODELACION.md) y [criterios íntegros](CRITERIOS_ACEPTACION.md).

## Revisar y reproducir

Abrir `C:/Users/allan/.codex/worktrees/mundos45/guardian-del-planeta/project.godot`. Las seis escenas editadas están en `Scenes/Mundo4` y `Scenes/Mundo5`. Para jugar un nivel con partida aislada desde PowerShell:

```powershell
python Docs/Integracion/Mundos4y5/ejecutar_qa.py jugar4-1
```

Cambiar el sufijo a `4-2`, `4-3`, `5-1`, `5-2` o `5-3`. Cerrar la ventana termina el ejecutor y retira la configuración temporal. Las pruebas pueden guardarse en esta carpeta con:

```powershell
$env:QA_EVIDENCE_DIR = 'Docs/Remodelacion/Mundos4y5/Evidencias'
python Docs/Integracion/Mundos4y5/ejecutar_qa.py visual
```

También existen `import`, `4`, `5`, `2`, `regresion`, `mapa4-3`, `mapa5-3`, `blancos4-1`, `blancos4-2`, `perfil` y `galeria`. No ejecutar simultáneamente dos perfiles sobre el mismo checkout.

La herramienta `Tools/Remodelacion/generar_nivel.py` es un compositor fuera del juego: reconstruye la escena indicada desde el contrato base y reemplaza ese archivo. Las escenas ya están generadas; no hace falta ejecutarla para jugar ni para editar en Godot.

## Referencias y decisiones

Prioridad aplicada: anteproyecto `Guardian_del_Planeta_TALLER2` (confirmado por el usuario), parámetros de aceptación, manual de remodelación, diagnóstico anterior, conceptos y referencias reales de M1/M2. Se mantuvieron los avances locales correctos y se conservaron los IDs de progresión. Las auditorías antiguas sobre jefes provisionales no sustituyen el estado recuperado posterior.

Ver [decisiones](DECISIONES.md), [defectos y retests](DEFECTOS_Y_RETEST.md) y `MANIFIESTO_CAMBIOS.json`. No se aprobó un reemplazo de modelos, no se añadieron los enemigos inventados de los conceptos y no se publicó nada.

HEAD de base: `{head}`. Los cambios de esta remodelación están sin commit. Mensaje sugerido: `Remodela los seis niveles de M4 y M5 y pule sus jefes y recorridos`.
'''
imp=read('qa_import.json');texto=texto.replace('Código {}; errores {}.',f'Código {imp.get("exit_code","pendiente")}; errores {imp.get("engine_errors","pendiente")}.')
(D/'INFORME_ENTREGA.md').write_text(texto,encoding='utf8')
print('Informe actualizado')
