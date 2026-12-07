# Retest de los 180 casos tras la remodelación

Se mantienen las acciones y resultados esperados originales. APROBADO solo cubre lo ejecutado íntegramente; las comprobaciones físicas y lógicas parciales se describen en el informe.

## Nivel 4-1

| ID | Acción | Resultado esperado | Estado | Evidencia / límite |
|---|---|---|---|---|
| QA-01 | Importar proyecto e iniciar nivel | Sin errores de compilación, importación ni carga | APROBADO | Importación limpia y carga real de la escena remodelada. Ver Evidencias/qa_import.log y suites por mapa. |
| QA-02 | Recorrer mapa desde el punto inicial | Primer objetivo y ruta reconocibles | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-03 | Inspeccionar assets y uniones de terreno | Sin penetraciones accidentales, flotación ni z-fighting | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-04 | Caminar, correr y saltar contra obstáculos | No atraviesa sólidos ni queda atrapado | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-05 | Recorrer límites y probar caídas | No sale accidentalmente del mapa; recuperación segura | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-06 | Pasar detrás de obstáculos | Guardián visible; opacidad restaurada; suelo intacto | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-07 | Probar todos los controles y herramientas | Respuesta correcta y municiones independientes | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-08 | Usar herramienta sobre objetivo inválido | No completa ni recompensa la acción incorrecta | APROBADO | Suites M4/M5 rechazan modos inválidos sin avanzar ni premiar. |
| QA-09 | Agotar cada recurso esencial | Recuperación disponible y sin bloqueo del recorrido | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-10 | Usar estaciones e intentar sin recursos | Costo/recarga/feedback correctos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-11 | Activar baliza dos veces | Segunda interacción bloqueada | APROBADO | Activación con E, uso único y guardado verificados. |
| QA-12 | Morir y recuperar checkpoint | Estado, inventario, objetivos y baliza correctos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-13 | Reiniciar nivel cinco veces | Sin errores, duplicaciones ni mezcla de progreso | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-14 | Enfrentar y derrotar enemigos | Animaciones, avisos, daño y destrucción correctos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-15 | Recoger y clasificar residuos | Accesibles, sin duplicación ni pérdida irreversible | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-16 | Recoger monedas y EcoDatos | Aparecen y actualizan progreso; contenido pertinente | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-17 | Seguir guía durante objetivos bloqueados | Orienta hacia el próximo paso válido | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-18 | Intentar abrir barrera anticipadamente | Bloqueo físico y requisitos claros | PENDIENTE | Barreras nuevas verificadas con raycasts en tres posiciones; falta recorrido completo y prueba de salto en todo el perímetro. No aplica en 4-2 y 5-1. |
| QA-19 | Completar requisitos y abrir barrera | Animación y colisión correctas | PENDIENTE | Barreras nuevas verificadas con raycasts en tres posiciones; falta recorrido completo y prueba de salto en todo el perímetro. No aplica en 4-2 y 5-1. |
| QA-20 | Ejecutar cruces de hielo o vuelo ida/vuelta | Destino válido, recursos y recuperación correctos | PENDIENTE | Cruces físicos de ida/vuelta, costo, retorno, derretimiento y recuperación de botas ejecutados; falta recorrido continuo y contingencias manuales. |
| QA-21 | Probar cada fase de jefe | Sin salto de fase, puntos débiles y ataques válidos | NO APLICA | Este nivel no tiene jefe ni minicinemática de jefe. |
| QA-22 | Ejecutar presentación y derrota del jefe | Retorno de cámara/control, sin daño injusto | NO APLICA | Este nivel no tiene jefe ni minicinemática de jefe. |
| QA-23 | Completar todas las tareas | Restauración del 100 % verificable | PENDIENTE | 100 % lógico en los seis niveles y clics reales sobre todos los blancos en escenarios preparados. Falta partida humana completa sin preparación de estados. |
| QA-24 | Completar objetivos principales y seguir explorando | Salida habilitada sin impedir opcionales pendientes | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-25 | Completar sin instrucciones externas | Jugadores de prueba se orientan sin ayuda | PENDIENTE | Faltan dos jugadores independientes. No se atribuye aprobación humana. |
| QA-26 | Revisar HUD, selector y resoluciones | Fredoka, layout compartido, sin desbordamientos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-27 | Pausar, reanudar, perder, repetir, volver al menú | Flujo correcto y sin bloqueos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-28 | Jugar 20 minutos y registrar FPS | Rendimiento estable y sin acumulación de objetos | PENDIENTE | Perfil gráfico breve y muestras por nivel registrados; no se certifican 20 minutos sostenidos ni el objetivo de 60 FPS. |
| QA-29 | Completar nivel y pasar al siguiente | Victoria, guardado y transición correctos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-30 | Probar regresión en mundos 1–3 | Sus sistemas, escenas y progreso siguen funcionando | FALLIDO | Cargan 106 scripts y 15 escenas; M2 256/256. Persisten los mismos 3 errores Jolt preexistentes en M1-2; sus fuentes están intactas. |

