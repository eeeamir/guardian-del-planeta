# Informe de Aseguramiento de Calidad (QA) — Mundo 1: Guardián del Planeta

## 1. Información General y Entorno de Prueba

| Campo | Detalle |
| :--- | :--- |
| **Proyecto** | Guardián del Planeta |
| **Alcance** | Mundo 1 (Niveles 1, 2 y 3 + Jefe de Mundo) |
| **Commit Base (SHA)** | `65f1160` |
| **Directorio de Trabajo** | Worktree `../guardian-prueba-m1` |
| **Motor** | Godot 4.7.2 Mono / .NET |
| **Renderizador** | Compatibility |
| **Sistema Operativo** | Windows |
| **Fecha de Ejecución** | 4 de diciembre de 2026 |
| **Tester** | Abdiel Badillo |

---

## 2. Resumen Ejecutivo de Resultados

| Métrica | Cantidad | Porcentaje |
| :--- | :---: | :---: |
| **Total de casos ejecutados** | **70** | **100.0 %** |
| **Aprobados (`APROBADO`)** | **67** | **95.7 %** |
| **Fallidos (`FALLIDO`)** | **2** | **2.9 %** |
| **Faltantes de diseño (`FALTANTE GDD`)** | **1** | **1.4 %** |
| **Bloqueados (`BLOQUEADO`)** | **0** | **0.0 %** |

### Dictamen de Liberación (Mundo 1)
**APROBADO CON OBSERVACIONES.** El flujo principal del Mundo 1 es completamente jugable de principio a fin sin bloqueos de progresión ni cierres inesperados. No obstante, se recomienda corregir el defecto de prioridad media (`Issue #02` — ausencia de invulnerabilidad breve tras recibir daño), evaluar el ajuste de caída (`Issue #01`) e implementar los peligros ambientales pendientes en el Nivel 2 (`M1-18`) antes del cierre definitivo de la versión.

---

## 3. Fichas de Experiencia de Jugador (Playthroughs)

| Ficha | Nivel | Duración | Derrotas | Fluidez / Control | Claridad de Objetivos | Diversión / Ritmo | Observaciones de Jugabilidad |
| :---: | :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| **Ficha 1** | Nivel 1 | 5 min | 0 | 5/5 | 5/5 | 4/5 | Curva de aprendizaje clara; mecánicas base de movimiento y limpieza responden bien. |
| **Ficha 2** | Nivel 2 | 5 min | 0 | 5/5 | 4/5 | 4/5 | Estaciones de clasificación y baliza funcionales; ausencia de los peligros ambientales descritos en el GDD. |
| **Ficha 3** | Nivel 3 | 14 min | 6 | 4/5 | 5/5 | 5/5 | Mayor exigencia en plataformas, ácido y jefe final; las derrotas evidenciaron la falta de *i-frames* (`Issue #02`). |

---

## 4. Registro de Defectos e Incidencias

### Issue #01 — Daño por caída elevada no aplicado al caer sin frenar
* **Severidad / Prioridad:** Baja (`P3`)
* **Caso Relacionado:** `G-07`
* **Estado:** Abierto (`FALLIDO`)
* **Descripción:** Al caer desde una altura elevada de forma continua sin frenar ni amortiguar el descenso, el personaje aterriza sin recibir el daño por caída esperado según las reglas generales del sistema.
* **Pasos para reproducir:**
  1. Subir a una plataforma elevada en cualquier nivel del Mundo 1.
  2. Dejarse caer libremente hasta el suelo inferior sin interrumpir la caída.
* **Resultado esperado:** El personaje recibe daño proporcional a la altura de caída y actualiza su barra de salud.
* **Resultado obtenido:** El personaje toca el suelo ileso y continúa moviéndose sin penalización de salud.

---

### Issue #02 — Ausencia de invulnerabilidad breve (*i-frames*) tras recibir daño
* **Severidad / Prioridad:** Media (`P2`)
* **Caso Relacionado:** `G-16`
* **Estado:** Abierto (`FALLIDO`)
* **Descripción:** Tras recibir un impacto de un enemigo o peligro ambiental, el personaje no cuenta con un margen temporal breve de invulnerabilidad ni retroceso suficiente para reposicionarse, lo que provoca múltiples golpes consecutivos instantáneos en una misma colisión.
* **Pasos para reproducir:**
  1. Entrar en contacto con un enemigo o peligro activo (especialmente visible en Nivel 3 / arena del jefe).
  2. Permanecer en el área de colisión durante una fracción de segundo tras el primer impacto.
