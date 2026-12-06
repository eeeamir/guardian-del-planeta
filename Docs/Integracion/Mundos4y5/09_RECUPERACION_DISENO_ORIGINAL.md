# Recuperación del diseño original

Esta corrección tiene prioridad sobre las decisiones visuales procedurales de la base y sobre las primeras capturas de esta intervención. Se conservan la rama y los seis commits previos, sin publicar ni fusionar.

## Fuentes identificadas

- Anteproyecto confirmado por el usuario: `C:/Users/allan/Downloads/Guardian_del_Planeta_TALLER2.docx`. Su portada dice Documento de Diseño del Videojuego; se registra la denominación de anteproyecto indicada por su autor.
- GDD PDF: `C:/Users/allan/OneDrive/Documents/UNIVERSIDAD/SEMESTRE II 2026/ANIMACIÓN/5. ASIGNACIONES/PROYECTOS/Proyecto_2/Guardian_del_Planeta.pdf`, 48 páginas.
- Conceptos originales: `referencias/Assets(1).docx`, láminas Mundo 4/image7 y Mundo 5/image9, conservadas en `mundo_4/referencias_extraidas` y `mundo_5/referencias_extraidas`.
- Bibliotecas de autoría: `mundo_4/Mundo_4_Oceanos_en_Peligro.blend` y `mundo_5/Mundo_5_Crisis_Atmosferica.blend`; informes e inventarios de esas mismas carpetas.

## Discrepancias y decisiones

| Tema | Diseño de las fuentes | Implementación de base | Decisión aplicada |
|---|---|---|---|
| Kraken | Masa de redes, bolsas y botellas; ocho tentáculos articulados en la biblioteca | Pulpo geométrico nuevo de cinco brazos | Usar O17 original, agrupar mallas estáticas conservando articulaciones y materiales; adaptar puntos débiles y animación |
| Solaris | Figura angular con torso, visor, brazos, manos, alas y cola | Esfera con anillos giratorios | Usar O19 original y animar sus alas/articulaciones; mantener fases y director de cámara |
| Desplazamiento M4 | §§3.1.4, 5.3, 5.4: botas criogénicas, hielo temporal, sin natación | Únicamente puentes predefinidos accionados como objetivo | Añadir placas automáticas bajo los pasos sobre agua, independientes del modo Red; conservar cruces renovables donde tienen función de tránsito |
| Agua | Superficie animada, residuos flotantes, actividad marítima | Plano visual y caída fuera de las plataformas | Océano continuo con movimiento facetado, costa continental, acantilados/arrecifes, perímetro de boyas y residuos en agua; recuperación segura al agotar suministros |
| Plataformas | Estaciones, muelles, descanso, rescate y arena justificados | Tres bloques separados con decoración | Conservar bases funcionales y objetivos; integrarlas en una bahía con costa conectada y cimientos/afloramientos oficiales |
| Tipografía | GDD menciona Arial como ejemplo de claridad | Fredoka establecida en proyecto y aceptación posterior | Conservar Fredoka por instrucción vigente, sin reemplazar HUD |
| Vuelo M5 | Propulsión avanzada y energía | Vuelo dirigido con coste 30 ya requerido por la misión de integración | Conservar coste 30 y rutas dirigidas; no reinterpretar el alcance de la corrección marítima |

El hielo no fue una invención ajena al anteproyecto. La desviación principal era sustituir las botas y el océano activo por un recorrido exclusivamente entre superficies estáticas. No se añadió natación ni una movilidad marítima sin relación con las fuentes.

## Procedencia de los modelos

O17 y O19 no fueron eliminados por la optimización: se conservaron en `Assets_Procesados/FBX/No_Aprobados` porque sus informes indicaban fidelidad artística parcial. Estaban fuera de la publicación del repositorio. La instrucción prioritaria autoriza recuperar las bibliotecas originales; esto no atribuye una aprobación artística independiente.

`recuperar_jefes.py` abre las bibliotecas en lectura, desactiva autoejecución, aplica modificadores en memoria y agrupa únicamente mallas hermanas. Conserva residuos como grupos ocultables y todos los pivotes. No reduce geometría ni cambia siluetas. Exporta GLB y reimporta en Blender para comparar triángulos, límites y presencia de pivotes. Registra hashes antes/después del original y de la exportación en `Evidencias/recuperacion_jefes.json`. No guarda ningún `.blend`.

Las escenas `jefe_visual.tscn` son ahora envoltorios de esos GLB. El director mantiene presentación, derrota, devolución de cámara/HUD/control, fases y guardado. Los objetivos interactivos se alinean con articulaciones/núcleo del modelo y no muestran una segunda geometría provisional encima.

## Botas y recursos

Las botas son una extensión centralizada utilizada solo en M4. Las placas usan el asset oficial N16, colisión real de 2×2 m, separación de 1.6 m y duración de 24 s; avisan durante los últimos cinco segundos. Una placa nueva o renovada cuesta 3 unidades de criogenia. Caminar sobre tierra o hielo ya vigente no cobra por frame. Se conserva la reserva de emergencia y el coste 15 de los cruces completos preexistentes.

El coste por placa es un parámetro nuevo de implementación necesario para movilidad libre; requiere revisión de balance del equipo. El despliegue no está ligado a seleccionar Hielo: permite caminar y usar Red al mismo tiempo, conforme al propósito marítimo. La energía de salto/propulsión se mantiene independiente y el HUD identifica la criogenia por su nombre.

El agua jugable se limita al área señalizada por boyas. En Kraken, las botas respetan el acceso condicionado; la barrera se extiende visual y físicamente a la anchura del paso marítimo. El agotamiento conserva la recuperación por caída y el inventario/checkpoint existentes.

## Validación

Se repiten importación, suites lógicas, pruebas físicas, clic sobre los núcleos originales y capturas después de la recuperación. Los resultados anteriores de modelos sustitutos son evidencia histórica y no certifican los modelos nuevos. La revisión artística y las partidas de dos jugadores siguen pendientes.
