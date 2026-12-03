# Diseño por sectores y parámetros (propuestos, no cifras del GDD)
## N1 — Raíces en peligro
Entrada segura (CP01, estación, exposición sembrador/riego) → P01/P02 → sector principal (CP02, C01/C02, P03/P04) → salida. Mirador lateral elevado con rampa y P05 opcional. Tres EcoDatos distribuidos. 6 obligatorios, 1 opcional; 98 nodos declarados.
## N2 — Incendios en la arboleda
Entrada segura → F01 e I01 → CP02 → F02/F03, I02, C01, P01/P02 → salida. Desvío elevado de madera P03 opcional. Suelo quemado y recuperación de sectores. 8 obligatorios, 1 opcional; 105 nodos declarados.
## N3 — Tronchador
Entrada/repaso P00/C00 → CP02 antes de arena → fase 1 (J01/J02, B01/B02) → fase 2 (F01/F02, L01/L02) → fase 3 (P01/P02/P03, N01) → salida. Mirador P04 opcional. Carcasa sólida, escudo visual y bloqueo lógico; límites de arena y espacio de circulación lateral. 14 obligatorios, 1 opcional; 135 nodos declarados.
## Parámetros
| Parámetro | Valor inicial |
|---|---|
| Vida, movimiento, salto, carrera | controlador original |
| Carga y coste de acción válida | 100 y 5, heredados |
| Alcance | 16, heredado |
| Radio ataque | 3.3, exportado |
| Intervalo/aviso | 5.5 s / 1.1 s, exportados |
| Daño por contacto y ataque | 1, invulnerabilidad heredada |
| Patrulla | eje y amplitud configurables |
| XP | 15 por obligatorio, 10 opcional, IDs persistentes |
| EcoDatos | 3 por nivel |
| Pasarelas | altura 0.8 / 0.8 / 0.6, con rampas |
| Restauración | objetivo completado + reciclaje en denominador, sectores visuales ligados a IDs |
## Escenas reutilizables
En Scenes/Mundo2/Objetos: PuntoPlantacion, ArbolJoven, FocoIncendio, Cortadora, Incendiaria, BrazoCortador, Lanzador, Nucleo. Vista coloreada del editor sustituida al iniciar por el modelo jugable. Propiedades: codigo único, fase, opcional, dependencias, eje/amplitud de patrulla, intervalo/radio/aviso. Ubicar sobre suelo/rampa, dejar acceso al objetivo y comprobar líneas de visión. Scripts comparten contrato recibir_herramienta, cambiado, aviso_incendio, aviso_corte, completo, restaurar. Escenas de nivel conservan los IDs declarados.
