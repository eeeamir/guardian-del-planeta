# Balizas de un solo uso y mejoras de combate forestal

Base: guardian-del-planeta(7).zip. Se conservaron escenas y recursos originales.

- La primera activación de cada baliza recarga los depósitos y emite una señal de guardado. La baliza sale del grupo interactuable, se mantiene como checkpoint y no puede volver a recargar al presionar E, incluso si se restaura un checkpoint. Los guardados automáticos de fases de los jefes siguen funcionando. Se conserva la recuperación de municiones al cargar un checkpoint en los mundos 1–3, no como interacción repetible.
- El dispensador y el semillero conservan sus precios y funciones. La guía forestal descarta balizas usadas y, si faltan nitrógenos, sugiere recoger o clasificar residuos cuando sea posible.
- Animación de máquinas: giro, balanceo, preparación, retroceso y reacción visual al impacto, inspirados en Mugrin. Se anima solo el pivote visual. Talador mantiene 3 impactos de vida y 3 residuos metálicos al morir.
- Talador: intervalo 2.8 → 1.8 s; aviso 0.75 → 0.55 s; detección 11 → 16 unidades; proyectil 10 → 16 unidades/s, vida 1.5 → 1.65 s (alcance teórico máximo 26.4 unidades). Las sierras siguen siendo no teledirigidas, con daño de 1 corazón y detección de obstáculos por raycast. Los parámetros del ataque del Talador son comunes a Mundo 2.

## Verificación
Se actualizaron QA de los mundos 2, 3, 4 y 5 para comprobar el bloqueo de la segunda interacción y la persistencia del estado. Se verificó el ZIP y la conservación de las escenas. No se ejecutó Godot: validar visualmente las poses, el alcance y el balance de combate, y ejecutar las suites QA en una copia aislada.
