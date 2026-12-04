# Mundo 3 — Contrato propuesto (herramientas, objetos y guardado)

> **Estado: PROPUESTA.** El contrato compartido del proyecto no define todavía el Mundo 3. Esto describe cómo está implementado en `trabajo/m3-ismael` **sin modificar archivos compartidos**. Daniel decide qué se adopta y si algo debe pasar a los sistemas comunes.

## 1. Archivos compartidos que NO se tocaron

`project.godot`, `Scripts/guardian_guia_nivel1.gd`, `Scripts/Sistemas/progreso.gd`, `Scripts/Nivel/nivel_base.gd`, `Scripts/Interfaz/hud_nivel.gd`, `Scenes/Interfaz/hud_nivel.tscn`, `seleccion_mundos.tscn`, configuración, sonidos, inventario. Tampoco `Scripts/Mundo2/` ni `Assets/Mundo 2/`.

**Excepción:** `Scripts/seleccion_mundos.gd` se modificó (ver §7) para que la tarjeta del Mundo 3 abra su mapa. Pendiente de revisión de Daniel en el PR.

Todo el Mundo 3 vive en `Scripts/Mundo3/`, `Scenes/Mundo3/` y `Docs/Mundo3/`.

## 2. Cómo se extiende sin editar lo común

| Necesidad | Solución |
|---|---|
| Lógica de nivel del Mundo 3 | `NivelMundo3 extends NivelBase` y sobrescribe métodos (`_reunir_objetos`, `_estado_extra`, `_restaurar_extra`, `terminar_nivel`, `objetivo_tareas`…). |
| Purificador y otras herramientas | `HerramientasM3` se agrega como **hijo del Guardián** al cargar el nivel. Como los hijos reciben `_unhandled_input` primero, intercepta Q / clic sin tocar `guardian_guia_nivel1.gd`. |
| Disparo del purificador | Usa el mismo proyectil del EcoBláster. Mientras el modo es purificador pone `potencia_limpieza = 0`, devuelve la carga del EcoBláster al crearse el proyectil y gasta filtro. Los objetos preguntan `HerramientasM3.modo` (variable estática) para saber qué herramienta los tocó. |
| Lentitud sin filtro | Nodo `LentitudSinFiltro` en el grupo `mancha` que el Guardián ya consulta para frenar (mismo mecanismo de las manchas del Mundo 1). |
| HUD | `HudM3` agrega filas (filtro, oxígeno, cartucho) dentro de `Raiz/PanelVida/Columna` y velos de smog/niebla, en tiempo de ejecución. |
| Mapa y desbloqueos | `DatosMundo3` (no `Progreso`) decide qué nivel está abierto. Mapa propio: `Scenes/Mundo3/niveles_mundo_3.tscn`. |

## 3. Identificadores

| Tipo | Formato | Ejemplo |
|---|---|---|
| Nivel | `3-N` | `3-1`, `3-2`, `3-3` |
| Herramienta | texto en minúsculas | `limpieza`, `sembrador`, `purificador`, `red`, `estabilizador` |
| Nube (foco) | `id_foco` | `A1`, `B2`, `OP1` (opcional) |
| Emisor | `id_emisor` | `E1` |
| Robot emisor / saboteador | `id_robot` | `RE1`, `RS2` |
| Máquina (estación, dispensador, rack, purificador, torre) | `id_maquina` | `EF1`, `DF2`, `RC1`, `PC3`, `A` |
| Fuente del jefe | `id_generador` | `G1` |
| Niebla | `id_zona` | `N1` |
| Recogibles | `id_objeto` con prefijo de nivel | `3-2/O03`, `3-1/F1`, `3-3/ED2` |
| Baliza | `id_baliza` | `P01` |

Las herramientas futuras (`red`, `estabilizador`) aparecen **bloqueadas** en la barra. El `sembrador` solo se habilita si el guardado del Mundo 2 lo registra en `Progreso.datos["herramientas"]` (contrato propuesto para Daniel/Edgar).

