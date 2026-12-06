# Informes por nivel
Fecha: 6 de diciembre de 2026. Rama `integracion/juego-completo`. Commit de código y pruebas: `068a81628bafddc9fd92889fc03eb1667a7ed056`. Base conservada: `7db7d3f03a771f791d43daf70616fdde3689dbb6`. Godot `4.7.2.stable.mono.official.ed1daf0bf`, Jolt/Compatibility, ANGLE/D3D11 en Intel N6000/UHD, 7.81 GiB RAM. Los documentos y evidencias se incorporan en un commit posterior.
El anteproyecto es Guardian_del_Planeta_TALLER2.docx, según confirmación del usuario. La procedencia y comparación con el GDD, originales y base se detallan en el informe 09. No se modificaron las bibliotecas Blender originales; SHA256 antes/después coincidentes.

## 4-1 — Costa contaminada
**Estado inicial y trabajo aprovechado:** Red, residuos marítimos, barco, fauna y reciclaje. La base ya contenía el mapa, adaptador, objetivos, recursos y sistemas compartidos.
**Cambios:** Océano facetado, litoral irregular con colisión a cota cero, boyas, arrecifes y botas automáticas compatibles con Red. También se ajustaron luz/niebla, panel de herramientas y tamaño de rótulos mediante el sistema avanzado común. Se agruparon superficies estáticas decorativas conservando colisiones y estados visibles.
**Archivos:** `Scenes/Mundo4/nivel_1_costa.tscn`; `Scripts/Sistemas/Avanzados/nivel.gd`, `guardian_avanzado.gd`, `objetivo.gd`, `decoracion_agrupada.gd`; `Tests/Mundo4/qa.gd` y `Tests/Integracion/qa_mundos45.gd`. Además: `botas_criogenicas.gd` y `Assets/Mundo 4/Terreno/oceano.gdshader`.

**Defectos y retest:** D02–D05, D11 y D12, con detalle y reproducción en 05_REGISTRO_DEFECTOS_Y_RETEST.md. Suite gráfica del mundo 4: 104/104 PASS y cero errores del motor. La integración de los seis niveles pasó 289/289; el retest final exclusivo de M4 tras ajustar litoral/agrupación pasó 150/150. Son totales de sus respectivas suites, no el número de casos humanos aprobados de este nivel.
**Restauración máxima comprobada:** 100 % numérico con principales, opcionales y clasificación mediante el HUD existente. Los escenarios preparan requisitos e inventario explícitamente. Falta alcanzarlo en una partida física completa desde el inicio.
**Criterios:** controles de movimiento/Q/E/clic y recursos independientes ejercitados; QA-01, QA-08 y QA-11 aprobados con el alcance registrado en la matriz. Presentación/cierre de jefes probados cuando aplica. Los 30 casos exactos de este nivel, su evidencia y pendientes figuran en 04_MATRIZ_QA_180_CASOS.md; los requisitos individuales figuran en 03_MATRIZ_CRITERIOS_ACEPTACION.md. No se convierte un PASS parcial en aprobación integral.
**Rendimiento observado:** 31 FPS en muestra breve final; supera 30 solo en esa muestra. Falta sesión de 20 minutos, memoria sostenida y control de acumulación.
**Evidencias reales:** [general](Evidencias/4-1_general.png), [jugador](Evidencias/4-1_jugador.png). [Botas en agua](Evidencias/4-1_botas.png).

**Puntuación sustentada:** no asignada; faltan evaluación artística, prueba humana independiente y cobertura completa.
**Riesgos y aprobación:** pendiente de dos jugadores, perímetro/cámara completo, selectores/resoluciones y transición por menú. Regresión QA-30 fallida por tres errores Jolt de M1-2 presentes en archivos idénticos a la base; M2 pasa 256/256 y 104 scripts/15 escenas cargan. No consta aprobación de Daniel, Edgar ni Abdiel. Videos narrativos siguen desactivados.

