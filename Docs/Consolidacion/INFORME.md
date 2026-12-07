# Informe de consolidación de Guardián del Planeta 3D

Fecha: 7 de diciembre de 2026 (Panamá).

## 1. Resultado ejecutivo

Se implementaron la distribución de herramientas, la recogida física avanzada, las secuencias ambientales adaptadas, la progresión secuencial, los cambios directos de mundo, las balizas únicas de M4/M5 y las minicinemáticas de Señor Smog. Se conservaron los mundos existentes y los modelos originales de los jefes.

**La intervención no cumple todavía la aceptación definitiva de la propuesta.** Hay funcionalidad implementada y pruebas instrumentales aprobadas, pero siguen pendientes partidas humanas de los quince niveles, revisión artística completa de los provisionales y el objetivo de rendimiento sostenido. Las mediciones locales muestran niveles por debajo de 30 FPS; no se declara conseguido el objetivo de 60 FPS.

## 2. Auditoría y requisitos

La orden del texto pegado se trató como solicitud; la propuesta adjunta como especificación. Se leyeron sus dieciocho secciones. Se localizó la rama real en `C:/Users/allan/.codex/worktrees/mundos45/guardian-del-planeta`; las carpetas de optimización de OneDrive son otros checkouts y no se utilizaron como rama de trabajo.

Inicio: rama `integracion/juego-completo` en `f94361d`, cuatro commits por detrás de origin. No había cambios rastreados pendientes. Se conservaron los archivos locales de capturas `CincoJefes`, los scripts `capturas_cinco_jefes_local.*` y `capturar_cinco_jefes_local.py`. Se ejecutó `fetch` y `pull --ff-only` hasta `7750a10d2b948fbef18a976b551968870111ea6f`, sin crear ramas ni hacer merges.

Se verificaron los cambios anteriores `973a7d1`, `e8fe1da`, `fd4297f` y `7750a10`: M3 no habilita semillas/sembrador, recupera un modo válido desde guardados antiguos y el botón de Tronchador llega realmente a 3.1. El estado inicial conservaba modos retirados en M4/M5, entrega directa de algunos materiales, 17 balizas en seis escenas, entrada libre a mundos avanzados y bloqueo por XP en M1.

La [matriz de requisitos](MATRIZ_REQUISITOS.md) reproduce las 35 tareas y cubre las dieciocho secciones, con estados y límites por requisito.

## 3. Sistemas universales

- El limpiador emplea su mismo depósito para limpieza, maquinaria, combate y riego de Solaris. M2 conserva el agua y sembrador ya implementados.
- E recoge en superficies sólidas. La Red recoge residuos flotantes y rescata fauna exclusivamente en M4.
- Neutralizar una máquina deja un paso de recogida separado. El inventario lleno conserva ese paso y su residuo; no vuelve a atacar una máquina neutralizada.
- Se reutilizan el inventario, los IDs de material, el catálogo y la clasificación de M1. En M5 se proyecta o busca apoyo sólido para los residuos.
- Movimiento universal conservado: caminar, correr, salto, doble salto, frenado de descenso y E. No se añadió vuelo libre. El doble salto se limita a un impulso aéreo y el frenado sigue consumiendo energía sin regenerarla en el aire.
- La tercera EcoMedalla exige 100 % de restauración y secundarios; la segunda exige 75 %. Se conservan recompensas y EcoDatos anteriores.

## 4. Herramientas y dependencias

M1: limpiador. M2: limpiador y sembrador. M3: limpiador y purificador, con filtro/cartucho/oxígeno. M4: limpiador y Red; criogenia como recurso de botas. M5: limpiador y estabilizador según objetivos; sembrador en la fase vegetal de Solaris y purificador en su fase atmosférica.

Riego y desarmador dejan de ser modos independientes. Hielo deja de ser un disparo. Se adaptaron barcos, submarinos, drones, vegetación, emisores y Solaris antes de retirar su selección. Los nombres antiguos solo se retienen en tablas de migración de índices; no se ofrecen en el HUD.

Los guardados avanzados nuevos almacenan el nombre de herramienta y versión 2 de los pasos. Los guardados antiguos completados permanecen completados, evitando volver a generar materiales entregados. Un modo retirado vuelve al limpiador. M2 también guarda un identificador de herramienta con compatibilidad numérica anterior.

## 5. Cambios en cada nivel

