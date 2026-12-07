# Corrección definitiva — entrega para revisión manual

Actualización del 6 de diciembre de 2026: por indicación del usuario se detienen las partidas instrumentales largas y se entrega el trabajo en la misma rama para realizar la aceptación manual. Consulte [ENTREGA_REVISION_MANUAL.md](ENTREGA_REVISION_MANUAL.md). Los resultados y pendientes descritos a continuación son un registro histórico del trabajo y no certifican seis partidas completas.

Rama de entrega: `integracion/juego-completo`. No se crea una rama nueva, PR ni merge.

## Reglas separadas por mundo

- Mundo 4: mar continuo entre playas, caletas y muelles. Las botas consumen criogenia y crean hielo temporal sólido. Sin apoyo, caer al agua cuesta un corazón y rescata al último punto seguro; no activa la derrota por vacío.
- Mundo 5: instalaciones suspendidas y huecos reales. Los vuelos conservan su coste de energía. Caer al vacío agota las vidas, elimina el checkpoint de ese intento y exige reiniciar el nivel.
- El anteproyecto no define una regla particular para el vacío infinito. Se aplica la corrección expresa del usuario exclusivamente al Mundo 5. El daño de caídas normales conserva su sistema compartido.

## Cambios aplicados

Los seis mapas se componen con escenas explícitas editables. El generador conserva los contratos locales anteriores en `Art/RemodelacionDefinitiva/contratos_originales.json`: IDs, fases, herramientas, dependencias y sistemas compartidos. Se añadieron piezas temáticas creadas en Blender, con fuentes y versiones optimizadas diferenciadas. El inventario verificable está en `Assets/RemodelacionDefinitiva/inventario_optimizacion.json`.

El Mundo 4 usa playas, muelles de madera, palmeras, rocas, corales, boyas, vallas azules y blancas y agua navegable con botas. Hay cangrejos contaminantes y drones marinos con patrulla, detección, avisos, ataques, recuperación y neutralización. La fauna rescatable conserva su función independiente.

El Mundo 5 sustituye edificios comunes por estaciones aéreas, plataformas tecnológicas y nubes. Conserva huecos que requieren vuelo, estabilización, escudos, purificación y las cuatro fases de Solaris. Se incorporaron drones atmosféricos y de tormenta.

O17 y O19 se mantienen como bases originales de los jefes. Kraken incorpora carga de residuos; Solaris, un halo energético. El director compartido anima articulaciones, anticipación, golpes, reacción, transiciones y minicinemáticas. El cierre añade fragmentos escénicos sin entregar materiales ni alterar el progreso. Las cinemáticas narrativas generales permanecen desactivadas.

Las poses de vuelo son aditivas sobre el esqueleto original: despegue, impulso, vuelo, planeo, caída y absorción del aterrizaje, con propulsión en las botas. No modifican la cápsula ni las animaciones de los mundos anteriores.

## Validación ejecutada

- Agua: **15/15**, cero errores de motor. Comprueba los tres niveles: ausencia de suelo invisible, daño de un corazón, rescate, ausencia de derrota por vacío y apoyo físico de las botas. Son escenarios preparados, no una partida completa.
- Mundo 4 lógico: **156/156**, cero errores de motor. Incluye fases, modos, enemigos adicionales, reciclaje, guardado y 100 % lógico de restauración. No certifica habilidad del jugador ni acceso físico a cada blanco.
- Vistas de los tres niveles del Mundo 4: carga gráfica sin errores y capturas generales y de jugador. Las capturas preceden algunos retoques posteriores y deben renovarse para la entrega final.
- La partida instrumental por controles está en depuración. Los intentos registrados **no alcanzaron la salida**: no se declaran aprobados. Permitieron corregir residuos superpuestos, conversión de coordenadas del verificador y guía de recarga con poca criogenia. Se mantienen los ataques activos y los recursos normales.

## Verificaciones aún pendientes

Completar las partidas por controles en los seis niveles; repetir los blancos físicos con la nueva distribución; validar vuelo, poses y derrota por vacío en los tres niveles aéreos; ejecutar regresión; revisar las seis escenas en el editor; renovar comparaciones visuales y grabar los jefes. Medir rendimiento sostenido en el equipo de referencia. Las muestras breves y el coste adicional del navegador de pruebas no certifican 30/60 FPS sostenidos.

La aceptación artística y las partidas humanas completas siguen pendientes. Este documento registra trabajo en curso y no sustituye la entrega final ni declara aprobados los criterios que todavía no se han probado.

## Decisiones y autorización

La creación de los assets adicionales está autorizada por la corrección definitiva y reemplaza la restricción anterior que los excluía. Se conservan las fuentes originales. No se han identificado decisiones de diseño que requieran aprobación adicional; publicar, crear PR o fusionar sigue reservado a autorización expresa.
