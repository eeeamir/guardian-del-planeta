"""Prepare isolated capture worktrees. Never writes game saves or merges branches."""
import argparse, concurrent.futures, json, pathlib, re, shutil, subprocess

ROOT = pathlib.Path(__file__).resolve().parent
PROJECT = ROOT.parent
SOURCES = PROJECT.parent / 'Cinematicas_Fuentes'

def name_source(world):
    config = SOURCES / f'M{world}' / 'project.godot'
    text = re.sub(r'^config/name=.*$', f'config/name="Guardian M{world} QA Captura"', config.read_text(encoding='utf-8'), flags=re.MULTILINE)
    config.write_text(text, encoding='utf-8')

def prepare(world, godot):
    target = SOURCES / f'M{world}'
    # These original resources are excluded by the historical .gitignore.
    for directory in ('Img', 'Audio', 'Assets/UI'):
        for source in (PROJECT / directory).rglob('*'):
            if source.is_file() and source.suffix != '.import':
                dest = target / source.relative_to(PROJECT)
                if not dest.exists():
                    dest.parent.mkdir(parents=True, exist_ok=True)
                    shutil.copy2(source, dest)
    name_source(world)
    cache = PROJECT / '.godot/imported'
    if cache.exists():
        shutil.copytree(cache, target / '.godot/imported', dirs_exist_ok=True)
    with (ROOT / f'Evidencias/import_M{world}.log').open('w', encoding='utf-8') as log:
        result = subprocess.run([godot, '--headless', '--path', str(target), '--editor', '--import'], stdout=log, stderr=subprocess.STDOUT)
    print(f'IMPORT M{world}: {result.returncode}', flush=True)
    return result.returncode

if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--godot', required=True)
    parser.add_argument('--worlds', nargs='+', type=int, default=[2,3,4,5])
    args = parser.parse_args()
    # Imports run serially to avoid exhausting memory with FBX conversion.
    for world in args.worlds:
        prepare(world, args.godot)