| Nivel | Cambios y conservación | Verificación realizada |
|---|---|---|
| 1.1 | Diseño y mecánicas conservados; progresión y tercera medalla compartidas. | Carga, jugador, corazones y baliza. |
| 1.2 | Conservado; colisión convexa del contenedor inclinado evita error de Jolt con escala no uniforme. | Carga sin ese error físico. |
| 1.3 | Rey Basurón conservado; avance directo a 2.1. | Carga y botón real de cambio de mundo; sin nueva batalla completa. |
| 2.1 | Limpieza/riego/sembrador y metales preservados; guardado estable y medallas. | Suite M2 de objetivos, materiales y guardado. |
| 2.2 | Incendios y máquinas preservados; sistemas compartidos coherentes. | Suite M2. |
| 2.3 | Tronchador conservado; avance 3.1 comprobado; ID duplicado C03 de nodo C04 corregido a su ID efectivo C04. | Suite M2, cierre/cámara y botón real. |
| 3.1 | Se verifican limpiador/purificador, ausencia de sembrador y carga antigua válida. | Carga y contratos de herramientas. |
| 3.2 | Recursos y requisitos propios conservados; tercera medalla compartida. | Carga y contratos de herramientas. |
| 3.3 | Presentación, suspensión de amenazas, desintegración por capas, cielo recuperado y avance 4.1. | Tres fases, checkpoint, recursos, daño, cámaras y botón real. |
| 4.1 | E en costa, Red en agua, agua contra maquinaria, suministros y una baliza central. | Objetivos, clasificación, guardado y caída al agua. |
| 4.2 | Botas sustituyen puentes manuales; máquinas y drones dejan residuos; estaciones comunes. | Secuencias, inventario, H01/H02 y regresos preparados. |
| 4.3 | Kraken original, tres fases, núcleo recogible/clasificable, baliza de arena y avance 5.1. | Suite M4, cierre/cámara, navegación preparada y cambio de mundo. |
| 5.1 | Vuelo por nodos, estabilización y agua; residuos en plataformas; una baliza. | Secuencias, vuelo físico, aterrizaje, coste y vacío. |
| 5.2 | Escudos y drones sin herramientas marinas, suministros renovables y recogida E. | Secuencias, guardado, vuelo y vacío. |
| 5.3 | Cuatro fases; jardines con agua; W01/W02 son instalaciones de filtración; selección por fase. | Secuencias completas, guardado de fases, cierre y capturas de herramientas. |

Estas comprobaciones no equivalen a completar quince partidas por controles.

## 6. Cinco jefes

Rey Basurón conserva fases, presentación y derrota; se corrigió su salida al bosque. Tronchador conserva el combate forestal, los metales y sus secuencias; su suite se ejecutó. Señor Smog conserva sus tres fases y añade cámara temporal, bloqueo seguro, congelación de amenazas y disgregación por capas. Kraken conserva íntegro su modelo O17, tres fases, advertencias y puntos débiles; el núcleo utiliza inventario y clasificación. Solaris conserva O19 y el cierre ambiental, con cuatro fases y herramientas contextuales.

La optimización de Kraken y Solaris agrupa superficies de colores planos equivalentes mediante colores de vértice, conservando todos los triángulos, texturas, propiedades de materiales y pivotes. La prueba compara el total de triángulos antes y después. Se redujeron 170 superficies en Kraken y 27 en Solaris. La aceptación visual del equipo sigue pendiente.

## 7. HUD, cámaras y menús

Se reutiliza el HUD común. Se retiraron los botones redundantes, se ajustaron iconos a botones uniformes de 112 × 112 y recursos especializados a 19 px. Q y clic recorren únicamente los modos disponibles. Solaris actualiza botones y recursos entre fases. Los selectores M4/M5 respetan el progreso anterior; M1 ya no pide repetir por XP. Las cámaras de exploración existentes se conservaron, con variaciones locales y cámaras internas de jefes.

## 8. Balizas, suministros y recuperación

Las quince escenas tienen exactamente una baliza física, comprobado por instancia. M4/M5 pasan de 17 a 6 balizas: se mantienen la central/arena y se sustituyen las demás por cajas de suministro existentes. Los checkpoints viejos CP01/CP03 recuperan la baliza superviviente; las fases de los jefes siguen guardándose internamente. Solaris conserva un destino seguro interno tras V02 sin añadir otra baliza.

Las balizas avanzadas guardan; no recargan. Los dispensadores proporcionan agua y recursos útiles de la fase, con reservas renovables gratuitas y espera. La criogenia de emergencia se repone a 100 para permitir regreso. Las fichas mantienen su canje existente sin bloquear el progreso. La guía ya no envía a una baliza de guardado para buscar munición. Las cápsulas de vida y estaciones existentes se conservan.

En M4 una caída cuesta un corazón y regresa al último suelo sólido; se excluye el hielo temporal como punto seguro. M5 conserva derrota por vacío y reinicio del intento. Las pruebas usan perfiles aislados, nunca el guardado real.

## 9. Arte y assets

