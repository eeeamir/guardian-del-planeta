# Mundo 3 — Ciudad sin aire

Entrega de Ismael Ramos (mecánicas + escenarios) en la rama `trabajo/m3-ismael`. Tres niveles jugables de principio a fin, con su mapa, guardado por baliza y pruebas de aceptación.

| Nivel | Escena | Qué enseña |
|---|---|---|
| 3-1 Ciudad entre humo | `Scenes/Mundo3/nivel_3_1_ciudad_humo.tscn` | Purificador, filtro de la máscara, oxígeno y dispensador, estación gratis, emisores (E en la terminal), robot emisor. |
| 3-2 Filtros bajo ataque | `Scenes/Mundo3/nivel_3_2_filtros.tscn` | Robots saboteadores (agua cuando bajan), cartuchos y purificadores de calle, niebla de baja visibilidad que se despeja al apagar sus emisores. |
| 3-3 Señor Smog | `Scenes/Mundo3/nivel_3_3_senor_smog.tscn` | Repaso + baliza previa; jefe en 3 fases: nubes, fuentes de smog con escudo, torres A/B/C y núcleo. |

## Cómo probarlo

1. Abrir el proyecto en Godot 4.7.
2. Abrir `Scenes/Mundo3/Desarrollo/prueba_mundo3.tscn` y pulsar **F6**.
3. Elegir un nivel (o "desde su baliza"). La escena copia tu guardado antes de tocar nada; "Restaurar guardado anterior" lo devuelve.

Controles nuevos: **Q** cambia de herramienta (Limpieza ↔ Purificador; Red y Estabilizador aparecen bloqueadas), **E** usa terminales y máquinas. El purificador gasta **filtro** (barra en el panel de vida), no carga del EcoBláster.

En la campaña: **Jugar → Mundo 3** abre el mapa del Mundo 3. El nivel 3-1 se desbloquea al completar el 1-3 (Rey Basurón).

## Documentos

| Archivo | Contenido |
|---|---|
| [CONTRATO_M3.md](CONTRATO_M3.md) | Cómo se extiende sin tocar lo común, IDs, interfaces de objetos, guardado, parche propuesto. |
| [PARAMETROS_M3.md](PARAMETROS_M3.md) | Todos los números (PROPUESTA) y dónde cambiarlos. |
| [FICHAS_OBJETOS_M3.md](FICHAS_OBJETOS_M3.md) | Cada escena de objeto, qué configurar y con qué herramienta se usa. |
| [CROQUIS_M3.md](CROQUIS_M3.md) | Croquis de los tres niveles con coordenadas. |
| [PRUEBAS_M3.md](PRUEBAS_M3.md) | 139 criterios de aceptación con su resultado (0 fallas) y regresión. |
| [INVENTARIO_FBX_M3.md](INVENTARIO_FBX_M3.md) | FBX usados, sin usar y faltantes (Señor Smog provisional). |
| [DESVIACIONES_M3.md](DESVIACIONES_M3.md) | Decisiones a aprobar y defectos abiertos. |
| [RESPONSABILIDADES_M3.md](RESPONSABILIDADES_M3.md) | Quién hizo qué y qué queda para otros. |
| `herramientas/` | Generador de escenas y pruebas automáticas. |
| `capturas/` | Capturas de las pruebas. |

## Archivos de esta entrega

```
Scripts/Mundo3/              26 scripts (+ Desarrollo/prueba_mundo3.gd)
Scenes/Mundo3/               3 niveles + niveles_mundo_3.tscn
Scenes/Mundo3/Objetos/       18 escenas de objetos
Scenes/Mundo3/Desarrollo/    prueba_mundo3.tscn (solo desarrollo)
Docs/Mundo3/                 esta documentación
```

Único archivo compartido modificado: `Scripts/seleccion_mundos.gd` (la tarjeta del Mundo 3 abre su mapa; +6 líneas). Debe revisarlo Daniel.
