# Entrega funcional — pruebas de Edgar Lorenzo
Estado: desarrollo remoto ampliado; todas las pruebas de ejecución y jugabilidad quedan pendientes de resultados reales. PR #2 (borrador). No hacer merge hasta corregir bloqueantes y graves.

## Preparación sin alterar el trabajo local
1. Cerrar Godot. En el repositorio existente ejecutar git status --short y git branch --show-current. No hacer reset ni borrar cambios.
2. Ejecutar git fetch origin. Registrar git rev-parse origin/trabajo/m2-daniel.
3. Desde ese repositorio crear una copia separada: git worktree add --detach "../guardian-m2-revision" origin/trabajo/m2-daniel. Usar una ruta nueva si ya existe.
4. En la copia, antes de abrir Godot, cambiar temporalmente config/name de project.godot a "Guardian M2 QA Edgar 2026-12-03" y verificar que no se use un directorio de usuario personalizado compartido. El cambio solo es para aislar partidas; no publicarlo.
5. Abrir la copia con la misma versión Godot 4.7.2 Compatibility validada por el equipo. Dejar terminar importación. Abrir Scenes/Mundo2/seleccion_bosque_desarrollo.tscn y F6. No esperar desbloqueo global por F5: está diferido al cierre.
6. Para QA automático, en PowerShell, con la ruta real de Godot en la variable $Godot, ejecutar:
   - & $Godot --headless --path . --editor --import
   - & $Godot --headless --path . res://Tests/Mundo2/qa_bosque.tscn
   - Comprobar el código de salida y los mensajes RESULTADO M2 y FAIL. No ejecutar en una partida personal. La prueba llama métodos de las escenas y no reemplaza las pruebas de controles reales.

## Casos de aceptación (manual, pp. 10–11)
| ID | Acción de Edgar | Resultado esperado |
|---|---|---|
| M2-01 | Nivel 1: Q y botones de modo | Limpieza y riego, Sembrador; tarjetas futuras visibles y bloqueadas |
| M2-02 | Sembrar en parcela válida, suelo libre y repetir | Solo cambia parcela válida, sin castigo ni doble premio |
| M2-03 | Regar antes y después de sembrar | Solo secuencia correcta produce árbol, transición visible |
| M2-04 | Agotar carga y acudir a estación/baliza | Recarga disponible y misión no bloqueada |
| M2-05 | Observar cortadora y esquivar | Patrulla, aviso, radio de peligro, corte recuperable y cese al desactivar |
| M2-06 | Mojar máquina dos veces | Primer impacto enfría, segundo desactiva; material recuperable |
| M2-07 | Activar baliza, gastar munición, intentar reactivarla y perder | No recarga ni guarda otra vez; reanuda desde el checkpoint y la baliza sigue bloqueada |
| M2-08 | Completar nivel 1 sin opcionales y repetir con ellos | Victoria, tres EcoDatos, rampa y plantación opcional alcanzables |
| M2-09 | Nivel 2: extinguir foco aislado | Se apaga, disminuye zona dañada al completar sector |
| M2-10 | Dejar actuar incendiaria, apagar y mojar dos veces | Reignición limitada, cese permanente tras desactivación |
| M2-11 | Cruzar zona peligrosa, usar rampa/pasarela, balizas y suministros | Colisiones correctas y recursos alcanzables |
| M2-12 | Completar nivel 2 y comparar capturas | Bosque transformado, salida habilitada |
| M2-13 | Entrar arena tras repaso; proteger árboles e inutilizar brazos | No saltar fase 1, árboles recuperables |
| M2-14 | Mojar lanzador antes de apagar fuego; luego apagar y mojar dos veces | Secuencia obligatoria; pasa fase 2 correctamente |
| M2-15 | Probar núcleo protegido; sembrar y regar tres puntos | Escudo permanece hasta restauración, núcleo luego desactivable |
| M2-16 | Perder y cerrar/reabrir en cada fase | Recupera fase correspondiente y no duplica recompensas |
| M2-17 | Desactivar Tronchador, recoger materiales, clasificar y salir | Jefe inactivo, victoria, mensaje y retorno al selector |
| EXTRA-01 | Apuntar a través de árbol, roca y carcasa; luego acercarse | No atraviesa obstáculos; alcance limitado |
| EXTRA-02 | Pausar en misión, abrir clasificación, cambiar modos y reanudar | HUD no tapa controles ni permite acción bloqueada |
| EXTRA-03 | Caminar por rampa, borde, pasarela y desnivel, caer fuera de mapa | No atravesar suelo ni quedar atrapado; recuperación posible |
| EXTRA-04 | Reiniciar nivel, recoger monedas/XP y volver al menú | No duplicar XP/monedas persistentes; sin errores de cambio de escena |
| EXTRA-05 | Revisar los tres niveles M1 | Sin regresión en movimiento, limpieza, clasificación, salida y progreso |

Revisar también orientación y escala FBX, legibilidad de etiquetas, rendimiento, disparo sobre la parte visible, duración y dificultad. M1–M2 deben abrir sin errores de script. Los modelos O13/O14/O15 siguen provisionales por ausencia de FBX aprobados. Los efectos reutilizan audios existentes; música forestal y arte final requieren validación/entrega independiente.

## Informe
Registrar SHA, versión Godot, nivel, caso, resultado PASS/FAIL/BLOQUEADO, pasos, esperado/real, gravedad y captura/vídeo. Cada FAIL grave debe originar una corrección y retest. Reportar también avances locales anteriores de Edgar; conservar la copia original y comparar antes de integrar. Abdiel realiza la segunda validación independiente y graba clips T27–T36 una vez aprobados.

## Revisión de coleccionables y restauración (2-1)
- Las 4 monedas y los 3 EcoDatos reaparecen en un intento nuevo sin borrar la XP ni el álbum de EcoDatos. Las monedas se acreditan una vez por intento, también al reanudar desde una baliza. Los EcoDatos recogidos antes de la baliza se conservan en el checkpoint; los posteriores pueden volver a encontrarse al reanudar.
- Las coordenadas X/Z de los coleccionables se mantienen; su altura y la de los metales soltados se ajustan al suelo físico del mapa por un raycast dedicado.
- Restauración = (objetivos forestales completados + metales clasificados + EcoDatos recogidos) / (10 + 12 + 3). Las monedas son recursos, no tareas ambientales. La salida se puede usar con tareas opcionales pendientes, pero la guía y el HUD muestran cómo alcanzar el 100 %.
- Taladores del nivel 2-1: radio del aviso 2.2 m, intervalo 2.2 s, anticipación 1.2 s. Se conserva detección a 16 m y velocidad de la sierra de 16 m/s. El radio visual se compensa por la escala del modelo.
- QA ampliada para coleccionables en una partida previa, persistencia de EcoDatos, no duplicación por contacto, denominador y 100 % alcanzable. No ejecutada aquí: motor Godot no instalado.