## 4-2 — Amenazas bajo el agua
**Estado inicial y trabajo aprovechado:** Criogenia, submarino, rescates, H01/H02 y retornos. La base ya contenía el mapa, adaptador, objetivos, recursos y sistemas compartidos.
**Cambios:** Mecánica de botas sobre agua y costa; se conservan cruces renovables, suministros y dependencias. También se ajustaron luz/niebla, panel de herramientas y tamaño de rótulos mediante el sistema avanzado común. Se agruparon superficies estáticas decorativas conservando colisiones y estados visibles.
**Archivos:** `Scenes/Mundo4/nivel_2_amenazas.tscn`; `Scripts/Sistemas/Avanzados/nivel.gd`, `guardian_avanzado.gd`, `objetivo.gd`, `decoracion_agrupada.gd`; `Tests/Mundo4/qa.gd` y `Tests/Integracion/qa_mundos45.gd`. Además: `botas_criogenicas.gd` y `Assets/Mundo 4/Terreno/oceano.gdshader`.

**Defectos y retest:** D02–D05, D11 y D12, con detalle y reproducción en 05_REGISTRO_DEFECTOS_Y_RETEST.md. Suite gráfica del mundo 4: 104/104 PASS y cero errores del motor. La integración de los seis niveles pasó 289/289; el retest final exclusivo de M4 tras ajustar litoral/agrupación pasó 150/150. Son totales de sus respectivas suites, no el número de casos humanos aprobados de este nivel.
**Restauración máxima comprobada:** 100 % numérico con principales, opcionales y clasificación mediante el HUD existente. Los escenarios preparan requisitos e inventario explícitamente. Falta alcanzarlo en una partida física completa desde el inicio.
**Criterios:** controles de movimiento/Q/E/clic y recursos independientes ejercitados; QA-01, QA-08 y QA-11 aprobados con el alcance registrado en la matriz. Presentación/cierre de jefes probados cuando aplica. Los 30 casos exactos de este nivel, su evidencia y pendientes figuran en 04_MATRIZ_QA_180_CASOS.md; los requisitos individuales figuran en 03_MATRIZ_CRITERIOS_ACEPTACION.md. No se convierte un PASS parcial en aprobación integral.
**Rendimiento observado:** 22 FPS en muestra breve final; no alcanza 30 FPS en este equipo. Falta sesión de 20 minutos, memoria sostenida y control de acumulación.
**Evidencias reales:** [general](Evidencias/4-2_general.png), [jugador](Evidencias/4-2_jugador.png). [Botas en agua](Evidencias/4-2_botas.png).

**Puntuación sustentada:** no asignada; faltan evaluación artística, prueba humana independiente y cobertura completa.
**Riesgos y aprobación:** pendiente de dos jugadores, perímetro/cámara completo, selectores/resoluciones y transición por menú. Regresión QA-30 fallida por tres errores Jolt de M1-2 presentes en archivos idénticos a la base; M2 pasa 256/256 y 104 scripts/15 escenas cargan. No consta aprobación de Daniel, Edgar ni Abdiel. Videos narrativos siguen desactivados.

## 4-3 — Kraken Plástico
**Estado inicial y trabajo aprovechado:** Tres fases, núcleo, estación flotante, baliza de arena, cámaras y guardado. La base ya contenía el mapa, adaptador, objetivos, recursos y sistemas compartidos.
**Cambios:** O17 original de la biblioteca Blender, articulaciones, residuos por brazo y núcleo integrado; costa, agua y botas. También se ajustaron luz/niebla, panel de herramientas y tamaño de rótulos mediante el sistema avanzado común. Se agruparon superficies estáticas decorativas conservando colisiones y estados visibles.
**Archivos:** `Scenes/Mundo4/nivel_3_kraken.tscn`; `Scripts/Sistemas/Avanzados/nivel.gd`, `guardian_avanzado.gd`, `objetivo.gd`, `decoracion_agrupada.gd`; `Tests/Mundo4/qa.gd` y `Tests/Integracion/qa_mundos45.gd`. Además: `botas_criogenicas.gd` y `Assets/Mundo 4/Terreno/oceano.gdshader`. Jefe: `Scenes/Mundo4/jefe_visual.tscn`, `Assets/Mundo 4/Jefes/O17_Original.glb` y `Scripts/Sistemas/jefe_ambiental.gd`.

