# Inventario de assets nuevos

Fuentes originales del equipo intactas. Los archivos nuevos se guardan separados en `Art/RemodelacionDefinitiva`. La optimización consolida piezas estáticas dentro de cada pivote; conserva articulaciones, geometría y silueta. No se atribuye reducción de triángulos a una unión de mallas.

| Asset | Triángulos antes → después | Mallas antes → después | Materiales antes → después |
|---|---:|---:|---:|
| valla_marina | 572 → 572 | 13 → 1 | 1 → 1 |
| valla_celeste | 484 → 484 | 11 → 1 | 1 → 1 |
| muelle_modular | 440 → 440 | 10 → 1 | 1 → 1 |
| poste_muelle | 176 → 176 | 4 → 1 | 1 → 1 |
| palmera_costera | 616 → 616 | 14 → 1 | 1 → 1 |
| rocas_costera | 132 → 132 | 3 → 1 | 1 → 1 |
| vegetacion_floral | 748 → 748 | 17 → 1 | 1 → 1 |
| borde_costero | 176 → 176 | 4 → 1 | 1 → 1 |
| plataforma_celeste | 264 → 264 | 6 → 1 | 1 → 1 |
| levitador | 94 → 94 | 3 → 1 | 2 → 2 |
| nube_cubica | 264 → 264 | 6 → 1 | 1 → 1 |
| portal_marino | 484 → 484 | 11 → 1 | 3 → 3 |
| barrera_hoja | 484 → 484 | 11 → 1 | 1 → 1 |
| cartel_tutorial | 144 → 144 | 4 → 1 | 1 → 1 |
| estacion_aerea | 572 → 572 | 15 → 1 | 2 → 2 |
| jardin_restauracion | 1100 → 1100 | 25 → 1 | 1 → 1 |
| cangrejo_contaminante | 772 → 772 | 19 → 7 | 2 → 2 |
| dron_marino | 464 → 464 | 12 → 3 | 3 → 3 |
| dron_atmosferico | 464 → 464 | 12 → 3 | 3 → 3 |
| dron_tormenta | 464 → 464 | 12 → 3 | 3 → 3 |
| kraken_residuos | 1404 → 1404 | 39 → 1 | 1 → 1 |
| halo_solaris | 1320 → 1320 | 30 → 1 | 2 → 2 |
| aerogenerador | 308 → 308 | 7 → 2 | 1 → 1 |

[Galería antes/después](ComparacionAssets/index.html). Los renders usan vértices reales para fijar idéntico encuadre antes y después. Los materiales de vértices se validan también tras importar a Godot mediante `Tools/Definitiva/importar_kit.gd`.

Los archivos O17 y O19 no se reexportan ni sobrescriben: sus envoltorios de escena incorporan componentes nuevos y animación de pivotes.
