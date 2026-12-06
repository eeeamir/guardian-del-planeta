# Guardian del Planeta — Parámetros de aceptación de los mundos 4 y 5

**Destinatario:** Daniel y Codex  
**Alcance:** Mundo 4, niveles 1, 2 y 3; Mundo 5, niveles 1, 2 y 3.  
**Referencias:** mundos 1, 2 y 3 del proyecto, especialmente los mapas remodelados del Mundo 2, el Rey Basurón y el Tronchador.  
**Propósito:** implementar, pulir y validar los seis niveles con un estándar común de calidad visual, funcional y jugable.

## 0. Instrucciones de ejecución para Codex

Trabaja directamente sobre el repositorio del proyecto. No te limites a producir recomendaciones o documentación. Inspecciona las escenas, scripts, recursos y pruebas existentes antes de modificar archivos. Usa la versión más reciente de los mundos 1–3 como referencia de integración, no una copia antigua de sus sistemas.

- [ ] Preservar los cambios locales del equipo; revisar `git status`, rama y diferencias antes de editar. No sobrescribir trabajo ajeno ni ejecutar operaciones destructivas de Git.
- [ ] Leer `Docs/Mundo4/AUDITORIA_EDGAR.md` y `Docs/Mundo5/AUDITORIA_EDGAR.md`, los scripts y pruebas de ambos mundos.
- [ ] Examinar los mapas de referencia, las escenas de selección, HUD, cámara, proyectiles, estaciones, guardado y restauración de los mundos 1–3.
- [ ] Identificar las funcionalidades existentes y reutilizarlas antes de desarrollar nuevas versiones.
- [ ] Conservar las mecánicas y la temática de M4/M5 que ya estén implementadas; reconciliar sus contratos locales con los sistemas compartidos.
- [ ] Implementar por etapas: estructura del mapa y colisiones → orientación → sistemas compartidos → objetivos y enemigos → jefes → QA y regresión.
- [ ] Mantener los cambios acotados. No rediseñar los mundos 1–3 ni cambiar su balance como efecto secundario.
- [ ] Mantener desactivadas las cinemáticas narrativas mientras se pulen los niveles; conservar las minicinemáticas funcionales de presentación y derrota de los jefes.
- [ ] Usar los assets existentes y aprobados. Si falta un modelo definitivo, registrar el bloqueo; no declarar aprobada la dirección artística usando un sustituto provisional.
- [ ] No hacer merge ni publicar cambios sin autorización. No modificar partidas reales del equipo.

### Escenas de trabajo y referencias

| Mundo | Escenas a revisar |
|---|---|
| 4 | `Scenes/Mundo4/nivel_1_costa.tscn`, `nivel_2_amenazas.tscn`, `nivel_3_kraken.tscn`, `seleccion_desarrollo.tscn` |
| 5 | `Scenes/Mundo5/nivel_1_vuelo.tscn`, `nivel_2_escudos.tscn`, `nivel_3_solaris.tscn`, `seleccion_desarrollo.tscn` |
| Referencia M1 | `Scenes/niveles_mundo_1.tscn`, escenas del Mundo 1 y lógica del Rey Basurón |
| Referencia M2 | `Scenes/Mundo2/`, `Scripts/Mundo2/`, especialmente los niveles remodelados y el Tronchador |
| Referencia M3 | `Scenes/Mundo3/`, `Scripts/Mundo3/` |
| Sistemas comunes | `Scenes/Interfaz/`, `Scripts/Interfaz/`, `Scripts/Sistemas/`, `Scripts/Nivel/` |
| QA | `Tests/Mundo4/`, `Tests/Mundo5/` y sus documentos de auditoría |

Confirmar las rutas y nombres en la rama efectiva antes de editarlos.

## 1. Qué se espera de un nivel bien construido

Un nivel no está terminado únicamente porque se puede ejecutar o porque sus objetivos están programados. Debe sentirse como parte del mismo producto, orientar al jugador sin ayuda externa, respetar la coherencia de los assets, ofrecer retos justos y permitir completar la restauración al 100 %.

### Referencias de diseño observables en los mapas existentes

- **Mundo 1:** zonas urbanas delimitadas, calles y plazas reconocibles, edificios en los bordes y espacio de acción en las rutas principales.
- **Mundo 2, nivel 1:** recinto delimitado, camino central y objetivos distribuidos a los lados; parcelas, enemigos y estaciones con una intención jugable.
- **Mundo 2, nivel 2:** progresión por sectores; combinación de amenazas, focos de incendio y restauración. La separación de áreas no debe convertirse en un obstáculo involuntario.
- **Mundo 2, nivel 3 y Rey Basurón:** recorrido previo, acceso condicionado mediante consola/compuerta, arena de combate diferenciada, estaciones, puntos débiles y fases del jefe.
- **Mundo 3:** recorridos urbanos reconocibles y continuidad de los controles y herramientas, sin que los efectos ambientales impidan comprender el camino.

No copiar literalmente estos mapas. Adaptar su filosofía de distribución, escala, orientación y progresión a las temáticas marítima y atmosférica.

## 2. Criterios generales obligatorios (aplican a cada uno de los seis niveles)

### CA-01 — Estructura y escala del escenario

