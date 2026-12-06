# Matriz QA: 180 registros

Rama integracion/juego-completo, base 7db7d3f; Godot 4.7.2. Resultados del 6 de diciembre de 2026.
Una prueba parcial conserva PENDIENTE. Las suites lógicas y los 272 checks de integración son distintos de estos 180 casos.

## Nivel 4-1

| ID | Acción | Resultado esperado | Estado | Evidencia / límite |
|---|---|---|---|---|
| QA-01 | Importar proyecto e iniciar nivel | Sin errores de compilación, importación ni carga | APROBADO | Importación final sin errores; seis escenas cargadas, scripts compilados; qa_import.log y suites M4/M5. |
| QA-02 | Recorrer mapa desde el punto inicial | Primer objetivo y ruta reconocibles | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-03 | Inspeccionar assets y uniones de terreno | Sin penetraciones accidentales, flotación ni z-fighting | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-04 | Caminar, correr y saltar contra obstáculos | No atraviesa sólidos ni queda atrapado | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-05 | Recorrer límites y probar caídas | No sale accidentalmente del mapa; recuperación segura | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-06 | Pasar detrás de obstáculos | Guardián visible; opacidad restaurada; suelo intacto | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-07 | Probar todos los controles y herramientas | Respuesta correcta y municiones independientes | PENDIENTE | Consumo independiente, Q, E, movimiento y un clic real por nivel verificados; faltan todos los controles y situaciones. |
| QA-08 | Usar herramienta sobre objetivo inválido | No completa ni recompensa la acción incorrecta | APROBADO | Suites existentes rechazan herramienta inválida en cada objetivo obligatorio; qa_4.log / qa_5.log. |
| QA-09 | Agotar cada recurso esencial | Recuperación disponible y sin bloqueo del recorrido | PENDIENTE | Reserva gratuita con depósitos vacíos verificada; falta agotamiento durante recorrido completo. |
| QA-10 | Usar estaciones e intentar sin recursos | Costo/recarga/feedback correctos | PENDIENTE | Reserva, espera y HUD de clasificación verificados; falta canje pagado y E en todas las estaciones. |
| QA-11 | Activar baliza dos veces | Segunda interacción bloqueada | APROBADO | Baliza activada con E; segunda E no recarga. Suites verifican guardado y uso único. |
| QA-12 | Morir y recuperar checkpoint | Estado, inventario, objetivos y baliza correctos | PENDIENTE | Se restauran fase/objetivos/inventario al recargar checkpoints lógicos; falta morir por combate en cada fase. |
| QA-13 | Reiniciar nivel cinco veces | Sin errores, duplicaciones ni mezcla de progreso | PENDIENTE | Cinco instancias nuevas por nivel sin IDs duplicados; falta cinco reinicios mediante menú. |
| QA-14 | Enfrentar y derrotar enemigos | Animaciones, avisos, daño y destrucción correctos | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-15 | Recoger y clasificar residuos | Accesibles, sin duplicación ni pérdida irreversible | PENDIENTE | Inventario lleno, bin incorrecto/correcto y reciclaje por HUD probados; falta recorrer todos los residuos con controles. |
| QA-16 | Recoger monedas y EcoDatos | Aparecen y actualizan progreso; contenido pertinente | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-17 | Seguir guía durante objetivos bloqueados | Orienta hacia el próximo paso válido | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-18 | Intentar abrir barrera anticipadamente | Bloqueo físico y requisitos claros | NO APLICA | El nivel no tiene barrera de arena condicionada ni fases de jefe. |
| QA-19 | Completar requisitos y abrir barrera | Animación y colisión correctas | NO APLICA | El nivel no tiene barrera de arena condicionada ni fases de jefe. |
| QA-20 | Ejecutar cruces de hielo o vuelo ida/vuelta | Destino válido, recursos y recuperación correctos | PENDIENTE | Ahora incluye botas de hielo libre; se verifican por prueba física específica, falta partida completa y contingencias. |
| QA-21 | Probar cada fase de jefe | Sin salto de fase, puntos débiles y ataques válidos | NO APLICA | El nivel no tiene barrera de arena condicionada ni fases de jefe. |
| QA-22 | Ejecutar presentación y derrota del jefe | Retorno de cámara/control, sin daño injusto | NO APLICA | Este nivel no tiene jefe ni minicinemática de jefe. |
| QA-23 | Completar todas las tareas | Restauración del 100 % verificable | PENDIENTE | 100 % numérico verificado incluyendo opcionales y clasificación por HUD; falta partida completa con controles. |
| QA-24 | Completar objetivos principales y seguir explorando | Salida habilitada sin impedir opcionales pendientes | PENDIENTE | Suite completa opcionales después de habilitar salida; falta exploración humana completa. |
| QA-25 | Completar sin instrucciones externas | Jugadores de prueba se orientan sin ayuda | PENDIENTE | Se requieren dos jugadores independientes; no se atribuye aprobación. |
| QA-26 | Revisar HUD, selector y resoluciones | Fredoka, layout compartido, sin desbordamientos | PENDIENTE | Capturas 1280x720 revisadas; faltan revisión completa de selectores y resolución inferior. |
| QA-27 | Pausar, reanudar, perder, repetir, volver al menú | Flujo correcto y sin bloqueos | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-28 | Jugar 20 minutos y registrar FPS | Rendimiento estable y sin acumulación de objetos | PENDIENTE | Ejecución gráfica automática corta; no se jugó 20 minutos por nivel ni se certificaron FPS sostenidos. |
| QA-29 | Completar nivel y pasar al siguiente | Victoria, guardado y transición correctos | PENDIENTE | Victoria y guardado lógico correctos; falta recorrido físico completo y navegación real al siguiente. |
| QA-30 | Probar regresión en mundos 1–3 | Sus sistemas, escenas y progreso siguen funcionando | FALLIDO | Carga M1-3 y 104 scripts; M2 256/256, pero M1-2 emite 3 errores Jolt de escala. Fuentes M1 intactas frente a base. |

