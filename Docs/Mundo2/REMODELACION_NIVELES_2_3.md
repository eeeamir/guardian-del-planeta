# Remodelación M2 — niveles 2 y 3

Base 93222093c4451dc8536d98b40056a10c7a972e0a. Edición remota mediante GitHub; pendiente abrir Godot, revisión artística y partida manual. No se certifica compilación ni FPS.

## Diseño
- 2-2: entrada forestal, corredor de respuesta al fuego, cortafuegos central y recuperación de parcelas; desvío elevado opcional. Se conservan los nueve objetivos y sus dependencias; se redistribuyen recargas, coleccionables y amenazas. Tres sectores visuales.
- 2-3: acceso de repaso, corredor industrial, arena abierta con maquinaria oficial Tronchador, tres fases y salida de recuperación. Se conservan 15 objetivos, fases 0–3 y dependencias del núcleo. Se conserva mirador opcional.
- Ambos: cielo de M2-1, iluminación, vallas oficiales, límites físicos altos en los cuatro lados, composición diferenciada de árboles, suelo, senderos y restos; se quitan duplicados de exhibición. Las posiciones están escritas en escenas y son editables. Se reutiliza el ajuste @tool existente; los sectores y pasarelas siguen construyendo sus representaciones por script, no se afirma que toda la geometría esté horneada.
- Se mantienen los recargadores iniciales y se añaden reservas gratuitas con 8 s de espera (decisión de diseño para evitar bloqueo por falta de nitrógeno). Revisar balance en local.
- Talador: 3 impactos, 2.2 m de radio, 1.2 s de aviso, 2.2 s intervalo, alcance 16 m; proyectil existente 16 m/s, 3 residuos. Máquinas restantes reutilizan destrucción animada y conservan la lógica de fases. Sin cambios en FBX ni cinemáticas.
- Se extiende cálculo de restauración por objetivos, EcoDatos y reciclaje, flecha y estado por intento a los tres niveles forestales. La salida se habilita con los obligatorios; los secundarios permiten buscar el 100%. Balizas usan la lógica compartida de un solo uso; el jefe conserva el autoguardado por fase.

## QA local obligatoria
1. Descargar integracion/juego-completo, abrir Godot Compatibility y esperar importación. Hacer copia con guardados aislados. Verificar consola y que los cinco mundos existentes no sufran regresión.
2. F6 2-2 y 2-3; después entrar desde selector normal. Revisar encuadre, composición, tamaño real de FBX, cielo, sol, vallas, terreno, posición pies, partículas botas, cámara y transparencia con colisión conservada. Ajustar posiciones/escala en editor si procede.
3. 2-2: F01→I01; F02/F03→I02; C01 y P01/P02; P03 sobre pasarela, reciclaje, tres EcoDatos, 100%, salida y transición. Probar reencendido, esquivar sierra, destruir maquinaria y recoger metal. Verificar que reserva gratuita y estaciones no bloquean objetivos.
4. 2-3: P00/C00; J01/J02/B01/B02; F01/F02/L01/L02; P01/P02/P03→N01. Probar núcleo antes de tiempo; P04 opcional en mirador, reciclaje, EcoDatos y 100%, salida. Derrota y reanudación en cada fase. Validar tamaño y alcance del jefe, escudo y animación de módulos; carcasa mantiene representación oficial estática, animación articulada específica del jefe aún pendiente de revisión local.
5. En ambos, activar cada baliza con E, repetir interacción (debe quedar bloqueada); probar nueva partida, reaparición, monedas y EcoDatos sin IDs duplicados y sin duplicar recompensas persistentes. Probar guía con herramientas vacías y reciclaje con inventario lleno. Comparar con M2-1 y medir rendimiento real si procede.
6. Cinemáticas continúan desactivadas conforme a base. No eliminar recursos. No publicar main antes de aprobación.