- [ ] El punto inicial, recorrido principal y destino final son reconocibles.
- [ ] La ubicación de cada asset tiene una intención artística, narrativa o funcional.
- [ ] El tamaño del escenario es proporcional a la cantidad de actividades. No hay largos recorridos vacíos sin propósito.
- [ ] Hay espacio suficiente para caminar, correr, saltar, combatir y esquivar.
- [ ] Los caminos secundarios ofrecen recursos, EcoDatos, objetivos o recompensas.
- [ ] Las áreas de aprendizaje, exploración y combate están diferenciadas sin perder continuidad visual.
- [ ] Los assets principales son visibles y editables desde Godot; no se generan decoraciones inesperadas por scripts.
- [ ] No quedan elementos obsoletos del mapa anterior al remodelar una escena.

### CA-02 — Límites y accesibilidad

- [ ] Los límites se integran con muros, rocas, vallas, vegetación, agua u otros assets temáticos.
- [ ] Los límites físicos corresponden a la geometría actual del mapa.
- [ ] No existen paredes invisibles en rutas que aparentan ser transitables.
- [ ] No hay caídas al vacío accidentales; las caídas previstas tienen recuperación segura.
- [ ] Las separaciones de plataformas corresponden a una mecánica intencional, no a errores de colocación.
- [ ] Todos los objetivos y recursos necesarios son alcanzables.
- [ ] No se puede acceder anticipadamente a zonas bloqueadas mediante saltos, bordes o huecos.

### CA-03 — Colocación de assets e integridad visual

- [ ] Ningún objeto sólido atraviesa visualmente a otro de manera incorrecta.
- [ ] Árboles, edificios, máquinas, vallas y rocas no se intersectan accidentalmente.
- [ ] Los objetos están apoyados sobre el terreno; no flotan ni quedan enterrados salvo diseño intencional.
- [ ] No hay parpadeos por superficies coplanares (z-fighting), huecos ni uniones defectuosas del suelo.
- [ ] La escala de los modelos es coherente con el Guardián y su función.
- [ ] Los enemigos y jefes tienen tamaños acordes con su amenaza.
- [ ] Las decoraciones no invaden los caminos, objetivos ni áreas de interacción.
- [ ] Los modelos finales no presentan materiales faltantes, errores de textura ni sustitutos geométricos provisionales.

### CA-04 — Colisiones y físicas

- [ ] El Guardián no atraviesa objetos sólidos al caminar, correr o saltar.
- [ ] Los enemigos no atraviesan estructuras, salvo comportamiento expresamente diseñado y comunicado (por ejemplo, vuelo sobre un obstáculo).
- [ ] Las colisiones se ajustan al tamaño, posición y forma jugable de cada modelo.
- [ ] No existen colisiones invisibles que sobresalgan injustificadamente del asset.
- [ ] No hay zonas donde el personaje pueda quedar atrapado entre objetos.
- [ ] Los pies del Guardián contactan correctamente con el terreno; las partículas de botas aparecen a la altura adecuada.
- [ ] Los proyectiles chocan con los obstáculos y objetivos que les corresponden.
- [ ] Los objetos destruidos eliminan sus colisiones y áreas de daño.
- [ ] Las barreras abiertas eliminan el bloqueo físico; las cerradas lo conservan.
- [ ] Los residuos generados aparecen en terreno accesible, nunca dentro de muros o fuera del mapa.
- [ ] Las plataformas de hielo y aterrizaje tienen superficies físicas válidas y estados coherentes.

**Prueba:** recorrer todo el perímetro, caminar/correr/saltar contra objetos sólidos, probar esquinas, pasillos, barreras y superficies con diferencias de altura. Registrar los resultados por nivel.

### CA-05 — Dirección artística

- [ ] Mantener el estilo 3D low-poly de Guardian del Planeta.
- [ ] Reutilizar los modelos oficiales del Guardián, EcoBláster, balizas, estaciones y coleccionables.
- [ ] Los nuevos modelos armonizan con los materiales, escala, colores y estilo existentes.
- [ ] Evitar mezclar estilos realistas con low-poly o utilizar assets provisionales en la entrega final.
- [ ] Mantener iluminación y sombras coherentes; no oscurecer objetivos ni saturar la escena hasta dificultar la lectura.
- [ ] Cada zona tiene una composición deliberada; no se colocan assets aleatoriamente para rellenar espacios.
- [ ] Cada mundo tiene identidad propia, pero comparte la estética general del videojuego.
- [ ] Las zonas contaminadas y restauradas se diferencian visualmente; la restauración produce cambios perceptibles.

### CA-06 — Intuición: el jugador no debe perderse

- [ ] El punto de aparición orienta hacia el camino principal y está libre de ataques inmediatos.
- [ ] El primer objetivo se reconoce con facilidad, sin leer un manual.
- [ ] Caminos, iluminación, estructuras, señales y distribución de assets guían al jugador naturalmente.
- [ ] Los objetivos interactivos se distinguen de la decoración.
- [ ] El jugador entiende qué herramienta debe utilizar y por qué.
- [ ] Las instrucciones aparecen cuando son relevantes, son breves y no saturan el HUD.
- [ ] Las rutas sin salida tienen una recompensa o razón clara.
- [ ] No es necesario regresar repetidamente al inicio sin propósito.
- [ ] Las estaciones y la salida son fáciles de localizar.
- [ ] Las barreras y consolas explican los requisitos pendientes en lenguaje comprensible.
- [ ] Las transiciones de fase comunican qué hacer a continuación.
- [ ] Existe confirmación visual o sonora al completar una actividad.