## Nivel 4-2

| ID | Acción | Resultado esperado | Estado | Evidencia / límite |
|---|---|---|---|---|
| QA-01 | Importar proyecto e iniciar nivel | Sin errores de compilación, importación ni carga | APROBADO | Importación final sin errores; seis escenas cargadas, scripts compilados; qa_import.log y suites M4/M5. |
| QA-02 | Recorrer mapa desde el punto inicial | Primer objetivo y ruta reconocibles | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-03 | Inspeccionar assets y uniones de terreno | Sin penetraciones accidentales, flotación ni z-fighting | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-04 | Caminar, correr y saltar contra obstáculos | No atraviesa sólidos ni queda atrapado | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-05 | Recorrer límites y probar caídas | No sale accidentalmente del mapa; recuperación segura | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-06 | Pasar detrás de obstáculos | Guardián visible; opacidad restaurada; suelo intacto | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-07 | Probar todos los controles y herramientas | Respuesta correcta y municiones independientes | PENDIENTE | Consumo independiente, Q, E, movimiento y un clic real por nivel verificados; faltan todos los controles y situaciones. |
| QA-08 | Usar herramienta sobre objetivo inválido | No completa ni recompensa la acción incorrecta | APROBADO | Suites existentes rechazan herramienta inválida en cada objetivo obligatorio; qa_4.log / qa_5.log. |
| QA-09 | Agotar cada recurso esencial | Recuperación disponible y sin bloqueo del recorrido | PENDIENTE | Reserva gratuita con depósitos vacíos verificada; falta agotamiento durante recorrido completo. |
| QA-10 | Usar estaciones e intentar sin recursos | Costo/recarga/feedback correctos | PENDIENTE | Reserva, espera y HUD de clasificación verificados; falta canje pagado y E en todas las estaciones. |
| QA-11 | Activar baliza dos veces | Segunda interacción bloqueada | APROBADO | Baliza activada con E; segunda E no recarga. Suites verifican guardado y uso único. |
| QA-12 | Morir y recuperar checkpoint | Estado, inventario, objetivos y baliza correctos | PENDIENTE | Se restauran fase/objetivos/inventario al recargar checkpoints lógicos; falta morir por combate en cada fase. |
| QA-13 | Reiniciar nivel cinco veces | Sin errores, duplicaciones ni mezcla de progreso | PENDIENTE | Cinco instancias nuevas por nivel sin IDs duplicados; falta cinco reinicios mediante menú. |
| QA-14 | Enfrentar y derrotar enemigos | Animaciones, avisos, daño y destrucción correctos | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-15 | Recoger y clasificar residuos | Accesibles, sin duplicación ni pérdida irreversible | PENDIENTE | Inventario lleno, bin incorrecto/correcto y reciclaje por HUD probados; falta recorrer todos los residuos con controles. |
| QA-16 | Recoger monedas y EcoDatos | Aparecen y actualizan progreso; contenido pertinente | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-17 | Seguir guía durante objetivos bloqueados | Orienta hacia el próximo paso válido | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-18 | Intentar abrir barrera anticipadamente | Bloqueo físico y requisitos claros | NO APLICA | El nivel no tiene barrera de arena condicionada ni fases de jefe. |
| QA-19 | Completar requisitos y abrir barrera | Animación y colisión correctas | NO APLICA | El nivel no tiene barrera de arena condicionada ni fases de jefe. |
| QA-20 | Ejecutar cruces de hielo o vuelo ida/vuelta | Destino válido, recursos y recuperación correctos | PENDIENTE | Hielo caminable ida/vuelta, deshielo y vuelos físicos verificados; falta E de cada ruta y contingencias de caída con recursos agotados. |
| QA-21 | Probar cada fase de jefe | Sin salto de fase, puntos débiles y ataques válidos | NO APLICA | El nivel no tiene barrera de arena condicionada ni fases de jefe. |
| QA-22 | Ejecutar presentación y derrota del jefe | Retorno de cámara/control, sin daño injusto | NO APLICA | Este nivel no tiene jefe ni minicinemática de jefe. |
| QA-23 | Completar todas las tareas | Restauración del 100 % verificable | PENDIENTE | 100 % numérico verificado incluyendo opcionales y clasificación por HUD; falta partida completa con controles. |
| QA-24 | Completar objetivos principales y seguir explorando | Salida habilitada sin impedir opcionales pendientes | PENDIENTE | Suite completa opcionales después de habilitar salida; falta exploración humana completa. |
| QA-25 | Completar sin instrucciones externas | Jugadores de prueba se orientan sin ayuda | PENDIENTE | Se requieren dos jugadores independientes; no se atribuye aprobación. |
| QA-26 | Revisar HUD, selector y resoluciones | Fredoka, layout compartido, sin desbordamientos | PENDIENTE | Capturas 1280x720 revisadas; faltan revisión completa de selectores y resolución inferior. |
| QA-27 | Pausar, reanudar, perder, repetir, volver al menú | Flujo correcto y sin bloqueos | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-28 | Jugar 20 minutos y registrar FPS | Rendimiento estable y sin acumulación de objetos | PENDIENTE | Ejecución gráfica automática corta; no se jugó 20 minutos por nivel ni se certificaron FPS sostenidos. |
| QA-29 | Completar nivel y pasar al siguiente | Victoria, guardado y transición correctos | PENDIENTE | Victoria y guardado lógico correctos; falta recorrido físico completo y navegación real al siguiente. |
| QA-30 | Probar regresión en mundos 1–3 | Sus sistemas, escenas y progreso siguen funcionando | FALLIDO | Carga M1-3 y 104 scripts; M2 256/256, pero M1-2 emite 3 errores Jolt de escala. Fuentes M1 intactas frente a base. |

