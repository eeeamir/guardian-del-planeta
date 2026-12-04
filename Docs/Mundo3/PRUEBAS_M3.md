# Mundo 3 — Pruebas de aceptación y resultados

**Fecha:** 3 de diciembre de 2026 · **Rama:** `trabajo/m3-ismael` · **Motor:** Godot 4.7.1 (el repo apunta a 4.7.2), renderer Compatibility, Jolt.

## Cómo se probó

Cada nivel tiene una prueba automática (`Docs/Mundo3/herramientas/prueba_m3_N.gd`) que juega el nivel con **entradas reales simuladas**: teclas (Q, E, Enter, movimiento) y clics del ratón en la posición en pantalla del objetivo. No llama a las funciones de daño directamente: si el tiro no llega, la prueba falla. Al terminar guarda capturas.

```
GODOT=/ruta/godot Docs/Mundo3/herramientas/correr_prueba.sh prueba_m3_1.gd
```

**Ojo:** la prueba borra el guardado local del proyecto al empezar.

Además se corrió una regresión (`regresion`): todos los scripts de `Scripts/`, `Scripts/Nivel/`, `Scripts/Sistemas/`, `Scripts/Interfaz/` y `Scripts/Mundo3/` compilan (0 errores) y se abren sin errores el menú principal, la selección de mundos, el mapa del Mundo 1, sus tres niveles, el mapa del Mundo 3 y la escena de desarrollo. El único archivo existente modificado es `Scripts/seleccion_mundos.gd`.

## Resumen

| Nivel | Criterios | OK | Fallas |
|---|---|---|---|
| 3-1 Ciudad entre humo | 46 | 46 | 0 |
| 3-2 Filtros bajo ataque | 47 | 47 | 0 |
| 3-3 Señor Smog | 46 | 46 | 0 |
| Regresión Mundo 1 / menús | 8 escenas + compilación | OK | 0 |

Casos exigidos por el instructivo y dónde se cubren:

| Caso | Prueba |
|---|---|
| Herramienta incorrecta | 3-1 (agua en nube y robot), 3-2 (purificador en saboteador), 3-3 (agua en escudo y núcleo) |
| Filtro agotado / sin saldo negativo | 3-1 (sin filtro: lento, sin daño, purificador bloqueado; dispensador sin oxígeno), 3-3 fase 1 |
| Alternativa recuperable | Estación gratis en los tres niveles (3-2: funciona mientras sabotean el dispensador) |
| Saboteador interfiere con una recarga | 3-2 A (DF1) y B (RC1); neutralizarlo restablece el acceso |
| Máquina averiada sin robot | 3-2 B: se repara con E |
| Visibilidad reducida y recuperación | 3-2 C (niebla N1) |
| Purificar antes de tiempo | 3-3 fases 1 y 3 |
| Activar torre dos veces / antes de tiempo | 3-3 (inicio, fase 2, fase 3) |
| Fuente todavía activa | 3-3 fase 2 (consola con escudo) |
| Muerte / reaparición en fase | 3-3 fase 2 |
| Reapertura de checkpoint | 3-1, 3-2 y 3-3 (fase 3) sin duplicar XP |
| Salida solo tras obligatorios | 3-1 y 3-2; 3-3 cierra al derrotar al jefe |
| Victoria registrada una vez | 3-3 |

## Menú

| Criterio | Resultado |
|---|---|
| Selección de mundos → Jugar en Mundo 3 abre el mapa del Mundo 3 | OK |
| Volver desde el mapa del Mundo 3 regresa a Selección de mundos | OK |
| Mundo 2 sigue mostrando "Próximamente" | OK |
| Victoria del 3-3: el botón dice "Mundo 4 en preparación" | OK |

## No probado (pendiente)

- Exportación web y rendimiento en una PC real (el entorno de prueba no tiene GPU).
- Prueba con jugadores: duración y dificultad reales no se midieron.