**Prueba de aceptación:** al menos dos jugadores ajenos a la construcción del nivel deben completarlo sin instrucciones externas. Registrar dónde se detienen, se desorientan o necesitan ayuda. Corregir los problemas observados y repetir la prueba.

### CA-07 — Flecha guía y progreso

- [ ] Reutilizar la flecha amarilla de los primeros mundos.
- [ ] La flecha indica un objetivo pendiente y actualmente alcanzable; no dirige a través de barreras cerradas ni hacia el vacío.
- [ ] Si el objetivo requiere una herramienta o recurso no disponible, orientar hacia el medio de recuperación correspondiente.
- [ ] No señalar enemigos derrotados, coleccionables recogidos, parcelas restauradas o balizas ya activadas.
- [ ] Antes de abrir una barrera, orientar a las tareas necesarias para desbloquearla.
- [ ] Después de completar los objetivos principales, orientar a los secundarios pendientes cuando corresponda.
- [ ] En rutas de hielo o vuelo, señalar el próximo punto de tránsito válido si el objetivo final no es accesible directamente.
- [ ] El HUD no muestra identificadores internos (H01, V02, etc.) como instrucciones principales.
- [ ] El jugador puede comprender el recorrido aunque temporalmente no mire la flecha.

### CA-08 — Cámara y visibilidad

- [ ] Reutilizar la cámara compartida, con el mismo ángulo y comportamiento general.
- [ ] Ajustar distancia únicamente por nivel si su escala lo requiere; no modificar globalmente la cámara sin justificación.
- [ ] El seguimiento es fluido y mantiene visible al Guardián.
- [ ] Los objetos que obstruyen la visión se desvanecen parcialmente y recuperan su opacidad.
- [ ] El suelo, césped, agua, senderos y plataformas no se vuelven transparentes por error.
- [ ] La transparencia no desactiva colisiones.
- [ ] La cámara permite anticipar ataques y localizar objetivos.
- [ ] Los vuelos y cruces no producen saltos de cámara ni pérdida prolongada de visibilidad.
- [ ] Las minicinemáticas devuelven cámara, controles y HUD al jugador; no causan daño injusto durante el bloqueo de control.

### CA-09 — HUD, menús y legibilidad

- [ ] Usar el HUD compartido de los mundos 1–3, no un HUD local independiente.
- [ ] Mantener el menú lateral de herramientas; no sustituirlo por una barra horizontal.
- [ ] Conservar indicadores de vida, XP, recursos, botas y stamina según corresponda.
- [ ] Integrar las nuevas municiones debajo de las existentes, respetando desbloqueos y necesidades del mundo.
- [ ] Mostrar solo herramientas disponibles o su estado de bloqueo de forma clara.
- [ ] Usar Fredoka y sus variantes (Bold para títulos, Medium/SemiBold para controles, Regular/Light para descripciones según legibilidad).
- [ ] Aplicar la fuente también a los textos generados por scripts y rótulos 3D.
- [ ] Ningún texto se desborda, se recorta o invade otro elemento.
- [ ] Los textos son breves, claros y están en español; las etiquetas indican la función real.
- [ ] Los iconos mantienen la identidad visual de los existentes.
- [ ] Adaptar los selectores M4/M5 al estilo gráfico de los selectores M1–M3 (banner, tarjetas, imágenes, estado, botones y navegación).
- [ ] Comprobar resoluciones de referencia y una resolución inferior sin perder botones ni información esencial.

### CA-10 — Centralización de funcionalidades

- [ ] El EcoBláster continúa siendo la herramienta central; integrar las modalidades nuevas sin crear sistemas paralelos innecesarios.
- [ ] Cada munición se administra independientemente y no se consume al utilizar otra modalidad.
- [ ] Limpiador, semillas y filtro conservan sus contratos establecidos; la Red, hielo y estabilización se integran con los nuevos requisitos.
- [ ] No hay munición negativa, consumo duplicado ni recompensas repetidas accidentalmente.
- [ ] Reutilizar movimiento, cámara, HUD, guardado, reciclaje, balizas, proyectiles y objetivos compartidos donde resulte compatible.
- [ ] Conservar controles existentes, incluyendo Q para herramientas y E para interacción cuando corresponda.
- [ ] Las mecánicas nuevas se enseñan gradualmente y mantienen una respuesta visual y sonora coherente.
- [ ] Evitar duplicar código; si se requiere una extensión específica, separar la configuración o comportamiento del mundo de la infraestructura común.
- [ ] Los cambios de M4/M5 no introducen regresiones en M1–M3.

### CA-11 — Estaciones, recursos y reciclaje