## Nivel 4-3

| ID | Acción | Resultado esperado | Estado | Evidencia / límite |
|---|---|---|---|---|
| QA-01 | Importar proyecto e iniciar nivel | Sin errores de compilación, importación ni carga | APROBADO | Importación final sin errores; seis escenas cargadas, scripts compilados; qa_import.log y suites M4/M5. |
| QA-02 | Recorrer mapa desde el punto inicial | Primer objetivo y ruta reconocibles | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-03 | Inspeccionar assets y uniones de terreno | Sin penetraciones accidentales, flotación ni z-fighting | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-04 | Caminar, correr y saltar contra obstáculos | No atraviesa sólidos ni queda atrapado | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-05 | Recorrer límites y probar caídas | No sale accidentalmente del mapa; recuperación segura | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-06 | Pasar detrás de obstáculos | Guardián visible; opacidad restaurada; suelo intacto | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-07 | Probar todos los controles y herramientas | Respuesta correcta y municiones independientes | PENDIENTE | Consumo independiente, Q, E, movimiento y un clic real por nivel verificados; faltan todos los controles y situaciones. |
| QA-08 | Usar herramienta sobre objetivo inválido | No completa ni recompensa la acción incorrecta | APROBADO | Suites existentes rechazan herramienta inválida en cada objetivo obligatorio; qa_4.log / qa_5.log. |
| QA-09 | Agotar cada recurso esencial | Recuperación disponible y sin bloqueo del recorrido | PENDIENTE | Reserva gratuita con depósitos vacíos verificada; falta agotamiento durante recorrido completo. |
| QA-10 | Usar estaciones e intentar sin recursos | Costo/recarga/feedback correctos | PENDIENTE | Reserva, espera y HUD de clasificación verificados; falta canje pagado y E en todas las estaciones. |
| QA-11 | Activar baliza dos veces | Segunda interacción bloqueada | APROBADO | Baliza activada con E; segunda E no recarga. Suites verifican guardado y uso único. |
| QA-12 | Morir y recuperar checkpoint | Estado, inventario, objetivos y baliza correctos | PENDIENTE | Se restauran fase/objetivos/inventario al recargar checkpoints lógicos; falta morir por combate en cada fase. |
| QA-13 | Reiniciar nivel cinco veces | Sin errores, duplicaciones ni mezcla de progreso | PENDIENTE | Cinco instancias nuevas por nivel sin IDs duplicados; falta cinco reinicios mediante menú. |
| QA-14 | Enfrentar y derrotar enemigos | Animaciones, avisos, daño y destrucción correctos | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-15 | Recoger y clasificar residuos | Accesibles, sin duplicación ni pérdida irreversible | PENDIENTE | Inventario lleno, bin incorrecto/correcto y reciclaje por HUD probados; falta recorrer todos los residuos con controles. |
| QA-16 | Recoger monedas y EcoDatos | Aparecen y actualizan progreso; contenido pertinente | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-17 | Seguir guía durante objetivos bloqueados | Orienta hacia el próximo paso válido | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-18 | Intentar abrir barrera anticipadamente | Bloqueo físico y requisitos claros | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-19 | Completar requisitos y abrir barrera | Animación y colisión correctas | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-20 | Ejecutar cruces de hielo o vuelo ida/vuelta | Destino válido, recursos y recuperación correctos | PENDIENTE | Hielo caminable ida/vuelta, deshielo y vuelos físicos verificados; falta E de cada ruta y contingencias de caída con recursos agotados. |
| QA-21 | Probar cada fase de jefe | Sin salto de fase, puntos débiles y ataques válidos | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-22 | Ejecutar presentación y derrota del jefe | Retorno de cámara/control, sin daño injusto | APROBADO | Presentación y derrota ejecutadas; bloqueo, cámara, control, ausencia de daño durante presentación y checkpoint verificados. |
| QA-23 | Completar todas las tareas | Restauración del 100 % verificable | PENDIENTE | 100 % numérico verificado incluyendo opcionales y clasificación por HUD; falta partida completa con controles. |
| QA-24 | Completar objetivos principales y seguir explorando | Salida habilitada sin impedir opcionales pendientes | PENDIENTE | Suite completa opcionales después de habilitar salida; falta exploración humana completa. |
| QA-25 | Completar sin instrucciones externas | Jugadores de prueba se orientan sin ayuda | PENDIENTE | Se requieren dos jugadores independientes; no se atribuye aprobación. |
| QA-26 | Revisar HUD, selector y resoluciones | Fredoka, layout compartido, sin desbordamientos | PENDIENTE | Capturas 1280x720 revisadas; faltan revisión completa de selectores y resolución inferior. |
| QA-27 | Pausar, reanudar, perder, repetir, volver al menú | Flujo correcto y sin bloqueos | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-28 | Jugar 20 minutos y registrar FPS | Rendimiento estable y sin acumulación de objetos | PENDIENTE | Ejecución gráfica automática corta; no se jugó 20 minutos por nivel ni se certificaron FPS sostenidos. |
| QA-29 | Completar nivel y pasar al siguiente | Victoria, guardado y transición correctos | PENDIENTE | Victoria y guardado lógico correctos; falta recorrido físico completo y navegación real al siguiente. |
| QA-30 | Probar regresión en mundos 1–3 | Sus sistemas, escenas y progreso siguen funcionando | FALLIDO | Carga M1-3 y 104 scripts; M2 256/256, pero M1-2 emite 3 errores Jolt de escala. Fuentes M1 intactas frente a base. |