## Nivel 4-2

| ID | Acción | Resultado esperado | Estado | Evidencia / límite |
|---|---|---|---|---|
| QA-01 | Importar proyecto e iniciar nivel | Sin errores de compilación, importación ni carga | APROBADO | Importación limpia y carga real de la escena remodelada. Ver Evidencias/qa_import.log y suites por mapa. |
| QA-02 | Recorrer mapa desde el punto inicial | Primer objetivo y ruta reconocibles | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-03 | Inspeccionar assets y uniones de terreno | Sin penetraciones accidentales, flotación ni z-fighting | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-04 | Caminar, correr y saltar contra obstáculos | No atraviesa sólidos ni queda atrapado | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-05 | Recorrer límites y probar caídas | No sale accidentalmente del mapa; recuperación segura | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-06 | Pasar detrás de obstáculos | Guardián visible; opacidad restaurada; suelo intacto | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-07 | Probar todos los controles y herramientas | Respuesta correcta y municiones independientes | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-08 | Usar herramienta sobre objetivo inválido | No completa ni recompensa la acción incorrecta | APROBADO | Suites M4/M5 rechazan modos inválidos sin avanzar ni premiar. |
| QA-09 | Agotar cada recurso esencial | Recuperación disponible y sin bloqueo del recorrido | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-10 | Usar estaciones e intentar sin recursos | Costo/recarga/feedback correctos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-11 | Activar baliza dos veces | Segunda interacción bloqueada | APROBADO | Activación con E, uso único y guardado verificados. |
| QA-12 | Morir y recuperar checkpoint | Estado, inventario, objetivos y baliza correctos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-13 | Reiniciar nivel cinco veces | Sin errores, duplicaciones ni mezcla de progreso | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-14 | Enfrentar y derrotar enemigos | Animaciones, avisos, daño y destrucción correctos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-15 | Recoger y clasificar residuos | Accesibles, sin duplicación ni pérdida irreversible | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-16 | Recoger monedas y EcoDatos | Aparecen y actualizan progreso; contenido pertinente | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-17 | Seguir guía durante objetivos bloqueados | Orienta hacia el próximo paso válido | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-18 | Intentar abrir barrera anticipadamente | Bloqueo físico y requisitos claros | NO APLICA | Este nivel no tiene una compuerta de fase; los cruces siguen sus requisitos de interacción. |
| QA-19 | Completar requisitos y abrir barrera | Animación y colisión correctas | NO APLICA | Este nivel no tiene una compuerta de fase; los cruces siguen sus requisitos de interacción. |
| QA-20 | Ejecutar cruces de hielo o vuelo ida/vuelta | Destino válido, recursos y recuperación correctos | PENDIENTE | Cruces físicos de ida/vuelta, costo, retorno, derretimiento y recuperación de botas ejecutados; falta recorrido continuo y contingencias manuales. |
| QA-21 | Probar cada fase de jefe | Sin salto de fase, puntos débiles y ataques válidos | NO APLICA | Este nivel no tiene jefe ni minicinemática de jefe. |
| QA-22 | Ejecutar presentación y derrota del jefe | Retorno de cámara/control, sin daño injusto | NO APLICA | Este nivel no tiene jefe ni minicinemática de jefe. |
| QA-23 | Completar todas las tareas | Restauración del 100 % verificable | PENDIENTE | 100 % lógico en los seis niveles y clics reales sobre todos los blancos en escenarios preparados. Falta partida humana completa sin preparación de estados. |
| QA-24 | Completar objetivos principales y seguir explorando | Salida habilitada sin impedir opcionales pendientes | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-25 | Completar sin instrucciones externas | Jugadores de prueba se orientan sin ayuda | PENDIENTE | Faltan dos jugadores independientes. No se atribuye aprobación humana. |
| QA-26 | Revisar HUD, selector y resoluciones | Fredoka, layout compartido, sin desbordamientos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-27 | Pausar, reanudar, perder, repetir, volver al menú | Flujo correcto y sin bloqueos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-28 | Jugar 20 minutos y registrar FPS | Rendimiento estable y sin acumulación de objetos | PENDIENTE | Perfil gráfico breve y muestras por nivel registrados; no se certifican 20 minutos sostenidos ni el objetivo de 60 FPS. |
| QA-29 | Completar nivel y pasar al siguiente | Victoria, guardado y transición correctos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-30 | Probar regresión en mundos 1–3 | Sus sistemas, escenas y progreso siguen funcionando | FALLIDO | Cargan 106 scripts y 15 escenas; M2 256/256. Persisten los mismos 3 errores Jolt preexistentes en M1-2; sus fuentes están intactas. |

