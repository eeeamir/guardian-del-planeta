# Defectos y retests

Base examinada: `7db7d3f`, Godot 4.7.2. Los logs iniciales se conservan y no se sustituyen por los de retest.

| ID | Nivel / prioridad | Reproducción y resultado real | Corrección | Retest / estado |
|---|---|---|---|---|
| D01 | Ambos jefes / prueba desactualizada | Suites originales llaman terminar_nivel antes de acabar la minicinemática. M4 90/91; M5 114/115 | Espera limitada de cierre; se mantienen victoria y persistencia; se añaden cámara y controles | Suites posteriores superan cierre y persistencia. Corregido en prueba, sin retirar protección del juego |
| D02 | Menús / P2 portabilidad | Importar: rutas en minúsculas no coinciden con Opciones.png y Seleccion de mundos.png | Rutas reales y metadatos coherentes | Reimportación y carga de menús sin discrepancia de mayúsculas |
| D03 | Seis niveles / P3 | Capturas iniciales: texto Desarmador recortado y panel excesivamente alto para pocas herramientas | Ancho/tipo/altura local del panel | Capturas posteriores: texto completo y panel según contenido |
| D04 | Seis niveles / P3 | Estación de reciclaje y rótulos gigantes dominan cámara; rótulos iniciales duplicados | Límites locales de tamaño y ocultación de duplicado | Capturas del jugador posteriores; aprobación visual final pendiente |
| D05 | Seis niveles / P3 | Luces combinadas saturan suelo y señales; niebla genérica terrosa | Luces y niebla temáticas locales | Capturas antes/después; aún requiere aprobación artística |
| D06 | M5 / P3 | iniciar_vuelo conserva la pose de reposo en vez de iniciar una animación aérea | Reutilizar salto y orientación; limpiar callback al cancelar | Rutas físicas y llegada retesteadas; revisión de animación final en equipo |
| D07 | Preparación QA de transporte | Prueba aislada inicial cruza barreras sin reflejar dependencias y deja activarse presentación mientras mide deshielo | Preparar requisitos y fase, actualizar barreras, separar presentación del escenario físico | 222/222 en segunda ejecución gráfica; no se cambió la producción para facilitar la prueba |
| D08 | M1-2 / físico, por evaluar | Regresión de carga: Jolt rechaza escala (1.24,1,1) de un cuerpo y aproxima a escala uniforme | Sin modificación: Scripts/Nivel/foco_contaminacion.gd y Scenes/Mundo1 sin diff frente a base | Abierto. No certificar regresión completa. Evidencia qa_regresion.log |
| D09 | Entorno gráfico | Driver Intel OpenGL provoca fallback automático ANGLE | Se conserva Compatibility y fallback del motor | Las capturas son reales en ANGLE/D3D11; rendimiento prolongado pendiente |

No se observaron errores GDScript en las ejecuciones M4/M5 registradas. Esta afirmación se limita a las rutas ejercitadas y no equivale a ausencia universal de defectos.

## Recuperación prioritaria y nuevos retests

- D10, P0 transitorio: referencia de N34 omitida al ampliar el litoral de Kraken. Se añadió la declaración; el registro de la incidencia está en Evidencias/referencia_kraken_retest.txt. La carga posterior M4 volvió a 104/104.
- D11, P1 transitorio: el CSG del litoral extruía hacia arriba y dejaba 0.9 m de desnivel, bloqueando H01R y el raycast al acceso. Se corrigió la cota de extrusión, se añadió una medición física de altura cero y se repitió la marcha de regreso.
- D12, rendimiento: muestras breves M4 de 14–17 FPS en N6000/Intel UHD antes de agrupar decoración. Tras agrupar superficies por material: 31/22/20 FPS para 4-1/4-2/4-3. Mejora parcial; 4-2 y 4-3 siguen debajo de 30 FPS. Abierto: optimización adicional y sesión de 20 minutos. El retest físico final M4 pasó 150/150; el PASS funcional no aprueba rendimiento.
- Recuperación de jefes: O17 y O19 proceden de originales con fidelidad artística parcial ya documentada. Se verificaron hashes, triángulos, límites y pivotes tras exportar/reimportar. Los clics reales alcanzan los núcleos recuperados; presentación y guardado continúan funcionando.
