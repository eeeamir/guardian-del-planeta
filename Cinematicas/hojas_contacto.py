"""Contact sheets of every captured panel; never substitutes for the source panels."""
import json,pathlib
from PIL import Image,ImageDraw
ROOT=pathlib.Path(__file__).resolve().parent
def main():
    m=json.loads((ROOT/'manifest.json').read_text(encoding='utf-8'))
    for group,ids in {'TG01_05':[f'TG{i:02}' for i in range(1,6)],'TG06_10':[f'TG{i:02}' for i in range(6,11)],'TE01_07':[f'TE{i:02}' for i in range(1,8)],'TE08_16':[f'TE{i:02}' for i in range(8,17)],'Historias':[e['id'] for e in m['entries'] if e['id'].startswith(('C','J'))]}.items():
        entries=[e for e in m['entries'] if e['id'] in ids]
        rows=[(e,s) for e in entries for s in e['shots']]
        columns=3;w=400;h=250
        # Split large groups into sheets of at most fifteen frames for readable inspection.
        for page,begin in enumerate(range(0,len(rows),15),1):
            chunk=rows[begin:begin+15];sheet=Image.new('RGB',(columns*w,((len(chunk)+columns-1)//columns)*h),'#101c32');draw=ImageDraw.Draw(sheet)
            for i,(e,s) in enumerate(chunk):
                x=(i%columns)*w;y=(i//columns)*h
                draw.text((x+8,y+4),e['id']+'/'+s['id'],fill='white')
                path=ROOT/s['image']
                if path.exists():sheet.paste(Image.open(path).resize((w,225)),(x,y+25))
                else:draw.text((x+8,y+90),'PENDIENTE',fill='#ffb36b')
            sheet.save(ROOT/f'Evidencias/{group}_{page:02}.jpg',quality=88)
if __name__=='__main__':main()
