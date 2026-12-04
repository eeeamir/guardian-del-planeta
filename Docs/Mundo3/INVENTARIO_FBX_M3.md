# Mundo 3 — Inventario de FBX y faltantes

Carpeta: `Assets/Mundo 3/` (71 FBX publicados). No se reemplazó ni se modificó ningún modelo. "Uso" indica dónde aparece en el Mundo 3.

## Usados (44)

| Carpeta | FBX | Uso |
|---|---|---|
| Contaminacion | N32 Emisor de smog pequeño | `emisor_pequeno.tscn` (3-1 E3, 3-2 E2, 3-3 E1) |
| Contaminacion | N33 Emisor de smog grande | `emisor_grande.tscn` (3-1 E2, 3-2 E3) |
| Contaminacion | N34 Nube smog densa | `nube_smog_densa.tscn`, jefe |
| Contaminacion | N35 Nube smog ligera | `nube_smog_ligera.tscn`, jefe |
| Contaminacion | O04 Chimenea contaminante | `emisor_chimenea.tscn` |
| Contaminacion | O05 Nube de smog | `nube_smog_media.tscn`, jefe |
| Edificios | N21, N22, N23, N24, O02, O03 | hileras de edificios |
| Edificios | N25 Tanque silo | decoración |
| Enemigos | O16 Robot emisor terrestre | `robot_emisor.tscn` |
| Enemigos | O17 Robot saboteador volador | `robot_saboteador.tscn` |
| Funcionales | N20 Tubería elevada | decoración |
| Funcionales | N27 Estación de filtrado | `estacion_filtrado.tscn` |
| Funcionales | N28 Rack de cartuchos | `rack_cartuchos.tscn` |
| Funcionales | N29 Filtro averiado | purificador de calle apagado |
| Funcionales | N30 Filtro nuevo | `filtro_suelto.tscn` |
| Funcionales | N38 Consola de reparación | consola de las fuentes del jefe |
| Funcionales | N39 Terminal de energía | terminal de los emisores |
| Funcionales | N43 Señal de aire limpio | restauración final |
| Funcionales | N50 Purificador de arena | `torre_aire.tscn` |
| Funcionales | N52 Generador de smog del jefe | `generador_jefe.tscn` |
| Funcionales | O07, O08, O10 | decoración |
| Funcionales | O09 Farola industrial | farolas |
| Funcionales | O12 Purificador de aire | `purificador_calle.tscn` |
| Funcionales | O13 Dispensador de filtros | `dispensador_filtros.tscn` |
| Funcionales | O14 Cubo de aire limpio | `cubo_oxigeno.tscn` |
| Obstaculos | N44–N49 | decoración y bordes |
| Pisos modulares | N08, N10, N11, N12 | aceras y borde de la arena |

## Sin usar (27) y motivo

| FBX | Motivo / propuesta |
|---|---|
| N01–N07, N09, N13, N14, O01 (pisos y calles) | A la escala del nivel (baldosas de 10 m) los bordillos y rampas quedan como escalones que el Guardián atraviesa. La calzada se hizo con una franja plana, como en el Mundo 1. Se pueden usar si Madeleine ajusta la escala o la colisión. |
| N36 Rejilla con turbina, O06 Turbina | Decoración disponible para 3-2/3-3. |
| N37 Superficie contaminada smog | Podría marcar el suelo bajo las nubes. |
| N15–N19 Tuberías | Decoración disponible. |
| N26 Torre de enfriamiento | Fondo industrial disponible. |
| N31 Purificador activo | Alternativa visual del purificador reparado (hoy se usa O12 con luz y anillo). |
| N40 Recarga de herramienta | No hay recarga de EcoBláster en el Mundo 3 (el purificador usa filtro). |
| N41 Generador industrial | Decoración disponible. |
| N42 Barrera de seguridad activable | Podría reemplazar el "muro de humo" de la arena 3-3. |
| N51 Plataforma central de combate | Podría ir bajo el Señor Smog (hoy un círculo plano). |
| N53 Cobertura industrial baja | Coberturas para esquivar bolas en la arena. |
| N54 Límite de arena | Bordes visibles de la arena (hoy barreras N48). |
| O11 Filtro de aire portátil | Alternativa al filtro suelto. |
| O15 Checkpoint holográfico | La baliza reutiliza la del Mundo 1 por coherencia. |

## Faltantes

| Pieza | Estado | Qué se hizo |
|---|---|---|
| **Señor Smog (M3 O18)** | Aplazado, no publicado | Jefe **provisional** armado con nubes N34/O05/N35, ojos y núcleo de cajas, con rótulo "modelo provisional". Su script (`senor_smog.gd`) no depende del modelo: al llegar el FBX se coloca como hijo y se ocultan las capas. |
| Imágenes de tarjeta del mapa | Existen (`Img/Niveles/Mundo 3/`) | Usadas en `niveles_mundo_3.tscn`. |
| Música del Mundo 3 | No existe | Se usa la música del menú, marcada como provisional en `MusicaNivel.editor_description`. |
| Sonidos propios (succión del purificador, tos) | No existen | Se reutilizan sonidos del Mundo 1 (`impacto`, `foco_limpio`, `reparacion`…). |
