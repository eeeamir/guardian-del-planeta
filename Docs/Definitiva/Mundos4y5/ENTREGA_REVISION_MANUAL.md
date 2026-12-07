# Mundos 4 y 5 — entrega para revisión manual

Fecha: 6 de diciembre de 2026. Rama: `integracion/juego-completo`.

El usuario solicitó publicar los avances en la rama existente y continuar la aceptación mediante pruebas manuales. Se detuvieron las partidas instrumentales largas. No se declara aprobada la aceptación artística, el rendimiento sostenido ni la finalización por controles de los seis niveles.

## Implementado

- Los seis mapas: costas y muelles en el Mundo 4; estaciones, nubes y plataformas suspendidas en el Mundo 5. Escenas explícitas editables, con distribución diferenciada por nivel.
- Mundo 4: botas que crean hielo temporal consumiendo criogenia, Red, rescate de fauna, barcos y submarino, reciclaje y restauración. Caer al agua sin apoyo cuesta un corazón y rescata a tierra; no aplica la derrota por vacío.
- Mundo 5: vuelos de 30 de energía, poses articuladas, propulsión, estabilización, escudos, purificación y cuatro fases de Solaris. Los objetivos de cada isla requieren el aterrizaje correspondiente. Caer al vacío agota las vidas y obliga a reiniciar el nivel.
- Cuatro familias de enemigos auxiliares con patrulla, detección, anticipación, ataque, recuperación, reacción y neutralización. La fauna rescatable sigue siendo independiente.
- Kraken y Solaris mantienen O17/O19 como bases, con componentes adicionales, articulaciones, transiciones, presentación y cierre. La física del personaje se suspende durante las minicinemáticas y se restaura al devolver el control para evitar caídas durante el encuadre.
- 23 assets nuevos con fuentes Blender diferenciadas, versiones optimizadas e inventario de mallas/materiales/triángulos. [Comparación antes/después](ComparacionAssets/index.html).
- Iconos originales reutilizados en copias con importación propia de 256 px para carteles 3D, preservando los ajustes del HUD compartido.
- Corrección de solapamientos de coleccionables con rocas, estaciones, balizas y nodos. La última comprobación física de colocación cubre **58 objetos y pasa sin fallos**.

Las cinemáticas narrativas generales permanecen desactivadas. No se cambian deliberadamente los mundos 1, 2 y 3 ni la configuración global del proyecto. Los cambios automáticos del editor sobre esa configuración y sobre las texturas compartidas se revirtieron.

## Evidencias y límites

- Importación técnica disponible sin errores de motor.
- Suites lógicas ejecutadas durante la remodelación: Mundo 4, 156/156; Mundo 5, 176/176, incluyendo los aterrizajes requeridos. Son escenarios preparados y no sustituyen una partida.
- Vuelo, poses, aterrizaje y vacío: 24/24 durante la revisión, antes de los últimos ajustes visuales y de colocación.
- Regresión: 111 scripts y 15 escenas cargados, sin fallos lógicos. El ejecutor registra tres errores Jolt preexistentes de escala no uniforme en focos de los mundos anteriores; no se modificaron esos mundos para ocultarlos.
- Las partidas instrumentales interrumpidas o fallidas no se consideran aprobadas. Sus registros se conservan para trazabilidad. Los problemas de colocación identificados se corrigieron y se verificaron con la prueba específica.
- Las [comparaciones de niveles](ComparacionNiveles/index.html) contienen las capturas disponibles. Algunas preceden los últimos retoques: no constituyen aceptación visual final.
- Los guiones de video y de medición gráfica están preparados, pero no se completaron esas ejecuciones al cambiar a revisión manual. No se entregan videos ni cifras de FPS como si se hubieran obtenido.

## Pruebas manuales pendientes

Abrir el proyecto de esta rama en Godot. Cada escena se puede ejecutar con F6 para revisar un nivel directamente. Mantener enemigos activos, recursos normales y cinco corazones; no utilizar estados preparados del QA para esta aceptación.

| Escena | Recorrido y resultado esperado |
|---|---|
| `Scenes/Mundo4/nivel_1_costa.tscn` | Recoger con Red, neutralizar ambos enemigos, cruzar agua con botas, desarmar el barco, rescatar fauna, reciclar y recoger los tres EcoDatos. Completar opcionales, alcanzar 100 % y salir. |
| `Scenes/Mundo4/nivel_2_amenazas.tscn` | Usar cruces renovables y botas; comprobar recargas, oleaje, drones marinos, barco, submarino y rescates. Completar ambos sectores y el reciclaje hasta 100 %. |
| `Scenes/Mundo4/nivel_3_kraken.tscn` | Superar la antesala y compuerta; retirar residuos de tentáculos, rescatar fauna, extraer y clasificar el núcleo en la estación flotante. Ver presentación, ataques, transiciones y cierre; conservar control y llegar al 100 %. |
| `Scenes/Mundo5/nivel_1_vuelo.tscn` | Realizar ambos vuelos con E, comprobar coste y poses, aterrizar, estabilizar y neutralizar enemigos. Completar reciclaje, opcionales y 100 %. |
| `Scenes/Mundo5/nivel_2_escudos.tscn` | Resolver escudos, nodos y amenazas UV; esquivar drones avanzados y verificar suministro de energía. Completar vuelos y restauración. |
| `Scenes/Mundo5/nivel_3_solaris.tscn` | Completar la antesala y las cuatro fases: residuos/reciclaje, vegetación/estabilización, purificación y confrontación final. Revisar alas, brazos, núcleo, ataques y devolución del control tras el cierre. |

En los tres niveles marinos, agotar las botas y caer al agua debe descontar un corazón y rescatar al personaje. En los tres aéreos, caer fuera de plataformas debe producir derrota y reinicio del nivel. Probar también pausas, checkpoints, inventario lleno y recarga.

Revisar cámara, escala, lectura de objetivos, colisiones y composición desde la vista del jugador y el editor. Medir FPS en los monitores de Godot durante recorridos y combates prolongados: objetivo 60, mínimo sostenido 30. Estas comprobaciones y la aceptación visual permanecen pendientes.
