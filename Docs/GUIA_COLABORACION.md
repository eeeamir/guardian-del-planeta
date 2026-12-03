# Inicio del trabajo colaborativo — Guardián del Planeta

Repositorio: https://github.com/eeeamir/guardian-del-planeta

La base común incluye el Mundo 1 existente y 281 componentes de los mundos 2–5: 65/71/72/73 FBX, 171 materiales y sus metadatos. Los mundos nuevos todavía no tienen niveles ni mecánicas implementados. No crear carpetas con escenas falsas o scripts vacíos.

## Preparar una copia de trabajo

Requisitos: Git y Godot 4.7.2. Se probó la edición Mono/.NET 4.7.2 con renderizador Compatibility; el proyecto contiene GDScript y no tiene archivos C#, .csproj o .sln, por lo que no necesita código .NET. La edición estándar de la misma versión es adecuada para GDScript, aunque no se ejecutó esa edición en esta validación.

Si aún no tienes una copia local:

```powershell
git clone https://github.com/eeeamir/guardian-del-planeta.git
Set-Location guardian-del-planeta
git fetch origin --prune
git branch -r
```

Si ya tienes una copia, entra en ella y revisa `git status` antes de cambiar de rama. Si hay trabajo sin guardar, consérvalo mediante commits en su rama o una copia externa segura antes de actualizar. No uses reset --hard, clean, force push ni sobrescribas la carpeta con otra descarga.

## Rama de cada integrante

Las cuentas siguientes fueron indicadas por el equipo; los permisos de escritura dependen de las invitaciones del propietario. Ver una rama en este repositorio público permite leerla, pero no acredita permiso para publicar cambios.

Verificación de publicación (3 de diciembre de 2026): Daniel, Ismael y Madeleine tienen escritura; Abdiel es administrador/propietario. Edgar (aobg1608) solo tiene lectura: el propietario eeeamir debe concederle escritura mediante la configuración de colaboradores y Edgar deberá aceptar la invitación si corresponde. Hasta entonces puede clonar y probar, pero no publicar su trabajo en la rama remota.

| Integrante | Cuenta de GitHub | Rama personal | Destino de sus PR |
|---|---|---|---|
| Daniel Domínguez | Andres27dd | trabajo/m2-daniel | desarrollo/mundo-2 |
| Edgar Lorenzo | aobg1608 | trabajo/m2-edgar | desarrollo/mundo-2 |
| Ismael Ramos | IsmaelR-cpu | trabajo/m3-ismael | desarrollo/mundo-3 |
| Madeleine Velásquez | MadeleineVelasquez | trabajo/m3-madeleine | desarrollo/mundo-3 |
| Abdiel Badillo | eeeamir | qa/abdiel-jugabilidad | main, solo documentación aprobada |

Ejecuta únicamente el bloque de tu integrante desde la carpeta del repositorio. Estos comandos son para crear la rama local cuando todavía no existe:

Daniel:

```powershell
git fetch origin --prune
git switch --track origin/trabajo/m2-daniel
```

Edgar:

```powershell
git fetch origin --prune
git switch --track origin/trabajo/m2-edgar
```

Ismael:

```powershell
git fetch origin --prune
git switch --track origin/trabajo/m3-ismael
```

Madeleine:

```powershell
git fetch origin --prune
git switch --track origin/trabajo/m3-madeleine
```

Abdiel:

```powershell
git fetch origin --prune
git switch --track origin/qa/abdiel-jugabilidad
```

Si tu rama local ya existe, no ejecutes --track de nuevo: usa `git switch nombre-de-tu-rama`, revisa `git status` y, con el árbol limpio, ejecuta `git pull --ff-only`. Si Git indica divergencia, conserva tus commits y coordina su integración; no fuerces la actualización.

## Abrir Godot y encontrar recursos

En el gestor de proyectos de Godot 4.7.2, pulsa Importar y selecciona project.godot de esta copia. Espera la importación completa antes de abrir escenas. Conserva Compatibility; no cambies project.godot para solucionar problemas locales sin coordinación.