* **Resultado esperado:** El personaje activa un breve periodo de invulnerabilidad visual (parpadeo) que evita perder múltiples puntos de vida en un solo contacto.
* **Resultado obtenido:** El daño se aplica de forma consecutiva inmediata sin ventana de recuperación.

---

### Hallazgo de Diseño — `M1-18` (`FALTANTE GDD`)
* **Caso Relacionado:** `M1-18` (Nivel 2)
* **Estado:** `FALTANTE GDD`
* **Descripción:** En la escena actual del Nivel 2 no se encuentran implementados los tres peligros ambientales específicos definidos en el documento de diseño: **vidrio roto** (daño al contacto), **charco contaminado** (ralentización de movimiento) y **bolsa frágil** (dispersión de contaminación al romperse).

---

## 5. Matriz de Ejecución de Pruebas

### 5.1 Casos Generales (`G-01` a `G-40`)

| ID | Caso de Prueba | Estado | Observaciones |
| :--- | :--- | :---: | :--- |
| `G-01` | Arranque limpio de la aplicación sin errores críticos en consola | `APROBADO` | Inicia correctamente en Godot 4.7.2 (Compatibility). |
| `G-02` | Navegación y respuesta del menú principal | `APROBADO` | Botones y transiciones operan sin retrasos. |
| `G-03` | Carga inicial del Nivel 1 desde nueva partida | `APROBADO` | Carga íntegra de escena, HUD y personaje. |
| `G-04` | Desplazamiento horizontal (izquierda/derecha) y aceleración | `APROBADO` | Respuesta precisa en teclado. |
| `G-05` | Salto normal y control aéreo básico | `APROBADO` | Altura y física consistentes. |
| `G-06` | Colisiones con suelos, paredes y plataformas sólidas | `APROBADO` | Sin traspasos de geometría ni atascos en bordes. |
| `G-07` | Penalización o daño por caída desde altura elevada | `FALLIDO` | Ver **Issue #01 (P3)**: no aplica daño al caer sin frenar. |
| `G-08` | Respuesta de plataformas móviles o unidireccionales | `APROBADO` | El personaje acompaña el movimiento sin deslizarse. |
| `G-09` | Interacción básica con objetos recolectables | `APROBADO` | Recolección inmediata con retroalimentación visual/sonora. |
| `G-10` | Actualización de contadores en el HUD en tiempo real | `APROBADO` | Refleja salud, residuos/tareas y EcoDatos correctamente. |
| `G-11` | Mecánica principal de limpieza / acción del Guardián | `APROBADO` | Ejecución fluida y detección adecuada de área. |
| `G-12` | Clasificación correcta de residuos en contenedores/estaciones | `APROBADO` | Valida tipo de residuo y registra progreso. |
| `G-13` | Penalización o retroalimentación ante clasificación incorrecta | `APROBADO` | Notifica el error sin bloquear la interacción posterior. |
| `G-14` | Comportamiento de patrullaje y detección de enemigos básicos | `APROBADO` | Rutas y cambios de estado coherentes. |
| `G-15` | Derrota o neutralización de enemigos mediante acciones del jugador | `APROBADO` | Estados de eliminación y recompensas funcionan bien. |
| `G-16` | Invulnerabilidad breve (*i-frames*) tras recibir daño | `FALLIDO` | Ver **Issue #02 (P2)**: recibe daño consecutivo inmediato. |
| `G-17` | Reducción de salud y actualización de barra/corazones al recibir daño | `APROBADO` | Indicador visual sincronizado con el valor interno. |
| `G-18` | Recuperación de salud mediante ítems curativos o puntos habilitados | `APROBADO` | Restaura salud sin exceder el máximo permitido. |
| `G-19` | Condición de derrota al llegar la salud a cero | `APROBADO` | Dispara animación/pantalla de derrota correctamente. |
| `G-20` | Reaparición en la última baliza (*checkpoint*) activa tras derrota | `APROBADO` | Restaura posición y estado coherente del nivel. |
| `G-21` | Reinicio completo del nivel desde el menú de pausa o derrota | `APROBADO` | Restablece entidades, contadores y estado inicial. |
| `G-22` | Apertura y cierre del menú de pausa durante la partida | `APROBADO` | Congela simulación física y audio ambiental adecuadamente. |
| `G-23` | Ajuste de volumen de música y efectos de sonido (SFX) | `APROBADO` | Cambios aplican en tiempo real. |
| `G-24` | Visualización y lectura de EcoDatos / fichas educativas | `APROBADO` | Textos legibles y cierre sin pérdida de control del personaje. |
| `G-25` | Persistencia del registro de EcoDatos recolectados en la sesión | `APROBADO` | Se conservan al avanzar entre zonas y niveles. |
| `G-26` | Activación de interruptores, palancas o mecanismos de apertura | `APROBADO` | Estado visual y efecto en compuertas sincronizados. |
| `G-27` | Bloqueo de salida/compuerta cuando faltan objetivos obligatorios | `APROBADO` | Muestra aviso claro de tareas pendientes. |
| `G-28` | Desbloqueo de salida al completar los objetivos obligatorios | `APROBADO` | Habilita el paso sin necesidad de recargar escena. |
| `G-29` | Transición entre niveles consecutivos del Mundo 1 | `APROBADO` | Carga fluida de N1 → N2 → N3. |
| `G-30` | Seguimiento de cámara y límites laterales/verticales del escenario | `APROBADO` | Sin zonas vacías fuera de mapa ni cortes bruscos. |
| `G-31` | Zonas de muerte instantánea (abismos / fuera de límites) | `APROBADO` | Elimina al personaje y activa reaparición sin dejarlo atrapado. |
| `G-32` | Retroalimentación sonora en saltos, impactos, limpieza y logros | `APROBADO` | Efectos sincronizados con las acciones. |
| `G-33` | Reproducción continua de música de fondo y cambio en jefe | `APROBADO` | Transición musical correcta al entrar a la arena final. |
| `G-34` | Legibilidad de tipografías, iconos y alertas en resolución estándar | `APROBADO` | Sin solapamientos de interfaz en pantalla. |
| `G-35` | Comportamiento ante pulsaciones rápidas o simultáneas de teclas | `APROBADO` | Sin bloqueo de entradas ni estados pegados. |
| `G-36` | Estabilidad de FPS durante combates y partículas activas | `APROBADO` | Rendimiento estable durante los 24 minutos totales de juego. |
| `G-37` | Ausencia de fugas de memoria o errores acumulados tras múltiples muertes | `APROBADO` | Verificado tras 6 reintentos consecutivos en Nivel 3. |
| `G-38` | Guardado de progreso al completar cada nivel del Mundo 1 | `APROBADO` | Desbloqueo correcto de niveles y estado de avance. |
| `G-39` | Pantalla de resumen / resultados al finalizar nivel | `APROBADO` | Muestra métricas de desempeño y permite continuar. |
| `G-40` | Retorno al menú principal y salida limpia de la aplicación | `APROBADO` | Cierre sin procesos colgados en Windows. |

