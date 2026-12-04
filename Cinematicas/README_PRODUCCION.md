# Producción audiovisual

Los MP4 H.264/AAC y los SRT se generan en `Cinematicas/Exportados/`. Los MP4 se conservan localmente; las imágenes, voces, efectos y scripts permiten reproducir y regenerar las secuencias. El informe final distingue exportación técnica, contenido con arte provisional e integración disponible en la campaña.

## Herramientas

Godot 4.7.2 Compatibility, Python 3, FFmpeg y ffprobe en PATH. No se usa Blender. Para regenerar la voz neuronal local:

```powershell
python -m pip install -r Cinematicas/requirements.txt
python Cinematicas/descargar_voz.py
python Cinematicas/producir_audio.py
```

El narrador es `es_MX-ald-medium`, de Piper. Su ficha declara Unlicense para el conjunto de voz y CC0 para la voz base. Procedencia, licencia y hashes están en `Evidencias/modelo_voz.json` y `Evidencias/LICENCIA_VOZ.txt`. No se necesita una cuenta de síntesis en la nube. Los nombres propios se conservan correctamente en los subtítulos; únicamente la locución separa fonéticamente “eco bláster”.

## Capturas oficiales

Consultar `Evidencias/ramas.json` para los commits exactos utilizados. Crear worktrees **detached** `../Cinematicas_Fuentes/M1` a `M5` con los commits de esa matriz. M1 usa la base de esta rama; M2, `trabajo/m2-daniel`; M3, `trabajo/m3-ismael`; M4, `trabajo/m4-daniel`; M5, `trabajo/m5-daniel`. No mezclar esas ramas en la campaña.

```powershell
$GodotProduccion = 'C:\Users\allan\OneDrive\Documents\GODOT\Godot_v4.7.2-stable_mono_win64_console.exe'
python Cinematicas/preparar_fuentes.py --godot $GodotProduccion --worlds 1 2 3 4 5
python Cinematicas/plan_capturas.py
foreach ($MundoProduccion in 1..5) {
    python Cinematicas/capturar.py --godot $GodotProduccion --world $MundoProduccion
    if ($LASTEXITCODE -ne 0) { throw 'Revisar el registro de captura' }
}
python Cinematicas/tratar_capturas.py
python Cinematicas/hojas_contacto.py
```

La preparación cambia solamente el nombre de aplicación **en los worktrees**, a `Guardian M<N> QA Captura`, para usar guardados separados. La captura se niega a operar sobre el directorio de guardado habitual. Se necesita una ventana gráfica: `--headless` no produce las imágenes de entrega. Un SubViewport obtiene 1920 × 1080 sin depender del tamaño físico de la pantalla. El movimiento del video se realiza después sobre esas imágenes estáticas.

Cada toma tiene intención, escena, acciones y commit en el plan y en los registros de captura. Los tutoriales usan el HUD y los métodos del juego. Movimiento, carrera y saltos usan acciones de entrada; varias operaciones de herramientas, restauración y fases se preparan mediante las API reales, como pruebas controladas. Esto no constituye una partida manual completa. El tratamiento aplica contraste y líneas de tinta sobre capturas narrativas; conserva el HUD de los tutoriales. `--force` vuelve a capturar una secuencia completa para mantener la dependencia antes/acción/resultado.

## Montaje y verificación

```powershell
python Cinematicas/render_videos.py --check
python Cinematicas/render_videos.py --id C01
python Cinematicas/render_videos.py --encoder auto
python Cinematicas/verificar_produccion.py --decode
```

El montaje conserva el aspecto de los personajes y todo el HUD, ajusta las viñetas a la duración real de la voz, incrusta subtítulos y escribe SRT independientes. La voz comienza a los 0,3 s y los efectos a los 0,5 s. La música oficial se mezcla a bajo nivel y continúa durante cada video, sin reiniciarse entre viñetas. `auto` comprueba Intel Quick Sync y usa libx264 si no está disponible. Los recibos de exportación incluyen hashes y evitan renderizados repetidos. `--draft` permite audio pendiente, añade una marca visible y nunca permite imágenes ausentes; no debe usarse para una entrega final.

`python Cinematicas/mezclar_audio_continuo.py` permite actualizar la mezcla de MP4 ya existentes conservando los paquetes H.264 (SHA-256 comprobado), sin recodificar la imagen. Después se debe ejecutar nuevamente la QA completa.

## Reproductor y campaña

`Cinematicas` es un autoload que presenta el reproductor PNG/WAV sobre una capa modal. Introduce C01 con Jugar, conserva la pausa anterior, registra secuencias vistas u omitidas en `user://audiovisual_guardian.cfg`, y permite repetirlas desde Ayuda. No modifica el archivo de progreso, XP, recursos, balizas o desbloqueos. La casilla de Ayuda permite desactivar tutoriales audiovisuales automáticos.

Los disparadores de M1 usan pasos y señales reales. Las transiciones requieren un resultado persistido y la pantalla de victoria. Las rutas de M2–M5 y el final de Solaris quedan preparadas para cuando esas escenas se integren en la campaña; este trabajo no desbloquea mundos ni integra sus ramas. Un recurso ausente no bloquea el juego. Los videos con modelos no definitivos se identifican en el catálogo y en la imagen exportada.

```powershell
& $GodotProduccion --headless --path . --editor --import
& $GodotProduccion --headless --path . --script res://Cinematicas/pruebas.gd
```

La prueba usa un archivo audiovisual temporal, comprueba el recorrido Jugar → C01 → mapa, pausa/continuar/omitir/repetición, y compara el progreso en memoria y en disco. Los resultados se guardan en `Evidencias/pruebas_reproductor.json`.

Los filtros de exportación incluyen los dos JSON necesarios y excluyen MP4, registros y herramientas de producción. Godot reproduce imágenes y WAV, sin depender de MP4 nativo, tanto en Windows como en Web.

## Exportación y prueba Web

La edición .NET del editor no exporta Web. Utilizar el editor **estándar** 4.7.2 y la plantilla oficial Web correspondiente. `preparar_web.py` verifica SHA-256 y extrae solamente la plantilla necesaria a una caché privada; no reemplaza las plantillas existentes del usuario.

```powershell
python Cinematicas/exportar_web.py --godot "$env:USERPROFILE/.cache/guardian-audiovisual/godot-standard/Godot_v4.7.2-stable_win64_console.exe"
python -m http.server 8767 --bind 127.0.0.1 --directory ../Cinematicas_Entrega_Web
```

El helper restaura el preset portable del proyecto después de exportar. El build local queda fuera del repositorio. En otra terminal, `python -i Cinematicas/probar_web.py` abre Chrome headless con perfil temporal propio y guarda capturas de prueba; no usa las pestañas del usuario. Los helpers `click`, `snapshot` y `close` permiten comprobar el canvas. Esta prueba requiere Chrome instalado y las dependencias de `requirements.txt`. Consultar `Evidencias/qa_web.json` para el recorrido realmente comprobado; no equivale a una regresión manual de toda la campaña.
