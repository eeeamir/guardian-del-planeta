# Revisión de integridad — Guardián del Planeta

## Correcciones realizadas

- **Introducción C01:** el archivo `Cinematicas/C01.ogv` era en realidad MP4 (H.264/AAC). Se convirtió a Ogg Theora/Vorbis, 960 × 540, 24 fps, con la duración original de 66 segundos y audio. Se conserva su UID y la ruta usada por Godot. El reproductor procesa durante la pausa de la escena; se prioriza el video en el área desplazable y se retira el recuadro si falla. Se elimina la suspensión duplicada de la música.
- **Rutas de banners:** se ajustaron las mayúsculas a los archivos existentes (`mundo3.png`, `opciones.png`, `seleccion de mundos.png`). Esto evita fallos en sistemas de archivos sensibles a mayúsculas.
- **Importación 3D:** se recuperaron exactamente los dos scripts y sus UID de la copia anterior `guardian-del-planeta(20261208-154109).zip`, sin restaurar el resto de Tools. `Tools/Definitiva/importar_kit.gd` lo utilizan 23 archivos `.import`; `Tools/Optimizacion/importar_modelo.gd` lo utilizan 18. Ambos mantienen la preparación de materiales y geometrías de los modelos. Los scripts de Render que requieren ya estaban presentes.

## Verificación estática

- 3,177 apariciones de rutas literales `res://` verificadas en scripts, escenas, recursos, configuración, JSON e importaciones (excluyendo caché generada, rutas dinámicas y patrones de exportación): ninguna inexistente.
- 15 rutas de nivel del catálogo, 32 entradas de contenido, láminas e iconos del catálogo, fondos y 5 imágenes de cierre comprobados.
- 602 UID registrados; no se detectaron duplicados ni UID sin recurso en las referencias revisadas.
- FFprobe confirmó contenedor Ogg, video Theora y audio Vorbis, duración 66 segundos.
- Se preservaron los cambios actuales del proyecto; no se restauraron los cuatro SVG antiguos de Mundo 2 porque no aparecen referencias a su carpeta en los recursos de ejecución actuales.

## Qué conservar y qué se puede omitir

Conservar `Assets`, `Audio`, `Cinematicas`, `Img`, `Scenes`, `Scripts`, `project.godot`, archivos `.import` y `.uid`, y los dos scripts recuperados en `Tools`. Mantener `export_presets.cfg` para exportar.

`.godot` es caché regenerable; no se incluye. `Docs`, `Art`, `Tests` y otras herramientas de generación no son necesarias para ejecutar la versión actual según las referencias revisadas; conviene guardarlas aparte para documentación, pruebas o futuras modificaciones. `C01_subtitulos.json` existe, pero está vacío: no hay transcripción sincronizada, por lo que no se agregaron subtítulos inventados.

## Alcance y prueba recomendada

No se dispone del ejecutable de Godot 4.7 en este entorno; no se ejecutaron pruebas de jugabilidad ni reimportación real. La revisión es estática y multimedia, no una certificación de que todos los errores de ejecución hayan desaparecido. Extraer el ZIP a una carpeta nueva, importar `project.godot` con la versión de Godot del proyecto y dejar que regenere `.godot`. Probar Nueva partida, Historia > El origen del Guardián, Omitir, Escape y la carga de los 15 niveles. Se recomienda conservar una copia del proyecto anterior antes de reemplazarlo.
