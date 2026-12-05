# 🌎 Guardián del Planeta

**Un pequeño guardián, una gran misión.**

Guardián del Planeta es un videojuego educativo de acción y aventura en 3D, desarrollado en Godot Engine, que busca fomentar la conciencia ambiental mediante la limpieza de espacios contaminados, la clasificación de residuos y la restauración de ecosistemas.

El jugador asume el papel de un guardián equipado con herramientas tecnológicas que deberá utilizar para combatir la contaminación y devolverle la vida al planeta.

## 🎮 Características principales

- Estilo visual 3D Low Poly.
- Cámara isométrica.
- Mundos 1 y 2 con tres niveles jugables cada uno y dificultad progresiva.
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

El EcoBláster forestal dispone de Limpieza, Sembrador, Riego y Desarmador. Los niveles comienzan directamente; los tutoriales audiovisuales quedan para una integración posterior.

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

Cuenta con cinco modos previstos para la progresión del videojuego:

| Herramienta | Función | Estado |
|---|---|---|
| Limpieza | Neutralizar la contaminación | Disponible |
| Sembrador | Sembrar brotes | Mundo 2 |
| Riego | Regar, apagar incendios y enfriar máquinas | Mundo 2 |
| Desarmador | Desactivar maquinaria enfriada | Mundo 2 |
| Purificar | Purificar espacios contaminados | Futuro |
| Red | Capturar elementos contaminantes | Futuro |
| Estabilizar | Estabilizar zonas afectadas | Futuro |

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
├── Scripts/         # Lógica y sistemas del videojuego
└── project.godot    # Configuración del proyecto
```

## 🚀 Instalación y ejecución

1. Clonar o descargar este repositorio.
2. Abrir Godot Engine 4.
3. Seleccionar la opción Importar.
4. Buscar el archivo `project.godot`.
5. Esperar a que Godot importe los recursos.
6. Presionar F6 para ejecutar una escena o F5 para iniciar el videojuego.

## 🎓 Propósito educativo

El proyecto busca demostrar que los videojuegos pueden utilizarse como herramientas de aprendizaje, promoviendo hábitos responsables relacionados con el reciclaje, la conservación ambiental y el manejo adecuado de los residuos.

## 📌 Estado del proyecto

- [x] Mundo 1 con tres niveles jugables.
- [x] Sistema de combate y movimiento.
- [x] Sistema de reciclaje.
- [x] Enemigos y jefe final.
- [x] Interfaz personalizada.
- [x] Cinemáticas de presentación y derrota.
- [ ] Desarrollo de nuevos mundos.
- [ ] Implementación de herramientas adicionales.

## 👥 Desarrollo

Proyecto académico desarrollado en la Universidad Tecnológica de Panamá.

---

🌱 **El futuro del planeta está en tus manos. ¡Conviértete en su guardián!**
