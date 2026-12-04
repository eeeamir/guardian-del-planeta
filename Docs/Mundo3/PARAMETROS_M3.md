# Mundo 3 — Parámetros (PROPUESTA)

Todos los valores son **PROPUESTA**: el GDD no fija consumos, impactos, XP ni desbloqueos del Mundo 3. Están reunidos en `Scripts/Mundo3/datos_mundo3.gd` (clase `DatosMundo3`) para ajustarlos en un solo lugar. Los valores por objeto (velocidades, tiempos) son `@export` en cada escena de `Scenes/Mundo3/Objetos/`.

Estado de cada valor: **P** = propuesto (pendiente de aprobación de Daniel/Abdiel), **A** = aprobado.

## Máscara y filtro

| Parámetro | Valor | Estado | Dónde |
|---|---|---|---|
| Filtro máximo | 100 | P | `FILTRO_MAXIMO` |
| Gasto por disparo del purificador | 6 % | P | `FILTRO_POR_DISPARO` |
| Gasto por segundo dentro de una nube | 7 %/s | P | `FILTRO_EN_SMOG` |
| Aviso de filtro bajo | ≤ 25 % | P | `FILTRO_BAJO` |
| Velocidad sin filtro | ×0.6 (≈ 3.9 m/s) | P | `FACTOR_VELOCIDAD_SIN_FILTRO` + `lentitud_sin_filtro.gd` |
| Daño por quedarse sin filtro | **ninguno** (tos + lentitud) | P | regla del instructivo |
| Estación de filtrado (gratis) | recarga hasta 60 % | P | `FILTRO_ESTACION_GRATIS` |
| Dispensador: costo de un filtro completo | 2 oxígeno | P | `OXIGENO_POR_FILTRO` |
| Filtro suelto (pickup) | +40 % | P | `FILTRO_RECOGIBLE` |
| Encender una torre del jefe | 30 % de filtro | P | `FILTRO_POR_TORRE` |
| Filtro inicial 3-1 / 3-2 / 3-3 | 45 / 50 / 80 % | P | `FILTRO_INICIAL` de cada nivel |
| Al reaparecer con menos de 60 % | se repone a 60 % | P | `NivelMundo3._al_reaparecer_nivel` |

El oxígeno es una moneda del Mundo 3 (`tipo_moneda = "oxigeno"`), no da XP y nunca queda en negativo: el dispensador no entrega filtro si no alcanza.

## Golpes necesarios

| Objetivo | Golpes | Herramienta | Estado |
|---|---|---|---|
| Nube ligera / media | 2 | Purificador | P |
| Nube densa | 4 | Purificador | P |
| Robot emisor | 3 | Purificador | P |
| Robot saboteador (solo cuando baja) | 2 | **Limpieza (agua)** | P |
| Escudo de una fuente del jefe | 3 | Purificador | P |
| Núcleo de Señor Smog | 6 | Purificador | P |
| Nubes del jefe (fase 1) | 1 cada una, 8 en total | Purificador | P |

## Tiempos y distancias (por objeto, `@export`)

| Objeto | Parámetro | Valor |
|---|---|---|
| Emisor | intervalo entre nubes / máx. nubes / radio | 7 s / 2 / 6 m |
| Robot emisor | velocidad / detección / aviso / recuperación | 1.6 m/s / 10 m / 1.2 s / 2.2 s |
| Robot emisor | intervalo de nubes / máx. nubes | 9 s / 2 |
| Saboteador | altura de vuelo / radio de vuelo | 6.5 m / 6 m |
| Saboteador | pausa entre sabotajes / aviso / sabotaje | 8 s / 2 s / 9 s |
| Saboteador | alcance de búsqueda | 30 m (14–16 m en 3-2) |
| Purificador de calle | radio de limpieza / ritmo | 9 m / 1 nube cada 1.5 s |
| Señor Smog | nubes vivas máx. / ritmo de nubes / ataque | 4 / 3 s / 5.5 s (fase 1), 7 s (fases 2–3) |
| Niebla 3-2 | tamaño N1 | 30 × 24 m |

## XP (propuesta)

| Acción | XP |
|---|---|
| Nube | 10 |
| Nube grande | 20 |
| Emisor apagado | 25 |
| Robot emisor | 20 |
| Saboteador | 20 |
| Purificador de calle reparado | 20 |
| Fuente del jefe apagada | 30 |
| Torre encendida | 30 |
| Completar nivel | 60 |
| Completar nivel del jefe | 120 |

Cada recompensa se registra por ID (`dar_xp("tipo/ID")`), así que restaurar desde una baliza o reintentar no la duplica.

## Desbloqueo (propuesta mientras el Mundo 2 no esté integrado)

| Nivel | Requisito actual | Requisito cuando exista el Mundo 2 |
|---|---|---|
| 3-1 | completar 1-3 (Rey Basurón) | completar 2-3 (Tronchador) |
| 3-2 | completar 3-1 | — |
| 3-3 | completar 3-2 | — |

Está en `DatosMundo3.REQUISITO`. Cambiar `"3-1": "1-3"` por `"3-1": "2-3"` al integrar el Mundo 2.
