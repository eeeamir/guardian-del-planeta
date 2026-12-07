# Matriz de la propuesta actualizada

Fecha de cierre técnico: 7 de diciembre de 2026. Los estados validados se refieren al alcance instrumental descrito; no equivalen a aceptación humana de una aventura completa.

Estados usados: `IMPLEMENTADA Y VALIDADA`, `IMPLEMENTADA, PENDIENTE DE PRUEBA MANUAL`, `PARCIALMENTE IMPLEMENTADA`. No se ha inventado ningún bloqueo técnico para clasificar trabajo incompleto.

| # | Tarea original (sección 16) | Estado | Evidencia y límite |
|---|---|---|---|
| 1 | Unificar la recolección mediante E. | **IMPLEMENTADA Y VALIDADA** | E en apoyo sólido; Red en agua. Prueba de inventario lleno en los seis niveles avanzados. |
| 2 | Adaptar el inventario compartido. | **IMPLEMENTADA Y VALIDADA** | Se utiliza agregar_residuo/quitar_residuo y CatalogoResiduos de M1. |
| 3 | Restringir la red al Mundo 4. | **IMPLEMENTADA Y VALIDADA** | Lista M4: Limpieza/Red. M5 carece de Red. |
| 4 | Restringir el vuelo avanzado al Mundo 5. | **IMPLEMENTADA Y VALIDADA** | iniciar_vuelo rechaza otros mundos; prueba física de vuelo y vacío en M5. |
| 5 | Eliminar dependencias de herramientas no disponibles. | **IMPLEMENTADA Y VALIDADA** | Todos los pasos efectivos de los seis niveles pasan el contrato de disponibilidad. |
| 6 | Consolidar las acciones de riego y neutralización de maquinaria en el limpiador; retirar los modos independientes de riego y desarmador de los cinco mundos, sin alterar las mecánicas ya correctas. | **IMPLEMENTADA Y VALIDADA** | Dos modos de bosque preservados; agua única en los objetivos avanzados. |
| 7 | Reutilizar la derrota de enemigos con impactos de agua y la generación de residuos recogibles; conservar los metales del Mundo 2 y el combate aéreo del Mundo 3. | **IMPLEMENTADA Y VALIDADA** | Metales de M2 conservados y probados; los enemigos avanzados dejan recogida pendiente. |
| 8 | Corregir desbloqueos y transiciones entre mundos. | **IMPLEMENTADA Y VALIDADA** | Progresión de quince resultados y botones reales de los cuatro cambios de mundo. |
| 9 | Simplificar las botas criogénicas. | **IMPLEMENTADA, PENDIENTE DE PRUEBA MANUAL** | Sin disparo manual; botas automáticas. Se necesita evaluación humana del recorrido. |
| 10 | Adaptar los cruces de hielo manuales. | **IMPLEMENTADA, PENDIENTE DE PRUEBA MANUAL** | Marcadores H01/H02 y regresos conservan sus IDs; cruce físico con entradas probado. |
| 11 | Reequilibrar la navegación marina. | **IMPLEMENTADA, PENDIENTE DE PRUEBA MANUAL** | Reservas renovables de 100 de criogenia; falta evaluar presión de ataques durante una partida completa. |
| 12 | Revisar la energía y las rutas aéreas. | **IMPLEMENTADA, PENDIENTE DE PRUEBA MANUAL** | Despegue, coste 30, pose y aterrizaje probados; falta evaluación humana de todas las rutas. |
| 13 | Adaptar las cuatro fases de Solaris, regando con el limpiador y sustituyendo los requisitos de desarme por limpieza. | **IMPLEMENTADA, PENDIENTE DE PRUEBA MANUAL** | Cuatro fases con herramientas contextuales; fase 3 usa instalaciones de filtración y recogida E. |
| 14 | Adaptar las secuencias de barcos, submarinos, drones, emisores y demás objetivos afectados de los mundos 4 y 5; conservar los requisitos de red, purificación o estabilización que tengan una función propia. | **IMPLEMENTADA Y VALIDADA** | Secuencias efectivas y residuos separados del combate; se conservan requisitos ambientales propios. |
| 15 | Eliminar semillas y sembrador del Mundo 3. | **IMPLEMENTADA Y VALIDADA** | Los cuatro cambios previos se verifican mediante carga, herramientas y transición real. |
| 16 | Unificar el HUD y los menús de herramientas. | **IMPLEMENTADA, PENDIENTE DE PRUEBA MANUAL** | HUD compartido, botones e iconos ajustados; requiere aceptación humana. |
| 17 | Mostrar únicamente recursos útiles. | **IMPLEMENTADA Y VALIDADA** | Filas especializadas dependen del conjunto disponible de la fase. |
| 18 | Actualizar selectores, iconos, textos, tutoriales, guías, recargas, secuencias de objetivos e índices de guardado para que no se ofrezca ni se exija riego o desarme como modo independiente. | **IMPLEMENTADA Y VALIDADA** | Compatibilidad numérica antigua; guardados nuevos con nombre de herramienta. Pruebas actualizadas. |
| 19 | Ajustar las cámaras del Mundo 4 y Mundo 5. | **IMPLEMENTADA, PENDIENTE DE PRUEBA MANUAL** | Encuadres existentes preservados y cámara temporal añadida a Smog. Falta comparar experiencia humana de los cinco mundos. |
| 20 | Mejorar la legibilidad de los textos. | **IMPLEMENTADA, PENDIENTE DE PRUEBA MANUAL** | Recursos avanzados a 19 px, iconos dentro de los botones originales de 112 px; rótulos cercanos conservados. |
| 21 | Conservar una baliza física por nivel. | **IMPLEMENTADA Y VALIDADA** | Una baliza por cada una de las quince escenas, verificado por instancia. CP antiguas caen en la baliza superviviente. |
| 22 | Unificar los assets de reciclaje. | **IMPLEMENTADA, PENDIENTE DE PRUEBA MANUAL** | Todas las estaciones avanzadas reutilizan Bote de Reciclaje.fbx; se mantienen las superficies del nivel. |
| 23 | Crear presentación cinematográfica de Señor Smog. | **IMPLEMENTADA, PENDIENTE DE PRUEBA MANUAL** | Presentación interna con controles y física bloqueados; prueba de daño/recursos y retorno de cámara. |
| 24 | Mejorar la derrota de Señor Smog. | **IMPLEMENTADA, PENDIENTE DE PRUEBA MANUAL** | Capas se separan, suben y desaparecen; cielo se recupera. Falta aceptación artística. |
| 25 | Unificar puntos débiles de los jefes. | **IMPLEMENTADA, PENDIENTE DE PRUEBA MANUAL** | Se conservan los indicadores avanzados y los de M1/M2; queda por aprobar uniformidad artística entre los cinco jefes. |
| 26 | Preservar el diseño aprobado del Kraken. | **IMPLEMENTADA, PENDIENTE DE PRUEBA MANUAL** | No se modificó O17_Original.glb; geometría completa y articulaciones conservadas. |
| 27 | Revisar las secuencias de Solaris. | **IMPLEMENTADA, PENDIENTE DE PRUEBA MANUAL** | Cuatro fases y cierre existentes adaptados sin herramientas marinas. Aceptación humana pendiente. |
| 28 | Sustituir assets provisionales por definitivos optimizados. | **PARCIALMENTE IMPLEMENTADA** | Se sustituyeron estaciones y objetivos de agua de Solaris por maquinaria existente. No se reemplazó globalmente todo asset provisional; O18 de M3 sigue fuera del catálogo definitivo aprobado. |
| 29 | Comprobar los quince niveles. | **PARCIALMENTE IMPLEMENTADA** | Quince cargas verificadas; M2/M4/M5 tienen pruebas lógicas amplias. No se completaron quince partidas humanas. |
| 30 | Comprobar que no existan objetivos inaccesibles. | **PARCIALMENTE IMPLEMENTADA** | Contratos y apoyo de residuos M5 probados; no hay una prueba exhaustiva de navegación de todos los objetivos. |
| 31 | Validar inventario, recursos y guardado. | **IMPLEMENTADA Y VALIDADA** | Inventario lleno, clasificación, fase guardada/restaurada y suministros renovables pasan pruebas. |
| 32 | Verificar riego y combate con el limpiador, caída y recolección de residuos, consumo de agua, recuperación de partidas guardadas y ausencia de objetivos que dependan de modos eliminados. | **IMPLEMENTADA Y VALIDADA** | Consumo y movimiento conservados; faltan partidas por controles que cubran todos los impactos y recorridos. |
| 33 | Comprobar las cinco batallas contra jefes. | **PARCIALMENTE IMPLEMENTADA** | M2, M3, Kraken y Solaris tienen comprobaciones instrumentales; M1 conserva su combate y se comprobó carga. No se simuló íntegramente la batalla de Rey Basurón en esta intervención. |
| 34 | Revisar la progresión completa. | **IMPLEMENTADA Y VALIDADA** | Resultados persistentes y los cuatro botones de cambio de mundo comprobados. |
| 35 | Realizar pruebas manuales de dificultad y rendimiento. | **PARCIALMENTE IMPLEMENTADA** | Se midieron seis entradas con renderizado; el objetivo de 30/60 FPS no está alcanzado. Dificultad humana y medición sostenida pendientes. |

