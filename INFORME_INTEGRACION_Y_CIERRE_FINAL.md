# Informe de integración y cierre final

> Actualización del 8 de diciembre: la etapa de integración de las 26 láminas finales y el video C01 completo está documentada en [INFORME_CIERRE_TUTORIALES_Y_C01.md](INFORME_CIERRE_TUTORIALES_Y_C01.md). Los estados siguientes describen la entrega anterior.

Rama: `integracion/juego-completo`. Base oficial optimizada: `c45161167d2c0703be3e808fdba7d9cfb9dbc27e`.

## Resultado y límite de esta entrega

Se integraron los sistemas centrales y sus contenidos. **No se declara completada toda la orden ni realizada la aceptación definitiva.** El usuario pidió limitar las pruebas y priorizar el cierre; se detuvieron las sesiones adicionales y no se inició la exportación web definitiva.

No se cambiaron mundos, modelos, enemigos, dificultad, recompensas ni herramientas. Se conservaron las presentaciones y derrotas internas de los cinco jefes y la optimización previa. Se protegieron los archivos locales CincoJefes existentes al inicio. No se crearon ramas, merges ni PR; main no se modificó.

## Estado por bloque

| Bloque | Estado | Evidencia / límites |
|---|---|---|
| P01 carga | IMPLEMENTADO Y VALIDADO | Carga asíncrona, progreso de ResourceLoader, error con salida segura; quince cargas en suite UI. |
| P02 transiciones | IMPLEMENTADO Y VALIDADO | Cargador único para selectores, continuación, reinicio y avance. Los cuatro avances entre mundos pasan consolidación; capítulos omitibles según progreso. |
| P03 créditos | IMPLEMENTADO, PENDIENTE DE ACEPTACIÓN HUMANA | Roles y datos académicos exactos; acceso desde menú y final; retorno y licencia Fredoka. |
| C01 | PARCIALMENTE IMPLEMENTADO | Por instrucción expresa del usuario, solo espacio reservado: el tráiler sigue en producción. Nueva partida no queda bloqueada. Destino futuro Cinematicas/C01.ogv y pista JSON. Reproducción/subtítulos reales no probados sin el montaje. |
| C02–C05 | IMPLEMENTADO, PENDIENTE DE ACEPTACIÓN HUMANA | Datos nativos, herramientas reales, controles derivados de InputMap, desbloqueo por nivel previo y consulta desde Historia. |
| C06 | IMPLEMENTADO, PENDIENTE DE ACEPTACIÓN HUMANA | Cinco estados restaurados, selección de imagen bajo demanda, resultados del guardado, créditos y regreso al mapa. No atribuye 100 % ni todas las medallas por terminar niveles. |
| TG01–TG10 | PARCIALMENTE IMPLEMENTADO | Diez entradas, consulta libre, activación gradual por pasos/acciones, omisión y persistencia; existen imágenes asociadas. Algunas tomas de acción requieren ajuste específico (carrera/resistencia, secuencia de salto, disparo y vida/recuperación). |
| TE01–TE16 | PARCIALMENTE IMPLEMENTADO | Dieciséis entradas, incluida TE03, inicio contextual y TE05 tras acción forestal; restricciones por progreso y señales de fase existentes. TE11/TE12/TE14 requieren mejorar imágenes de botas, rescate y vuelo efectivo. TE16 reutiliza evidencia real de cuatro fases. No se certifican todas las activaciones mediante una partida continua. |
| Menús y Manual | IMPLEMENTADO, PENDIENTE DE ACEPTACIÓN HUMANA | Nueva partida con confirmación, Continuar, mapa existente, Manual (General/Mundos/Historia), Opciones, Créditos y Salir adaptado a web. Acceso desde pausa/H; conserva nivel y estado previo de pausa. |
| Accesibilidad | IMPLEMENTADO, PENDIENTE DE ACEPTACIÓN HUMANA | Tres tamaños, tres perfiles de sombras conservando Alto, subtítulos de C01 preparados, pistas e indicadores, persistencia, foco y Escape. Volúmenes, resolución y pantalla completa conservados. Falta aceptación de todas las resoluciones y del video final. |
| Rendimiento | PARCIALMENTE IMPLEMENTADO | Imágenes WebP y miniaturas, carga bajo demanda y un solo overlay. No se completó nueva comparación antes/después; los resultados previos de optimización no certifican 30 FPS sostenidos en todas las escenas. |
| Web | PARCIALMENTE IMPLEMENTADO | Preset conserva Compatibility y excluye Docs/Tests/Tools; se incluyen explícitamente los JSON de contenido. No se generó ni validó nuevo paquete definitivo, Chrome/Edge o persistencia web de esta integración. |