## 3-1 Ciudad entre humo — 46 OK, 0 fallas

| # | Criterio | Resultado |
|---|---|---|
| M3-1.01 | se muestra la misión del nivel 3-1 | OK |
| M3-1.02 | Enter cierra la misión | OK |
| M3-1.03 | 3 emisores y 2 robots emisores | OK |
| M3-1.04 | 6 nubes obligatorias (+1 opcional) | OK |
| M3-1.05 | la máscara empieza al 45 % | OK |
| M3-1.06 | paso 1: cambiar al purificador | OK |
| M3-1.07 | Purificador desbloqueado; Red bloqueada | OK |
| | **A. Herramienta incorrecta y purificador** | |
| M3-1.08 | el agua no absorbe el smog | OK |
| M3-1.09 | Q cambia al purificador | OK |
| M3-1.10 | paso 2: absorber la nube (nube) | OK |
| M3-1.11 | el purificador absorbe la nube A1 | OK |
| M3-1.12 | el purificador no gasta carga del EcoBláster (90 -> 90) | OK |
| M3-1.13 | el purificador gasta filtro (33 %) | OK |
| M3-1.14 | paso 3: oxígeno y dispensador (filtro) | OK |
| | **B. Oxígeno, dispensador y estación** | |
| M3-1.15 | sin oxígeno el dispensador no entrega filtro ni deja saldo negativo | OK |
| M3-1.16 | se recogen 2 cubos de oxígeno (2) | OK |
| M3-1.17 | dispensador: 2 oxígeno -> filtro 100 % | OK |
| M3-1.18 | el oxígeno no da XP | OK |
| M3-1.19 | paso 4: plaza (plaza) | OK |
| M3-1.20 | respirar smog agota el filtro | OK |
| M3-1.21 | sin filtro no se pierde vida | OK |
| M3-1.22 | sin filtro el Guardián camina más lento (3.9 m/s) | OK |
| M3-1.23 | con el filtro vacío el purificador no funciona | OK |
| M3-1.24 | la estación de filtrado recarga gratis al 60 % (60) | OK |
| M3-1.25 | nubes B1 (densa) y B2 absorbidas | OK |
| M3-1.26 | paso 5: emisor (emisor) | OK |
| | **C. Emisor y robot** | |
| M3-1.27 | E en la terminal apaga el emisor E1 | OK |
| M3-1.28 | el emisor apagado ya no crea nubes | OK |
| M3-1.29 | paso 6: robot (robot) | OK |
| M3-1.30 | el agua no desactiva al robot emisor | OK |
| M3-1.31 | el purificador desactiva al robot RE1 | OK |
| | **D. Baliza y resto** | |
| M3-1.32 | baliza P01 activada | OK |
| M3-1.33 | checkpoint guardado | OK |
| | **Baliza: restaurar** | |
| M3-1.34 | desde la baliza no se muestra la misión | OK |
| M3-1.35 | se restauran emisor E1 y robot RE1 | OK |
| M3-1.36 | se restaura la nube A1 absorbida | OK |
| M3-1.37 | empieza en la baliza | OK |
| M3-1.38 | restaurar no duplica XP | OK |
| M3-1.39 | objetivos obligatorios cumplidos | OK |
| M3-1.40 | la salida se activa | OK |
| M3-1.41 | paso final: salida (salida) | OK |
| M3-1.42 | 3 EcoDatos | OK |
| | **E. Salida** | |
| M3-1.43 | termina el nivel 3-1 | OK |
| M3-1.44 | pantalla de victoria | OK |
| M3-1.45 | resultado guardado | OK |
| M3-1.46 | se desbloquea el nivel 3-2 | OK |
| | **RESULTADO NIVEL 3-1: 0 fallas** | |

## 3-2 Filtros bajo ataque — 47 OK, 0 fallas