- [ ] Cada estación tiene un modelo, función y señal visual identificables.
- [ ] La interacción indica costo, recurso y disponibilidad; no cobra sin entregar la recarga correspondiente.
- [ ] Las estaciones recargan exclusivamente sus recursos configurados.
- [ ] Respetar los costos y tiempos de espera establecidos; ajustar por nivel para evitar bloqueos.
- [ ] Es posible recuperar recursos esenciales aun después de agotarlos.
- [ ] No se puede quedar atrapado en una isla, plataforma o arena sin energía, hielo, filtro u otra munición requerida.
- [ ] Las estaciones necesarias para un jefe permanecen accesibles dentro de la zona de combate.
- [ ] El inventario respeta su capacidad; clasificar incorrectamente no concede premios ni pierde materiales esenciales de forma irreversible.
- [ ] La clasificación correcta actualiza una sola vez los contadores y recompensas.

### CA-12 — Balizas, checkpoints y reinicio

- [ ] La baliza se activa una sola vez por intento, guarda el progreso y recarga municiones.
- [ ] La baliza activada permanece encendida, pero no permite recargar ni guardar otra vez por interacción.
- [ ] Restaurar un checkpoint no reactiva una baliza utilizada.
- [ ] Colocar balizas antes de enfrentamientos importantes, en lugares seguros.
- [ ] Reaparecer recupera objetivos, inventario, coleccionables, barreras y fases según el estado guardado.
- [ ] No duplicar XP, recompensas, metal ni coleccionables por morir o volver a cargar.
- [ ] Un intento nuevo restablece objetivos y coleccionables según las reglas comunes, sin mezclar progreso entre niveles.
- [ ] Todos los identificadores son únicos y los checkpoints de versiones anteriores incompatibles se manejan sin bloquear el juego.
- [ ] Reiniciar cinco veces consecutivas funciona sin errores ni objetos duplicados.
- [ ] La pausa, derrota, repetir y volver al selector funcionan correctamente.

### CA-13 — Enemigos y combate

- [ ] Los enemigos cuentan con reposo, movimiento, anticipación, ataque, reacción al daño y derrota animados; si son fijos por diseño, animar sus partes o comportamiento correspondiente.
- [ ] Se orientan hacia la dirección de desplazamiento o de ataque de forma natural.
- [ ] No aparecen dentro de otros objetos o del Guardián.
- [ ] Los ataques se anticipan mediante señales legibles; el aviso corresponde a la zona y al momento reales del daño.
- [ ] Los ataques pueden esquivarse utilizando los controles normales.
- [ ] Las partículas y proyectiles nacen desde el lugar correcto del modelo.
- [ ] Alcance, velocidad, daño, intervalos y detección se equilibran en pruebas reales.
- [ ] Evitar acumulaciones injustas de ataques y daño duplicado por un solo impacto.
- [ ] Los enemigos derrotados dejan de atacar, eliminan colisiones y generan recompensas correspondientes una sola vez.
- [ ] Aumentar dificultad mediante comportamientos, combinaciones y distribución, no únicamente mediante vida adicional.
- [ ] La fauna rescatable se distingue de los enemigos y no se trata como un objetivo de daño.

### CA-14 — Coleccionables y restauración

- [ ] Monedas y EcoDatos aparecen en ejecución y son alcanzables, visibles y ubicados correctamente.
- [ ] Los EcoDatos tienen identificadores únicos y contenido distinto, relacionado con la problemática de cada nivel.
- [ ] El contenido educativo es claro, breve y científicamente correcto.
- [ ] El cálculo de restauración utiliza la cantidad real de tareas y se adapta a cambios de escena.
- [ ] Los objetivos generados dinámicamente se contabilizan según su función, sin impedir el 100 % por generación ilimitada.
- [ ] Los objetivos completados se registran una sola vez.
- [ ] Se puede alcanzar el 100 % sin modificar archivos, usar depurador ni depender de azar desfavorable.
- [ ] Las tareas pendientes se pueden identificar mediante el HUD y la guía.
- [ ] La salida no impide completar tareas opcionales si el jugador desea seguir explorando; la salida debe requerir las actividades principales.
- [ ] Los recursos y objetos necesarios nunca se pierden permanentemente.
- [ ] La restauración produce efectos visibles en agua, corales, vegetación, aire o escudos según la temática.

### CA-15 — Estabilidad y rendimiento

- [ ] El proyecto importa y compila sin errores de GDScript ni dependencias faltantes.
- [ ] Los niveles cargan desde su selector y, cuando se autorice la integración, desde la campaña.
- [ ] No hay errores críticos en el depurador durante la ejecución normal.
- [ ] Las partículas y proyectiles tienen un ciclo de vida controlado; no se acumulan indefinidamente.
- [ ] Optimizar texturas, geometría y colisiones sin perjudicar la estética o funcionalidades.
- [ ] Realizar una sesión de al menos 20 minutos sin degradación significativa del rendimiento.
- [ ] Registrar equipo, resolución y FPS; objetivo propuesto: 60 FPS y mínimo aceptable 30 FPS sostenidos en el equipo de referencia acordado.
- [ ] Las transiciones, menús, pausa, guardado, derrota y reinicio no provocan bloqueos.

---

## 3. Mundo 4 — Criterios específicos

Revisar y conservar las mecánicas descritas en `Docs/Mundo4/AUDITORIA_EDGAR.md`. Los valores de balance y la colocación de los assets son ajustables mediante pruebas; las dependencias de objetivos y la posibilidad de completar el nivel son obligatorias.