Todas las estaciones avanzadas usan `Assets/Mundo 1/Funcionales/Bote de Reciclaje.fbx`; los suelos, muelles y plataformas del recorrido permanecen. Los objetivos W01/W02 de Solaris usan un modelo de filtración ya existente en M3 y tamaño legible. Las balizas retiradas usan una caja de suministros definitiva existente en M5.

No se eliminaron ni sobrescribieron FBX, GLB o Blender originales. No se sustituyó al Kraken ni a Solaris por primitivas. No fue necesario exportar nuevos FBX para estos cambios; la optimización es de materiales en memoria.

**Alcance artístico incompleto:** no se sustituyó globalmente cada provisional. En particular, el catálogo de exportación anterior clasifica O18 de M3 como pendiente artístico y no existe en el catálogo FBX definitivo del checkout; se conserva el torbellino existente con la nueva animación. La elección/aprobación final de ese modelo y la auditoría artística de todos los assets quedan pendientes; no se presentan como bloqueo técnico de Godot.

## 10. Rendimiento real

Windows, Godot 4.7.2 Mono, Compatibility, ANGLE/D3D11 sobre Intel UHD. Se midieron diez segundos por entrada de M4/M5, tras calentamiento, con HUD e IA activos y protección de vida solo para el benchmark. No son mediciones sostenidas de una partida ni incluyen todas las arenas. El primer arranque tuvo calentamiento de shaders considerable.

| Nivel | FPS antes | FPS última muestra | p95 última (ms) | Dibujos antes → después |
|---|---:|---:|---:|---:|
| 4-1 | 34.7 | 25.9 | 47.3 | 352 → 350 |
| 4-2 | 29.7 | 26.9 | 48.6 | 684 → 684 |
| 4-3 | 17.1 | 18.7 | 70.7 | 954 → 748 |
| 5-1 | 33.9 | 33.4 | 35.2 | 461 → 463 |
| 5-2 | 28.9 | 30.3 | 41.1 | 490 → 488 |
| 5-3 | 18.1 | 16.6 | 78.7 | 868 → 860 |

Hay variación entre pasadas y el personaje protegido parpadea; no se atribuye toda variación de FPS a la optimización. La reducción de superficies/dibujos sí es observable, pero **30 FPS sostenidos y 60 FPS objetivo no están alcanzados**. Se necesita continuar el perfilado de arenas, sombras y geometría estática en el equipo de referencia.

## 11. Pruebas y reproducibilidad

Comando reproducible (Python estándar, ruta de Godot configurable):

```powershell
python Tools/Definitiva/verificar_consolidacion.py --godot "RUTA/Godot.exe" --visual
```

El ejecutor rechaza un `override.cfg` existente, crea un perfil `GuardianCodexQA/Consolidacion/...` por suite, conserva el guardado real y retira su override al terminar. No publica cachés.

- Consolidación: 634/634 comprobaciones. Incluye quince cargas, distribución, inventario lleno, apoyo de residuos, modos antiguos, suministros, Smog, conservación geométrica y los cuatro botones reales entre mundos.
- M2: 256/256, incluyendo agua, semillas, incendios, metales, guardado y Tronchador.
- M4: 148/148, incluyendo objetivos, clasificación, checkpoints por fases y cierre de Kraken.
- M5: 158/158, incluyendo objetivos, fases, guardado, cierre de Solaris y herramientas adaptadas.
- Agua: escenarios preparados de caídas, apoyo automático y H01/H02 con regresos por entradas. Resultado final en `Evidencias/agua.log` y `agua.json`.
- Cielo: 24/24 comprobaciones físicas de vuelo, energía, poses, aterrizaje y vacío en los tres niveles.
- Capturas y benchmark: `Evidencias/presentacion.log`, `rendimiento.json` y PNG. La escena de Smog tiene capturas separadas de presentación, disgregación y cielo recuperado.
- `git diff --check` y revisión de importación sin errores de scripts durante las cargas.

Los tests de M4/M5 se actualizaron para usar E y balizas sin recarga, conservando sus verificaciones de guardado, fases, cierre y restauración. No se ajustaron para ignorar objetivos obligatorios. Las pruebas lógicas invocan acciones en escenarios preparados; no se confunden con partidas humanas.

## 12. Problemas corregidos

Selección de herramientas retiradas; requisitos de Red en plataformas; riego/desarme independientes; entrega de materiales al inventario durante combate; recolección bloqueada por inventario lleno; dependencia de puentes manuales; balizas utilizadas como suministros; guía hacia recarga no renovable; salida de Smog sin mundo siguiente; selectores avanzados sin requisitos; bloqueo de M1 por XP; tercera medalla con menos de 100 %; colisión no uniforme del contenedor de M1; ID forestal duplicado.

## 13. Archivos modificados, creados y eliminados