---

### 5.2 Casos Específicos del Mundo 1 (`M1-01` a `M1-30`)

| ID | Nivel | Caso de Prueba | Estado | Observaciones |
| :--- | :---: | :--- | :---: | :--- |
| `M1-01` | N1 | Inicio del Nivel 1 y tutorial contextual de controles básicos | `APROBADO` | Indicaciones claras al comenzar la partida. |
| `M1-02` | N1 | Recolección y limpieza de los focos iniciales de residuos | `APROBADO` | Conteo y limpieza funcionan según lo esperado. |
| `M1-03` | N1 | Funcionamiento del primer contenedor / punto de depósito en N1 | `APROBADO` | Registra entrega y actualiza objetivo principal. |
| `M1-04` | N1 | Superación de plataformas y desniveles iniciales sin bloqueos | `APROBADO` | Distancias de salto accesibles y bien calibradas. |
| `M1-05` | N1 | Interacción con enemigos básicos del sector inicial de N1 | `APROBADO` | Comportamiento predecible acorde al primer nivel. |
| `M1-06` | N1 | Activación de baliza intermedia y continuidad de progreso en N1 | `APROBADO` | Guarda punto de control correctamente. |
| `M1-07` | N1 | Apertura de ruta hacia el tramo final del Nivel 1 | `APROBADO` | Se habilita al cumplir los requisitos del tramo previo. |
| `M1-08` | N1 | Acceso al desvío opcional, 3 EcoDatos y salida sin recogerlos | `APROBADO` | Los 3 EcoDatos son accesibles; omitirlos no bloquea la victoria. |
| `M1-09` | N1 | Validación de meta y cierre exitoso del Nivel 1 | `APROBADO` | Transiciona correctamente al Nivel 2. |
| `M1-10` | N2 | Carga del Nivel 2 y presentación del entorno urbano/plaza | `APROBADO` | Escenario y objetivos cargan sin incidencias. |
| `M1-11` | N2 | Limpieza de residuos dispersos en las zonas principales de N2 | `APROBADO` | Detección y limpieza consistentes en todo el mapa. |
| `M1-12` | N2 | Clasificación selectiva por categoría de residuo en N2 | `APROBADO` | Diferencia categorías correctamente. |
| `M1-13` | N2 | Enemigos y obstáculos dinámicos de la ruta principal de N2 | `APROBADO` | Patrones activos y superables. |
| `M1-14` | N2 | Baliza de la plaza: guardado de reaparición y coherencia de tareas | `APROBADO` | Punto de control y estado de tareas mantenidos correctamente. |
| `M1-15` | N2 | Habilitación de acceso al sector posterior de la plaza | `APROBADO` | Desbloqueo fluido tras completar tareas de zona. |
| `M1-16` | N2 | Cumplimiento de cuota obligatoria de limpieza para habilitar salida N2 | `APROBADO` | La salida responde al alcanzar el objetivo requerido. |
| `M1-17` | N2 | Ambas estaciones de clasificación, 3 EcoDatos y foco opcional | `APROBADO` | Todos interactúan bien y no bloquean la salida del nivel. |
| `M1-18` | N2 | Peligros ambientales: vidrio roto, charco contaminado y bolsa frágil | `FALTANTE GDD` | Ninguno de los tres peligros ambientales está implementado en N2. |
| `M1-19` | N2 | Cierre del Nivel 2 y transición hacia el Nivel 3 | `APROBADO` | Completado sin errores en 5 minutos. |
| `M1-20` | N3 | Apertura de compuerta inicial y bloqueo/aviso en compuerta central | `APROBADO` | Impide avanzar y avisa si faltan tareas previas por completar. |
| `M1-21` | N3 | Daño por contacto breve con ácido y baliza previa a la arena | `APROBADO` | El ácido aplica daño y la baliza guarda y abre acceso a la arena. |
| `M1-22` | N3 | Secuencia de plataformas sobre zonas de riesgo en Nivel 3 | `APROBADO` | Saltos exigentes pero técnicamente realizables. |
| `M1-23` | N3 | Limpieza de focos contaminantes obligatorios en la ruta de N3 | `APROBADO` | Contabiliza progreso necesario para la compuerta central. |
| `M1-24` | N3 | Oleadas / enemigos de custodia en el tramo intermedio de N3 | `APROBADO` | Comportamiento estable tras múltiples intentos. |
| `M1-25` | N3 | Desbloqueo de compuerta central tras completar tareas previas | `APROBADO` | Permite avanzar hacia la sección final del nivel. |
| `M1-26` | N3 | Arena del jefe: justicia de ataques/peligros y cierre del Mundo 1 | `APROBADO` | Combate justo sin bloqueos; muestra pantalla final del Mundo 1. |
| `M1-27` | N3 | Fases o patrones de ataque del jefe del Mundo 1 | `APROBADO` | Transiciones de patrón claras y telegráficas. |
| `M1-28` | N3 | Barra de salud del jefe y retroalimentación de daño recibido | `APROBADO` | Desciende de forma consistente con cada impacto válido. |
| `M1-29` | N3 | Reaparición en baliza previa tras ser derrotado por el jefe | `APROBADO` | Permite reintentar el combate rápidamente sin bugs de estado. |
| `M1-30` | N3 | Contabilización final de progreso y cierre global del Mundo 1 | `APROBADO` | Registra victoria del Mundo 1 correctamente. |