### M4-N1 — Costa contaminada: aprender

**Objetivo:** enseñar la Red, la recolección y clasificación de residuos marinos, y presentar las amenazas de la costa.

- [ ] Construir una costa reconocible con playa, agua, caminos y estructuras temáticas. El punto inicial y la primera actividad son evidentes.
- [ ] Introducir la Red en una situación segura; la acción válida recoge el residuo, consume la carga correspondiente y entrega el material correcto.
- [ ] La Red no recoge objetos inválidos ni consume recursos indebidamente.
- [ ] Los residuos no están enterrados, inaccesibles ni dentro de otros assets.
- [ ] La estación de reciclaje es cercana a las primeras actividades y explica las categorías.
- [ ] Llenar el inventario y clasificar bien/mal produce los resultados esperados sin duplicar premios.
- [ ] El barco cuenta con animaciones, advertencia de lanzamiento, trayectoria acotada y daño evitable; se detiene al neutralizarlo.
- [ ] Las zonas acuáticas peligrosas y transitables se distinguen visualmente.
- [ ] Las actividades de rescate, si están presentes, se diferencian del combate.
- [ ] Los tres EcoDatos previstos en la auditoría son accesibles y pertinentes a la contaminación marina; si cambia la cantidad, actualizar escena, cálculo y pruebas juntos.
- [ ] El agua y la costa muestran restauración progresiva.
- [ ] La salida se habilita al completar objetivos principales; se puede obtener el 100 %.

### M4-N2 — Amenazas bajo el agua: aplicar

**Objetivo:** combinar Red, reciclaje, rescate de fauna y cruces de hielo.

- [ ] Introducir el primer cruce de hielo de forma gradual, con destino visible y sin ataque inmediato.
- [ ] La activación del hielo mediante los controles implementados consume criogenia según la configuración.
- [ ] Cada placa cuenta con colisión real durante su vida útil.
- [ ] Existe una señal clara antes de que desaparezca el hielo.
- [ ] Se puede renovar el cruce y regresar desde ambos extremos (incluidos H01R/H02R cuando se conserven esos identificadores).
- [ ] Caer al agua devuelve al jugador a un punto seguro con el daño previsto, sin nadar si la mecánica no lo contempla ni perder progreso esencial.
- [ ] Agotar criogenia permite recuperar el recurso mediante el canje de calor o estación correspondiente; la baliza no se reutiliza indefinidamente.
- [ ] No es posible quedar atrapado en una isla; la guía indica el cruce o recarga accesible.
- [ ] La estación flotante puede alcanzarse y utilizarse.
- [ ] El submarino se desplaza y ataca con animaciones y avisos; solo es vulnerable cuando emerge, según el diseño.
- [ ] El estado vulnerable del submarino se comunica visualmente.
- [ ] Las tortugas y otros animales se rescatan sin causarles daño.
- [ ] Los EcoDatos aportan información nueva, vinculada a amenazas y fauna marina.
- [ ] El recorrido incrementa la complejidad sin volverse confuso y permite alcanzar la salida y el 100 %.

### M4-N3 — Kraken Plástico: dominar

**Objetivo:** integrar las mecánicas de contaminación marina en un enfrentamiento final coherente con los jefes de los mundos 1 y 2.

#### Recorrido y arena

- [ ] Existe un recorrido previo con amenazas y objetivos reconocibles, una baliza y una entrada a la arena.
- [ ] La consola/barrera reutiliza la lógica de acceso condicionado; no permite ingresar antes de cumplir los objetivos obligatorios previos.
- [ ] El modelo definitivo del Kraken conserva el estilo low-poly y tiene cuerpo/tentáculos animados.
- [ ] La arena ofrece espacio de esquiva y acceso a estaciones, fauna y cruces necesarios.
- [ ] Reutilizar la cámara de jefe y minicinemática al cruzar la entrada, con devolución del control.
- [ ] Los puntos vulnerables son visibles y sus colisiones corresponden al modelo, siguiendo el lenguaje visual de puntos débiles de los jefes anteriores cuando sea apropiado.

#### Fase 1 — Retirar residuos de los brazos

- [ ] Los tres brazos afectados se distinguen visualmente; el jugador entiende qué debe limpiar o retirar.
- [ ] Los ataques y golpes de tentáculos son anticipables y esquivables.
- [ ] Los brazos liberan materiales accesibles; no se duplican al repetir impactos.
- [ ] No se puede saltar la fase antes de completar sus requisitos.

#### Fase 2 — Rescatar fauna

- [ ] Los animales atrapados aparecen en lugares accesibles y claramente identificables.
- [ ] El rescate se realiza mientras se esquivan ataques, sin dañar animales.
- [ ] El núcleo permanece protegido hasta liberar la fauna requerida.

#### Fase 3 — Extraer y reciclar el núcleo

- [ ] La Red permite extraer el núcleo cuando está habilitado y registrarlo en inventario.
- [ ] La estación de playa no permite completar la clasificación final destinada a la estación flotante.
- [ ] El cruce de hielo hasta la estación flotante funciona y puede renovarse.
- [ ] Solo la clasificación correcta del núcleo habilita la victoria.
- [ ] Si el jugador cae o muere con el núcleo, puede recuperarlo según el checkpoint; no hay pérdida irreversible.