## Nivel 4-3

| ID | Acción | Resultado esperado | Estado | Evidencia / límite |
|---|---|---|---|---|
| QA-01 | Importar proyecto e iniciar nivel | Sin errores de compilación, importación ni carga | APROBADO | Importación limpia y carga real de la escena remodelada. Ver Evidencias/qa_import.log y suites por mapa. |
| QA-02 | Recorrer mapa desde el punto inicial | Primer objetivo y ruta reconocibles | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-03 | Inspeccionar assets y uniones de terreno | Sin penetraciones accidentales, flotación ni z-fighting | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-04 | Caminar, correr y saltar contra obstáculos | No atraviesa sólidos ni queda atrapado | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-05 | Recorrer límites y probar caídas | No sale accidentalmente del mapa; recuperación segura | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-06 | Pasar detrás de obstáculos | Guardián visible; opacidad restaurada; suelo intacto | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-07 | Probar todos los controles y herramientas | Respuesta correcta y municiones independientes | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-08 | Usar herramienta sobre objetivo inválido | No completa ni recompensa la acción incorrecta | APROBADO | Suites M4/M5 rechazan modos inválidos sin avanzar ni premiar. |
| QA-09 | Agotar cada recurso esencial | Recuperación disponible y sin bloqueo del recorrido | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-10 | Usar estaciones e intentar sin recursos | Costo/recarga/feedback correctos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-11 | Activar baliza dos veces | Segunda interacción bloqueada | APROBADO | Activación con E, uso único y guardado verificados. |
| QA-12 | Morir y recuperar checkpoint | Estado, inventario, objetivos y baliza correctos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-13 | Reiniciar nivel cinco veces | Sin errores, duplicaciones ni mezcla de progreso | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-14 | Enfrentar y derrotar enemigos | Animaciones, avisos, daño y destrucción correctos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-15 | Recoger y clasificar residuos | Accesibles, sin duplicación ni pérdida irreversible | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-16 | Recoger monedas y EcoDatos | Aparecen y actualizan progreso; contenido pertinente | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-17 | Seguir guía durante objetivos bloqueados | Orienta hacia el próximo paso válido | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-18 | Intentar abrir barrera anticipadamente | Bloqueo físico y requisitos claros | PENDIENTE | Barreras nuevas verificadas con raycasts en tres posiciones; falta recorrido completo y prueba de salto en todo el perímetro. No aplica en 4-2 y 5-1. |
| QA-19 | Completar requisitos y abrir barrera | Animación y colisión correctas | PENDIENTE | Barreras nuevas verificadas con raycasts en tres posiciones; falta recorrido completo y prueba de salto en todo el perímetro. No aplica en 4-2 y 5-1. |
| QA-20 | Ejecutar cruces de hielo o vuelo ida/vuelta | Destino válido, recursos y recuperación correctos | PENDIENTE | Cruces físicos de ida/vuelta, costo, retorno, derretimiento y recuperación de botas ejecutados; falta recorrido continuo y contingencias manuales. |
| QA-21 | Probar cada fase de jefe | Sin salto de fase, puntos débiles y ataques válidos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-22 | Ejecutar presentación y derrota del jefe | Retorno de cámara/control, sin daño injusto | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-23 | Completar todas las tareas | Restauración del 100 % verificable | PENDIENTE | 100 % lógico en los seis niveles y clics reales sobre todos los blancos en escenarios preparados. Falta partida humana completa sin preparación de estados. |
| QA-24 | Completar objetivos principales y seguir explorando | Salida habilitada sin impedir opcionales pendientes | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-25 | Completar sin instrucciones externas | Jugadores de prueba se orientan sin ayuda | PENDIENTE | Faltan dos jugadores independientes. No se atribuye aprobación humana. |
| QA-26 | Revisar HUD, selector y resoluciones | Fredoka, layout compartido, sin desbordamientos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-27 | Pausar, reanudar, perder, repetir, volver al menú | Flujo correcto y sin bloqueos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-28 | Jugar 20 minutos y registrar FPS | Rendimiento estable y sin acumulación de objetos | PENDIENTE | Perfil gráfico breve y muestras por nivel registrados; no se certifican 20 minutos sostenidos ni el objetivo de 60 FPS. |
| QA-29 | Completar nivel y pasar al siguiente | Victoria, guardado y transición correctos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-30 | Probar regresión en mundos 1–3 | Sus sistemas, escenas y progreso siguen funcionando | FALLIDO | Cargan 106 scripts y 15 escenas; M2 256/256. Persisten los mismos 3 errores Jolt preexistentes en M1-2; sus fuentes están intactas. |

