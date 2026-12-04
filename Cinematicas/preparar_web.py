"""Install only the correct Web release template from the official checked archive.

Godot .NET cannot export this GDScript project to Web. Use the standard editor.
The large distribution archive is streamed, SHA-256 checked, and removed after
extracting the single needed template; existing .NET templates are preserved.
"""
import hashlib,io,json,os,pathlib,zipfile
import requests
ROOT=pathlib.Path(__file__).resolve().parent
URL='https://github.com/godotengine/godot-builds/releases/download/4.7.2-stable/Godot_v4.7.2-stable_export_templates.tpz'
EXPECTED='f298490b8d44d934be425a5a65a51bf15f422428b229a06a6e11d9ffea248011'

def valid(path):
    if not path.is_file():return False
    try:
        with zipfile.ZipFile(path) as archive:
            names=archive.namelist()
            return any(name.endswith('.wasm') for name in names) and not any('AndroidManifest' in name for name in names)
    except zipfile.BadZipFile:return False

def main():
    folder=pathlib.Path.home()/'.cache/guardian-audiovisual/web-template'
    if folder.is_junction() or folder.is_symlink():
        raise RuntimeError('Use a real standard-template directory; do not overwrite a linked .NET template directory.')
    folder.mkdir(parents=True,exist_ok=True)
    destination=folder/'web_nothreads_release.zip'
    if valid(destination):print('Plantilla Web válida:',destination);return destination
    cache=pathlib.Path.home()/'.cache/guardian-audiovisual'
    cache.mkdir(parents=True,exist_ok=True)
    distribution=cache/'Godot_v4.7.2-stable_export_templates.tpz'
    digest=hashlib.sha256();size=0
    with requests.get(URL,stream=True,timeout=(30,180)) as response:
        response.raise_for_status()
        with distribution.open('wb') as output:
            for block in response.iter_content(1024*1024):
                output.write(block);digest.update(block);size+=len(block)
    if digest.hexdigest()!=EXPECTED:
        raise RuntimeError('Official distribution SHA-256 mismatch; nothing was installed')
    with zipfile.ZipFile(distribution) as archive:
        matches=[entry for entry in archive.infolist() if entry.filename.endswith('/web_nothreads_release.zip')]
        if len(matches)!=1:raise RuntimeError('Expected exactly one Web release template')
        payload=archive.read(matches[0])
    with zipfile.ZipFile(io.BytesIO(payload)) as inner:
        if not any(name.endswith('.wasm') for name in inner.namelist()):raise RuntimeError('Not a Web template')
    destination.write_bytes(payload)
    record={'source':URL,'distribution_sha256':EXPECTED,'download_bytes':size,'installed_file':str(destination),'installed_bytes':len(payload),'installed_sha256':hashlib.sha256(payload).hexdigest(),'distribution_removed':True}
    (ROOT/'Evidencias/plantilla_web.json').write_text(json.dumps(record,indent=2),encoding='utf-8')
    distribution.unlink()
    print('Instalada solamente la plantilla Web:',destination,len(payload),'bytes',flush=True)
    return destination

if __name__=='__main__':main()