#### Derrota y restauración

- [ ] Al neutralizar al Kraken, se detienen los ataques y áreas de daño.
- [ ] Existe minicinemática de derrota coherente con el modelo y temática, seguida por retorno de cámara y control.
- [ ] La masa de residuos disminuye; agua y corales muestran recuperación visible.
- [ ] Se conserva victoria y restauración; se puede alcanzar el 100 % y salir.
- [ ] Probar muerte y carga de checkpoint en cada fase, incluyendo el inventario del núcleo y recompensas.

---

## 4. Mundo 5 — Criterios específicos

Revisar y conservar las mecánicas de `Docs/Mundo5/AUDITORIA_EDGAR.md`. El mundo debe representar la culminación de la aventura sin abandonar el lenguaje visual ni los sistemas de los anteriores.

### M5-N1 — Vuelo entre nodos: aprender

- [ ] Las plataformas conforman un recorrido legible, con puntos de despegue, destino y aterrizaje claramente señalados.
- [ ] El primer vuelo se realiza desde una zona segura y enseña el control E si corresponde a la implementación.
- [ ] El vuelo dirigido consume la energía configurada (30 unidades en V01 según la auditoría actual, salvo ajuste documentado) y termina sobre una superficie válida.
- [ ] El costo de energía se comunica antes de iniciar el vuelo.
- [ ] Con energía insuficiente no se inicia una trayectoria que deje al jugador atrapado.
- [ ] Existen recargas, rutas de retorno y recuperación ante caídas.
- [ ] El aterrizaje y la cámara funcionan sin colocar al personaje dentro del terreno ni perder visibilidad.
- [ ] Los nodos estabilizables tienen estados visibles; solo la herramienta correcta completa la acción.
- [ ] Los enemigos voladores tienen movimiento acotado, animaciones, advertencia y proyectiles esquivables; cesan al ser neutralizados.
- [ ] Los cruces posteriores incrementan gradualmente la dificultad.
- [ ] Los EcoDatos y todos los objetivos previstos pueden alcanzarse; salida y restauración funcionan correctamente.

### M5-N2 — Escudos atmosféricos: aplicar

- [ ] Las islas/plataformas mantienen rutas de ida y vuelta válidas.
- [ ] Las áreas de radiación UV o peligro se distinguen antes de entrar.
- [ ] Los pulsos UV tienen advertencias, zonas de daño coherentes y son evitables.
- [ ] Los escudos muestran su estado y comunican la acción necesaria para estabilizarlos.
- [ ] Estabilizar el escudo las veces requeridas (dos en la prueba actual) genera protección visible y elimina el peligro asociado.
- [ ] Los efectos atmosféricos no ocultan al Guardián, los nodos ni los caminos de vuelo.
- [ ] Las estaciones y recargas están distribuidas según el consumo de energía.
- [ ] No quedan islas inaccesibles ni bloqueos por falta de recursos.
- [ ] La guía indica el próximo punto de vuelo cuando el objetivo no es accesible directamente.
- [ ] Los EcoDatos diferencian el agotamiento de ozono y la exposición UV del calentamiento global causado por gases de efecto invernadero.
- [ ] Se puede finalizar el nivel y obtener restauración completa.

### M5-N3 — Solaris: dominar y culminar

**Objetivo:** reunir las mecánicas aprendidas en los cinco mundos. El Sol no debe presentarse como el enemigo ambiental; la amenaza debe comunicar el problema ambiental representado.

#### Recorrido y presentación

- [ ] Construir una arena final reconocible, con acceso condicionado, baliza y recursos disponibles.
- [ ] Utilizar un modelo de jefe definitivo y coherente con el estilo low-poly; si no existe, registrar pendiente de aprobación artística.
- [ ] Incorporar animaciones, puntos débiles visibles y cámara de jefe reutilizada.
- [ ] Reproducir minicinemática de presentación al entrar, sin daño al jugador durante el bloqueo de control.

#### Fase 1 — Limpieza y reciclaje

- [ ] Limpiar, recoger y clasificar residuos que protegen al jefe.
- [ ] La estación de reciclaje central permanece accesible.
- [ ] La fase no avanza hasta completar la clasificación requerida.

#### Fase 2 — Reforestación

- [ ] Sembrar, regar y estabilizar nodos requeridos en el orden correcto.
- [ ] Regar antes de sembrar no completa el objetivo.
- [ ] La restauración produce cambios visuales y comunica la progresión de fase.

#### Fase 3 — Purificación y limpieza marina

- [ ] Purificar smog, desactivar el emisor y limpiar el agua según las dependencias existentes.
- [ ] El filtro consume su recurso independiente y existe una vía de recarga/canje de oxígeno.
- [ ] La Red entrega los materiales correctos al inventario.
- [ ] Las herramientas responden únicamente a objetivos válidos.

#### Fase 4 — Vuelo y estabilización final

- [ ] El vuelo final (V02 según la auditoría) y la estabilización de los dos nodos previstos son accesibles y obligatorios antes de habilitar el núcleo.
- [ ] Los pulsos son señalizados y evitables.
- [ ] Existe una ruta segura de retorno y recuperación de energía.
- [ ] El núcleo permanece protegido hasta completar todas las dependencias; no se puede saltar una fase.
- [ ] El ataque final requiere la herramienta y condiciones indicadas por el diseño, con respuesta visual clara.

