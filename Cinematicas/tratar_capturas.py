"""Non-destructive to game assets; applies a subtle ink treatment to captured panels.
Receipts make processing idempotent. Recreate raw panels with capturar.py --force.
"""
import argparse,hashlib,json,pathlib
from PIL import Image,ImageChops,ImageEnhance,ImageFilter
ROOT=pathlib.Path(__file__).resolve().parent

def process(ids=None):
    manifest=json.loads((ROOT/'manifest.json').read_text(encoding='utf-8'))
    receipt=ROOT/'Evidencias/tratamiento.json'
    rows=json.loads(receipt.read_text(encoding='utf-8')) if receipt.exists() else {}
    for entry in manifest['entries']:
        if ids and entry['id'] not in ids:continue
        for shot in entry['shots']:
            path=ROOT/shot['image']
            if not path.exists():continue
            key=shot['image'];input_hash=hashlib.sha256(path.read_bytes()).hexdigest()
            if rows.get(key,{}).get('output_sha256')==input_hash:continue
            image=Image.open(path).convert('RGB')
            assert image.size==(1920,1080),path
            treatment='HUD preserved'
            if not entry['kind'].startswith('tutorial') and not (entry['id']=='C01' and shot['id']=='07'):
                image=ImageEnhance.Contrast(image).enhance(1.06)
                edge=image.convert('L').filter(ImageFilter.FIND_EDGES)
                edge=ImageChops.invert(edge.point(lambda v:min(255,max(0,v-30)*2)))
                image=Image.blend(image,ImageChops.multiply(image,Image.merge('RGB',(edge,edge,edge))),.22)
                treatment='contrast 1.06, ink edges 22%'
                if entry['id']=='C01' and shot['id'] in ['01','02']:
                    image=ImageEnhance.Brightness(image).enhance(.64)
                    treatment+=', night brightness 0.64'
                image.save(path,optimize=True)
            rows[key]={'input_sha256':input_hash,'output_sha256':hashlib.sha256(path.read_bytes()).hexdigest(),'treatment':treatment}
    receipt.write_text(json.dumps(rows,ensure_ascii=False,indent=2),encoding='utf-8')

if __name__=='__main__':
    ap=argparse.ArgumentParser();ap.add_argument('--id',action='append');args=ap.parse_args();process(args.id)
