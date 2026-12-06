# Resultados reproducibles

Rama `integracion/juego-completo`, base `7db7d3f`. Godot `4.7.2.stable.mono.official.ed1daf0bf`, Jolt, Compatibility. Fecha: 6 de diciembre de 2026.

## Equipo y aislamiento

Windows 11, Intel Pentium Silver N6000, Intel UHD Graphics, RAM 7.81 GiB. El motor utiliza ANGLE/D3D11 por compatibilidad del controlador OpenGL. Capturas de ventana 1280×720, viewport del juego 1600×900. Muestras breves finales de M4: 31, 22 y 20 FPS para 4-1, 4-2 y 4-3, respectivamente; antes de agrupar decoración se observaron 14–17 FPS. No se midieron FPS sostenidos. 4-2 y 4-3 no alcanzan 30 FPS en estas muestras; no se certifica el objetivo de rendimiento. No hay una medición comparable final de M5.

`ejecutar_qa.py` configura un nombre y un directorio de usuario exclusivos mediante override.cfg temporal. Rechaza sobrescribir un override previo, impone timeout, guarda logs/JSON y retira el override. No toca project.godot ni partidas personales. Una salida 0 del motor con errores en el log se registra como fallo.

## Pruebas y límites

| Ejecución | Evidencia | Alcance |
|---|---|---|
| Importación final: 0 errores | qa_import.log/json | Importadores, fuentes y recursos; no sustituye cargar cada escena |
| Suite gráfica M4: 104/104 PASS, 0 errores | qa_4v.log/json | Tres niveles, dependencias, modos inválidos, balizas, fases/checkpoint/XP, estación incorrecta del núcleo, clasificación por HUD, opcionales, cálculo 100 % y derrota |
| Suite gráfica M5: 126/126 PASS, 0 errores | qa_5v.log/json | Tres niveles y cuatro fases de Solaris, dependencias, reciclaje, checkpoint, retorno de cámara y 100 % numérico |
| Integración gráfica: 289/289 PASS | qa_visual.log/json e integracion_visual.json | Entradas de movimiento/Q/E/clic, física de hielo y vuelo, recursos, inventario, presentación, placas de botas y núcleos originales; capturas del motor |
| Retest físico final M4: 150/150 PASS, 0 errores | qa_visual4.log/json e integracion_visual_m4.json | Repetido tras corregir la cota del litoral y agrupar decoración; muestras de FPS incluidas |
| Suite M2 existente | qa_2.log/json | 256/256 PASS, sin alterar sus pruebas ni fuentes |
| Regresión de carga | qa_regresion.log/json | 104 scripts y 15 escenas cargan; el ejecutor falla por tres errores físicos Jolt en M1-2 |
| Exportación GLB | recuperacion_jefes.json y recuperacion_blender.log | Reapertura en Blender, triángulos, límites, pivotes, hashes de originales sin cambio |

Los contadores definitivos de cada ejecución están en sus JSON/logs, no se suman como si fueran los 180 casos QA. Las matrices conservan pendientes cuando solo existe evidencia parcial.

Las suites lógicas llaman métodos de los objetivos y preparan inventario/estados. La prueba física también prepara condiciones para cada escenario de transporte. Los clics y teclas se inyectan mediante Input; las rutas de hielo se caminan con movimiento del controlador, y los vuelos usan move_and_collide y aterrizaje real. Esto es más cobertura que llamar únicamente métodos, pero no equivale a recorrer las seis misiones completas con un jugador independiente.

Los 100 % comprobados son resultados numéricos al completar objetivos y reciclaje por las reglas existentes. No se certifica que un jugador haya alcanzado físicamente cada secundario sin asistencia. Las pruebas de cinco instancias tampoco se presentan como cinco reinicios mediante el menú.

## Reproducción

Desde el worktree, con Python y Godot instalado en la ruta configurada:

```powershell
python Docs/Integracion/Mundos4y5/ejecutar_qa.py import
python Docs/Integracion/Mundos4y5/ejecutar_qa.py 4v
python Docs/Integracion/Mundos4y5/ejecutar_qa.py 5v
python Docs/Integracion/Mundos4y5/ejecutar_qa.py visual
python Docs/Integracion/Mundos4y5/ejecutar_qa.py visual4
python Docs/Integracion/Mundos4y5/ejecutar_qa.py 2
python Docs/Integracion/Mundos4y5/ejecutar_qa.py regresion
```

La variable de entorno GODOT permite indicar otra instalación compatible. El modo visual abre la ejecución del juego y guarda las capturas. No ejecutar dos objetivos del ejecutor a la vez: comparten el override temporal protegido. Los logs no se interpretan como aprobación si contienen FAIL, errores del motor, timeout o si faltó el cierre esperado.

Para reexportar los jefes sin guardar los originales:

```powershell
& 'C:\Program Files\Blender Foundation\Blender 3.6\blender.exe' -b --disable-autoexec --python-exit-code 1 --python Docs/Integracion/Mundos4y5/recuperar_jefes.py
```

## Evidencias y aceptación

Las imágenes `4-1` a `5-3` muestran vistas generales y cámara del jugador. Los sufijos `_botas` muestran hielo generado durante el desplazamiento marítimo, y `_presentacion` los jefes originales en sus minicinemáticas. `_derrota` muestra el retorno a la cámara del jugador tras cerrar el combate. `Inicial/` conserva imágenes anteriores de los sustitutos como comparación histórica; no son el estado final.

No se usaron imágenes generadas como evidencia de Godot. Los renders externos de las bibliotecas sirven solo para comparar procedencia y fidelidad. No se aprobaron artísticamente los modelos ni se atribuyó validación a Daniel, Edgar o Abdiel.

La regresión completa permanece pendiente por el hallazgo físico de M1-2 y por falta de partidas completas M1–M3. Sus archivos de escena y foco_contaminacion.gd coinciden con la base de esta intervención. No se alteraron para ocultar el hallazgo.

Los logs con sufijo inicial, importacion.log e integracion.json son históricos y pueden contener fallos corregidos. Los retests vigentes son qa_4v, qa_5v, qa_visual4, qa_import y qa_regresion; qa_visual conserva la cobertura de seis niveles previa al último ajuste del litoral M4. Los informes por nivel referencian el commit de código 068a81628bafddc9fd92889fc03eb1667a7ed056.