#### Derrota y cierre

- [ ] Al completar Solaris, todos los ataques y riesgos asociados se detienen.
- [ ] Reproducir una secuencia de derrota/cierre representativa, con recuperación ambiental perceptible.
- [ ] Devolver cámara y control; guardar victoria, XP y restauración correctamente.
- [ ] Probar muerte, reinicio y checkpoint durante cada fase, incluido el aterrizaje final.
- [ ] Los EcoDatos de los tres niveles mantienen precisión científica.
- [ ] El 100 % y la finalización son alcanzables sin intervención del desarrollador.
- [ ] Si la integración de campaña/final global está fuera de la rama actual, documentar la dependencia y no afirmar que fue validada.

---

## 5. Matriz de pruebas obligatorias para cada nivel

Registrar por separado los resultados de M4-N1, M4-N2, M4-N3, M5-N1, M5-N2 y M5-N3. Los casos no aplicables requieren una justificación explícita. No marcar aprobado un caso no ejecutado.

| ID | Acción | Resultado esperado |
|---|---|---|
| QA-01 | Importar proyecto e iniciar nivel | Sin errores de compilación, importación ni carga |
| QA-02 | Recorrer mapa desde el punto inicial | Primer objetivo y ruta reconocibles |
| QA-03 | Inspeccionar assets y uniones de terreno | Sin penetraciones accidentales, flotación ni z-fighting |
| QA-04 | Caminar, correr y saltar contra obstáculos | No atraviesa sólidos ni queda atrapado |
| QA-05 | Recorrer límites y probar caídas | No sale accidentalmente del mapa; recuperación segura |
| QA-06 | Pasar detrás de obstáculos | Guardián visible; opacidad restaurada; suelo intacto |
| QA-07 | Probar todos los controles y herramientas | Respuesta correcta y municiones independientes |
| QA-08 | Usar herramienta sobre objetivo inválido | No completa ni recompensa la acción incorrecta |
| QA-09 | Agotar cada recurso esencial | Recuperación disponible y sin bloqueo del recorrido |
| QA-10 | Usar estaciones e intentar sin recursos | Costo/recarga/feedback correctos |
| QA-11 | Activar baliza dos veces | Segunda interacción bloqueada |
| QA-12 | Morir y recuperar checkpoint | Estado, inventario, objetivos y baliza correctos |
| QA-13 | Reiniciar nivel cinco veces | Sin errores, duplicaciones ni mezcla de progreso |
| QA-14 | Enfrentar y derrotar enemigos | Animaciones, avisos, daño y destrucción correctos |
| QA-15 | Recoger y clasificar residuos | Accesibles, sin duplicación ni pérdida irreversible |
| QA-16 | Recoger monedas y EcoDatos | Aparecen y actualizan progreso; contenido pertinente |
| QA-17 | Seguir guía durante objetivos bloqueados | Orienta hacia el próximo paso válido |
| QA-18 | Intentar abrir barrera anticipadamente | Bloqueo físico y requisitos claros |
| QA-19 | Completar requisitos y abrir barrera | Animación y colisión correctas |
| QA-20 | Ejecutar cruces de hielo o vuelo ida/vuelta | Destino válido, recursos y recuperación correctos |
| QA-21 | Probar cada fase de jefe | Sin salto de fase, puntos débiles y ataques válidos |
| QA-22 | Ejecutar presentación y derrota del jefe | Retorno de cámara/control, sin daño injusto |
| QA-23 | Completar todas las tareas | Restauración del 100 % verificable |
| QA-24 | Completar objetivos principales y seguir explorando | Salida habilitada sin impedir opcionales pendientes |
| QA-25 | Completar sin instrucciones externas | Jugadores de prueba se orientan sin ayuda |
| QA-26 | Revisar HUD, selector y resoluciones | Fredoka, layout compartido, sin desbordamientos |
| QA-27 | Pausar, reanudar, perder, repetir, volver al menú | Flujo correcto y sin bloqueos |
| QA-28 | Jugar 20 minutos y registrar FPS | Rendimiento estable y sin acumulación de objetos |
| QA-29 | Completar nivel y pasar al siguiente | Victoria, guardado y transición correctos |
| QA-30 | Probar regresión en mundos 1–3 | Sus sistemas, escenas y progreso siguen funcionando |

### Ejecución técnica de QA

Los documentos de auditoría actuales indican que M4 y M5 son candidatos que no habían sido ejecutados en Godot al documentarse. No asumir que pasan las pruebas. Consultar la versión del motor exigida por la rama; las auditorías mencionan Godot 4.7.2. Usar la versión compatible realmente disponible y registrar cuál se empleó.

En una copia de trabajo aislada, con partidas de prueba independientes, localizar el ejecutable de Godot y ejecutar comandos equivalentes a:

```powershell
& $Godot --headless --path . --editor --import
& $Godot --headless --path . res://Tests/Mundo4/qa.tscn
& $Godot --headless --path . res://Tests/Mundo5/qa.tscn
```