**Defectos y retest:** D01–D05, D10–D12, con detalle y reproducción en 05_REGISTRO_DEFECTOS_Y_RETEST.md. Suite gráfica del mundo 4: 104/104 PASS y cero errores del motor. La integración de los seis niveles pasó 289/289; el retest final exclusivo de M4 tras ajustar litoral/agrupación pasó 150/150. Son totales de sus respectivas suites, no el número de casos humanos aprobados de este nivel.
**Restauración máxima comprobada:** 100 % numérico con principales, opcionales y clasificación mediante el HUD existente. Los escenarios preparan requisitos e inventario explícitamente. Falta alcanzarlo en una partida física completa desde el inicio.
**Criterios:** controles de movimiento/Q/E/clic y recursos independientes ejercitados; QA-01, QA-08 y QA-11 aprobados con el alcance registrado en la matriz. Presentación/cierre de jefes probados cuando aplica. Los 30 casos exactos de este nivel, su evidencia y pendientes figuran en 04_MATRIZ_QA_180_CASOS.md; los requisitos individuales figuran en 03_MATRIZ_CRITERIOS_ACEPTACION.md. No se convierte un PASS parcial en aprobación integral.
**Rendimiento observado:** 20 FPS en muestra breve final; no alcanza 30 FPS en este equipo. Falta sesión de 20 minutos, memoria sostenida y control de acumulación.
**Evidencias reales:** [general](Evidencias/4-3_general.png), [jugador](Evidencias/4-3_jugador.png). [Botas en agua](Evidencias/4-3_botas.png). [Presentación original](Evidencias/4-3_presentacion.png), [derrota y cámara devuelta](Evidencias/4-3_derrota.png).

**Puntuación sustentada:** no asignada; faltan evaluación artística, prueba humana independiente y cobertura completa.
**Riesgos y aprobación:** pendiente de dos jugadores, perímetro/cámara completo, selectores/resoluciones y transición por menú. Regresión QA-30 fallida por tres errores Jolt de M1-2 presentes en archivos idénticos a la base; M2 pasa 256/256 y 104 scripts/15 escenas cargan. No consta aprobación de Daniel, Edgar ni Abdiel. Videos narrativos siguen desactivados.

## 5-1 — Vuelo entre nodos
**Estado inicial y trabajo aprovechado:** Nodos, rutas dirigidas, enemigos, retorno y coste de vuelo 30. La base ya contenía el mapa, adaptador, objetivos, recursos y sistemas compartidos.
**Cambios:** Pose de salto durante vuelo, orientación al destino y limpieza del callback al cancelar; luz, niebla, HUD y rótulos. También se ajustaron luz/niebla, panel de herramientas y tamaño de rótulos mediante el sistema avanzado común. Se agruparon superficies estáticas decorativas conservando colisiones y estados visibles.
**Archivos:** `Scenes/Mundo5/nivel_1_vuelo.tscn`; `Scripts/Sistemas/Avanzados/nivel.gd`, `guardian_avanzado.gd`, `objetivo.gd`, `decoracion_agrupada.gd`; `Tests/Mundo5/qa.gd` y `Tests/Integracion/qa_mundos45.gd`.

