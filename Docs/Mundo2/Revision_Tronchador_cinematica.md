# Tronchador: animaciones, presentación y derrota

- Solo 2-3: distancia de cámara 1.44 × la original (otro 20 % respecto al ajuste previo), sin cambiar el FOV de juego.
- Al entrar a la arena después de abrir la barrera, se utiliza `CamaraJefe`, se bloquea temporalmente al jugador y se presenta el jefe. Se guarda si ya se presentó para no repetir la secuencia al reanudar.
- Botones rojos con cuerpo físico independiente, basados en `parte_jefe.gd` del Rey Basurón. Dos botones de 4 impactos para las sierras, dos de 3 para los lanzadores, uno de 8 para el núcleo. El cuerpo no recibe daño directo. Las parcelas siguen protegiendo el núcleo.
- Animaciones procedurales de reposo, anticipación, lanzamiento y reacción a impactos. Los puntos débiles y el cuerpo físico siguen la pose.
- Derrota: dos pisotones alternados, caída, fragmentos y onda verde, desaparición y flores. La cámara vuelve al jugador; la salida no se activa antes de terminar la secuencia. Se conserva el reciclaje de los restos del jefe.
- Se conservaron el mapa y la escena originales, el balance, las fases y el sistema de recargas.

## Validación
Se revisaron las referencias de scripts y recursos, el flujo de estados y los casos de QA. El motor Godot no está instalado en el entorno de edición, por lo que las pruebas de ejecución y el ajuste visual exacto de la ubicación de los botones quedan pendientes. Abrir `Scenes/Mundo2/nivel_3_tronchador.tscn` y recorrer la compuerta, los cinco puntos débiles y la derrota. Las animaciones son del modelo completo; no se añadieron clips esqueléticos ni movimientos individuales de las sierras.
