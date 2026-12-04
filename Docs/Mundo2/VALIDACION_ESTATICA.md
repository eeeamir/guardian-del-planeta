# Revisión estructural previa a entrega
Comprobación remota de 13 archivos .tscn (tres niveles, selector, ocho prefabs y escena QA): referencias de recursos, identificadores de recursos internos, conteo load_steps y jerarquía declarada, sin inconsistencias detectadas. Validación separada del grafo de objetivos: IDs únicos por nivel, dependencias existentes en fase actual/anterior, simulación topológica de las rutas obligatoria y con opcionales, salida y tres EcoDatos por nivel.
| Nivel | Nodos declarados | Obligatorios | Opcionales | Acciones válidas mínimas sin ataques ni recargas |
|---|---:|---:|---:|---:|
| 1 | 98 | 6 | 1 | 12 |
| 2 | 105 | 8 | 1 | 13 |
| 3 | 135 | 14 | 1 | 23 |
La simulación del grafo es estática; no ejecuta GDScript ni comprueba colisiones, animaciones, rutas físicas, consumo real, guardado real, importación, controles o rendimiento. Las pruebas automatizadas de escena y M2-01 a M2-17 siguen pendientes de ejecución. No declarar mundo certificado ni integrar PR #2 hasta validación independiente. Modelos O13/O14/O15 provisionales y arte/sonidos de bosque pendientes de aprobación. La progresión global y otros mundos no se modifican.
