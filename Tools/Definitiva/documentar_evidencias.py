"""Índices de evidencias; no convierte comprobaciones pendientes en aprobadas."""
from pathlib import Path
import json,shutil,html
ROOT=Path(__file__).resolve().parents[2]
OUT=ROOT/'Docs/Definitiva/Mundos4y5'
inventory=json.loads((ROOT/'Assets/RemodelacionDefinitiva/inventario_optimizacion.json').read_text(encoding='utf8'))
lines=['# Inventario de assets nuevos','', 'Fuentes originales del equipo intactas. Los archivos nuevos se guardan separados en `Art/RemodelacionDefinitiva`. La optimización consolida piezas estáticas dentro de cada pivote; conserva articulaciones, geometría y silueta. No se atribuye reducción de triángulos a una unión de mallas.','', '| Asset | Triángulos antes → después | Mallas antes → después | Materiales antes → después |','|---|---:|---:|---:|']
for e in inventory:
 a=e['antes'];d=e['despues'];lines.append(f'| {e["asset"]} | {a["triangulos"]} → {d["triangulos"]} | {a["mallas"]} → {d["mallas"]} | {a["materiales"]} → {d["materiales"]} |')
lines+=['','[Galería antes/después](ComparacionAssets/index.html). Los renders usan vértices reales para fijar idéntico encuadre antes y después. Los materiales de vértices se validan también tras importar a Godot mediante `Tools/Definitiva/importar_kit.gd`.','', 'Los archivos O17 y O19 no se reexportan ni sobrescriben: sus envoltorios de escena incorporan componentes nuevos y animación de pivotes.']
(OUT/'INVENTARIO_ASSETS.md').write_text('\n'.join(lines)+'\n',encoding='utf8')
gallery=OUT/'ComparacionNiveles';gallery.mkdir(exist_ok=True)
names=['ChatGPT Image Dec 6, 2026, 01_27_36 PM-1.png','ChatGPT Image Dec 6, 2026, 01_27_36 PM-2.png','ChatGPT Image Dec 6, 2026, 01_27_37 PM-3.png','ChatGPT Image Dec 6, 2026, 01_27_37 PM-4.png','ChatGPT Image Dec 6, 2026, 01_27_38 PM-5.png','ChatGPT Image Dec 6, 2026, 01_27_39 PM-6.png']
rows=[]
for index,(id,name) in enumerate(zip(['4-1','4-2','4-3','5-1','5-2','5-3'],names)):
 source=Path('C:/Users/allan/Downloads')/name
 if source.exists():shutil.copy2(source,gallery/(id+'_referencia.png'))
 rows.append(f'<article><h2>Nivel {id}</h2><div><figure><img src="{id}_referencia.png"><figcaption>Concepto proporcionado</figcaption></figure><figure><img src="../Evidencias/{id}_general.png"><figcaption>Escena real · captura disponible más reciente</figcaption></figure></div><details><summary>Cámara de jugador</summary><img src="../Evidencias/{id}_jugador.png"></details></article>')
(gallery/'index.html').write_text('<!doctype html><meta charset="utf-8"><title>Comparación de niveles</title><style>body{background:#142235;color:#edf4ff;font:16px system-ui;margin:24px}article{margin:40px auto;max-width:1400px}article div{display:flex;gap:18px}figure{margin:0;width:50%}img{width:100%;border-radius:8px}figcaption{padding:12px}details img{max-width:1100px}</style><h1>Conceptos y escenas reales</h1><p>Comparación de trabajo. Las capturas no constituyen aceptación artística ni certifican partidas completas. Las vistas generales usan una cámara frontal elevada uniforme; el ángulo de los conceptos puede diferir. Revise las fechas de captura y el estado de pruebas antes de considerar una entrega final.</p>'+''.join(rows),encoding='utf8')
print('Inventario e índices de comparación actualizados')