## Nivel 5-1

| ID | Acción | Resultado esperado | Estado | Evidencia / límite |
|---|---|---|---|---|
| QA-01 | Importar proyecto e iniciar nivel | Sin errores de compilación, importación ni carga | APROBADO | Importación final sin errores; seis escenas cargadas, scripts compilados; qa_import.log y suites M4/M5. |
| QA-02 | Recorrer mapa desde el punto inicial | Primer objetivo y ruta reconocibles | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-03 | Inspeccionar assets y uniones de terreno | Sin penetraciones accidentales, flotación ni z-fighting | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-04 | Caminar, correr y saltar contra obstáculos | No atraviesa sólidos ni queda atrapado | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-05 | Recorrer límites y probar caídas | No sale accidentalmente del mapa; recuperación segura | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-06 | Pasar detrás de obstáculos | Guardián visible; opacidad restaurada; suelo intacto | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-07 | Probar todos los controles y herramientas | Respuesta correcta y municiones independientes | PENDIENTE | Consumo independiente, Q, E, movimiento y un clic real por nivel verificados; faltan todos los controles y situaciones. |
| QA-08 | Usar herramienta sobre objetivo inválido | No completa ni recompensa la acción incorrecta | APROBADO | Suites existentes rechazan herramienta inválida en cada objetivo obligatorio; qa_4.log / qa_5.log. |
| QA-09 | Agotar cada recurso esencial | Recuperación disponible y sin bloqueo del recorrido | PENDIENTE | Reserva gratuita con depósitos vacíos verificada; falta agotamiento durante recorrido completo. |
| QA-10 | Usar estaciones e intentar sin recursos | Costo/recarga/feedback correctos | PENDIENTE | Reserva, espera y HUD de clasificación verificados; falta canje pagado y E en todas las estaciones. |
| QA-11 | Activar baliza dos veces | Segunda interacción bloqueada | APROBADO | Baliza activada con E; segunda E no recarga. Suites verifican guardado y uso único. |
| QA-12 | Morir y recuperar checkpoint | Estado, inventario, objetivos y baliza correctos | PENDIENTE | Se restauran fase/objetivos/inventario al recargar checkpoints lógicos; falta morir por combate en cada fase. |
| QA-13 | Reiniciar nivel cinco veces | Sin errores, duplicaciones ni mezcla de progreso | PENDIENTE | Cinco instancias nuevas por nivel sin IDs duplicados; falta cinco reinicios mediante menú. |
| QA-14 | Enfrentar y derrotar enemigos | Animaciones, avisos, daño y destrucción correctos | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-15 | Recoger y clasificar residuos | Accesibles, sin duplicación ni pérdida irreversible | PENDIENTE | Inventario lleno, bin incorrecto/correcto y reciclaje por HUD probados; falta recorrer todos los residuos con controles. |
| QA-16 | Recoger monedas y EcoDatos | Aparecen y actualizan progreso; contenido pertinente | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-17 | Seguir guía durante objetivos bloqueados | Orienta hacia el próximo paso válido | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-18 | Intentar abrir barrera anticipadamente | Bloqueo físico y requisitos claros | NO APLICA | El nivel no tiene barrera de arena condicionada ni fases de jefe. |
| QA-19 | Completar requisitos y abrir barrera | Animación y colisión correctas | NO APLICA | El nivel no tiene barrera de arena condicionada ni fases de jefe. |
| QA-20 | Ejecutar cruces de hielo o vuelo ida/vuelta | Destino válido, recursos y recuperación correctos | PENDIENTE | Hielo caminable ida/vuelta, deshielo y vuelos físicos verificados; falta E de cada ruta y contingencias de caída con recursos agotados. |
| QA-21 | Probar cada fase de jefe | Sin salto de fase, puntos débiles y ataques válidos | NO APLICA | El nivel no tiene barrera de arena condicionada ni fases de jefe. |
| QA-22 | Ejecutar presentación y derrota del jefe | Retorno de cámara/control, sin daño injusto | NO APLICA | Este nivel no tiene jefe ni minicinemática de jefe. |
| QA-23 | Completar todas las tareas | Restauración del 100 % verificable | PENDIENTE | 100 % numérico verificado incluyendo opcionales y clasificación por HUD; falta partida completa con controles. |
| QA-24 | Completar objetivos principales y seguir explorando | Salida habilitada sin impedir opcionales pendientes | PENDIENTE | Suite completa opcionales después de habilitar salida; falta exploración humana completa. |
| QA-25 | Completar sin instrucciones externas | Jugadores de prueba se orientan sin ayuda | PENDIENTE | Se requieren dos jugadores independientes; no se atribuye aprobación. |
| QA-26 | Revisar HUD, selector y resoluciones | Fredoka, layout compartido, sin desbordamientos | PENDIENTE | Capturas 1280x720 revisadas; faltan revisión completa de selectores y resolución inferior. |
| QA-27 | Pausar, reanudar, perder, repetir, volver al menú | Flujo correcto y sin bloqueos | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-28 | Jugar 20 minutos y registrar FPS | Rendimiento estable y sin acumulación de objetos | PENDIENTE | Ejecución gráfica automática corta; no se jugó 20 minutos por nivel ni se certificaron FPS sostenidos. |
| QA-29 | Completar nivel y pasar al siguiente | Victoria, guardado y transición correctos | PENDIENTE | Victoria y guardado lógico correctos; falta recorrido físico completo y navegación real al siguiente. |
| QA-30 | Probar regresión en mundos 1–3 | Sus sistemas, escenas y progreso siguen funcionando | FALLIDO | Carga M1-3 y 104 scripts; M2 256/256, pero M1-2 emite 3 errores Jolt de escala. Fuentes M1 intactas frente a base. |

