"""Download the documented local narrator once; no cloud speech service is used."""
import hashlib,json,pathlib,urllib.request
ROOT=pathlib.Path(__file__).resolve().parent
DEST=pathlib.Path.home()/'.cache/guardian-audiovisual'
BASE='https://huggingface.co/rhasspy/piper-voices/resolve/main/es/es_MX/ald/medium/'
FILES=['es_MX-ald-medium.onnx','es_MX-ald-medium.onnx.json','MODEL_CARD']
def main():
    DEST.mkdir(parents=True,exist_ok=True)
    rows=[]
    for name in FILES:
        path=DEST/name
        if not path.exists():urllib.request.urlretrieve(BASE+name,path)
        rows.append({'file':name,'source':BASE+name,'sha256':hashlib.sha256(path.read_bytes()).hexdigest(),'bytes':path.stat().st_size})
    (ROOT/'Evidencias/modelo_voz.json').write_text(json.dumps({'engine':'piper-tts 1.9.0 (GPL-3.0)','voice':'es_MX-ald-medium','dataset_license':'Unlicense','local_cache':str(DEST),'files':rows},indent=2),encoding='utf-8')
    (ROOT/'Evidencias/LICENCIA_VOZ.txt').write_text((DEST/'MODEL_CARD').read_text(encoding='utf-8'),encoding='utf-8')
    print('Narrador disponible:',DEST)
if __name__=='__main__':main()
