# Mundo 3 — Fichas de objetos (instanciación)

Todas las escenas están en `Scenes/Mundo3/Objetos/`. Se arrastran al nivel dentro de `07_Juego/<Sector>` y se configuran en el Inspector. Cada escena trae su modelo como vista previa ("Modelo"): el script lo reutiliza, así que se puede mover/escalar en el editor.

Regla general: **todo ID debe ser único dentro del nivel** (lo usa el guardado de la baliza y la XP).

| Escena | Script | Qué es | Configurar | Herramienta / uso |
|---|---|---|---|---|
| `nube_smog_ligera.tscn` | `nube_smog.gd` | Nube pequeña (N35) | `id_foco`, `es_opcional` | Purificador, 2 golpes |
| `nube_smog_media.tscn` | `nube_smog.gd` | Nube normal (O05) | `id_foco`, `es_opcional` | Purificador, 2 golpes |
| `nube_smog_densa.tscn` | `nube_smog.gd` | Nube grande (N34) | `id_foco` | Purificador, 4 golpes |
| `emisor_chimenea.tscn` | `emisor_smog.gd` | Chimenea (O04) que crea nubes | `id_emisor`, `posicion_terminal`, `intervalo`, `max_nubes` | E en su terminal |
| `emisor_pequeno.tscn` | `emisor_smog.gd` | Emisor N32 | igual | E en su terminal |
| `emisor_grande.tscn` | `emisor_smog.gd` | Emisor N33 | igual | E en su terminal |
| `robot_emisor.tscn` | `robot_emisor.gd` | Robot terrestre (O16): patrulla, echa nubes y bocanadas | `id_robot`, `puntos_patrulla` (relativos), `velocidad` | Purificador, 3 golpes. El agua no lo afecta |
| `robot_saboteador.tscn` | `robot_saboteador.gd` | Robot volador (O17): baja a dañar máquinas | `id_robot`, `alcance_busqueda`, `pausa_entre_sabotajes`, `radio_vuelo` | **Agua**, 2 golpes, solo cuando baja |
| `estacion_filtrado.tscn` | `estacion_filtrado.gd` | Estación N27: filtro gratis hasta 60 % | `id_maquina` (no saboteable) | E |
| `dispensador_filtros.tscn` | `dispensador_filtros.gd` | Dispensador O13: 2 oxígeno → filtro 100 % | `id_maquina`, `saboteable` | E |
| `rack_cartuchos.tscn` | `rack_cartuchos.gd` | Rack N28: entrega un cartucho | `id_maquina`, `saboteable` | E (uno a la vez) |
| `purificador_calle.tscn` | `purificador_calle.gd` | Purificador O12: averiado hasta instalar cartucho; absorbe nubes en 9 m | `id_maquina`, `radio_limpieza`, `empieza_activo` | E con cartucho |
| `torre_aire.tscn` | `torre_aire.gd` | Torre del jefe (N50), color por ID (A celeste, B verde, C amarillo) | `id_maquina` = `A`/`B`/`C` | E en fase 3, gasta 30 % de filtro |
| `generador_jefe.tscn` | `generador_jefe.gd` | Fuente de smog del jefe (N52) con escudo y consola | `id_generador` | Purificador (escudo) + E |
| `senor_smog.tscn` | `senor_smog.gd` | Jefe **provisional** (nubes M3 + núcleo) | — | ver nivel 3-3 |
| `niebla_zona.tscn` | `niebla_zona.gd` | Zona de baja visibilidad | `id_zona`, `tamano`, `emisores_ids` | Se despeja al apagar sus emisores |
| `filtro_suelto.tscn` | `filtro_suelto.gd` | Filtro nuevo N30 (+40 %) | `id_objeto` (`3-N/F#`) | Se recoge al pasar |
| `cubo_oxigeno.tscn` | `recolectable.gd` (Mundo 1) | Cubo de aire limpio O14 (moneda `oxigeno`) | `id_objeto` (`3-N/O##`) | Se recoge al pasar |

Objetos del Mundo 1 reutilizados sin cambios: `Scenes/Objetos/baliza.tscn`, `ecodato.tscn`, `capsula_reparacion.tscn`, `salida_nivel.tscn`.

## Estructura de un nivel del Mundo 3

```
NivelXX (script nivel_3_N_*.gd, extends NivelMundo3)
├─ Ambiente, Sol          (copiados del Mundo 1, cielo más gris)
├─ JugadorGuia            (guardian.tscn)
├─ HUD                    (hud_nivel.tscn)
├─ MusicaNivel            (provisional)
├─ 01_Escenario           (pisos, límites, farolas, decoración; se fusiona al cargar)
├─ 05_Edificios           (fuera de los límites; se fusiona al cargar)
└─ 07_Juego
   ├─ SectorA_...         (objetos jugables por sector)
   └─ ...
```

Los grupos `01_Escenario` y `05_Edificios` se **fusionan en tiempo de carga** (`UtilM3.fusionar`): de ~4 200 mallas a ~450, necesario para que corra en web. Si se agrega decoración, ponerla ahí.

## Reconstruir las escenas

Las escenas se generaron con `construir_mundo3.gd` (herramienta de construcción, fuera del repo). Pueden editarse a mano en Godot sin problema; volver a generarlas sobrescribiría los cambios manuales.
