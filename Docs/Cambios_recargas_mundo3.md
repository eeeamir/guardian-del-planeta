# Centralización de recargas — Mundos 1, 2 y 3

- Mundo 3: el HUD agrupa LIMPIADOR, SEMILLAS y FILTRO en el panel de recursos. Se mantienen XP, nitrógeno, oxígeno y el indicador de cartucho. Semillas es una reserva de cuatro unidades; el modo Sembrador conserva la condición previa de desbloqueo. Q prioriza Limpieza y Purificador.
- El disparo común consulta el tipo de munición y consume exclusivamente el depósito correspondiente. El purificador consume filtro directamente, incluso con limpiador agotado, sin modificar la carga de agua. El smog sigue consumiendo filtro.
- Las máquinas de filtro mantienen sus reglas existentes: dispensador de pago y estación gratuita. No se agregan semilleros ni dispensadores de limpiador al Mundo 3. La limpieza con agua se conserva porque los saboteadores la requieren.
- E activa una baliza nueva una sola vez: recarga los depósitos disponibles al máximo y guarda el checkpoint. Una baliza activa ya no ofrece interacción ni recarga. Mundo 2 también recarga semillas. Al reanudar desde el checkpoint se mantiene la recuperación de munición prevista por el juego, pero la baliza sigue activa y bloqueada.
- Se actualizaron las verificaciones de Mundo 2 y la prueba de Mundo 3 nivel 1 (recarga repetida y purificador con limpiador vacío). No se ejecutaron en Godot porque el ejecutable no está disponible en el entorno.