## Nivel 5-2

| ID | Acción | Resultado esperado | Estado | Evidencia / límite |
|---|---|---|---|---|
| QA-01 | Importar proyecto e iniciar nivel | Sin errores de compilación, importación ni carga | APROBADO | Importación final sin errores; seis escenas cargadas, scripts compilados; qa_import.log y suites M4/M5. |
| QA-02 | Recorrer mapa desde el punto inicial | Primer objetivo y ruta reconocibles | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-03 | Inspeccionar assets y uniones de terreno | Sin penetraciones accidentales, flotación ni z-fighting | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-04 | Caminar, correr y saltar contra obstáculos | No atraviesa sólidos ni queda atrapado | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-05 | Recorrer límites y probar caídas | No sale accidentalmente del mapa; recuperación segura | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-06 | Pasar detrás de obstáculos | Guardián visible; opacidad restaurada; suelo intacto | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-07 | Probar todos los controles y herramientas | Respuesta correcta y municiones independientes | PENDIENTE | Consumo independiente, Q, E, movimiento y un clic real por nivel verificados; faltan todos los controles y situaciones. |
| QA-08 | Usar herramienta sobre objetivo inválido | No completa ni recompensa la acción incorrecta | APROBADO | Suites existentes rechazan herramienta inválida en cada objetivo obligatorio; qa_4.log / qa_5.log. |
| QA-09 | Agotar cada recurso esencial | Recuperación disponible y sin bloqueo del recorrido | PENDIENTE | Reserva gratuita con depósitos vacíos verificada; falta agotamiento durante recorrido completo. |
| QA-10 | Usar estaciones e intentar sin recursos | Costo/recarga/feedback correctos | PENDIENTE | Reserva, espera y HUD de clasificación verificados; falta canje pagado y E en todas las estaciones. |
| QA-11 | Activar baliza dos veces | Segunda interacción bloqueada | APROBADO | Baliza activada con E; segunda E no recarga. Suites verifican guardado y uso único. |
| QA-12 | Morir y recuperar checkpoint | Estado, inventario, objetivos y baliza correctos | PENDIENTE | Se restauran fase/objetivos/inventario al recargar checkpoints lógicos; falta morir por combate en cada fase. |
| QA-13 | Reiniciar nivel cinco veces | Sin errores, duplicaciones ni mezcla de progreso | PENDIENTE | Cinco instancias nuevas por nivel sin IDs duplicados; falta cinco reinicios mediante menú. |
| QA-14 | Enfrentar y derrotar enemigos | Animaciones, avisos, daño y destrucción correctos | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-15 | Recoger y clasificar residuos | Accesibles, sin duplicación ni pérdida irreversible | PENDIENTE | Inventario lleno, bin incorrecto/correcto y reciclaje por HUD probados; falta recorrer todos los residuos con controles. |
| QA-16 | Recoger monedas y EcoDatos | Aparecen y actualizan progreso; contenido pertinente | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-17 | Seguir guía durante objetivos bloqueados | Orienta hacia el próximo paso válido | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-18 | Intentar abrir barrera anticipadamente | Bloqueo físico y requisitos claros | NO APLICA | El nivel no tiene barrera de arena condicionada ni fases de jefe. |
| QA-19 | Completar requisitos y abrir barrera | Animación y colisión correctas | NO APLICA | El nivel no tiene barrera de arena condicionada ni fases de jefe. |
| QA-20 | Ejecutar cruces de hielo o vuelo ida/vuelta | Destino válido, recursos y recuperación correctos | PENDIENTE | Hielo caminable ida/vuelta, deshielo y vuelos físicos verificados; falta E de cada ruta y contingencias de caída con recursos agotados. |
| QA-21 | Probar cada fase de jefe | Sin salto de fase, puntos débiles y ataques válidos | NO APLICA | El nivel no tiene barrera de arena condicionada ni fases de jefe. |
| QA-22 | Ejecutar presentación y derrota del jefe | Retorno de cámara/control, sin daño injusto | NO APLICA | Este nivel no tiene jefe ni minicinemática de jefe. |
| QA-23 | Completar todas las tareas | Restauración del 100 % verificable | PENDIENTE | 100 % numérico verificado incluyendo opcionales y clasificación por HUD; falta partida completa con controles. |
| QA-24 | Completar objetivos principales y seguir explorando | Salida habilitada sin impedir opcionales pendientes | PENDIENTE | Suite completa opcionales después de habilitar salida; falta exploración humana completa. |
| QA-25 | Completar sin instrucciones externas | Jugadores de prueba se orientan sin ayuda | PENDIENTE | Se requieren dos jugadores independientes; no se atribuye aprobación. |
| QA-26 | Revisar HUD, selector y resoluciones | Fredoka, layout compartido, sin desbordamientos | PENDIENTE | Capturas 1280x720 revisadas; faltan revisión completa de selectores y resolución inferior. |
| QA-27 | Pausar, reanudar, perder, repetir, volver al menú | Flujo correcto y sin bloqueos | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-28 | Jugar 20 minutos y registrar FPS | Rendimiento estable y sin acumulación de objetos | PENDIENTE | Ejecución gráfica automática corta; no se jugó 20 minutos por nivel ni se certificaron FPS sostenidos. |
| QA-29 | Completar nivel y pasar al siguiente | Victoria, guardado y transición correctos | PENDIENTE | Victoria y guardado lógico correctos; falta recorrido físico completo y navegación real al siguiente. |
| QA-30 | Probar regresión en mundos 1–3 | Sus sistemas, escenas y progreso siguen funcionando | FALLIDO | Carga M1-3 y 104 scripts; M2 256/256, pero M1-2 emite 3 errores Jolt de escala. Fuentes M1 intactas frente a base. |