## Nivel 5-1

| ID | Acción | Resultado esperado | Estado | Evidencia / límite |
|---|---|---|---|---|
| QA-01 | Importar proyecto e iniciar nivel | Sin errores de compilación, importación ni carga | APROBADO | Importación limpia y carga real de la escena remodelada. Ver Evidencias/qa_import.log y suites por mapa. |
| QA-02 | Recorrer mapa desde el punto inicial | Primer objetivo y ruta reconocibles | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-03 | Inspeccionar assets y uniones de terreno | Sin penetraciones accidentales, flotación ni z-fighting | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-04 | Caminar, correr y saltar contra obstáculos | No atraviesa sólidos ni queda atrapado | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-05 | Recorrer límites y probar caídas | No sale accidentalmente del mapa; recuperación segura | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-06 | Pasar detrás de obstáculos | Guardián visible; opacidad restaurada; suelo intacto | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-07 | Probar todos los controles y herramientas | Respuesta correcta y municiones independientes | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-08 | Usar herramienta sobre objetivo inválido | No completa ni recompensa la acción incorrecta | APROBADO | Suites M4/M5 rechazan modos inválidos sin avanzar ni premiar. |
| QA-09 | Agotar cada recurso esencial | Recuperación disponible y sin bloqueo del recorrido | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-10 | Usar estaciones e intentar sin recursos | Costo/recarga/feedback correctos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-11 | Activar baliza dos veces | Segunda interacción bloqueada | APROBADO | Activación con E, uso único y guardado verificados. |
| QA-12 | Morir y recuperar checkpoint | Estado, inventario, objetivos y baliza correctos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-13 | Reiniciar nivel cinco veces | Sin errores, duplicaciones ni mezcla de progreso | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-14 | Enfrentar y derrotar enemigos | Animaciones, avisos, daño y destrucción correctos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-15 | Recoger y clasificar residuos | Accesibles, sin duplicación ni pérdida irreversible | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-16 | Recoger monedas y EcoDatos | Aparecen y actualizan progreso; contenido pertinente | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-17 | Seguir guía durante objetivos bloqueados | Orienta hacia el próximo paso válido | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-18 | Intentar abrir barrera anticipadamente | Bloqueo físico y requisitos claros | NO APLICA | Este nivel no tiene una compuerta de fase; los cruces siguen sus requisitos de interacción. |
| QA-19 | Completar requisitos y abrir barrera | Animación y colisión correctas | NO APLICA | Este nivel no tiene una compuerta de fase; los cruces siguen sus requisitos de interacción. |
| QA-20 | Ejecutar cruces de hielo o vuelo ida/vuelta | Destino válido, recursos y recuperación correctos | PENDIENTE | Cruces físicos de ida/vuelta, costo, retorno, derretimiento y recuperación de botas ejecutados; falta recorrido continuo y contingencias manuales. |
| QA-21 | Probar cada fase de jefe | Sin salto de fase, puntos débiles y ataques válidos | NO APLICA | Este nivel no tiene jefe ni minicinemática de jefe. |
| QA-22 | Ejecutar presentación y derrota del jefe | Retorno de cámara/control, sin daño injusto | NO APLICA | Este nivel no tiene jefe ni minicinemática de jefe. |
| QA-23 | Completar todas las tareas | Restauración del 100 % verificable | PENDIENTE | 100 % lógico en los seis niveles y clics reales sobre todos los blancos en escenarios preparados. Falta partida humana completa sin preparación de estados. |
| QA-24 | Completar objetivos principales y seguir explorando | Salida habilitada sin impedir opcionales pendientes | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-25 | Completar sin instrucciones externas | Jugadores de prueba se orientan sin ayuda | PENDIENTE | Faltan dos jugadores independientes. No se atribuye aprobación humana. |
| QA-26 | Revisar HUD, selector y resoluciones | Fredoka, layout compartido, sin desbordamientos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-27 | Pausar, reanudar, perder, repetir, volver al menú | Flujo correcto y sin bloqueos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-28 | Jugar 20 minutos y registrar FPS | Rendimiento estable y sin acumulación de objetos | PENDIENTE | Perfil gráfico breve y muestras por nivel registrados; no se certifican 20 minutos sostenidos ni el objetivo de 60 FPS. |
| QA-29 | Completar nivel y pasar al siguiente | Victoria, guardado y transición correctos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-30 | Probar regresión en mundos 1–3 | Sus sistemas, escenas y progreso siguen funcionando | FALLIDO | Cargan 106 scripts y 15 escenas; M2 256/256. Persisten los mismos 3 errores Jolt preexistentes en M1-2; sus fuentes están intactas. |

