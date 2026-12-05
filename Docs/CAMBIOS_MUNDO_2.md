# Integración del Mundo 2 — El bosque en peligro

## Cambios
- Retiradas las referencias al gestor de cinemáticas eliminado: autoload, menú, HUD y filtros de exportación. Los niveles inician directamente sin pantalla «¡A restaurar!». Se conservan el HUD contextual, los objetivos, la ayuda de controles y las animaciones de combate y derrota del Rey Basurón.
- Al registrar la derrota del Rey Basurón, la pantalla de victoria ofrece «Ir al Mundo 2». El desbloqueo se basa en la victoria persistente del nivel 1-3, no en la XP. Los niveles del bosque se desbloquean de manera sucesiva.
- El menú forestal usa el mismo diseño de tarjetas del Mundo 1 y las imágenes ya disponibles del Mundo 2, con paleta verde, medallas, restauración y opción de continuar desde la baliza o comenzar de nuevo.
- Se sustituyeron los modelos provisionales de taladores, máquinas incendiarias y Tronchador por los FBX proporcionados. Los módulos de corte y de incendio reutilizan Talador y Máquina Incendiaria; el núcleo utiliza N39_Generador_energia. Se conservaron las fases, dependencias, colisiones de juego, recompensas y señales. Se mantienen mallas simples para efectos de ataque, partículas, escudo y colisiones invisibles: son elementos funcionales, no enemigos provisionales.
- Se actualizó la prueba aislada de Mundo 2 para comprobar el bloqueo inicial, la persistencia y el inicio directo.

## Comprobación realizada
Revisión estática de 165 archivos de escenas, scripts y configuración, con 941 referencias de recursos comprobadas y sin rutas faltantes detectadas. También se revisaron las declaraciones ExtResource/SubResource, los enlaces del selector y la ausencia de referencias al gestor de cinemáticas. No se ejecutó el motor Godot en este entorno: el ajuste visual de los FBX, las colisiones y el recorrido completo deben validarse en el editor.

## Prueba manual sugerida
1. Abrir `project.godot` en la versión compatible indicada por el proyecto (4.7), importar los recursos y pulsar F5. Comprobar que Jugar abre el selector directamente.
2. Con una partida nueva, comprobar que el Mundo 2 está bloqueado. Completar el Mundo 1 hasta derrotar al Rey Basurón.
3. En la victoria, pulsar «Ir al Mundo 2». Comprobar que solamente el primer nivel del bosque está habilitado.
4. Completar los niveles del bosque en orden, comprobar el guardado y reiniciar el juego para verificar la persistencia.
5. Revisar la escala, orientación, materiales y colisiones de los tres nuevos FBX, incluidos los módulos del jefe. Para desarrollo directo se puede abrir cada escena del Mundo 2 con F6; el bloqueo corresponde al flujo normal desde los menús.

El ZIP completo contiene el proyecto de trabajo sin el historial `.git` ni la caché `.godot`. El ZIP de cambios contiene exclusivamente los archivos añadidos o modificados respecto al ZIP recibido, para copiar sobre el repositorio existente sin sustituir su historial. Las cinemáticas ya estaban ausentes del ZIP original y no se añaden de nuevo.
