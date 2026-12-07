# Defectos y repetición de pruebas

| Caso | Hallazgo | Corrección / estado |
|---|---|---|
| RM-01 | El antiguo conjunto compartido de reciclaje sobresalía del muelle. | Se conserva su script y se instancia la estación marina original con escala y caja local adecuadas. |
| RM-02 | Los centros de los cruces se expresaron inicialmente en coordenadas globales, aunque la placa es hija del objetivo. | Conversión a coordenadas locales. La misma placa queda entre ambas orillas; los cuatro cruces del 4-3 pasan en ambos sentidos. |
| RM-03 | La cara superior del hielo quedaba 14 cm por encima del suelo e impedía caminar de forma continua. | Se alinea la cara superior a y=0. Retest físico 4-3: 61/61. |
| RM-04 | El residuo ACCESO conservaba una posición situada detrás de la barrera nueva. | Se coloca el nodo ResiduoAcceso en la antesala, conservando su ID ACCESO. El clic y la apertura se verifican. |
| RM-05 | Un muestreo de vida posterior a la devolución de cámara contabilizaba combate reanudado como daño de presentación. | La prueba vigila vida durante todo el bloqueo; se elimina el retardo diferido de entrada y se añade protección al devolver control. |
| RM-06 | Un turno de ataques basado en reloj absoluto podía caducar mientras el juego estaba pausado. | Cuenta regresiva de juego; prueba de conservación durante pausa añadida. |
| RM-07 | El ensayo ampliado disparaba a brazos durante su anticipación y a opcionales durante el cierre del jefe. | Se separa la prueba de acceso a blancos del combate: riesgos desactivados solo en ese ensayo, fases preparadas y espera explícita del cierre. El juego conserva sus ataques. Se preserva el log inicial de integración. |
| RM-08 | Las nubes de contaminación decorativas no reflejaban la recuperación local. | Se agrupan por sector y desaparecen al completar sus objetivos correspondientes; no se alteran las nubes de fondo. |
| RM-10 | El muelle nuevo quedaba bajo el submarino y una de las redes de fauna. | Se trasladan a la segunda franja de agua; se repiten los clics físicos en 4-1/4-2. |
| RM-09 | Muestras gráficas breves inferiores a 30 FPS, especialmente cerca de los jefes. | Se ejecuta perfil comparativo de HUD, sombras, animación y decoración. No se declara aprobado el rendimiento sostenido. |

Los escenarios de blancos usan posicionamiento y preparación explícitos, no certifican una partida continua. Los registros de aceptación conservan pendientes las pruebas humanas y las contingencias no recorridas.
