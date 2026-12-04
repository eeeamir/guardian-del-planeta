"""Export with the standard Godot editor and a private official Web template.
The project's portable export preset is restored even if export fails.
"""
import argparse,pathlib,re,subprocess
from preparar_web import main as prepare
ROOT=pathlib.Path(__file__).resolve().parent
def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('--godot',default=str(pathlib.Path.home()/'.cache/guardian-audiovisual/godot-standard/Godot_v4.7.2-stable_win64_console.exe'))
    parser.add_argument('--output',default=str(ROOT.parent.parent/'Cinematicas_Entrega_Web/index.html'))
    args=parser.parse_args()
    template=prepare()
    output=pathlib.Path(args.output);output.parent.mkdir(parents=True,exist_ok=True)
    preset=ROOT.parent/'export_presets.cfg'
    original=preset.read_text(encoding='utf-8')
    patched=re.sub(r'^custom_template/release=.*$',f'custom_template/release="{template.as_posix()}"',original,count=1,flags=re.MULTILINE)
    try:
        preset.write_text(patched,encoding='utf-8')
        with (ROOT/'Evidencias/export_web_consola.log').open('w',encoding='utf-8') as log:
            result=subprocess.run([args.godot,'--headless','--path',str(ROOT.parent),'--export-release','Web',str(output),'--log-file',str(ROOT/'Evidencias/export_web.log')],stdout=log,stderr=subprocess.STDOUT)
    finally:
        preset.write_text(original,encoding='utf-8')
    print('EXPORTACION WEB',result.returncode,output,flush=True)
    return result.returncode
if __name__=='__main__':raise SystemExit(main())