## Nivel 5-2

| ID | Acción | Resultado esperado | Estado | Evidencia / límite |
|---|---|---|---|---|
| QA-01 | Importar proyecto e iniciar nivel | Sin errores de compilación, importación ni carga | APROBADO | Importación limpia y carga real de la escena remodelada. Ver Evidencias/qa_import.log y suites por mapa. |
| QA-02 | Recorrer mapa desde el punto inicial | Primer objetivo y ruta reconocibles | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-03 | Inspeccionar assets y uniones de terreno | Sin penetraciones accidentales, flotación ni z-fighting | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-04 | Caminar, correr y saltar contra obstáculos | No atraviesa sólidos ni queda atrapado | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-05 | Recorrer límites y probar caídas | No sale accidentalmente del mapa; recuperación segura | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-06 | Pasar detrás de obstáculos | Guardián visible; opacidad restaurada; suelo intacto | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-07 | Probar todos los controles y herramientas | Respuesta correcta y municiones independientes | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-08 | Usar herramienta sobre objetivo inválido | No completa ni recompensa la acción incorrecta | APROBADO | Suites M4/M5 rechazan modos inválidos sin avanzar ni premiar. |
| QA-09 | Agotar cada recurso esencial | Recuperación disponible y sin bloqueo del recorrido | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-10 | Usar estaciones e intentar sin recursos | Costo/recarga/feedback correctos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-11 | Activar baliza dos veces | Segunda interacción bloqueada | APROBADO | Activación con E, uso único y guardado verificados. |
| QA-12 | Morir y recuperar checkpoint | Estado, inventario, objetivos y baliza correctos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-13 | Reiniciar nivel cinco veces | Sin errores, duplicaciones ni mezcla de progreso | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-14 | Enfrentar y derrotar enemigos | Animaciones, avisos, daño y destrucción correctos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-15 | Recoger y clasificar residuos | Accesibles, sin duplicación ni pérdida irreversible | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-16 | Recoger monedas y EcoDatos | Aparecen y actualizan progreso; contenido pertinente | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-17 | Seguir guía durante objetivos bloqueados | Orienta hacia el próximo paso válido | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-18 | Intentar abrir barrera anticipadamente | Bloqueo físico y requisitos claros | PENDIENTE | Barreras nuevas verificadas con raycasts en tres posiciones; falta recorrido completo y prueba de salto en todo el perímetro. No aplica en 4-2 y 5-1. |
| QA-19 | Completar requisitos y abrir barrera | Animación y colisión correctas | PENDIENTE | Barreras nuevas verificadas con raycasts en tres posiciones; falta recorrido completo y prueba de salto en todo el perímetro. No aplica en 4-2 y 5-1. |
| QA-20 | Ejecutar cruces de hielo o vuelo ida/vuelta | Destino válido, recursos y recuperación correctos | PENDIENTE | Cruces físicos de ida/vuelta, costo, retorno, derretimiento y recuperación de botas ejecutados; falta recorrido continuo y contingencias manuales. |
| QA-21 | Probar cada fase de jefe | Sin salto de fase, puntos débiles y ataques válidos | NO APLICA | Este nivel no tiene jefe ni minicinemática de jefe. |
| QA-22 | Ejecutar presentación y derrota del jefe | Retorno de cámara/control, sin daño injusto | NO APLICA | Este nivel no tiene jefe ni minicinemática de jefe. |
| QA-23 | Completar todas las tareas | Restauración del 100 % verificable | PENDIENTE | 100 % lógico en los seis niveles y clics reales sobre todos los blancos en escenarios preparados. Falta partida humana completa sin preparación de estados. |
| QA-24 | Completar objetivos principales y seguir explorando | Salida habilitada sin impedir opcionales pendientes | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-25 | Completar sin instrucciones externas | Jugadores de prueba se orientan sin ayuda | PENDIENTE | Faltan dos jugadores independientes. No se atribuye aprobación humana. |
| QA-26 | Revisar HUD, selector y resoluciones | Fredoka, layout compartido, sin desbordamientos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-27 | Pausar, reanudar, perder, repetir, volver al menú | Flujo correcto y sin bloqueos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-28 | Jugar 20 minutos y registrar FPS | Rendimiento estable y sin acumulación de objetos | PENDIENTE | Perfil gráfico breve y muestras por nivel registrados; no se certifican 20 minutos sostenidos ni el objetivo de 60 FPS. |
| QA-29 | Completar nivel y pasar al siguiente | Victoria, guardado y transición correctos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-30 | Probar regresión en mundos 1–3 | Sus sistemas, escenas y progreso siguen funcionando | FALLIDO | Cargan 106 scripts y 15 escenas; M2 256/256. Persisten los mismos 3 errores Jolt preexistentes en M1-2; sus fuentes están intactas. |

