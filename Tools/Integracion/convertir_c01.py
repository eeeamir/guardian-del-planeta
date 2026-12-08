"""Convierte el montaje aportado completo y verifica su decodificación antes de instalarlo."""
import argparse,subprocess
from pathlib import Path
p=argparse.ArgumentParser();p.add_argument('--ffmpeg',required=True);p.add_argument('--origen',required=True);p.add_argument('--destino',required=True);a=p.parse_args()
destino=Path(a.destino);temporal=destino.with_name(destino.stem+'.verificando.ogv');destino.parent.mkdir(parents=True,exist_ok=True)
try:
 subprocess.run([a.ffmpeg,'-hide_banner','-loglevel','error','-y','-i',a.origen,'-vf','scale=1280:720','-c:v','libtheora','-q:v','5','-c:a','libvorbis','-q:a','4','-pix_fmt','yuv420p',str(temporal)],check=True)
 subprocess.run([a.ffmpeg,'-hide_banner','-loglevel','error','-xerror','-i',str(temporal),'-f','null','-'],check=True)
 temporal.replace(destino)
finally:
 if temporal.exists():temporal.unlink()
print(destino, destino.stat().st_size)
