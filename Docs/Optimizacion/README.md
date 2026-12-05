# Optimización de los assets de los mundos 2–5

Base: `43d4972afb20526ad1351dc2ada39896101a6c70`, rama remota `integracion/juego-completo`. Trabajo en `optimizacion/assets-mundos-2-5`, en worktree independiente. La fase 10 (cinemáticas y tutoriales) queda excluida por instrucción del usuario.

Los originales permanecen recuperables individualmente desde el commit base. `BASE_Y_RESPALDO.json` registra los hashes de los archivos versionados y los maestros externos de Blender; no se guardan modificaciones en esos maestros. Mundo 1 se utiliza solamente como referencia.

Herramientas comprobadas: Blender 3.6.23 y Godot 4.7.2, Compatibility. La automatización importa los FBX oficiales, intenta Collapse desde el ratio de categoría y aumenta el ratio cuando falla la conservación de forma. En piezas con varios materiales usa Decimate Planar a 0.1 grados con fronteras de material, UV y normales protegidas: Collapse no respeta esos delimitadores. Las piezas con 24 triángulos o menos se conservan; también se protegen rigs, pesos, shape keys, animaciones y modificadores. Se conservan los materiales nativos y los archivos de importación originales.

Cada pieza reducida debe mantener todos sus materiales, los límites dentro del 0.5 % de su diagonal y una distancia bidireccional de muestras a la superficie inferior al 1.2 % de su diagonal. Estas comprobaciones geométricas son filtros técnicos; no equivalen a aprobación artística. Shade Flat se aplica a las piezas reducidas; las piezas conservadas mantienen sus normales originales.

La consolidación se limita a hojas estáticas con el mismo padre en vegetación, edificios, terrenos, pisos modulares y decoración. Se excluyen nombres referenciados por escenas o scripts y recursos con nombres que indican movimiento o activación. Enemigos, fauna, máquinas funcionales, contaminación y obstáculos conservan sus piezas y pivotes. Cada exportación se reimporta en Blender y se comprueban materiales, dimensiones, nombres, padres y matrices; un fallo conserva el FBX original.

## Repetir

Los scripts aceptan rutas explícitas. Ejecutar desde la raíz del proyecto, con una copia original intacta en `../guardian-optimizacion-base`:

```powershell
& 'C:/Program Files/Blender Foundation/Blender 3.6/blender.exe' --background --disable-autoexec --python Docs/Optimizacion/Herramientas/optimizar_assets.py -- audit . ../guardian-optimizacion-base
# Inspeccionar inventario, luego ejecutar piloto:
& 'C:/Program Files/Blender Foundation/Blender 3.6/blender.exe' --background --disable-autoexec --python Docs/Optimizacion/Herramientas/optimizar_assets.py -- pilot . ../guardian-optimizacion-base
# Revisar comparaciones antes de procesar la biblioteca:
& 'C:/Program Files/Blender Foundation/Blender 3.6/blender.exe' --background --disable-autoexec --python Docs/Optimizacion/Herramientas/optimizar_assets.py -- all . ../guardian-optimizacion-base
python Docs/Optimizacion/Herramientas/ejecutar_godot.py . ../Optimizacion_Trabajo/final import
python Docs/Optimizacion/Herramientas/ejecutar_godot.py . ../Optimizacion_Trabajo/final snapshot
python Docs/Optimizacion/Herramientas/ejecutar_pruebas.py . ../Optimizacion_Trabajo/qa_final
```

Las pruebas usan perfiles temporales de Godot. Las QA de los mundos 2, 4 y 5 exigen además un nombre especial de proyecto: el ejecutor lo cambia temporalmente y lo restaura en `finally`. No ejecutar las pruebas directamente sobre el perfil personal. Los scripts del Mundo 3 se construyen temporalmente a partir de las herramientas existentes; sus capturas se redirigen al directorio de pruebas.

Las mediciones de rendimiento usan dos repeticiones de 45 fotogramas de calentamiento y 90 muestras por nivel, 1280×720, sin VSync. Representan la vista inicial del nivel, no recorridos completos ni FPS garantizados. No se deben ejecutar en paralelo con otras pruebas o renders.

## Recuperación individual

Para recuperar un modelo, extraer su FBX desde el commit base mediante Git y reimportarlo en Godot. Las rutas y los materiales `.tres` siguen siendo los oficiales. No copiar la caché `.godot` entre versiones ni publicarla.