- `Scenes/Mundo2/nivel_3_tronchador.tscn`
- `Scenes/Mundo4/nivel_1_costa.tscn`
- `Scenes/Mundo4/nivel_2_amenazas.tscn`
- `Scenes/Mundo4/nivel_3_kraken.tscn`
- `Scenes/Mundo5/nivel_1_vuelo.tscn`
- `Scenes/Mundo5/nivel_2_escudos.tscn`
- `Scenes/Mundo5/nivel_3_solaris.tscn`
- `Scripts/Interfaz/hud_nivel.gd`
- `Scripts/Mundo2/nivel_bosque.gd`
- `Scripts/Mundo3/datos_mundo3.gd`
- `Scripts/Mundo3/herramientas_m3.gd`
- `Scripts/Mundo3/nivel_3_3_senor_smog.gd`
- `Scripts/Mundo3/nivel_mundo3.gd`
- `Scripts/Mundo3/senor_smog.gd`
- `Scripts/Mundo4/baliza.gd`
- `Scripts/Mundo4/selector.gd`
- `Scripts/Mundo5/baliza.gd`
- `Scripts/Mundo5/guardian_avanzado.gd`
- `Scripts/Mundo5/nivel.gd`
- `Scripts/Mundo5/selector.gd`
- `Scripts/Nivel/foco_contaminacion.gd`
- `Scripts/Nivel/nivel_base.gd`
- `Scripts/Sistemas/Avanzados/botas_criogenicas.gd`
- `Scripts/Sistemas/Avanzados/dispensador.gd`
- `Scripts/Sistemas/Avanzados/enemigo_auxiliar.gd`
- `Scripts/Sistemas/Avanzados/guardian_avanzado.gd`
- `Scripts/Sistemas/Avanzados/nivel.gd`
- `Scripts/Sistemas/Avanzados/objetivo.gd`
- `Scripts/Sistemas/Avanzados/superficies_cubicas.gd`
- `Scripts/Sistemas/jefe_ambiental.gd`
- `Scripts/Sistemas/progreso.gd`
- `Scripts/nivel_3_rey_basuron.gd`
- `Scripts/niveles_mundo_1.gd`
- `Scripts/seleccion_mundos.gd`
- `Tests/Definitiva/qa_agua.gd`
- `Tests/Definitiva/qa_partida.gd`
- `Tests/Mundo2/qa_bosque.gd`
- `Tests/Mundo4/qa.gd`
- `Tests/Mundo5/qa.gd`

Nuevos: `Scripts/Sistemas/Avanzados/superficies_cubicas.gd`, las pruebas `qa_consolidacion`, `qa_presentacion`, `qa_smog_visual` con sus escenas, `Tools/Definitiva/verificar_consolidacion.py`, este informe, la matriz y evidencias. Los `.gd.uid` propios generados por Godot acompañan a sus scripts cuando corresponde.

No se eliminó ningún archivo rastreado del proyecto. No se incluyeron los archivos de capturas locales que ya estaban sin seguimiento al empezar.

## 14. Publicación, commits y SHA

Rama única: `integracion/juego-completo`. Base sincronizada: `7750a10d2b948fbef18a976b551968870111ea6f`. Commits funcionales: `e7406796665ab2fdf1c37a71699634c7f5f68f08` (herramientas, residuos, progresión, balizas, HUD y materiales) y `6b3ff2b01891cdf67b992a91f26d58505bed6b50` (Señor Smog). El commit de validación se registra en `git log` y en la entrega de publicación. El SHA final local/remoto se verifica tras el push normal y se informa en el mensaje de entrega, para evitar una referencia circular al SHA del propio informe.

No se creó rama, merge ni PR; no se tocó main ni se utilizó force push. La revisión final comprueba que no hay eliminaciones rastreadas, credenciales, override temporal o caché de Godot en los commits.

## 15. Pendientes de aceptación y alcance no completado

1. Completar y aprobar quince partidas humanas, equilibrar presión de enemigos, agua, distancias y recuperación con jugadores.
2. Validar cada objetivo por navegación y controles en toda la aventura, además de los contratos instrumentales y rutas preparadas ya probados.
3. Revisar visualmente las cinco batallas completas, especialmente el combate de Rey Basurón sin una nueva ejecución integral en esta intervención.
4. Aprobar tipografías, tamaños, cámaras, ubicación de balizas y claridad de los puntos débiles en las resoluciones soportadas.
5. Resolver O18 de M3 y terminar la sustitución/auditoría global de provisionales con aprobación artística.
6. Conseguir y medir el mínimo sostenido de 30 FPS y el objetivo de 60 FPS. El equipo medido aún presenta resultados inferiores.

No hay impedimento demostrado para seguir desarrollando estos puntos. Permanecen incompletos; no se ocultan bajo una aceptación técnica de carga ni se declara terminado el videojuego únicamente porque compile.