## Nivel 5-3

| ID | Acción | Resultado esperado | Estado | Evidencia / límite |
|---|---|---|---|---|
| QA-01 | Importar proyecto e iniciar nivel | Sin errores de compilación, importación ni carga | APROBADO | Importación final sin errores; seis escenas cargadas, scripts compilados; qa_import.log y suites M4/M5. |
| QA-02 | Recorrer mapa desde el punto inicial | Primer objetivo y ruta reconocibles | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-03 | Inspeccionar assets y uniones de terreno | Sin penetraciones accidentales, flotación ni z-fighting | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-04 | Caminar, correr y saltar contra obstáculos | No atraviesa sólidos ni queda atrapado | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-05 | Recorrer límites y probar caídas | No sale accidentalmente del mapa; recuperación segura | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-06 | Pasar detrás de obstáculos | Guardián visible; opacidad restaurada; suelo intacto | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-07 | Probar todos los controles y herramientas | Respuesta correcta y municiones independientes | PENDIENTE | Consumo independiente, Q, E, movimiento y un clic real por nivel verificados; faltan todos los controles y situaciones. |
| QA-08 | Usar herramienta sobre objetivo inválido | No completa ni recompensa la acción incorrecta | APROBADO | Suites existentes rechazan herramienta inválida en cada objetivo obligatorio; qa_4.log / qa_5.log. |
| QA-09 | Agotar cada recurso esencial | Recuperación disponible y sin bloqueo del recorrido | PENDIENTE | Reserva gratuita con depósitos vacíos verificada; falta agotamiento durante recorrido completo. |
| QA-10 | Usar estaciones e intentar sin recursos | Costo/recarga/feedback correctos | PENDIENTE | Reserva, espera y HUD de clasificación verificados; falta canje pagado y E en todas las estaciones. |
| QA-11 | Activar baliza dos veces | Segunda interacción bloqueada | APROBADO | Baliza activada con E; segunda E no recarga. Suites verifican guardado y uso único. |
| QA-12 | Morir y recuperar checkpoint | Estado, inventario, objetivos y baliza correctos | PENDIENTE | Se restauran fase/objetivos/inventario al recargar checkpoints lógicos; falta morir por combate en cada fase. |
| QA-13 | Reiniciar nivel cinco veces | Sin errores, duplicaciones ni mezcla de progreso | PENDIENTE | Cinco instancias nuevas por nivel sin IDs duplicados; falta cinco reinicios mediante menú. |
| QA-14 | Enfrentar y derrotar enemigos | Animaciones, avisos, daño y destrucción correctos | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-15 | Recoger y clasificar residuos | Accesibles, sin duplicación ni pérdida irreversible | PENDIENTE | Inventario lleno, bin incorrecto/correcto y reciclaje por HUD probados; falta recorrer todos los residuos con controles. |
| QA-16 | Recoger monedas y EcoDatos | Aparecen y actualizan progreso; contenido pertinente | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-17 | Seguir guía durante objetivos bloqueados | Orienta hacia el próximo paso válido | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-18 | Intentar abrir barrera anticipadamente | Bloqueo físico y requisitos claros | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-19 | Completar requisitos y abrir barrera | Animación y colisión correctas | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-20 | Ejecutar cruces de hielo o vuelo ida/vuelta | Destino válido, recursos y recuperación correctos | PENDIENTE | Hielo caminable ida/vuelta, deshielo y vuelos físicos verificados; falta E de cada ruta y contingencias de caída con recursos agotados. |
| QA-21 | Probar cada fase de jefe | Sin salto de fase, puntos débiles y ataques válidos | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-22 | Ejecutar presentación y derrota del jefe | Retorno de cámara/control, sin daño injusto | APROBADO | Presentación y derrota ejecutadas; bloqueo, cámara, control, ausencia de daño durante presentación y checkpoint verificados. |
| QA-23 | Completar todas las tareas | Restauración del 100 % verificable | PENDIENTE | 100 % numérico verificado incluyendo opcionales y clasificación por HUD; falta partida completa con controles. |
| QA-24 | Completar objetivos principales y seguir explorando | Salida habilitada sin impedir opcionales pendientes | PENDIENTE | Suite completa opcionales después de habilitar salida; falta exploración humana completa. |
| QA-25 | Completar sin instrucciones externas | Jugadores de prueba se orientan sin ayuda | PENDIENTE | Se requieren dos jugadores independientes; no se atribuye aprobación. |
| QA-26 | Revisar HUD, selector y resoluciones | Fredoka, layout compartido, sin desbordamientos | PENDIENTE | Capturas 1280x720 revisadas; faltan revisión completa de selectores y resolución inferior. |
| QA-27 | Pausar, reanudar, perder, repetir, volver al menú | Flujo correcto y sin bloqueos | PENDIENTE | Evidencia parcial o inspección inicial; falta ejecutar íntegramente el caso. |
| QA-28 | Jugar 20 minutos y registrar FPS | Rendimiento estable y sin acumulación de objetos | PENDIENTE | Ejecución gráfica automática corta; no se jugó 20 minutos por nivel ni se certificaron FPS sostenidos. |
| QA-29 | Completar nivel y pasar al siguiente | Victoria, guardado y transición correctos | PENDIENTE | Victoria y guardado lógico correctos; falta recorrido físico completo y navegación real al siguiente. |
| QA-30 | Probar regresión en mundos 1–3 | Sus sistemas, escenas y progreso siguen funcionando | FALLIDO | Carga M1-3 y 104 scripts; M2 256/256, pero M1-2 emite 3 errores Jolt de escala. Fuentes M1 intactas frente a base. |

## Recuento

{"APROBADO": 20, "PENDIENTE": 138, "NO APLICA": 16, "FALLIDO": 6}

Muestras finales de rendimiento M4: 4-1 = 31 FPS; 4-2 = 22 FPS; 4-3 = 20 FPS. Las dos últimas incumplen 30 FPS en la muestra; QA-28 sigue pendiente de su sesión completa de 20 minutos y de optimización adicional. No se extrapolan los PASS funcionales a rendimiento.