## Capturas y recursos

47 imágenes reales seleccionadas: 15 entradas de carga, 1 HUD reutilizado por tres tutoriales generales, 7 imágenes generales adicionales, 16 específicas, 5 restauraciones y 3 fases adicionales de Solaris. Se generaron en Godot con estados preparados; las tres imágenes de fases se reutilizaron de evidencia real existente. No se generaron imágenes artificiales ni nuevos videos.

Fondos/ilustraciones WebP: **3 361 514 bytes**. Miniaturas: **377 072 bytes**. Total visual añadido: **3 738 586 bytes**, sin contar metadatos de importación. Resolución seleccionada: hasta 1280 × 720. La galería y la relación captura/pantalla están en `CAPTURAS.json` y `Evidencias/hoja_contacto.jpg`. Originales, descartes, galería local y sesiones fotográficas permanecen fuera de producción en `Integracion_Trabajo` de la carpeta del proyecto.

La colección está reunida, pero **no cierra todavía la calidad y composición de todo el inventario exigido**: varias cargas muestran la entrada y necesitan un encuadre más representativo del nivel/arena; las imágenes de acciones señaladas arriba requieren refinamiento. Los intentos nuevos de esas tomas se detuvieron al limitar las pruebas. No se atribuye aprobación visual al equipo.

## Pruebas efectivamente terminadas

- UI: **69/69**. Catálogo, desbloqueos, pausa anterior, vistos/omitidos, migración, preferencias, error de carga, resultados y quince cargas mediante el cargador real.
- Consolidación existente: **634/634**. Contratos de herramientas, objetivos, guardados, cinco mundos y cuatro botones de avance. Se adaptó la espera del test al cargador asíncrono sin retirar comprobaciones.
- Bosque: **256/256**, según log conservado; incluye Tronchador, materiales y persistencia.
- Océano: ejecución parcial interrumpida; no se cuenta como suite aprobada. Cielo no llegó a iniciarse en el ejecutor final.
- Se produjeron capturas de menú, seis plantillas y opciones en tres tamaños. Se revisaron capturas y hojas de contacto, sin sustituir la aceptación humana.
- Se corrigieron avisos de foco al cerrar rápidamente. La suite UI conserva un aviso de 46 instancias ObjectDB al salir; no se atribuye una causa ni se declara resuelta su liberación. No impidió los 69 casos aprobados.
- `git diff --check`: sin errores antes del cierre. No se completaron partidas humanas ni mediciones nuevas de FPS, memoria o sesiones prolongadas.

## Continuidad y pendientes

1. Refinar las capturas concretas y encuadres de carga descritos; revisar legibilidad de imágenes y navegación de tutoriales con varios pasos/fases.
2. Validar todos los disparadores contextuales y el cierre mediante partidas; terminar las regresiones interrumpidas cuando se decida reanudarlas.
3. Investigar el aviso de liberación y comparar rendimiento en condiciones equivalentes a la base optimizada.
4. Incorporar el montaje C01 cuando producción lo entregue y comprobar audio/subtítulos.
5. Completar la aceptación visual/accesible y las quince partidas humanas; siguen vigentes los pendientes artísticos y de FPS de la intervención anterior.
6. Solo después, exportar y validar el paquete web en Chrome/Edge con guardado y opciones del navegador.

El instructivo semestral se contrastó con los requisitos reproducidos en la orden: inicio, quince niveles existentes, carga, transición, créditos y actividades educativas se conservan o integran. No se recibió en esta intervención un documento adicional para una comparación independiente. La evaluación educativa sigue en objetivos ambientales, clasificación, EcoDatos y EcoMedallas; no se añadieron exámenes.

## Commits y SHA

Commits funcionales: `f4317` (navegación/interfaz/accesibilidad) y `b026d` (catálogo y recursos). El commit de evidencias e informe completa esta entrega. Los identificadores concretos y el SHA final se conservan en `git log` y se informan al entregar; no se inserta un SHA autorreferente en este archivo. Publicación mediante push normal a la misma rama, sin force push.