Los recursos nuevos están en Assets/Mundo 2, Mundo 3, Mundo 4 y Mundo 5, por categorías. Cada FBX es un componente completo: instancia su PackedScene desde el panel de archivos. Conserva sus piezas internas y pivotes para animación futura. Los materiales de Materiales/*.tres y los .fbx.import deben viajar con el modelo: contienen asociaciones portables res:// y parámetros originales de color, rugosidad, metalicidad, alfa y emisión.

No copies maestros .blend, capturas, cachés .godot, credenciales o configuraciones personales al repositorio. No se requieren los originales de Blender para importar estos recursos. Los recursos no añaden colisiones ni comportamiento; cada equipo los construirá en su desarrollo.

La organización futura es Scenes/Mundo2 y Scripts/Mundo2 para el bosque, Scenes/Mundo3 y Scripts/Mundo3 para aire. Se conservan Scenes/Mundo1, Objetos, Personajes e Interfaz; Scripts/Nivel, Sistemas e Interfaz; Assets/Guardian y Animations; Audio e Img. Assets/UI solo se añadirá si existe contenido real que lo requiera. No mover o renombrar archivos existentes para imponer este esquema.

## Responsabilidades

- Daniel: mecánicas forestales, herramientas, siembra, riego, enfriamiento/desarmado, máquinas enemigas y Tronchador; coordinación de sistemas compartidos e integración general.
- Edgar: recuperar su trabajo local previo sin perder cambios; tres escenarios del Mundo 2, colocación de assets, colisiones, plataformas, recorridos, arena y ambientación forestal; integración conjunta con Daniel.
- Ismael: purificador, máscara/filtros, smog, robots emisores/saboteadores, torres de purificación y mecánicas de Señor Smog.
- Madeleine: tres escenarios del Mundo 3, objetivos, edificios/decoración, colisiones, plataformas, arena, ambientación industrial y restauración visual.
- Abdiel: QA independiente, registro y reproducción de errores, comprobación de correcciones, dificultad, evidencias, clips tutoriales y revisión sonora. No corregir mecánicas directamente: registrar GitHub Issues o informes.

### Recuperación del trabajo de Edgar

Esta preparación no accede al computador de Edgar y no demuestra que su trabajo previo esté en GitHub. Antes de clonar encima de su proyecto o actualizarlo, debe conservar su carpeta completa y revisar git status, ramas y commits en su computador. Coordinar con Daniel la incorporación selectiva a trabajo/m2-edgar; no sustituir su carpeta ni descartar cambios.

## Guardar, revisar y publicar cambios

Guarda las escenas/scripts desde Godot, comprueba que funcionan y revisa las diferencias. Añade archivos concretos, incluyendo los metadatos necesarios; no uses git add . sin inspeccionar todos los cambios.

```powershell
git status
git diff
# Reemplaza la ruta siguiente por un archivo real de tu cambio.
git add -- "ruta/real/del/archivo"
git diff --cached
git commit -m "feat(mundo): describir el cambio realizado"
git push
```

Las ramas locales creadas con --track ya tendrán upstream. Si necesitas configurarlo, utiliza `git push -u origin nombre-de-tu-rama` en tu rama personal. El propietario debe conceder escritura mediante una invitación aceptada; no compartas contraseñas o tokens.

En GitHub, crea el Pull Request eligiendo base y compare según la tabla de flujo. Describe qué cambia, cómo se probó y qué queda pendiente. No crees PR vacíos entre ramas recién creadas. Cada integración futura requiere revisión y pruebas; no está autorizado automatizar merges futuros a main.

## Flujo de integración

| Origen | Destino | Coordinación |
|---|---|---|
| trabajo/m2-edgar | desarrollo/mundo-2 | Daniel y Edgar |
| trabajo/m2-daniel | desarrollo/mundo-2 | Daniel y Edgar |
| trabajo/m3-ismael | desarrollo/mundo-3 | Ismael y Madeleine |
| trabajo/m3-madeleine | desarrollo/mundo-3 | Ismael y Madeleine |
| desarrollo/mundo-2 | integracion/mundos-2-3 | Daniel |
| desarrollo/mundo-3 | integracion/mundos-2-3 | Daniel |
| integracion/mundos-2-3 | main | Revisión y pruebas de integración |
| qa/abdiel-jugabilidad | main | Únicamente documentación aprobada |

integracion/mundos-2-3 nace de main actualizado; desarrollo/mundo-2 y desarrollo/mundo-3 nacen de integración; cada rama personal nace de su rama de desarrollo. QA nace de main. No se preparan ramas de desarrollo de los mundos 4 y 5.

Para probar una rama sin incorporar código a QA, Abdiel puede usar una copia de trabajo separada. Con el destino inexistente:

```powershell
git fetch origin --prune
git worktree add --detach "..\guardian-prueba-m2" origin/desarrollo/mundo-2
```

Abrir el project.godot de esa copia para probar. Usar un perfil de pruebas aislado para no sobrescribir partidas personales. Registrar en QA el SHA probado, pasos, resultado esperado/observado y evidencia; no hacer merge del código de desarrollo hacia QA.

## Archivos compartidos: coordinar con Daniel

No editar simultáneamente sin acordar responsable y ventana de integración:

- project.godot.
- Scripts/guardian_guia_nivel1.gd.
- Scripts/Sistemas/progreso.gd.
- Scripts/Nivel/nivel_base.gd.
- Scripts/Interfaz/hud_nivel.gd.
- Scenes/Interfaz/hud_nivel.tscn.
- Scripts/seleccion_mundos.gd y Scenes/seleccion_mundos.tscn.
- Sistemas de configuración, sonidos e inventario.

Reutilizar la arquitectura existente y alojar las funciones específicas en los directorios de cada mundo cuando sea posible. Esta preparación no cambia ninguno de esos archivos ni las mecánicas del Mundo 1.

## Pendientes artísticos aplazados

| Mundo | Código | Componente |
|---|---|---|
| 2 | O13 | Robot cortador forestal |
| 2 | O14 | Máquina incendiaria |
| 2 | O15 | Tronchador |
| 3 | O18 | Señor Smog |
| 4 | O17 | Kraken Plástico |
| 5 | N15 | Nube transitable |
| 5 | O18 | Torbellino atmosférico |
| 5 | O19 | Solaris |

No están en la base de producción. Sus FBX permanecen en la entrega artística local Assets_Procesados/FBX/No_Aprobados, junto con sus maestros fuera del repositorio. El refinamiento será una tarea posterior. Si el equipo necesita un modelo temporal durante el desarrollo, debe identificarlo claramente como provisional; no convertirlo en sustitución artística definitiva ni crear modelos nuevos sin autorización.

## Animaciones o manipulación futura

Las fuentes no incluyen rigs ni acciones. Los 31 componentes marcados conservan piezas/pivotes para trabajo posterior; esta guía no crea animaciones. Listado derivado del inventario de autoría verificado:

| Mundo | Código | Componente | Estado artístico |
|---|---|---|---|
| 2 | O10 | Maquina_riego_enfriamiento | Definitivo |
| 2 | N35 | Aspersor_portatil | Variante |
| 2 | O13 | Robot_cortador_forestal | Pendiente artístico |
| 2 | O14 | Maquina_incendiaria | Pendiente artístico |
| 2 | O15 | Tronchador | Pendiente artístico |
| 3 | O06 | Turbina_de_ventilacion | Definitivo |
| 3 | O07 | Tuberia_en_arco_con_valvula | Definitivo |
| 3 | N18 | Valvula_independiente | Definitivo |
| 3 | N36 | Rejilla_de_ventilacion_con_turbina | Variante |
| 3 | O16 | Robot_emisor_terrestre | Definitivo |
| 3 | O17 | Robot_saboteador_volador | Definitivo |
| 3 | O18 | Senor_Smog | Pendiente artístico |
| 4 | O09 | Tortuga_marina | Definitivo |
| 4 | N27 | Tortuga_atrapada | Variante |
| 4 | N28 | Tortuga_liberada | Variante |
| 4 | N29 | Peces_ambientacion | Definitivo |
| 4 | O11 | Botas_criogenicas | Definitivo |
| 4 | N43 | Grua_recolectora | Definitivo |
| 4 | O15 | Barco_contaminante | Definitivo |
| 4 | O16 | Maquina_submarina_contaminante | Definitivo |
| 4 | O17 | Kraken_Plastico | Pendiente artístico |
| 5 | O09 | Antena_parabolica | Definitivo |
| 5 | N23 | Antena_parabolica_grande | Variante |
| 5 | O12 | Propulsor_avanzado | Definitivo |
| 5 | O13 | Botas_propulsoras_avanzadas | Definitivo |
| 5 | N39 | Ventilador_alta_velocidad | Definitivo |
| 5 | N41 | Torbellino_atmosferico_movil | Definitivo |
| 5 | N51 | Caja_suministros_abrible | Variante |
| 5 | O17 | Enemigo_volador_atmosferico | Definitivo |
| 5 | O18 | Torbellino_atmosferico | Pendiente artístico |
| 5 | O19 | Solaris | Pendiente artístico |

## Alcance de las verificaciones

Se comprobaron los 289 FBX en Blender/Godot y los 281 recursos aprobados en el proyecto de producción. La regresión automatizada básica cargó menú, selección y tres niveles, encontró Guardián/EcoBláster y comprobó movimiento. No equivale a una partida completa ni certifica dificultad, rendimiento de niveles futuros o ausencia de todos los defectos. Persisten tres mensajes preexistentes de Jolt relativos a escala no uniforme de Cuerpo; deben registrarse en QA sin corregir mecánicas durante esta preparación.
