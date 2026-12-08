# Espacio de la introducción C01

El usuario confirmó que el tráiler sigue en producción. No se reutilizaron los antiguos videos. Nueva partida muestra una tarjeta que permite comenzar inmediatamente.

Destino técnico previsto: `res://Cinematicas/C01.ogv` (video Theora compatible con Godot). No existe aún: incorporar solamente el montaje del origen, sin publicidad ni acontecimientos posteriores. Subtítulos nativos en `C01_subtitulos.json`: lista de objetos con `inicio`, `fin` (segundos) y `texto`.

El reproductor se crea bajo demanda, permite omitir, respeta la opción de subtítulos y suspende la música de la escena mientras se reproduce. La validación de video, audio y subtítulos reales queda pendiente de recibir el montaje final.
