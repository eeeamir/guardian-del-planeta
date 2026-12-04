# Mundo 4 — entrega para auditoría de Edgar

Estado: candidato sin ejecutar en Godot. No se ha validado visualmente ni se afirma que sea funcional al 100 %. Revisar y corregir antes de fusionar.

## Preparación
Cerrar Godot, preservar cambios locales, ejecutar git fetch origin. Crear una copia aislada: git worktree add --detach ../guardian-m4-revision origin/trabajo/m4-daniel. Antes de abrir Godot, cambiar únicamente el nombre local de aplicación a "Guardian M4 QA Edgar" en project.godot para evitar alterar partidas reales. No publicar ese cambio. Usar Godot 4.7.2 compatible con la base. Importar todos los FBX. Abrir Scenes/Mundo4/seleccion_desarrollo.tscn y ejecutar F6. F5 sigue abriendo la campaña original; integración global se difiere.

## Prueba automática
Con la ruta real a Godot en $Godot, desde la copia: & $Godot --headless --path . --editor --import ; luego & $Godot --headless --path . res://Tests/Mundo4/qa.tscn. Registrar logs, código de salida y RESULTADO M4. QA programa la secuencia llamando métodos directamente, no verifica movimiento, apuntado, vuelo, hielo físico, selección de estación ni rendimiento; no sustituye la prueba manual. No ejecutada en el entorno remoto.

## Casos obligatorios
- M4-01: Costa: movimiento, Q, botones, Red en basura válida e inválida. Esperado: Solo la acción válida recoge, consume carga y entrega el tipo correcto al inventario.
- M4-02: Llenar inventario, usar estación, clasificar mal y bien. Esperado: Capacidad original, error neutral y sin premio doble.
- M4-03: Observar barco y esquivar lanzamiento. Esperado: Aviso visible, trayectoria acotada, daño evitable, cese al desactivar.
- M4-04: Recoger tres EcoDatos y restaurar costa. Esperado: Registro persistente, mejora visual, salida no bloqueada por opcionales.
- M4-05: Amenazas: activar H01 por clic y E, cruzar y renovar. Esperado: Placa con colisión temporal, consumo criogénico, sin natación.
- M4-06: Dejar derretir hielo, caer y recuperar. Esperado: No quedar atrapado; vuelve a un punto seguro y recibe daño previsto.
- M4-07: Cruzar de regreso por H01R/H02R. Esperado: Cruces renovables desde ambos lados.
- M4-08: Agotar criogenia y canjear calor o usar baliza. Esperado: Recarga disponible, fichas simbólicas y sin duplicación.
- M4-09: Rescatar tortugas, atacar submarino sumergido y emergido. Esperado: Fauna liberada sin violencia; submarino solo apuntable en superficie.
- M4-10: Cruzar a estación flotante y alcanzar salida. Esperado: Recorrido accesible, tres EcoDatos y objetivos correctos.
- M4-11: Kraken fase 1: retirar residuos de tres brazos, esquivar golpes. Esperado: No saltar fase; brazos dejan materiales.
- M4-12: Fase 2: rescatar fauna mientras esquiva tentáculos. Esperado: No exponer núcleo antes de liberar fauna.
- M4-13: Fase 3: usar Red, intentar estación de playa y cruzar hielo. Esperado: Núcleo en inventario; clasificación únicamente en estación flotante.
- M4-14: Clasificar núcleo incorrecta y correctamente. Esperado: Solo clasificación correcta desbloquea victoria.
- M4-15: Perder y recargar en cada fase. Esperado: Checkpoint conserva fase, inventario y recompensas.
- M4-16: Completar jefe y comparar antes/después. Esperado: Masa de residuos disminuye, corales y agua recuperados, victoria persistente.
- EXTRA-01: ejecutar los tres niveles de Mundo 1 y verificar regresión.
- EXTRA-02: pausas, clasificación, cambio de herramienta, derrota, repetir y volver al selector.
- EXTRA-03: iluminación, escala, colisiones, rendimiento, sonido, accesibilidad de texto y dificultad.

Registrar SHA, nivel, pasos, esperado/real, gravedad P0–P3, captura, retest. Edgar revisa; Abdiel valida independientemente. No hacer merge antes de corregir P0/P1. No se han alterado los scripts comunes. Modelos de jefe provisionales porque no hay FBX aprobados de Kraken/Solaris. Música específica y animación definitiva requieren revisión artística. Parámetros de número de objetivos, duración, intervalos y rutas son decisiones propuestas. La campaña, banco tecnológico, narrativa final y desbloqueos globales quedan pendientes de integración. Las implementaciones locales de herramientas previas no dependen de M2/M3; reconciliar contratos cuando se aprueben esas ramas.
