# Fredoka — identidad tipográfica

Se usa Fredoka como fuente base global (`gui/theme/custom_font`), además de las asignaciones explícitas en el tema compartido, las escenas y los elementos generados por GDScript. Se conservaron los modelos, las mecánicas y las imágenes de la versión recibida.

- Light: subtítulos de tamaño suficiente.
- Regular: descripciones, ayuda, EcoDatos, notas y valores secundarios.
- Medium: HUD, indicadores de recursos y rótulos en el escenario.
- SemiBold: botones, instrucciones y avisos.
- Bold: títulos, nombres de mundos, niveles y jefes.

Ajustes de legibilidad: panel de recursos ampliado a 344 px de ancho en el viewport base; columnas de munición alineadas, espacio reservado para el botón de siguiente nivel, ajuste de línea para títulos variables y scroll vertical para listas de objetivos de pausa. Los textos de las imágenes y logotipos se mantienen sin modificaciones; los símbolos gráficos no incluidos en Fredoka pueden recurrir al fallback de glifos de Godot.

## Verificación

- 110 Label, 82 Label3D, 49 Button, 2 CheckButton y 1 OptionButton con referencia explícita a Fredoka en 39 escenas.
- 28 constructores de Label, Label3D y Button en scripts con asignación explícita.
- Comprobación de referencias tipográficas y de medidas de texto (FreeType/Pillow) para cajas fijas y controles críticos.
- Las cinco variantes originales incluyen las letras acentuadas, ñ y signos de apertura del español.

La verificación es estática: no se pudo ejecutar Godot en el entorno de edición. Al abrir el proyecto, permitir que importe las fuentes y revisar las interfaces en ejecución, especialmente en los niveles con listas largas de objetivos y mensajes dinámicos.

## Licencia

Las fuentes suministradas se conservan sin cambios. Su licencia OFL 1.1 está en `Assets/Fonts/Fredoka/OFL.txt`, verificada contra https://github.com/google/fonts/blob/main/ofl/fredoka/OFL.txt. El preset Web incluye este archivo. Conservar el aviso de copyright y la licencia al distribuir el videojuego.
