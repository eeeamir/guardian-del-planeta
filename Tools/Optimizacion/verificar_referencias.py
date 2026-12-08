"""Verifica rutas literales completas y contratos de los generadores conservados.

No interpreta concatenaciones de GDScript: esas cargas se cubren con las
pruebas de los quince niveles y el grafo importado de dependencias.
"""
from pathlib import Path
import argparse
import json
import re

ROOT = Path(__file__).resolve().parents[2]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--salida', type=Path, required=True)
    args = parser.parse_args()
    checked = 0
    missing = []
    for folder in ['Scenes', 'Scripts', 'Tests', 'Tools', 'Art', 'Cinematicas']:
        for source in (ROOT / folder).rglob('*'):
            if source.suffix not in {'.gd', '.tscn', '.tres', '.gdshader', '.json'}:
                continue
            text = source.read_text(encoding='utf-8', errors='replace')
            for match in re.finditer(r'["\'](res://[^"\'\r\n]+)["\']', text):
                resource = match.group(1).removeprefix('res://')
                # Directorios/prefijos para concatenación y salidas de QA no
                # son entradas completas con una extensión de recurso.
                if not Path(resource).suffix or resource.startswith('Docs/'):
                    continue
                if '%d' in resource:
                    # Estas tres plantillas sólo seleccionan mundos avanzados.
                    # Los selectores anteriores tienen rutas explícitas.
                    assert resource in {'Scenes/Mundo%d/seleccion_desarrollo.tscn', 'Scenes/Mundo%d/jefe_visual.tscn'}, resource
                    for world in [4, 5]:
                        checked += 1
                        if not (ROOT / (resource % world)).is_file():
                            missing.append({'fuente': source.relative_to(ROOT).as_posix(), 'recurso': resource % world})
                    continue
                checked += 1
                if not (ROOT / resource).exists():
                    missing.append({'fuente': source.relative_to(ROOT).as_posix(), 'recurso': resource})
    catalog = json.loads((ROOT / 'Tools/Remodelacion/catalogo.json').read_text(encoding='utf-8'))
    for item in catalog:
        resource = item['path'].removeprefix('res://')
        checked += 1
        if not (ROOT / resource).is_file():
            missing.append({'fuente': 'Tools/Remodelacion/catalogo.json', 'recurso': resource})
    result = {'rutas_completas_verificadas': checked, 'referencias_ausentes': missing}
    args.salida.write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding='utf-8')
    print(json.dumps(result, ensure_ascii=False))
    raise SystemExit(bool(missing))


if __name__ == '__main__':
    main()
