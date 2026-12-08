"""Optimiza únicamente capturas reales seleccionadas; conserva originales fuera del juego."""
import argparse,json,html
from pathlib import Path
from PIL import Image,ImageDraw
p=argparse.ArgumentParser();p.add_argument('--fuentes',required=True);p.add_argument('--galeria',required=True);a=p.parse_args()
root=Path(__file__).resolve().parents[2]
out=root/'Assets/UI/Integracion';mini=out/'mini';out.mkdir(parents=True,exist_ok=True);mini.mkdir(exist_ok=True)
galeria=Path(a.galeria);galeria.mkdir(parents=True,exist_ok=True)
fuentes=json.loads(Path(a.fuentes).read_text(encoding='utf8'));datos=json.loads((root/'Cinematicas/contenido_guardian.json').read_text(encoding='utf8'))
registros=[];tarjetas=[];lienzo=Image.new('RGB',(1280,205*((len(fuentes)+3)//4)),(12,25,31));d=ImageDraw.Draw(lienzo)
for i,(id,ruta) in enumerate(fuentes.items()):
 f=Path(ruta)
 if not f.exists():raise SystemExit('Falta captura seleccionada: '+str(f))
 im=Image.open(f).convert('RGB');im.thumbnail((1280,720),Image.Resampling.LANCZOS);im.save(out/(id+'.webp'),'WEBP',quality=84,method=6)
 im.thumbnail((320,180),Image.Resampling.LANCZOS);im.save(mini/(id+'.webp'),'WEBP',quality=76,method=6)
 x=i%4*320;y=i//4*205;lienzo.paste(im,(x,y));d.text((x+8,y+182),id,fill='white')
 usos=[k for k,v in datos['contenidos'].items() if id in v.get('imagenes',[v['imagen']])]+[k for k,v in datos['niveles'].items() if v['imagen']==id]
 if id.startswith('FIN'):usos.append('C06')
 registros.append({'id':id,'origen':str(f),'uso':usos,'bytes':(out/(id+'.webp')).stat().st_size,'resolucion':list(Image.open(out/(id+'.webp')).size)})
 tarjetas.append('<figure><img src="'+html.escape(str(out/(id+'.webp')))+'"><figcaption>'+id+' · '+html.escape(', '.join(usos))+'</figcaption></figure>')
lienzo.save(galeria/'hoja_contacto.jpg',quality=88)
(galeria/'inventario.json').write_text(json.dumps(registros,ensure_ascii=False,indent=2),encoding='utf8')
(galeria/'galeria.html').write_text('<!doctype html><meta charset="utf-8"><title>Capturas reales del Guardián</title><style>body{background:#0c191f;color:#f1e8c9;font:18px sans-serif}main{display:grid;grid-template-columns:repeat(auto-fit,minmax(360px,1fr));gap:16px}figure{margin:0}img{width:100%}</style><h1>Capturas reales · revisión del equipo pendiente</h1><p>Escenarios y estados preparados con Godot; no son imágenes generadas ni prueba de quince partidas completas.</p><main>'+''.join(tarjetas)+'</main>',encoding='utf8')
print(json.dumps({'imagenes':len(registros),'bytes':sum(r['bytes'] for r in registros),'miniaturas_bytes':sum(f.stat().st_size for f in mini.glob('*.webp'))}))
