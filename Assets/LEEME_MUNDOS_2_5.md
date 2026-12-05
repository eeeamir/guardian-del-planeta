# Bibliotecas visuales de los mundos 2–5

Modelos FBX independientes, exportados con Blender 3.6.23 y comprobados con Godot 4.7.2, renderizador Compatibility. Procedencia y clasificación en TRAZABILIDAD_MUNDOS_2_5.md.

Cada FBX representa un componente completo. La raíz de catálogo se exportó al origen, conservando posiciones relativas y pivotes. Unidades: metros. Y arriba en Godot; el frente -Y de autoría se corresponde con +Z. Instanciar el PackedScene y colocar su raíz; mantener sus partes internas para futuras animaciones.

Conservar juntos los FBX, sus .import y Materiales/*.tres. Los materiales nativos trasladan los valores de Blender (RGB, rugosidad, metalicidad, alfa y emisión) porque el importador FBX no conserva todos esos parámetros automáticamente. Las rutas son relativas al proyecto.

No hay rigs, acciones, animaciones nuevas, lógica, colisiones de juego o niveles nuevos. Las colisiones deberán diseñarse en la fase de niveles. Los enemigos y varias máquinas contienen piezas articulables independientes para animación posterior.

Los modelos oficiales se optimizaron con reducción conservadora de geometría y consolidación de hojas estáticas no referenciadas. Se mantienen las piezas articulables, los pivotes y las jerarquías funcionales de enemigos, fauna y máquinas. Las fronteras de material y los patrones de color se protegen mediante simplificación planar cuando corresponde. Resultados, excepciones, comparaciones y pruebas en [Docs/Optimizacion](../Docs/Optimizacion/ESTADO_PARCIAL.md). Los LOD y shadow meshes generados por el motor son cachés de importación y no se incluyen en Git.

Los pendientes artísticos permanecen fuera del repositorio: M2 O13/O14/O15; M3 O18; M4 O17; M5 N15/O18/O19. Los originales y maestros de Blender se conservan en la entrega artística externa. Mundo 1, escenas y scripts existentes no fueron modificados.

| Mundo | Componentes incorporados |
|---|---:|
| 2 | 65 |
| 3 | 71 |
| 4 | 72 |
| 5 | 73 |
