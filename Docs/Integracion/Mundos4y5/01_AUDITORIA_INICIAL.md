# Auditoría inicial — mundos 4 y 5

Fecha: 6 de diciembre de 2026. Rama: `integracion/juego-completo`. Base: `7db7d3f03a771f791d43daf70616fdde3689dbb6`.

## Repositorio y conservación

Se ejecutó `git fetch origin` en el repositorio local original. El remoto termina en la base indicada, sin commits posteriores en esta rama. Se verificaron los seis commits solicitados y sus cambios, junto con las implementaciones actuales centralizadas. No se empleó main, merge, reset ni limpieza destructiva.

El checkout de cinemáticas estaba limpio en `desarrollo/cinematicas-tutoriales`. El checkout de optimización tenía modificaciones y archivos no seguidos de otro trabajo: se conservó íntegro. Se creó un worktree en `C:/Users/allan/.codex/worktrees/mundos45/guardian-del-planeta`, vinculado a la rama acordada y a este chat. Las otras copias no se editaron.

## Fuentes

Leídos los dos informes AUDITORIA_EDGAR, los parámetros de aceptación suministrados, documentación de M2 (contrato, pruebas, remodelaciones y revisiones), pruebas y contrato de M3, instrucciones de colaboración, recargas compartidas y código de M1–M5. Inspeccionadas las seis imágenes de referencia recibidas: recintos delimitados, senderos centrales, sectores y arenas diferenciadas.

El GDD completo y anteproyecto no se localizaron en el checkout, carpeta original ni adjuntos disponibles. Las referencias al GDD en informes anteriores no sustituyen esos documentos. Dependencia pendiente de suministro; no se atribuye conformidad integral al GDD.

## Entorno

Godot instalado: `4.7.2.stable.mono.official.ed1daf0bf`, compatible con `config/features=4.7`. Proyecto con GL Compatibility, Jolt, Fredoka, autoloads Configuracion, Progreso, Sonidos y CinematicasReservadas. Input Map conserva WASD/flechas, salto, carrera, Q, E, disparo, pausa y ayuda. Exportación configurada para Web; exportación final no certificada.

Importación real de 445 recursos finalizada. El primer arranque informó caché Fredoka ausente antes de importar; las suites posteriores cargaron la fuente sin ese error. Se detectaron rutas con mayúsculas incorrectas en banners de opciones y selector general. Evidencia: `Evidencias/importacion.log`.

Las pruebas usan override.cfg temporal con nombre y directorio de usuario exclusivo `GuardianCodexQA/20261206/...`. El ejecutor rechaza sobrescribir un override existente y lo retira al terminar, incluso con timeout. No cambia project.godot ni borra partidas del equipo.

## Clasificación inicial

| Área | Estado inicial | Evidencia / siguiente paso |
|---|---|---|
| Adaptadores y herencia M4/M5 | Implementado y carga verificada | Seis escenas cargan en suites existentes; M5 conserva configuración propia |
| Objetivos, dependencias, modos inválidos | Implementado, prueba lógica inicial favorable | M4 90/91; M5 114/115; no equivale a partida física |
| Balizas, fases y XP | Implementado, prueba lógica favorable | Activación única, restauración y ausencia de doble XP |
| Cierre de jefes en QA | Prueba desactualizada | Intenta terminar antes de finalizar minicinemática asíncrona |
| Hielo y vuelo físico | Implementado, pendiente de prueba adicional | Las suites originales saltan transporte físico |
| Municiones independientes | Implementado, pendiente de cobertura ampliada | Necesario verificar consumo y controles |
| Remodelación y modelos propios | Implementado, pendiente de revisión visual y humana | Se conserva geometría editable oficial y jefes low-poly |
| Menús generales | Implementado con defecto de rutas | Dos banners con discrepancias de mayúsculas |
| Narrativa audiovisual | Desactivada, integración conservada | CinematicasReservadas.HABILITADAS=false |
| 100 %, partida completa, rendimiento | Pendiente | No aprobar por inspección estática ni pruebas de métodos |
| Revisión artística y dos jugadores | Pendiente humana | No existen aprobaciones atribuibles al equipo |

Los 180 registros QA y los 239 requisitos individuales se conservan en las matrices. Las verificaciones parciales no se presentan como aceptación completa.

## Actualización por instrucción prioritaria

Se localizó después el anteproyecto Guardian_del_Planeta_TALLER2.docx, confirmado por el usuario, y el GDD PDF en la carpeta universitaria del Proyecto 2. La búsqueda inicial dentro del checkout no implicaba su ausencia en el equipo. Se leyeron las secciones de reglas y se contrastaron las bibliotecas originales. Ver 09_RECUPERACION_DISENO_ORIGINAL.md: la recuperación de O17/O19 y las botas sustituye la decisión inicial de conservar los sustitutos visuales.
