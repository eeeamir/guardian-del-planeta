"""Generate inventory CSVs, measured summaries and contact sheets from actual run outputs."""
import csv,json,sys,statistics,hashlib
from pathlib import Path
from collections import Counter
PROJECT=Path(sys.argv[1]).resolve();WORK=Path(sys.argv[2]).resolve();OUT=PROJECT/'Docs/Optimizacion'
def read(p):return json.loads(p.read_text(encoding='utf-8'))
def csv_write(name,rows):
    if not rows:return
    with (OUT/name).open('w',encoding='utf-8-sig',newline='') as f:
        writer=csv.DictWriter(f,fieldnames=list(rows[0]));writer.writeheader();writer.writerows(rows)
def inventory(row,final=False):
    s=row['final' if final else 'original']
    return dict(mundo=row['world'],codigo=row['code'],ruta=row['path'],categoria=row['category'],vertices=s['vertices'],aristas=s['edges'],caras=s['faces'],triangulos=s['triangles'],mallas=s['meshes'],superficies=s['surfaces'],materiales=len(s['materials']),dimensiones=json.dumps(s['dimensions']),animaciones=json.dumps(s['actions']),texturas=json.dumps(s['textures']),bytes=row.get('bytes_final',row['bytes_original']) if final else row['bytes_original'],dependencias=';'.join(row['dependencies']),sha256_original=row['sha256'])
def reports():
    audit=read(OUT/'audit.json');rows=read(OUT/'all.json')
    csv_write('INVENTARIO_ORIGINAL.csv',[inventory(r) for r in audit if r.get('world') in range(1,6) and 'error' not in r])
    csv_write('INVENTARIO_OPTIMIZADO.csv',[inventory(r,True) for r in rows if 'final' in r])
    result=[];summary=[]
    for r in rows:
        if 'final' not in r:continue
        a,b=r['original'],r['final']
        result.append(dict(mundo=r['world'],codigo=r['code'],ruta=r['path'],categoria=r['category'],vertices_originales=a['vertices'],vertices_finales=b['vertices'],caras_originales=a['faces'],caras_finales=b['faces'],triangulos_originales=a['triangles'],triangulos_finales=b['triangles'],reduccion_porcentual=round((1-b['triangles']/a['triangles'])*100,3),mallas_originales=a['meshes'],mallas_finales=b['meshes'],superficies_originales=a['surfaces'],superficies_finales=b['surfaces'],materiales_originales=len(a['materials']),materiales_finales=len(b['materials']),ratio_inicial=r['ratio_initial'],metodos=json.dumps(r['methods']),bytes_originales=r['bytes_original'],bytes_finales=r['bytes_final'],estado=r['status'],visual='ver hojas piloto; resto validacion geometrica',importacion='ver comparacion Godot',funcional='ver QA por nivel',observaciones=';'.join(r.get('errors',[]))))
    csv_write('COMPARACION_GEOMETRIA.csv',result)
    for w in range(1,6):
        group=[r for r in (audit if w==1 else rows) if r.get('world')==w and 'original' in r]
        before={key:sum(r['original'][key] for r in group) for key in ['triangles','meshes','surfaces']}
        after={key:sum(r.get('final',r['original'])[key] for r in group) for key in before}
        summary.append(dict(world=w,assets=len(group),before=before,after=after,reduction_percent=(1-after['triangles']/before['triangles'])*100))
    (OUT/'RESUMEN.json').write_text(json.dumps(dict(worlds=summary,statuses=dict(Counter(r.get('status','error') for r in rows))),ensure_ascii=False,indent=2),encoding='utf-8')
    print(json.dumps(summary,indent=2))
def sheets():
    from PIL import Image,ImageDraw,ImageFont
    font=ImageFont.truetype('C:/Windows/Fonts/arial.ttf',20);small=ImageFont.truetype('C:/Windows/Fonts/arial.ttf',16)
    pilot=read(OUT/'pilot.json'); dest=OUT/'Evidencias';dest.mkdir(exist_ok=True)
    for row in pilot:
        canvas=Image.new('RGB',(1280,1370),'#202735');draw=ImageDraw.Draw(canvas)
        a,b=row['original'],row['final']
        draw.text((15,8),f"Mundo {row['world']} | {Path(row['path']).stem}",font=font,fill='white')
        draw.text((15,38),f"Original: {a['triangles']} tris / {a['meshes']} mallas     Optimizado: {b['triangles']} tris / {b['meshes']} mallas",font=small,fill='white')
        draw.text((15,63),f"Ratio inicial {row['ratio_initial']} | Reduccion {100*(1-b['triangles']/a['triangles']):.1f}% | Original / optimizado en cada pareja",font=small,fill='white')
        for i,view in enumerate(['Frente','Lateral','Posterior','Superior','Isometrica']):
            x=(i%2)*640;y=100+(i//2)*420
            draw.text((x+8,y),view,font=font,fill='white')
            for j,version in enumerate(['base','pilot']):
                p=WORK/version/'renders'/f"M{row['world']}_{row['code']}_{i}.png"
                if p.exists():canvas.paste(Image.open(p).convert('RGB').resize((320,320)),(x+j*320,y+30))
        canvas.save(dest/f"M{row['world']}_{row['code']}.jpg",quality=88)
    thumbs=[]
    for p in sorted(dest.glob('M*.jpg')):
        im=Image.open(p);im.thumbnail((320,343));thumbs.append(im.copy())
    grid=Image.new('RGB',(1280,343*((len(thumbs)+3)//4)),'#202735')
    for i,im in enumerate(thumbs):grid.paste(im,((i%4)*320,(i//4)*343))
    grid.save(dest/'PILOTO_CONTACTO.jpg',quality=90)
if __name__=='__main__':
    if sys.argv[3]=='sheets':sheets()
    else:reports()
