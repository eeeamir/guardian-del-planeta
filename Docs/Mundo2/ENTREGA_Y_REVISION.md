# Mundo 2 — candidato para revisión de Edgar y QA de Abdiel
Base: 65f1160a1a7ae89429b5c6a3acdcb986f0c7f31c. Rama trabajo/m2-daniel. Edgar conserva su rama sin cambios publicados; su trabajo local no está disponible. No se ha recuperado ni sustituido. Antes de integrar, comparar sus escenas y commits locales.

## Acceso
Abrir el proyecto Godot 4.7.2 con Compatibility, importar recursos. Abrir Scenes/Mundo2/seleccion_bosque_desarrollo.tscn y pulsar F6. También F6 en cada nivel. Q o botones para Limpieza y riego, Sembrador; clic izquierdo apunta y acciona el modo; E interactúa; WASD/flechas, Mayús, Espacio, Esc permanecen del Guardián original. Usar copia y perfil aislados: el selector guarda con Progreso existente. No usar F5 como prueba de acceso al bosque: mapa y fabricación global siguen diferidos.

## Contenido y parámetros de diseño propuestos
| Nivel | Obligatorios | Opcionales |
|---|---|---|
| Raíces en peligro | 4 plantaciones (sembrar y regar), 2 cortadoras (enfriar y desactivar con agua) | 1 plantación, 3 EcoDatos, materiales |
| Incendios en la arboleda | 3 incendios, 2 incendiarias y 1 cortadora, 2 plantaciones | 1 plantación, 3 EcoDatos, materiales |
| Tronchador | repaso inicial (plantación y cortadora); fase 1: 2 árboles y 2 brazos; fase 2: 2 incendios y 2 lanzadores; fase 3: 3 plantaciones y núcleo | 1 plantación, 3 EcoDatos, materiales |

GDD §§3.1.3, 3.2, 4.2–4.5, 5.3–5.6, 6.3–6.4, 7.2, 9.5–9.6 y 10.2. Valores y posiciones no fijados por GDD: propuestas ajustables. XP forestal 15 por objetivo obligatorio, 10 opcional; coste usa controlador existente. Balizas y estaciones recargan; recursos y XP persistentes reutilizan Progreso. La fase 1 de Tronchador permite recuperar árboles dañados; la fase 2 exige apagar antes de enfriar y desactivar con agua; la fase 3 protege el núcleo mediante dependencias. Se guarda al entrar a cada fase. No incluye banco tecnológico ni desbloqueo definitivo del mundo.

## Edición de escenarios
Cada objetivo es nodo editable con codigo único, tipo, fase, opcional, dependencias y amplitud_patrulla. Decoración tiene FBX y dimensiones exportadas. Los modelos aprobados se usan con visual_ajustable.gd. Colisiones simples. O13/O14/O15 ausentes del remoto: maquinaria y carcasa de Tronchador provisionales, sin aprobación artística. Ajustar proporciones, cámara, terreno, sonido, animaciones y rutas mediante pruebas visuales; no modificar maestros Blender. No tocar archivos compartidos ni ramas M3.

## Validación
Pruebas automatizadas Tests/Mundo2/qa_bosque.tscn: reglas, carga, objetivos y victoria, restauración de fases y XP. No ejecutadas en Godot en este entorno. No equivalen a una partida manual. Para evitar borrar partidas, usar copia local temporal y cambiar SOLO el nombre de aplicación a Guardian M2 QA <identificador> en el project.godot de esa copia. Nunca publicar ese cambio. Importar y ejecutar la escena de pruebas en headless. Registrar logs y código de salida. Verificar compilación, controles reales, disparo, colisiones, navegación, recuperación, recursos, salida y tres niveles M1; revisar legibilidad, duración y dificultad. No fusionar hasta corregir errores y obtener validación independiente.

## Revisión de Edgar
1. Respaldar proyecto local. Comparar trabajo previo sin reset ni force push.
2. Revisar y probar los tres niveles desde inicio a victoria, incluidas derrotas en cada fase.
3. Proponer mejoras de escenario y modelos provisionales. No asumir que las cantidades son definitivas.
4. Abdiel ejecuta manual QA M2-01 a M2-17 y regresión M1. Entregar SHA, vídeo y reporte.
5. PR hacia desarrollo/mundo-2; sin merge a main ni integración hasta autorización y pruebas.


## Ampliación para entrega funcional
Escenarios ampliados con sectores restaurables, plataformas y rampas, decoración FBX, delimitación de arena, escudo, señalización y ocho prefabs editables. Herramientas con iconos y guía contextual; aviso visual de ataques, partículas de fuego, corte recuperable y guardado repetible por baliza. Consultar PARAMETROS_Y_CROQUIS.md y PRUEBAS_EDGAR.md. Esta entrega cubre desarrollo de ambos integrantes, sin afirmar aprobación artística ni ejecución real. No hay cambios en sistemas comunes ni en ramas ajenas. Mantener PR borrador hasta QA.
