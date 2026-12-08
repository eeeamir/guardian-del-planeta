"""Compara dos copias QA aisladas; nunca ejecutar sobre el proyecto personal.

Requiere qa_optimizacion_perfil.gd en ambas copias y perfiles GuardianCodexQA.
Ejemplo: --godot RUTA --antes COPIA_A --despues COPIA_B --salida EVIDENCIAS
--orden antes,despues,despues,antes --casos "4-3 arena,5-3 arena"
"""
from pathlib import Path
import argparse
import json
import os
import subprocess


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--godot', required=True)
    parser.add_argument('--antes', type=Path, required=True)
    parser.add_argument('--despues', type=Path, required=True)
    parser.add_argument('--salida', type=Path, required=True)
    parser.add_argument('--orden', default='antes,despues')
    parser.add_argument('--casos', default='')
    parser.add_argument('--capturas', action='store_true', help='Capturar la primera ejecución')
    args = parser.parse_args()
    args.salida.mkdir(parents=True, exist_ok=True)
    roots = {'antes': args.antes.resolve(), 'despues': args.despues.resolve()}
    for root in roots.values():
        config = root / 'override.cfg'
        if not config.is_file() or 'GuardianCodexQA/' not in config.read_text(encoding='utf-8'):
            raise SystemExit(f'Falta perfil QA aislado: {root}')
    results = []
    for index, phase in enumerate(args.orden.split(','), start=1):
        root = roots[phase]
        name = f'{index:02d}_{phase}'
        output = args.salida / name
        output.mkdir(exist_ok=True)
        config = root / 'override.cfg'
        previous = config.read_bytes()
        env = os.environ.copy()
        env.update(QA_FISICA_ACTIVA='1', QA_BENCHMARK_CASOS=args.casos,
                   QA_BENCHMARK_RESULT=str((output / 'perfil.json').resolve()),
                   QA_BENCHMARK_CAPTURAS='1' if args.capturas and index == 1 else '0')
        try:
            config.write_text('[application]\nconfig/name="Guardian M4 QA Comparacion"\n'
                              'config/use_custom_user_dir=true\n'
                              f'config/custom_user_dir="GuardianCodexQA/OptimizacionFinal/comparacion/{name}"\n', encoding='utf-8')
            with (output / 'perfil.log').open('w', encoding='utf-8') as log:
                run = subprocess.run([args.godot, '--path', str(root),
                                      'res://Tests/Definitiva/qa_optimizacion_perfil.tscn'],
                                     cwd=root, env=env, stdout=log,
                                     stderr=subprocess.STDOUT, timeout=1500)
            text = (output / 'perfil.log').read_text(encoding='utf-8', errors='replace')
            errors = [line for line in text.splitlines() if 'ERROR:' in line]
            results.append({'ejecucion': name, 'codigo': run.returncode, 'errores': errors})
            (args.salida / 'resultados.json').write_text(json.dumps(results, ensure_ascii=False, indent=2), encoding='utf-8')
            print(name, run.returncode, len(errors), flush=True)
            if run.returncode or errors:
                raise SystemExit('Comparación detenida: revisar registro')
        finally:
            config.write_bytes(previous)


if __name__ == '__main__':
    main()