Registrar salida, logs y código de retorno de cada prueba. Si una prueba automatizada llama métodos directamente, no sustituye la prueba de movimiento, colisiones, apuntado, interfaz, cámara, hielo, vuelo, rendimiento ni jugabilidad. Abrir y jugar cada nivel dentro de Godot. Si no hay motor o entorno gráfico disponible, reportar el bloqueo, completar las verificaciones estáticas posibles y dejar los casos manuales como **PENDIENTES**, no aprobados.

## 6. Gravedad de defectos y prioridades

| Prioridad | Tipo | Ejemplos |
|---|---|---|
| P0 | Bloqueante | Proyecto no compila, nivel no carga, imposible finalizar |
| P1 | Crítico | Atravesar sólidos, perder progreso esencial, quedar atrapado, jefe imposible de derrotar, 100 % inalcanzable |
| P2 | Alto | Desorientación importante, guía incorrecta, cámara que oculta objetivos, ataques injustos, HUD incorrecto |
| P3 | Medio | Animaciones deficientes, objetos flotantes, textos recortados, desajustes visuales |
| P4 | Bajo | Detalles de decoración e iluminación que no afectan el juego |

Priorizar P0/P1, después P2 y finalmente el pulimiento P3/P4. Cualquier defecto que viole un criterio obligatorio impide aprobar dicho criterio aunque su prioridad sea menor. No cerrar defectos sin retest.

## 7. Rúbrica propuesta de aprobación (por nivel)

| Categoría | Puntos |
|---|---:|
| Colisiones y colocación de assets | 15 |
| Intuición y orientación | 20 |
| Dirección artística | 15 |
| Funcionalidades y centralización | 15 |
| Enemigos, animaciones y combate | 10 |
| Cámara e interfaz | 10 |
| Restauración y coleccionables | 5 |
| Estabilidad y optimización | 10 |
| **Total** | **100** |

La puntuación mínima propuesta es 90/100 por nivel. No se utiliza un promedio de los seis niveles para ocultar problemas de uno de ellos. La rúbrica complementa los criterios obligatorios, no permite compensar un incumplimiento funcional con puntos de estética.

## 8. Definition of Done — Condiciones de entrega

- [ ] Cada nivel cumple todos los criterios generales y específicos aplicables.
- [ ] Obtiene al menos 90/100 en la rúbrica propuesta y no presenta P0/P1 ni problemas de orientación que impidan continuar.
- [ ] Se puede completar desde el inicio hasta la salida y alcanzar el 100 % de restauración.
- [ ] Los assets y colisiones han sido revisados visualmente en Godot.
- [ ] El mapa es intuitivo, los enemigos y jefes funcionan y las mecánicas conservan continuidad con los mundos anteriores.
- [ ] Se realizaron las pruebas manuales y automatizadas aplicables; se registraron resultados y retests.
- [ ] El desarrollador probó el nivel y al menos dos personas ajenas a su construcción lo jugaron sin instrucciones externas.
- [ ] Los mundos 1–3 no sufrieron regresiones.
- [ ] Las funcionalidades provisionales o pendientes de recursos están identificadas y no se presentan como finalizadas.
- [ ] Edgar realiza la revisión y Abdiel la validación independiente, conforme a los documentos de auditoría; el merge requiere aprobación del equipo.

## 9. Entregables de Codex

Al terminar el trabajo, entregar:

1. Cambios implementados directamente en las escenas y scripts, evitando duplicaciones innecesarias.
2. Resumen de cambios por mundo y nivel, con archivos modificados y decisiones de diseño.
3. Matriz QA por nivel con estado APROBADO / FALLIDO / PENDIENTE / NO APLICA y evidencia.
4. Registro de defectos: SHA, nivel, pasos, esperado, real, prioridad, evidencia, corrección y retest.
5. Capturas reales de los mapas y las interfaces durante ejecución, si se dispone de Godot; no sustituirlas por ilustraciones ni afirmar haber ejecutado pruebas no realizadas.
6. Lista de recursos faltantes, bloqueos, decisiones de balance y dependencias de integración que necesiten aprobación.
7. Resumen y descripción de commit sugeridos, sin publicar o fusionar automáticamente.

### Plantilla de seguimiento

```markdown
## Mundo X — Nivel Y
- Rama / SHA:
- Versión de Godot:
- Equipo / resolución:
- Estado: En desarrollo / En QA / Aprobado / Bloqueado
- Puntuación: __/100
- Restauración máxima comprobada: __%
- Prueba sin ayuda externa: Pendiente / Aprobada / Fallida
- QA ejecutadas:
- QA pendientes y motivo:
- Defectos encontrados y retest:
- Archivos modificados:
- Evidencias:
- Aprobación del equipo:
```

## Principio fundamental

**El jugador debe perder únicamente porque no logró superar un desafío del videojuego, nunca porque se perdió, porque no entendió qué hacer, porque un asset atravesó otro, porque una colisión invisible lo bloqueó o porque el juego le quitó la posibilidad de continuar.**

Los parámetros de puntuación, rendimiento y número de evaluadores son estándares propuestos para la aceptación del equipo. Los criterios específicos se basan en la documentación de auditoría y en los sistemas de referencia; no certifican que los niveles actuales los cumplan. Las modificaciones de alcance, modelos definitivos y balance deben documentarse y validarse antes de aprobar la entrega.
