"""Reconcile published asset documentation with the measured optimization inventory."""
import json,re,sys
from pathlib import Path
root=Path(sys.argv[1]).resolve();out=root/'Docs/Optimizacion'
rows=json.loads((out/'all.json').read_text(encoding='utf-8'));lookup={(str(r['world']),r['code']):r for r in rows}
p=root/'Assets/LEEME_MUNDOS_2_5.md';text=p.read_text(encoding='utf-8')
old='La geometría base y las jerarquías se preservan. La cantidad de objetos puede ser elevada: medir coste de nodos y draw calls al construir niveles; no se fusionaron mallas ni se redujeron polígonos. Los LOD y shadow meshes generados por el motor son cachés de importación y no se incluyen en Git.'
new='Los modelos oficiales se optimizaron con reducción conservadora de geometría y consolidación de hojas estáticas no referenciadas. Se mantienen las piezas articulables, los pivotes y las jerarquías funcionales de enemigos, fauna y máquinas. Las fronteras de material y los patrones de color se protegen mediante simplificación planar cuando corresponde. Resultados, excepciones, comparaciones y pruebas en [Docs/Optimizacion](../Docs/Optimizacion/INFORME_FINAL.md). Los LOD y shadow meshes generados por el motor son cachés de importación y no se incluyen en Git.'
if old in text:p.write_text(text.replace(old,new),encoding='utf-8')
p=root/'Assets/TRAZABILIDAD_MUNDOS_2_5.md';text=p.read_text(encoding='utf-8')
if 'mallas_optimizadas' not in text:
    lines=[];count=0
    for line in text.splitlines():
        if line.startswith('|'):
            parts=[x.strip() for x in line.split('|')[1:-1]]
            if len(parts)==10:
                if parts[0]=='mundo':parts[8]='mallas_originales';parts.insert(9,'mallas_optimizadas')
                elif parts[0].startswith('---'):parts.insert(9,'---')
                elif (parts[0],parts[1]) in lookup:
                    r=lookup[(parts[0],parts[1])];parts[8]=str(r['original']['meshes']);parts.insert(9,str(r['final']['meshes']));count+=1
                line='| '+' | '.join(parts)+' |'
        lines.append(line)
    if count!=281:raise RuntimeError('Trazabilidad incompleta: '+str(count))
    lines+=['','Mallas medidas antes/después de optimizar los FBX oficiales; se conservan las fuentes y clasificaciones artísticas originales. Detalle en [Docs/Optimizacion](../Docs/Optimizacion/INFORME_FINAL.md).']
    p.write_text('\n'.join(lines)+'\n',encoding='utf-8')
else:
    lines=[]
    for line in text.splitlines():
        if line.startswith('|'):
            parts=[x.strip() for x in line.split('|')[1:-1]]
            if len(parts)==11 and (parts[0],parts[1]) in lookup:
                r=lookup[(parts[0],parts[1])];parts[8]=str(r['original']['meshes']);parts[9]=str(r['final']['meshes']);line='| '+' | '.join(parts)+' |'
        lines.append(line)
    p.write_text('\n'.join(lines)+'\n',encoding='utf-8')
print('Documentacion de assets reconciliada')
