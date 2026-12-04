# Mundo 3 — Responsabilidades

El instructivo asigna el Mundo 3 a Madeleine (escenarios) e Ismael (mecánicas). **Ismael asumió también la parte de Madeleine**, así que en esta rama todo el Mundo 3 lo entrega Ismael. La tabla conserva la división original para que Abdiel y Daniel sepan qué revisar en cada parte.

| Área | Asignado originalmente | Entregado por | Archivos |
|---|---|---|---|
| Purificador, filtro, oxígeno, cartuchos | Ismael | Ismael | `herramientas_m3.gd`, `hud_m3.gd`, `lentitud_sin_filtro.gd`, máquinas |
| Emisores, nubes, robots emisor/saboteador | Ismael | Ismael | `emisor_smog.gd`, `nube_smog.gd`, `robot_*.gd`, `bola_smog.gd` |
| Señor Smog: estados, barra, avisos, transiciones | Ismael | Ismael | `senor_smog.gd`, `generador_jefe.gd`, `torre_aire.gd`, `nivel_3_3_senor_smog.gd` |
| Objetivos, guía, guardado por baliza | Ismael | Ismael | `nivel_mundo3.gd`, `nivel_3_*.gd` |
| Escenario 3-1 (calle, plaza de filtros, sector principal) | Madeleine | Ismael | `nivel_3_1_ciudad_humo.tscn` |
| Escenario 3-2 (sector industrial, niebla, rutas y recargas) | Madeleine | Ismael | `nivel_3_2_filtros.tscn`, `niebla_zona.gd` |
| Escenario 3-3 (repaso, baliza previa, arena, torres distinguibles) | Madeleine | Ismael | `nivel_3_3_senor_smog.tscn` |
| Croquis, inventario FBX | Madeleine | Ismael | `CROQUIS_M3.md`, `INVENTARIO_FBX_M3.md` |
| Mapa del Mundo 3 y acceso de desarrollo | Ismael | Ismael | `niveles_mundo_3.*`, `Desarrollo/prueba_mundo3.*` |
| Pruebas de aceptación | Ismael | Ismael | `PRUEBAS_M3.md`, `Docs/Mundo3/herramientas/` |

## Lo que queda en manos de otros

| Quién | Qué |
|---|---|
| **Daniel** | Aprobar el contrato propuesto y los parámetros; decidir si aplica el parche de `seleccion_mundos.gd` (CONTRATO §7); revisar que nada choque con los sistemas comunes. |
| **Daniel / Edgar** | Mundo 2. Al integrarlo: registrar `"sembrador"` en `Progreso.datos["herramientas"]` y cambiar el requisito de 3-1 a `2-3`. |
| **Abdiel** | Revisión de QA y recepción de los SHA de cada candidato. |
| **Modelado** | FBX definitivo de Señor Smog (M3 O18) y, si se quiere, música/sonidos propios. |