## Cobertura de las dieciocho secciones

| Sección | Estado técnico | Límite |
|---|---|---|
| 1. Filosofía | Implementada en los contratos compartidos | Aceptación de coherencia y diversión pendiente. |
| 2. Funcionalidades y EcoBláster | Implementada y probada por contratos | M2 mantiene su implementación previa. |
| 3. Movimiento | Conservado; especializaciones restringidas | Falta partida humana en los quince recorridos. |
| 4. Recolección | Implementada y probada | No se afirma navegación exhaustiva de todo el mapa. |
| 5. Mundo 4 | Implementado; pruebas lógicas y físicas | Balance de combate y navegación pendiente de aceptación. |
| 6. Mundo 5 | Implementado; vuelo/vacío y fases probados | Balance humano y rendimiento pendientes. |
| 7. Quince niveles | Quince escenas cargadas; cambios concretos en informe | Faltan quince partidas humanas completas. |
| 8. HUD | Adaptado y capturado | Aceptación manual de todas las resoluciones pendiente. |
| 9. Cámaras | Encuadres conservados, Smog con cámara temporal | Comparación manual entre mundos pendiente. |
| 10. Jefes | Conservados/adaptados, Smog ampliado | Uniformidad artística y batalla completa de M1 sin prueba nueva. |
| 11. Balizas | Quince balizas comprobadas, suministros separados | Aceptación de ubicación durante una aventura completa pendiente. |
| 12. Dificultad | Recursos renovables y escenarios de recuperación probados | La escala de dificultad no se certifica sin jugadores. |
| 13. Progresión | Secuencia y cambios de mundo probados | XP sigue siendo recompensa. |
| 14. Recompensas | Tercera medalla requiere 100 % y secundarios | Compatibilidad preserva medallas obtenidas antiguamente. |
| 15. Arte y optimización | Sustituciones selectivas y materiales optimizados | Revisión global de provisionales y objetivo FPS pendientes. |
| 16. Plan | Véanse las 35 filas anteriores | No se declara completado el 100 %. |
| 17. Restricciones | Rama única; sin PR/merge/force; originales conservados | Videos narrativos siguen desactivados. |
| 18. Resultado | Sistemas centrales consolidados | Aceptación definitiva pendiente por balance, arte y rendimiento. |