**Defectos y retest:** D02–D06, con detalle y reproducción en 05_REGISTRO_DEFECTOS_Y_RETEST.md. Suite gráfica del mundo 5: 126/126 PASS y cero errores del motor. La integración de los seis niveles pasó 289/289; el retest final exclusivo de M4 tras ajustar litoral/agrupación pasó 150/150. Son totales de sus respectivas suites, no el número de casos humanos aprobados de este nivel.
**Restauración máxima comprobada:** 100 % numérico con principales, opcionales y clasificación mediante el HUD existente. Los escenarios preparan requisitos e inventario explícitamente. Falta alcanzarlo en una partida física completa desde el inicio.
**Criterios:** controles de movimiento/Q/E/clic y recursos independientes ejercitados; QA-01, QA-08 y QA-11 aprobados con el alcance registrado en la matriz. Presentación/cierre de jefes probados cuando aplica. Los 30 casos exactos de este nivel, su evidencia y pendientes figuran en 04_MATRIZ_QA_180_CASOS.md; los requisitos individuales figuran en 03_MATRIZ_CRITERIOS_ACEPTACION.md. No se convierte un PASS parcial en aprobación integral.
**Rendimiento observado:** Sin muestra comparable final de FPS; no evaluado como aprobado. Falta sesión de 20 minutos, memoria sostenida y control de acumulación.
**Evidencias reales:** [general](Evidencias/5-1_general.png), [jugador](Evidencias/5-1_jugador.png).

**Puntuación sustentada:** no asignada; faltan evaluación artística, prueba humana independiente y cobertura completa.
**Riesgos y aprobación:** pendiente de dos jugadores, perímetro/cámara completo, selectores/resoluciones y transición por menú. Regresión QA-30 fallida por tres errores Jolt de M1-2 presentes en archivos idénticos a la base; M2 pasa 256/256 y 104 scripts/15 escenas cargan. No consta aprobación de Daniel, Edgar ni Abdiel. Videos narrativos siguen desactivados.

## 5-2 — Escudos atmosféricos
**Estado inicial y trabajo aprovechado:** Escudos, UV, eliminación del riesgo, energía, recargas y retorno. La base ya contenía el mapa, adaptador, objetivos, recursos y sistemas compartidos.
**Cambios:** Pose de vuelo y ajustes locales de presentación; se conservan objetivos y balance. También se ajustaron luz/niebla, panel de herramientas y tamaño de rótulos mediante el sistema avanzado común. Se agruparon superficies estáticas decorativas conservando colisiones y estados visibles.
**Archivos:** `Scenes/Mundo5/nivel_2_escudos.tscn`; `Scripts/Sistemas/Avanzados/nivel.gd`, `guardian_avanzado.gd`, `objetivo.gd`, `decoracion_agrupada.gd`; `Tests/Mundo5/qa.gd` y `Tests/Integracion/qa_mundos45.gd`.

**Defectos y retest:** D02–D06, con detalle y reproducción en 05_REGISTRO_DEFECTOS_Y_RETEST.md. Suite gráfica del mundo 5: 126/126 PASS y cero errores del motor. La integración de los seis niveles pasó 289/289; el retest final exclusivo de M4 tras ajustar litoral/agrupación pasó 150/150. Son totales de sus respectivas suites, no el número de casos humanos aprobados de este nivel.
**Restauración máxima comprobada:** 100 % numérico con principales, opcionales y clasificación mediante el HUD existente. Los escenarios preparan requisitos e inventario explícitamente. Falta alcanzarlo en una partida física completa desde el inicio.
**Criterios:** controles de movimiento/Q/E/clic y recursos independientes ejercitados; QA-01, QA-08 y QA-11 aprobados con el alcance registrado en la matriz. Presentación/cierre de jefes probados cuando aplica. Los 30 casos exactos de este nivel, su evidencia y pendientes figuran en 04_MATRIZ_QA_180_CASOS.md; los requisitos individuales figuran en 03_MATRIZ_CRITERIOS_ACEPTACION.md. No se convierte un PASS parcial en aprobación integral.
**Rendimiento observado:** Sin muestra comparable final de FPS; no evaluado como aprobado. Falta sesión de 20 minutos, memoria sostenida y control de acumulación.
**Evidencias reales:** [general](Evidencias/5-2_general.png), [jugador](Evidencias/5-2_jugador.png).