## 4. Interfaces de objetos (duck typing, igual que el Mundo 1)

**Foco / nube** (`nube_smog.gd`, grupo `foco` si cuenta como objetivo):
`signal limpiado(foco)`, `esta_limpio()`, `id_foco`, `es_opcional`, `golpes_necesarios`, `punto_de_mira()`, `recibir_limpieza(potencia, punto)`, `restaurar_limpio(ya)`, `absorber(con_efectos)`, `contiene(pos)` (grupo `smog`).

**Enemigo** (`robot_emisor.gd`, `robot_saboteador.gd`, grupo `enemigo_m3`):
`signal neutralizado(enemigo)`, `esta_neutralizado()`, `id_enemigo()`, `xp_valor()`, `nombre_enemigo()`, `punto_de_mira()`, `reiniciar_posicion()`, `restaurar_neutralizado(ya)`, `residuos`.

**Interactuable** (terminales y máquinas, grupo `interactuable`):
`puede_interactuar(j)`, `texto_interaccion(j)`, `resaltar(activo)`, `interactuar(j)`, `radio_interaccion`.

**Saboteable** (máquinas con `saboteable = true`, grupo `saboteable`):
`puede_sabotearse()`, `reservar_sabotaje(si)`, `sabotear(si)`, `saboteada`. Una máquina saboteada se repara con E si el robot ya se fue, o vuelve sola al neutralizarlo. Nunca queda bloqueada para siempre.

**Emisor** (grupo `emisor`): `signal apagado(emisor)`, `esta_apagado()`, `apagar(con_efectos)`, `terminal()`.

**Cuerpos de impacto**: las nubes, robots, escudos y el jefe tienen un `StaticBody3D` en la **capa 10** (`1 << 9`): el chorro y el cursor los detectan, el Guardián los atraviesa.

## 5. Guardado por baliza

`NivelMundo3._estado_extra()` agrega al estado común del checkpoint:

```
"extra": {
  "herramientas": {"filtro": 70.0, "cartucho": false, "modo": "purificador"},
  "emisores": ["E1", "E2"],
  "purificadores": ["PC1"],
  "filtros": ["3-1/F1"],
  "nivel": { ... propio de cada nivel ... }
}
```

- 3-2 guarda la niebla de forma derivada (se recalcula según los emisores apagados).
- 3-3 guarda `{"fase": 2, "generadores": ["G1"], "torres": []}`. El checkpoint se escribe al **inicio de cada fase** del jefe; al reabrir, el jefe vuelve al comienzo de la fase guardada y las fuentes/torres ya registradas no reaparecen.

Las recompensas usan IDs (`dar_xp("emisor/E1", …)`), así que restaurar no las repite.

## 6. Acceso de desarrollo

`Scenes/Mundo3/Desarrollo/prueba_mundo3.tscn` (abrir con **F6** en el editor). Lanza cualquier nivel o su baliza, hace una copia del guardado real antes de tocar nada y permite restaurarla. Solo funciona en compilaciones de depuración y no está enlazada desde la campaña.

## 7. Cambio en `seleccion_mundos.gd` (archivo de Daniel, APLICADO, pendiente de su revisión)

Para que la tarjeta del Mundo 3 abra su mapa:

```gdscript
# en _ready(), dentro del for:
if numero == 1:
    boton.pressed.connect(_abrir_mundo_1)
elif numero == 3:
    boton.pressed.connect(_abrir_mundo_3)
else:
    boton.pressed.connect(_proximamente.bind(numero))

func _abrir_mundo_3() -> void:
    get_tree().change_scene_to_file("res://Scenes/Mundo3/niveles_mundo_3.tscn")
```

También cambia el aviso de "Próximamente" a "Por ahora puedes entrar a los Mundos 1 y 3". Si Daniel prefiere otra forma, se revierte en un commit.
