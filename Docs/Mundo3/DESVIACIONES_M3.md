# Mundo 3 — Desviaciones del GDD, decisiones y defectos abiertos

## Desviaciones y decisiones que necesitan aprobación

| # | Tema | Qué dice el GDD / instructivo | Qué se hizo | Por qué |
|---|---|---|---|---|
| D1 | Modelo de Señor Smog | M3 O18 definitivo | Jefe provisional con nubes del Mundo 3, rotulado "modelo provisional" | El FBX está aplazado. La lógica no depende del modelo. |
| D2 | Desbloqueo de 3-1 | Debería seguir al Mundo 2 | Pide completar 1-3 | El Mundo 2 aún no está integrado. Un cambio de una línea en `DatosMundo3.REQUISITO`. |
| D3 | Entrada al Mundo 3 | Tarjeta del Mundo 3 en selección de mundos | No se tocó `seleccion_mundos.gd`; se entra por la escena de desarrollo | Archivo compartido de Daniel. Parche propuesto en CONTRATO §7. |
| D4 | Calles modulares (N01–N07) | Pisos modulares del paquete | Calzada plana + baldosas de acera | A esta escala los bordillos son escalones atravesables. |
| D5 | Saboteador | Se neutraliza con la herramienta adecuada | Con **agua** y solo cuando baja a sabotear | Distinguirlo claramente del robot emisor (purificador). |
| D6 | Niebla (3-2) | Zonas de baja visibilidad | Velo de bordes oscuros + humo; la flecha guía y los símbolos ▼ de los emisores siguen visibles | Evitar niebla ilegible (instructivo §11.7). No hace daño. |
| D7 | Muro de humo (3-3) | Acceso de repaso antes de la arena | La arena se abre al despejar la calle de repaso | Que el combate no empiece con objetivos previos pendientes y los pasos sigan en orden. |
| D8 | Reaparecer en el jefe | Reinicio razonable | La fase actual vuelve a empezar; fuentes/torres ya registradas se conservan; en fase 1 el contador de nubes vuelve a 0 | Igual que el Rey Basurón del Mundo 1. |
| D9 | Música y sonidos | Propios del Mundo 3 | Música del menú y sonidos del Mundo 1 | No hay audio del Mundo 3 publicado. |
| D10 | Todos los números | No los fija el GDD | Valores PROPUESTA en `PARAMETROS_M3.md` | Para que el diseñador los apruebe. |

## Defectos abiertos y riesgos conocidos

| # | Severidad | Descripción | Mitigación |
|---|---|---|---|
| A1 | Baja | Con la cámara oblicua del Mundo 1 se ve poco hacia adelante (~7 m). Objetivos lejanos quedan arriba de la pantalla hasta acercarse. En la arena la cámara se aleja (×1.45) para ver al jefe. | Ajustar el encuadre si al probar con jugadores resulta incómodo. |
| A2 | Baja | Algún objeto puede quedar detrás de una farola respecto de la cámara; el tiro choca con ella. | Moverse un poco; la guía no se bloquea. |
| A3 | Media | Rendimiento en el entorno de prueba sin GPU (~3–4 FPS con render por software). No se midió en una PC real ni en web. | Medir en la PC del equipo y en la exportación web antes de entregar. |
| A4 | Baja | El jefe provisional se ve pequeño desde la cámara cenital. | Se resuelve con el FBX definitivo. |
| A6 | Baja | En la victoria del 3-3, el tercer botón del HUD común dice "Mundo 2 en preparación" (texto fijo de `hud_nivel.gd`, archivo compartido). | Daniel: que el texto dependa del mundo, o que el Mundo 3 lo cambie al mostrar la victoria. |
| A5 | — | No se probó la exportación web ni la campaña completa desde el menú principal (la tarjeta del Mundo 3 no está enlazada). | Pendiente de D3. |

## Fuera de alcance de esta rama

- Mundo 2 (Daniel/Edgar según el instructivo).
- Transición narrativa y herramienta del Mundo 4 (cierre global).
- Cambios en sistemas comunes.