## Nivel 5-3

| ID | Acción | Resultado esperado | Estado | Evidencia / límite |
|---|---|---|---|---|
| QA-01 | Importar proyecto e iniciar nivel | Sin errores de compilación, importación ni carga | APROBADO | Importación limpia y carga real de la escena remodelada. Ver Evidencias/qa_import.log y suites por mapa. |
| QA-02 | Recorrer mapa desde el punto inicial | Primer objetivo y ruta reconocibles | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-03 | Inspeccionar assets y uniones de terreno | Sin penetraciones accidentales, flotación ni z-fighting | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-04 | Caminar, correr y saltar contra obstáculos | No atraviesa sólidos ni queda atrapado | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-05 | Recorrer límites y probar caídas | No sale accidentalmente del mapa; recuperación segura | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-06 | Pasar detrás de obstáculos | Guardián visible; opacidad restaurada; suelo intacto | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-07 | Probar todos los controles y herramientas | Respuesta correcta y municiones independientes | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-08 | Usar herramienta sobre objetivo inválido | No completa ni recompensa la acción incorrecta | APROBADO | Suites M4/M5 rechazan modos inválidos sin avanzar ni premiar. |
| QA-09 | Agotar cada recurso esencial | Recuperación disponible y sin bloqueo del recorrido | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-10 | Usar estaciones e intentar sin recursos | Costo/recarga/feedback correctos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-11 | Activar baliza dos veces | Segunda interacción bloqueada | APROBADO | Activación con E, uso único y guardado verificados. |
| QA-12 | Morir y recuperar checkpoint | Estado, inventario, objetivos y baliza correctos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-13 | Reiniciar nivel cinco veces | Sin errores, duplicaciones ni mezcla de progreso | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-14 | Enfrentar y derrotar enemigos | Animaciones, avisos, daño y destrucción correctos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-15 | Recoger y clasificar residuos | Accesibles, sin duplicación ni pérdida irreversible | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-16 | Recoger monedas y EcoDatos | Aparecen y actualizan progreso; contenido pertinente | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-17 | Seguir guía durante objetivos bloqueados | Orienta hacia el próximo paso válido | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-18 | Intentar abrir barrera anticipadamente | Bloqueo físico y requisitos claros | PENDIENTE | Barreras nuevas verificadas con raycasts en tres posiciones; falta recorrido completo y prueba de salto en todo el perímetro. No aplica en 4-2 y 5-1. |
| QA-19 | Completar requisitos y abrir barrera | Animación y colisión correctas | PENDIENTE | Barreras nuevas verificadas con raycasts en tres posiciones; falta recorrido completo y prueba de salto en todo el perímetro. No aplica en 4-2 y 5-1. |
| QA-20 | Ejecutar cruces de hielo o vuelo ida/vuelta | Destino válido, recursos y recuperación correctos | PENDIENTE | Cruces físicos de ida/vuelta, costo, retorno, derretimiento y recuperación de botas ejecutados; falta recorrido continuo y contingencias manuales. |
| QA-21 | Probar cada fase de jefe | Sin salto de fase, puntos débiles y ataques válidos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-22 | Ejecutar presentación y derrota del jefe | Retorno de cámara/control, sin daño injusto | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-23 | Completar todas las tareas | Restauración del 100 % verificable | PENDIENTE | 100 % lógico en los seis niveles y clics reales sobre todos los blancos en escenarios preparados. Falta partida humana completa sin preparación de estados. |
| QA-24 | Completar objetivos principales y seguir explorando | Salida habilitada sin impedir opcionales pendientes | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-25 | Completar sin instrucciones externas | Jugadores de prueba se orientan sin ayuda | PENDIENTE | Faltan dos jugadores independientes. No se atribuye aprobación humana. |
| QA-26 | Revisar HUD, selector y resoluciones | Fredoka, layout compartido, sin desbordamientos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-27 | Pausar, reanudar, perder, repetir, volver al menú | Flujo correcto y sin bloqueos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-28 | Jugar 20 minutos y registrar FPS | Rendimiento estable y sin acumulación de objetos | PENDIENTE | Perfil gráfico breve y muestras por nivel registrados; no se certifican 20 minutos sostenidos ni el objetivo de 60 FPS. |
| QA-29 | Completar nivel y pasar al siguiente | Victoria, guardado y transición correctos | PENDIENTE | Implementado y parcialmente probado. Ver INFORME_ENTREGA.md, registros por nivel y pruebas manuales; no equivale a aceptación completa. |
| QA-30 | Probar regresión en mundos 1–3 | Sus sistemas, escenas y progreso siguen funcionando | FALLIDO | Cargan 106 scripts y 15 escenas; M2 256/256. Persisten los mismos 3 errores Jolt preexistentes en M1-2; sus fuentes están intactas. |

## Recuento

{"APROBADO": 20, "PENDIENTE": 138, "NO APLICA": 16, "FALLIDO": 6}

Muestras finales de rendimiento M4: 4-1 = 31 FPS; 4-2 = 22 FPS; 4-3 = 20 FPS. Las dos últimas incumplen 30 FPS en la muestra; QA-28 sigue pendiente de su sesión completa de 20 minutos y de optimización adicional. No se extrapolan los PASS funcionales a rendimiento.
