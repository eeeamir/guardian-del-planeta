# 🌎 Guardián del Planeta

**Un pequeño guardián, una gran misión.**

Guardián del Planeta es un videojuego educativo de acción y aventura en 3D, desarrollado en Godot Engine, que busca fomentar la conciencia ambiental mediante la limpieza de espacios contaminados, la clasificación de residuos y la restauración de ecosistemas.

El jugador asume el papel de un guardián equipado con herramientas tecnológicas que deberá utilizar para combatir la contaminación y devolverle la vida al planeta.

## 🎮 Características principales

- Estilo visual 3D Low Poly.
- Cámara isométrica.
- Cinco mundos, quince niveles jugables y cinco jefes con dificultad progresiva.
- Sistema de combate mediante el EcoBláster.
- Recolección y clasificación interactiva de residuos.
- Sistema de vida, stamina y energía para las botas.
- Sistema de experiencia y recolección de nitrógeno.
- Puntos de control mediante balizas.
- Enemigos con comportamientos y ataques personalizados.
- Animaciones de combate, efectos de partículas y ambientación sonora.
- Restauración visual del entorno conforme avanza el jugador.

## 🗺️ Mundo 1 — Comunidad sostenible

| Nivel | Nombre | Descripción |
|---|---|---|
| 01 | Comunidad | Limpia espacios urbanos, neutraliza enemigos y aprende a clasificar residuos. |
| 02 | Basura desde el aire | Enfrenta enemigos voladores, explora plataformas y recupera espacios contaminados. |
| 03 | Rey Basurón | Explora una planta de reciclaje industrial y enfréntate al jefe final. |

## 🌳 Mundo 2 — El bosque en peligro

Se desbloquea al derrotar al Rey Basurón. El resultado se guarda en la partida y cada nivel del bosque habilita el siguiente al completarse.

| Nivel | Nombre | Descripción |
|---|---|---|
| 01 | Raíces en peligro | Siembra, riega y desactiva los taladores. |
| 02 | Incendios en la arboleda | Apaga incendios y desactiva máquinas incendiarias. |
| 03 | Tronchador | Recupera la vegetación, desactiva los módulos de combate y expón el núcleo. |

El EcoBláster forestal dispone de Limpieza y riego, y Sembrador. El agua también enfría y desactiva las máquinas según su estado.

## Mundos 3, 4 y 5

| Mundo | Entorno | Jefe |
|---|---|---|
| 3 | Ciudad y contaminación del aire | Señor Smog |
| 4 | Costa y ecosistema marino | Kraken |
| 5 | Atmósfera y plataformas aéreas | Solaris |

Cada mundo contiene tres niveles. La progresión incorpora purificación, captura con red, estabilización, navegación acuática y vuelo según el nivel. Cada nivel conserva su baliza y el sistema de reanudación.

## 👾 Enemigos

### Mugrín
Criatura formada por residuos contaminantes que persigue al Guardián y lanza proyectiles de basura.

### Ala-Sucia
Enemigo volador que patrulla el escenario y realiza ataques en picada.

### Rey Basurón
Jefe final del Mundo 1. Su combate se divide en tres fases:

1. **Armadura contaminada:** limpieza de sus placas protectoras.
2. **Escudo protector:** neutralización de enemigos, clasificación de residuos y activación de las compactadoras.
3. **Núcleo expuesto:** enfrentamiento final mediante ciclos de limpieza y reciclaje.

## 🔫 EcoBláster

Herramienta tecnológica diseñada para combatir la contaminación sin destruir el medio ambiente.

Los modos se habilitan según el mundo y sus objetivos:

| Herramienta | Función | Estado |
|---|---|---|
| Limpieza / Limpieza y riego | Neutralizar contaminación, regar, enfriar y desactivar según el mundo | Disponible |
| Sembrador | Sembrar brotes | Mundos 2 y 5 |
| Purificador | Purificar espacios contaminados | Mundos 3 y 5 |
| Red | Capturar elementos contaminantes | Mundo 4 |
| Estabilizador | Estabilizar zonas afectadas | Mundo 5 |

## ♻️ Sistema de reciclaje

Los residuos recolectados deben clasificarse correctamente en cinco categorías:

- 🟡 Plástico
- 🔵 Papel y cartón
- 🟤 Orgánicos
- ⚪ Metal
- 🟢 Vidrio

Esta mecánica integra el aprendizaje ambiental directamente dentro de la jugabilidad.

## ⌨️ Controles

| Tecla | Acción |
|---|---|
| WASD | Movimiento |
| Shift | Correr |
| Espacio | Saltar |
| Ratón | Apuntar |
| Clic izquierdo | Disparar |
| E | Interactuar |
| Q | Cambiar modo del EcoBláster |
| Esc | Pausar |

## 🛠️ Tecnologías utilizadas

- Godot Engine 4
- GDScript
- Blender
- Modelos 3D en formato FBX
- Shaders y postprocesado
- Git y GitHub

## 📂 Estructura del proyecto

```text
Guardian del Planeta/
├── Assets/          # Modelos, texturas e interfaz
├── Audio/           # Música y efectos sonoros
├── Img/             # Recursos gráficos
├── Scenes/          # Escenarios, personajes y menús
├── Scripts/         # Mundo1–5, Personajes y Sistemas compartidos
├── Tests/           # Regresión, contratos y perfiles de rendimiento aislados
├── Tools/           # Importación, optimización y herramientas de autoría
├── Art/             # Fuentes de autoría; fuera de la exportación
├── Docs/            # Documentación y evidencias; fuera de la exportación
└── project.godot    # Configuración del proyecto
```

## 🚀 Instalación y ejecución

1. Clonar o descargar este repositorio.
2. Abrir Godot Engine 4.7.2, edición estándar (sin .NET) para exportar a Web.
3. Seleccionar la opción Importar.
4. Buscar el archivo `project.godot`.
5. Esperar a que Godot importe los recursos.
6. Presionar F6 para ejecutar una escena o F5 para iniciar el videojuego.

Para exportar, instalar las plantillas oficiales de la misma versión y usar el preset **Web**. `Docs`, `Tests`, `Tools` y las fuentes de `Art` quedan fuera del paquete; permanecen en el repositorio para mantenimiento y validación.

## 🎓 Propósito educativo

El proyecto busca demostrar que los videojuegos pueden utilizarse como herramientas de aprendizaje, promoviendo hábitos responsables relacionados con el reciclaje, la conservación ambiental y el manejo adecuado de los residuos.

## 📌 Estado del proyecto

- [x] Cinco mundos con tres niveles jugables cada uno.
- [x] Sistema de combate y movimiento.
- [x] Sistema de reciclaje.
- [x] Enemigos y jefe final.
- [x] Interfaz personalizada.
- [x] Cinemáticas de presentación y derrota.
- [x] Herramientas y sistemas específicos de los cinco mundos.
- [ ] Aceptación humana completa de los quince niveles.

## 👥 Desarrollo

Proyecto académico desarrollado en la Universidad Tecnológica de Panamá.

---

🌱 **El futuro del planeta está en tus manos. ¡Conviértete en su guardián!**
