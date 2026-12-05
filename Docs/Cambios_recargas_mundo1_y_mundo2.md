# EcoBláster — recargas y Mundo 2
- HUD: Limpiador en Mundo 1 y 2; barra de semillas exclusiva del Mundo 2.
- Munición: el mismo EcoBláster dispara agua o semillas, con contadores independientes.
- Mundo 1: dispensadores con el FBX ya elegido, precio de 3 nitrógenos. Clasificar un residuo nuevo correctamente otorga 1 nitrógeno; se conservan las recargas de balizas/estaciones del flujo original.
- Mundo 2: dispensadores gratuitos con 8 s de espera; semilleros gratuitos con 4 semillas de capacidad. E interactúa. Balizas guardan y reciclaje clasifica sin sustituir la recarga.
- M2 N1: límites físicos continuos, suelo ampliado, colisiones de terreno FBX y tocones. IDs duplicados corregidos y reciclaje opcional recuperado.
- Talador: sierra giratoria, ataque cada 2.8 s, aviso de 0.75 s, 1 segmento de daño, 2 impactos de agua para desactivar; la sierra no sigue al jugador después del aviso.
- QA: se actualizó la suite existente M2 para validar la separación de recursos y cooldown. La revisión estática de rutas de recursos e IDs de objetivos pasó. No se ejecutó Godot en este entorno; validar escenas, colisiones y equilibrio en el editor antes de subir cambios.