| # | Criterio | Resultado |
|---|---|---|
| M3-2.01 | se muestra la misión del nivel 3-2 | OK |
| M3-2.02 | 3 saboteadores y 1 robot emisor | OK |
| M3-2.03 | 3 emisores, 3 purificadores de calle y 2 racks | OK |
| M3-2.04 | 7 nubes obligatorias (+1 opcional) y 3 EcoDatos | OK |
| M3-2.05 | la máscara empieza al 50 % | OK |
| M3-2.06 | paso 1: saboteador (saboteador) | OK |
| | **A. Primer saboteador** | |
| M3-2.07 | 2 cubos de oxígeno recogidos | OK |
| M3-2.08 | el saboteador avisa, baja y sabotea | OK |
| M3-2.09 | la máquina saboteada es el dispensador DF1 | OK |
| M3-2.10 | con el saboteador encima el dispensador no entrega filtro ni cobra oxígeno | OK |
| M3-2.11 | alternativa: la estación gratis sigue funcionando (60) | OK |
| M3-2.12 | la estación no salta el paso del saboteador | OK |
| M3-2.13 | el purificador no detiene al saboteador (herramienta incorrecta) | OK |
| M3-2.14 | el agua neutraliza al saboteador RS1 | OK |
| M3-2.15 | neutralizarlo devuelve el dispensador | OK |
| M3-2.16 | paso 2: recuperar filtros (dispensador) | OK |
| M3-2.17 | dispensador recuperado: 2 oxígeno -> filtro 100 % | OK |
| M3-2.18 | paso 3: cartucho (cartucho) | OK |
| | **B. Cartuchos y purificadores** | |
| M3-2.19 | sin cartucho el purificador no se repara | OK |
| M3-2.20 | el rack entrega un cartucho | OK |
| M3-2.21 | solo se lleva un cartucho a la vez | OK |
| M3-2.22 | paso 4: purificador (purificador) | OK |
| M3-2.23 | el cartucho repara el purificador PC1 | OK |
| M3-2.24 | el purificador encendido absorbe la nube B1 solo | OK |
| M3-2.25 | si el saboteador se va, la máquina queda averiada (Rack_RC1) | OK |
| M3-2.26 | una máquina averiada se repara con E | OK |
| M3-2.27 | saboteador RS2 neutralizado | OK |
| M3-2.28 | paso 5: baliza (baliza) | OK |
| | **C. Baliza y niebla** | |
| M3-2.29 | baliza P01 guarda el progreso | OK |
| M3-2.30 | desde la baliza no se muestra la misión | OK |
| M3-2.31 | se restauran RS1 y RS2 neutralizados | OK |
| M3-2.32 | se restauran PC1 reparado y DF1 funcionando | OK |
| M3-2.33 | restaurar no duplica XP | OK |
| M3-2.34 | paso 6: niebla (niebla) | OK |
| M3-2.35 | dentro de la niebla baja la visibilidad | OK |
| M3-2.36 | la flecha guía sigue apuntando dentro de la niebla | OK |
| M3-2.37 | al apagar E1 y E2 la niebla se despeja | OK |
| M3-2.38 | sin niebla se recupera la visibilidad | OK |
| M3-2.39 | paso 7: fábrica (fabrica) | OK |
| | **D. Resto del barrio** | |
| M3-2.40 | objetivos obligatorios cumplidos | OK |
| M3-2.41 | la salida se activa | OK |
| M3-2.42 | paso final: salida (salida) | OK |
| M3-2.43 | 3 EcoDatos | OK |
| | **E. Salida** | |
| M3-2.44 | termina el nivel 3-2 | OK |
| M3-2.45 | pantalla de victoria | OK |
| M3-2.46 | resultado guardado | OK |
| M3-2.47 | se desbloquea el nivel 3-3 | OK |
| | **RESULTADO NIVEL 3-2: 0 fallas** | |

## 3-3 Señor Smog — 46 OK, 0 fallas

