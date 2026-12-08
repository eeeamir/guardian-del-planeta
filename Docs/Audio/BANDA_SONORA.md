# Banda sonora original — Mundos 1 a 3

Seis piezas instrumentales sintetizadas, OGG Vorbis estéreo 32 kHz, diseñadas para repetirse. No contienen audio de la pista comercial facilitada como referencia. Los niveles 1 y 2 de cada mundo comparten su tema de exploración. El nivel 3 comienza con el mismo tema y cambia al tema de jefe al comenzar su presentación; la baliza restaurada en combate inicia directamente con ese tema cuando `presentado` está activo.

| Mundo | Exploración | Jefe | BPM (exploración / jefe) |
|---|---|---|---|
| 1 | Día solar | Rey Basurón | 90 / 132 |
| 2 | Raíces heridas | Tronchador | 99 / 144 |
| 3 | Ciudad sin cielo | Señor Smog | 108 / 150 |

El volumen se mantiene en el bus Musica (-10 dB por reproductor); las opciones existentes controlan ese bus. Las escenas de menú, los efectos y los mundos 4 y 5 no se modificaron. El reproductor pertenece al nivel, por lo que se libera al cambiar de escena. El cambio de tema tiene una salida y entrada progresivas (0,45 y 0,65 s). La música se compuso mediante síntesis y banco de instrumentos General MIDI; no son grabaciones reales. El script generador se incluye como referencia reproducible (Linux, FluidSynth, NumPy, FFmpeg y banco GM). No es necesario ejecutarlo para usar el juego.

## Verificación en Godot
1. Importar el proyecto y esperar que Godot importe los seis OGG.
2. Abrir y probar los nueve niveles de los tres mundos.
3. En cada nivel de jefe, comprobar que la música cambia al presentar al jefe y que al cargar una baliza en combate se inicia su tema.
4. Cambiar el volumen de música a cero y volver a subirlo; los efectos conservan su control separado.
5. Volver al menú y cambiar de nivel; comprobar que no hay pistas superpuestas.
6. Dejar reproducir cada pista hasta el final y verificar el bucle.

Se verificaron estáticamente las rutas de escenas y la decodificación de los OGG. No se ejecutó Godot en el entorno de generación, por lo que estas pruebas de juego quedan pendientes.
