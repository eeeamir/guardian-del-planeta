# Revisión Mundo 2 — suelo, Talador y rejugabilidad

Base: guardian-del-planeta(6).zip.

- C05 tenía código C02. Corregido en escena y en la lista del sector. El registro de objetivos asigna códigos únicos deterministas ante futuros duplicados o códigos vacíos, emitiendo una advertencia en vez de detener la escena.
- Se ajustó la cápsula y el origen visual del Guardián forestal a los del nivel 1 del Mundo 1, y se hornean las colisiones del terreno remodelado en coordenadas globales. Se mantiene el suelo de respaldo.
- Talador: 3 impactos, frecuencia de patrulla 1.65 frente a 0.65, sierras cada 2.8 s, sigue activo hasta recibir el tercer impacto. Cae, se encoge y desaparece; el nodo lógico permanece para preservar el progreso. Suelta tres metales (dos tapas y una lata). Los IDs de los residuos evitan duplicados al restaurar, y el total de reciclaje se adapta. Guardados antiguos de taladores completos migran de estado 2 a 3.
- Dispensador: se interpretó «como en el Mundo 1» como costo de 3 nitrógenos y sin cooldown. El semillero sigue gratis. La baliza sigue recargando todo; la guía dirige a la baliza si falta nitrógeno. Clasificar residuos nuevos en Mundo 2 otorga un nitrógeno por unidad. La estación de reciclaje del nivel 1 no sustituye al dispensador.
- Se reutiliza el desvanecimiento del Mundo 1 para árboles, vallas y elementos funcionales del mapa remodelado; los límites físicos y terreno no se desvanecen.

## Verificación
Se verificaron estáticamente los 34 códigos de objetivos de los tres niveles forestales y las referencias de dependencias/sectores. Se actualizaron las pruebas QA de vida, recarga, ID, cápsula y materiales. No se dispone de Godot ejecutable en el entorno; se requiere probar visualmente el contacto con suelo, las transparencias y el combate y ejecutar las pruebas QA en Godot.
