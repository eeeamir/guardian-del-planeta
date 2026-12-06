# Cambios implementados

Base: `7db7d3f`. Rama: `integracion/juego-completo`.

## Trabajo aprovechado

1. Conservados los seis mapas, sus objetivos, dependencias, recursos oficiales, colisiones, accesos, rutas y selectores de la base. Conservados los adaptadores de ambos mundos y los cinco sistemas centralizados.
2. Conservadas las fases, director de cámaras, inventario y guardado. Por instrucción prioritaria se sustituyen los modelos procedurales por O17/O19 recuperados de las bibliotecas originales, adaptando animaciones y puntos vulnerables. Ver 09_RECUPERACION_DISENO_ORIGINAL.md.
3. Perfeccionada la presentación local del HUD compartido: panel lateral más ancho, altura según las herramientas disponibles, texto e iconos de botones secundarios sin recorte. Limitados los tamaños de rótulos 3D en M4/M5; oculto el rótulo inicial duplicado por HUD/señal de sector.
4. Corregida iluminación de los seis escenarios: ambiente 0.38 y luz direccional 0.85 para recuperar contraste y reducir blancos saturados observados en ejecución. Niebla marítima/atmosférica local, conservando el sistema común de restauración. No se modificaron materiales maestros ni modelos FBX.
5. El vuelo reutiliza la animación de salto y orienta al Guardián hacia el destino. Se limpian callbacks al cancelar o chocar. Conservados coste de 30, arco, duración, colisiones y devolución del coste ante obstrucción.
6. Corregidas rutas de banners del selector general y opciones, respetando sus mayúsculas reales y metadatos de importación. Es el único ajuste fuera de los sistemas/escenas avanzadas, necesario para navegación portable.
7. Ampliadas las suites M4/M5: esperan la derrota asíncrona, comprueban retorno de cámara/controles, opcionales y 100 % numérico. Reciclaje por HUD/estación existente; no se eliminan aserciones originales.
8. Añadidas pruebas de integración de entradas, raycast, animación de disparo, consumo independiente, baliza con E, reserva esencial, inventario/clasificación, hielo físico y caminable, vuelos, presentación y cinco instancias consecutivas. La preparación explícita de estados no certifica una partida humana completa.
9. Agrupación local de superficies decorativas por material dentro de cada objeto, preservando padres, colisiones, modelos y ocultación; se excluyen corales y estados restaurados. No afecta a M1–M3.
10. Añadidos ejecutor con perfiles aislados, timeout, limpieza del override y detección de errores del motor aun si este retorna 0; logs, capturas originales y matrices.

## Alcance por nivel

| Nivel | Ajuste de producción | Comportamiento conservado |
|---|---|---|
| 4-1 Costa contaminada | Océano, litoral, botas, residuos marítimos, agrupación, luz, niebla, HUD/rótulos | Red, barco, fauna, reciclaje, progresión |
| 4-2 Amenazas bajo el agua | Océano, litoral, botas, agrupación, luz, niebla, HUD/rótulos | H01/H02 y retornos, criogenia, submarino y rescate |
| 4-3 Kraken Plástico | O17 original y pivotes, vulnerabilidades integradas, litoral, botas, agrupación, luz, niebla, HUD/rótulos | Tres fases, núcleo, estación flotante, jefe y cámaras |
| 5-1 Vuelo entre nodos | Luz, niebla, HUD/rótulos, pose de vuelo | Coste 30, ida/vuelta, nodos y enemigos |
| 5-2 Escudos atmosféricos | Luz, niebla, HUD/rótulos, pose de vuelo | Escudos, UV, eliminación de riesgo y recargas |
| 5-3 Solaris | O19 original y pivotes, núcleo integrado, luz, niebla, HUD/rótulos, pose de vuelo | Cuatro fases, barreras, vuelo final y cierre |

## Balance y compatibilidad

Se conservan costes de herramientas existentes, recursos gratuitos de emergencia, monedas, duración del hielo, energía de vuelo, XP y requisitos. Las botas añaden movilidad marítima mediante placas de 24 s a 3 unidades de criogenia por placa; se documenta como parámetro nuevo de balance. La iluminación es una decisión visual propuesta, pendiente de revisión artística. No se duplicaron movimiento, cámara, HUD, guardado, balizas ni clasificación. No se editaron M1–M3 ni sus sistemas de combate.

Los videos narrativos permanecen desactivados mediante CinematicasReservadas. No se generaron ni activaron videos. Las minicinemáticas internas continúan operativas.

## Límites

La corrección prioritaria añade costa continental y océano activo, botas automáticas independientes de Red, recuperación de jefes y validación de exportación. Persisten verificaciones manuales y aprobación del equipo. Se detectó un problema de escala Jolt en M1-2, cuyo script y escena coinciden con la base; se registra como hallazgo fuera del ajuste local M4/M5. No se afirma certificación integral ni puntuación artística.

## Trabajo previo y autoría

La base contiene el trabajo integrado de ChatGPT y de otros desarrolladores. Se conserva su historial y se auditan los seis commits en el informe 01; no se atribuye la autoría individual de archivos sin evidencia. Los sistemas de movimiento, cámara, guardado, EcoDatos, EcoMedallas, enemigos, XP y reciclaje existentes se aprovechan. Los ajustes locales se detallan arriba; las novedades necesarias son las botas sobre agua, adaptación de los modelos originales, composición marítima y el ejecutor/evidencias. Las pruebas humanas, aprobación artística, rendimiento prolongado y regresión completa siguen pendientes.
