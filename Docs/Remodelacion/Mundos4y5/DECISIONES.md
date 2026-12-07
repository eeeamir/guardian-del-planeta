# Decisiones de remodelación

Base local: `302a8958571986c4e6370b4643c36746fab8d9c4`. Rama `integracion/juego-completo`. Fecha: 6 de diciembre de 2026, Panamá.

1. Se conserva la recuperación anterior de O17 y O19, sus GLB, materiales, pivotes, secuencias y contratos de guardado. No se reexportaron ni modificaron modelos fuente. Los brazos, alas y núcleo de las imágenes conceptuales orientan la puesta en escena; no sustituyen esos originales.
2. `Guardian_del_Planeta_TALLER2` es el anteproyecto, según confirmación del usuario. Sus botas crean hielo al caminar. Se conservan además los cruces renovables H01/H02 y sus retornos: 15 de criogenia y 24 segundos. El hielo automático sigue siendo independiente de Red.
3. Se priorizan el anteproyecto y la aceptación sobre los conceptos: no se añaden cangrejos, tiburones, palmeras ni enemigos nuevos para imitar las imágenes. La costa utiliza arrecifes, rocas, faro, grúa, corales y estaciones disponibles. El cielo utiliza plataformas, edificios, barandillas y nubes originales.
4. Cada escena tiene una distribución explícita y editable, tres zonas y un perímetro continuo de unos 26 × 56 m. La decoración antigua se retira de esas seis escenas. El generador es una herramienta de edición fuera del juego; no genera mapas aleatorios en ejecución.
5. Las vallas de M4 son instancias de la valla oficial compartida, con color azul local. M5 conserva su barandilla tecnológica original. Los sólidos decorativos ajustan su caja a la malla normalizada; las barreras tienen módulos visibles y colisión continua. Su altura impide saltarse las fases mediante doble salto.
6. Se mantienen los sistemas compartidos de HUD, estaciones, inventario, XP, guardado, modos, cámara, proyectiles y recuperación. Las estaciones usan la lógica de clasificación existente y un modelo marino compacto, también en M5, para evitar el enorme conjunto de seis recipientes en muelles y plataformas pequeñas.
7. Los suministros declaran qué recursos entregan. La reserva esencial gratuita, el canje existente y la espera de 3 s se conservan. La guía filtra proveedores por recurso y zona. No se cambian los cinco corazones, velocidades, costos de herramientas, capacidad de seis residuos ni los 30 de energía por vuelo.
8. Los peligros comparten turnos de anticipación con una separación real entre impactos. La pausa conserva ese turno. Cada impacto sigue apuntando a una posición fijada; no persigue al jugador. Kraken y Solaris articulan sus piezas originales en reposo, carga, impacto, retorno, presentación y cierre. Al volver de una minicinemática hay un segundo de protección.
9. Los videos narrativos generales continúan desactivados mediante `CinematicasReservadas.HABILITADAS = false`. Las minicinemáticas de los jefes permanecen activas y guardan su estado.
10. Las auditorías antiguas describían jefes provisionales y campaña no integrada. Se toma como base el estado recuperado y diagnosticado posterior, en lugar de repetir ese trabajo o restaurar sustitutos antiguos.

11. El perfil de la fase 4 de Solaris midió 25.9 FPS promedio con el atlas original y 32.0 con atlas de 1024, manteniendo HUD y sombras principales. M4/M5 usan 1024 en ejecución, con exportación editable y restauración del valor configurado al salir. No se cambia project.godot ni la configuración de M1–3. El criterio sostenido continúa pendiente.

## Decisiones que requieren aprobación

La aprobación artística final de estas composiciones y las pruebas independientes siguen pendientes. Reemplazar O17/O19 o introducir los enemigos y la vegetación dibujados en los conceptos requeriría una decisión de diseño adicional; no se ha realizado. No se ha publicado, fusionado ni creado una pull request.
