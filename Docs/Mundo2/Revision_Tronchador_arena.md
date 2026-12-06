# Mundo 2, nivel 3 — Arena del Tronchador

## Integración

- Se conserva la escena remodelada por el usuario. El suelo y los límites físicos se extienden hasta el final de la arena; se eliminan los límites antiguos que la atravesaban. Las rocas, raíces, troncos, árboles quemados y plataforma tienen colisiones; las capas quemadas decorativas no generan superficies físicas duplicadas.
- Los 18 objetivos forestales de la escena tienen códigos únicos. Los tres refuerzos de la arena solo se activan en fase 2, y las cuatro parcelas de la arena en fase 3. Los nueve coleccionables tienen identificadores distintos.
- El megafoco de la entrada se integra en los objetivos. La consola reutiliza `terminal_nivel3.gd`; la interacción queda bloqueada hasta apagar los focos y los árboles en llamas y eliminar la maquinaria del recorrido. La barrera desciende y pierde su colisión únicamente al completar la interacción. Sembrar y regar los árboles del recorrido sigue siendo requisito para la salida, no para usar la consola.
- Fase 1: dos módulos de corte, cuatro impactos cada uno, seis residuos metálicos en total. Sierras y ataques de área telegrafiados.
- Fase 2: dos módulos incendiarios, tres impactos cada uno; dos taladores y una incendiaria de refuerzo; apagar todos los focos; clasificar seis metales provenientes del jefe. Se reutilizan las partículas y el sistema de propagación acotada de incendios.
- Fase 3: sembrar y regar las cuatro parcelas del jefe; después ocho impactos en el núcleo. Se conserva el modelo FBX y se indican los módulos mediante puntos luminosos: no se separa físicamente la geometría de los brazos, porque el combate usa el modelo colocado como una unidad visual.
- El jefe entrega once metales en total. El porcentaje inicial se calcula sobre 49 tareas/unidades (18 objetivos, 6 tareas de puerta y módulos, 24 metales totales y un EcoDato); los incendios propagados aumentan el denominador dinámicamente.
- Se añade una estación de reciclaje editable dentro de la arena. El dispensador de la ruta mantiene su costo de 3 nitrógenos; el de la arena es gratuito con 8 s de espera, para evitar quedarse sin munición durante el combate. Si las estaciones duplicadas están fuera de la arena por la transformación de su carpeta, se corrige su posición al iniciar. Las balizas siguen siendo de un uso. Se guarda al abrir la barrera y al entrar a las fases 2 y 3 si ya se activó la baliza.
- El EcoDato propio del nivel trata sobre restauración con especies nativas. Se invalidan checkpoints anteriores incompatibles de 2-3, no los de otros niveles.

## Pruebas

Se revisaron estáticamente los identificadores, rutas de los 141 nodos y referencias de recursos. `Tests/Mundo2/qa_bosque.gd` incorpora casos específicos para la consola, el bloqueo físico, las fases, el escudo, la clasificación y la restauración del 100 %. La prueba no se ejecutó: el entorno de edición no tiene Godot. Se debe ejecutar la escena en el editor y ajustar visualmente los límites de colisión, el tamaño de la caja del jefe, la accesibilidad de los dispensadores y el alcance real de los proyectiles antes de dar el nivel por cerrado.

## Ajuste del tronco y encuadre (revisión 2)

- El tronco incendiado F03 utiliza el FBX original en un prefab de incendio. Conserva su posición y escala de escena, recibe agua y desaparece con su colisión y partículas al completarse. Se conserva su estado lógico para restauración y checkpoints.
- El objetivo se registra como incendio obligatorio y bloquea la consola mientras siga activo. El cálculo dinámico suma una tarea más.
- La cámara de 2-3 se aleja un 20 % respecto del punto de mira sin cambiar el FOV ni el ángulo; no se modifica la cámara de otros niveles.
- La revisión de mapa pasa a tronchador_arena_v2 para evitar recuperar una barrera abierta sin haber apagado el nuevo objetivo. Solo se invalidan checkpoints antiguos de 2-3.
- Se agregan comprobaciones QA de cámara, objetivo, consola y restauración. No se ejecutaron en Godot. No se altera la lógica del jefe.