| # | Criterio | Resultado |
|---|---|---|
| M3-3.01 | se muestra la misión del nivel 3-3 | OK |
| M3-3.02 | jefe, 3 fuentes de smog y 3 torres (A, B, C) | OK |
| M3-3.03 | 3 EcoDatos | OK |
| M3-3.04 | paso 1: repaso (repaso) | OK |
| M3-3.05 | una torre no se enciende antes de la fase 3 | OK |
| M3-3.06 | con la calle sin despejar el jefe no empieza | OK |
| M3-3.07 | el muro de humo impide entrar a la arena (z -32.1) | OK |
| | **A. Repaso y baliza** | |
| M3-3.08 | calle de repaso despejada (Smog 2/2 - Emisores 1/1) | OK |
| M3-3.09 | paso 2: baliza (baliza) | OK |
| M3-3.10 | al despejar la calle se abre el muro de humo | OK |
| M3-3.11 | baliza P01 activada antes de la arena | OK |
| M3-3.12 | paso 3: arena (arena) | OK |
| | **B. Fase 1** | |
| M3-3.13 | al entrar a la arena empieza la fase 1 y se ve la barra de contaminación | OK |
| M3-3.14 | el inicio de la fase 1 se guarda en la baliza | OK |
| M3-3.15 | purificar al jefe antes de tiempo no funciona | OK |
| M3-3.16 | con el filtro vacío no se absorben sus nubes | OK |
| M3-3.17 | la estación de la arena recarga el filtro (60) | OK |
| M3-3.18 | 8 nubes absorbidas: pasa a la fase 2 (intentos 9) | OK |
| | **C. Fase 2** | |
| M3-3.19 | el inicio de la fase 2 se guarda | OK |
| M3-3.20 | paso: fase 2 (fase2) | OK |
| M3-3.21 | aparecen 2 robots emisores de refuerzo | OK |
| M3-3.22 | en la fase 2 las torres siguen sin energía | OK |
| M3-3.23 | con el escudo activo la consola no apaga la fuente | OK |
| M3-3.24 | el agua no absorbe el escudo de smog | OK |
| M3-3.25 | escudo absorbido + E: fuente G1 apagada | OK |
| M3-3.26 | al reaparecer en la fase 2 la fuente apagada no se reactiva | OK |
| M3-3.27 | reaparecer no duplica XP | OK |
| M3-3.28 | 3 fuentes apagadas: pasa a la fase 3 | OK |
| | **D. Fase 3 y reapertura desde la baliza** | |
| M3-3.29 | el inicio de la fase 3 se guarda | OK |
| M3-3.30 | reabrir desde la baliza retoma la fase 3 | OK |
| M3-3.31 | las fuentes apagadas no reaparecen | OK |
| M3-3.32 | la calle de repaso sigue despejada | OK |
| M3-3.33 | reabrir no duplica XP | OK |
| M3-3.34 | paso: fase 3 (fase3) | OK |
| M3-3.35 | sin las tres torres el núcleo no se puede purificar | OK |
| M3-3.36 | sin 30 % de filtro la torre no se enciende | OK |
| M3-3.37 | torre A encendida (gasta 30 % de filtro) | OK |
| M3-3.38 | activar la torre dos veces no da XP de nuevo | OK |
| M3-3.39 | torres B y C encendidas | OK |
| M3-3.40 | con las 3 torres se expone el núcleo (nucleo) | OK |
| | **E. Núcleo y cierre** | |
| M3-3.41 | el agua no purifica el núcleo | OK |
| M3-3.42 | 6 purificaciones del núcleo derrotan al Señor Smog | OK |
| M3-3.43 | el nivel termina al despejar el cielo | OK |
| M3-3.44 | pantalla de victoria | OK |
| M3-3.45 | victoria registrada | OK |
| M3-3.46 | la victoria se registra una sola vez | OK |
| | **RESULTADO NIVEL 3-3: 0 fallas** | |