# Mundo 5 — entrega para auditoría de Edgar

Estado: candidato sin ejecutar en Godot. No se ha validado visualmente ni se afirma que sea funcional al 100 %. Revisar y corregir antes de fusionar.

## Preparación
Cerrar Godot, preservar cambios locales, ejecutar git fetch origin. Crear una copia aislada: git worktree add --detach ../guardian-m5-revision origin/trabajo/m5-daniel. Antes de abrir Godot, cambiar únicamente el nombre local de aplicación a "Guardian M5 QA Edgar" en project.godot para evitar alterar partidas reales. No publicar ese cambio. Usar Godot 4.7.2 compatible con la base. Importar todos los FBX. Abrir Scenes/Mundo5/seleccion_desarrollo.tscn y ejecutar F6. F5 sigue abriendo la campaña original; integración global se difiere.

## Prueba automática
Con la ruta real a Godot en $Godot, desde la copia: & $Godot --headless --path . --editor --import ; luego & $Godot --headless --path . res://Tests/Mundo5/qa.tscn. Registrar logs, código de salida y RESULTADO M5. QA programa la secuencia llamando métodos directamente, no verifica movimiento, apuntado, vuelo, hielo físico, selección de estación ni rendimiento; no sustituye la prueba manual. No ejecutada en el entorno remoto.

## Casos obligatorios
- M5-01: Vuelo: interactuar E con plataforma V01. Esperado: Trayectoria dirigida, consumo de 30 energía, llegada segura y estado completado.
- M5-02: Repetir retorno, energía insuficiente, caída. Esperado: Recarga al aterrizar, retorno posible sin bloqueo.
- M5-03: Estabilizar nodos válidos e inválidos. Esperado: Solo herramienta correcta completa; estado visible.
- M5-04: Probar enemigo volador y esquivar proyectiles. Esperado: Movimiento acotado, aviso, ataque evitable, cese al neutralizar.
- M5-05: Cruzar V02, completar nodos y recoger EcoDatos. Esperado: Desbloqueo de salida por objetivos, tres EcoDatos.
- M5-06: Escudos: entrar en zonas UV debilitadas. Esperado: Pulsos señalizados, daño evitable.
- M5-07: Estabilizar dos veces escudo y observar restauración. Esperado: Protección visible, peligro asociado cesa.
- M5-08: Volar entre islas, recargar y usar rutas de retorno. Esperado: No hay islas inaccesibles ni bloqueos de energía.
- M5-09: Solaris fase 1: limpiar, recoger y clasificar residuos del escudo. Esperado: No avanza hasta clasificación; reciclaje central accesible.
- M5-10: Fase 2: sembrar, regar, estabilizar nodos. Esperado: No regar antes de sembrar, restauración visible.
- M5-11: Fase 3: purificar smog, desactivar emisor y limpiar agua. Esperado: Filtro consume recurso; oxígeno canjeable, red entrega materiales.
- M5-12: Fase 4: V02 y estabilización de dos nodos. Esperado: Vuelo obligatorio antes del núcleo; pulsos evitables.
- M5-13: Intentar núcleo antes de dependencias y luego estabilizar. Esperado: Núcleo no permite salto de fase.
- M5-14: Perder y reabrir en cada fase, incluido aterrizaje final. Esperado: Checkpoint y XP correctos, ruta de retorno posible.
- M5-15: Completar Solaris. Esperado: Victoria persistente, barra refleja problema ambiental, Sol no es enemigo.
- M5-16: Leer los tres EcoDatos de cada nivel. Esperado: Distingue UV/ozono de calentamiento por gases de efecto invernadero.
- EXTRA-01: ejecutar los tres niveles de Mundo 1 y verificar regresión.
- EXTRA-02: pausas, clasificación, cambio de herramienta, derrota, repetir y volver al selector.
- EXTRA-03: iluminación, escala, colisiones, rendimiento, sonido, accesibilidad de texto y dificultad.

Registrar SHA, nivel, pasos, esperado/real, gravedad P0–P3, captura, retest. Edgar revisa; Abdiel valida independientemente. No hacer merge antes de corregir P0/P1. No se han alterado los scripts comunes. Modelos de jefe provisionales porque no hay FBX aprobados de Kraken/Solaris. Música específica y animación definitiva requieren revisión artística. Parámetros de número de objetivos, duración, intervalos y rutas son decisiones propuestas. La campaña, banco tecnológico, narrativa final y desbloqueos globales quedan pendientes de integración. Las implementaciones locales de herramientas previas no dependen de M2/M3; reconciliar contratos cuando se aprueben esas ramas.