**Puntuación sustentada:** no asignada; faltan evaluación artística, prueba humana independiente y cobertura completa.
**Riesgos y aprobación:** pendiente de dos jugadores, perímetro/cámara completo, selectores/resoluciones y transición por menú. Regresión QA-30 fallida por tres errores Jolt de M1-2 presentes en archivos idénticos a la base; M2 pasa 256/256 y 104 scripts/15 escenas cargan. No consta aprobación de Daniel, Edgar ni Abdiel. Videos narrativos siguen desactivados.

## 5-3 — Solaris
**Estado inicial y trabajo aprovechado:** Cuatro fases, barreras, vuelo final, cierre, cámaras y persistencia. La base ya contenía el mapa, adaptador, objetivos, recursos y sistemas compartidos.
**Cambios:** O19 original con alas, manos, visor y cola; pivotes animados y núcleo sobre el torso, restauración cromática al cierre. También se ajustaron luz/niebla, panel de herramientas y tamaño de rótulos mediante el sistema avanzado común. Se agruparon superficies estáticas decorativas conservando colisiones y estados visibles.
**Archivos:** `Scenes/Mundo5/nivel_3_solaris.tscn`; `Scripts/Sistemas/Avanzados/nivel.gd`, `guardian_avanzado.gd`, `objetivo.gd`, `decoracion_agrupada.gd`; `Tests/Mundo5/qa.gd` y `Tests/Integracion/qa_mundos45.gd`. Jefe: `Scenes/Mundo5/jefe_visual.tscn`, `Assets/Mundo 5/Jefes/O19_Original.glb` y `Scripts/Sistemas/jefe_ambiental.gd`.

**Defectos y retest:** D01–D06, con detalle y reproducción en 05_REGISTRO_DEFECTOS_Y_RETEST.md. Suite gráfica del mundo 5: 126/126 PASS y cero errores del motor. La integración de los seis niveles pasó 289/289; el retest final exclusivo de M4 tras ajustar litoral/agrupación pasó 150/150. Son totales de sus respectivas suites, no el número de casos humanos aprobados de este nivel.
**Restauración máxima comprobada:** 100 % numérico con principales, opcionales y clasificación mediante el HUD existente. Los escenarios preparan requisitos e inventario explícitamente. Falta alcanzarlo en una partida física completa desde el inicio.
**Criterios:** controles de movimiento/Q/E/clic y recursos independientes ejercitados; QA-01, QA-08 y QA-11 aprobados con el alcance registrado en la matriz. Presentación/cierre de jefes probados cuando aplica. Los 30 casos exactos de este nivel, su evidencia y pendientes figuran en 04_MATRIZ_QA_180_CASOS.md; los requisitos individuales figuran en 03_MATRIZ_CRITERIOS_ACEPTACION.md. No se convierte un PASS parcial en aprobación integral.
**Rendimiento observado:** Sin muestra comparable final de FPS; no evaluado como aprobado. Falta sesión de 20 minutos, memoria sostenida y control de acumulación.
**Evidencias reales:** [general](Evidencias/5-3_general.png), [jugador](Evidencias/5-3_jugador.png). [Presentación original](Evidencias/5-3_presentacion.png), [derrota y cámara devuelta](Evidencias/5-3_derrota.png).

**Puntuación sustentada:** no asignada; faltan evaluación artística, prueba humana independiente y cobertura completa.
**Riesgos y aprobación:** pendiente de dos jugadores, perímetro/cámara completo, selectores/resoluciones y transición por menú. Regresión QA-30 fallida por tres errores Jolt de M1-2 presentes en archivos idénticos a la base; M2 pasa 256/256 y 104 scripts/15 escenas cargan. No consta aprobación de Daniel, Edgar ni Abdiel. Videos narrativos siguen desactivados.
