# Cierre de tutoriales y C01

Fecha: 8 de diciembre de 2026 (Panamá). Rama exclusiva: `integracion/juego-completo`.

Base sincronizada por avance rápido: `d68a0`, conservando la banda sonora reciente. No se crearon ramas, merges ni PR. Se preservaron `Assets.zip` y las capturas locales de jefes existentes.

## Resultado

| Componente | Estado | Resultado |
|---|---|---|
| TG01–TG10 y TE01–TE16 | IMPLEMENTADO, PENDIENTE DE REVISIÓN VISUAL | Las 26 láminas WebP aportadas se muestran completas, sin deformación ni títulos antiguos superpuestos. |
| Navegación de tutoriales | IMPLEMENTADO | Anterior, Siguiente, Instrucciones/Ver lámina, Entendido, Omitir y Volver/Cerrar; foco inicial habilitado, teclado y ratón. |
| Manual | IMPLEMENTADO, PENDIENTE DE REVISIÓN VISUAL | Tarjetas con miniaturas, categorías General/Mundos/Historia, identificación de mundo y regreso a la categoría consultada. Conserva desbloqueos y pausa. |
| C01 | IMPLEMENTADO, PENDIENTE DE REVISIÓN VISUAL | Se integra el montaje completo de 66 segundos, por confirmación del usuario, con el único reproductor existente. Omisión, término natural, recuperación ante fallo y restauración de música/pausa. |
| Pantallas relacionadas | IMPLEMENTADO, PENDIENTE DE REVISIÓN VISUAL | Tipografía Fredoka, títulos jerarquizados, contraste, botones turquesa/verde y foco dorado compartidos por capítulos, carga, final, créditos y opciones. El menú conserva su arte y estilos aprobados. |
| Subtítulos | PARCIAL | Compatibilidad y opción conservadas. No se aportó una transcripción/pista sincronizada; `C01_subtitulos.json` sigue vacío. No se inventó texto del audio. |

Las láminas contienen texto rasterizado; el botón **Instrucciones** ofrece el mismo contenido en texto nativo ampliable. La franja inferior reservada de la lámina mantiene sus botones fuera de las explicaciones. TE16 utiliza una sola composición; ya no apila SOL02–SOL04.

## Recursos y rutas

- Fuente: `Tutoriales_Guardian_Completos.zip`. Producción: `Assets/UI/Tutoriales/{TG01…TG10,TE01…TE16}.webp`; miniaturas en `mini/`. Láminas: **3 632 678 bytes**; miniaturas: **221 162 bytes**. No se incorporaron PNG ni galerías del ZIP al juego.
- Fuente: `Guardian_del_Planeta_Trailer_Oficial.mp4`. Producción: `Cinematicas/C01.ogv`, Theora/Vorbis, 1280 × 720, montaje completo y audio conservado. Peso final: **21 223 403 bytes** (original MP4: 37 355 098 bytes). El MP4 original y el conversor permanecen fuera de producción.
- Catálogo: `Cinematicas/contenido_guardian.json`. Procedencia y hashes de los adjuntos: `Docs/CierreTutorialesC01/RECURSOS.json`.
- Capturas de revisión y registros: carpeta externa `Cierre_Tutoriales_C01` junto a los proyectos. La selección de evidencia entregada se conserva también en `Docs/CierreTutorialesC01`.

## Fidelidad y ajustes

Se contrastaron textos y teclas con InputMap y los controladores existentes: carrera/resistencia, salto/doble salto/frenado con energía, limpiador, filtros, clasificación 1–5, botas automáticas, Red marina frente a E en tierra, vuelo por plataforma con coste de 30 de energía y combinaciones de Solaris.

Las seis placas del Rey Basurón, módulos de Tronchador, nubes/generadores/torres/núcleo de Smog y fases marinas/atmosféricas conservan su funcionamiento. No se cambiaron enemigos, dificultad ni mecánicas. TG09 incorpora una aclaración nativa: en mundos 4 y 5 la baliza guarda y los recursos se recuperan en suministros. Se eliminaron controles Q innecesarios de las instrucciones del Mundo 1.

Se corrigió el límite vacío del bucle WAV del menú para poder restaurar su música tras C01. El video usa un contenedor 16:9; una primera conversión con artefactos fue descartada y sustituida antes de la entrega.

## Comprobaciones puntuales

Se ejecutó únicamente `qa_tutoriales_c01`: 26 cargas de láminas y comprobación de franja segura, botones, foco, vista accesible, pausa, persistencia, reproducción/omisión/finalización y fallo de video. No se abrieron niveles ni se repitieron suites globales o benchmarks.

El primer pase registró 65/66, con el caso de audio pendiente. Tras corregirlo se repitió solamente el caso de audio/video. El archivo definitivo pasó decodificación completa sin errores y **4/4** comprobaciones focalizadas en Godot: ausencia de música simultánea, restauración de música, liberación/pausa y término natural de los 66 segundos. Se conservaron los registros iniciales y finales separados.

`git diff --check` sin errores. La revisión visual es técnica; no equivale a aprobación del equipo ni a aceptación de quince partidas. No se inició exportación web ni optimización global, fuera del alcance de esta etapa.

## Commits

Commit de implementación: `e272eb82251ad69312d1713375dc643d3e1de133` — `feat(ui): cerrar tutoriales ilustrados, video C01 y navegacion coherente`. El commit posterior contiene este informe y sus evidencias; su SHA final se informa en la entrega para evitar una referencia autorreferente.
