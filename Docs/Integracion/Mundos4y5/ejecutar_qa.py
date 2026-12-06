"""Ejecutor local con perfil aislado, logs y límite real de tiempo.

Uso: python Docs/Integracion/Mundos4y5/ejecutar_qa.py 4
     python Docs/Integracion/Mundos4y5/ejecutar_qa.py import
GODOT puede indicar otra instalación compatible. No toca project.godot.
"""
from pathlib import Path
import json
import os
import re
import subprocess
import sys
import time

ROOT = Path(__file__).resolve().parents[3]
GODOT = os.environ.get('GODOT', 'C:/Users/allan/OneDrive/Documents/GODOT/Godot_v4.7.2-stable_mono_win64_console.exe')
target = sys.argv[1]
evidence = Path(__file__).resolve().parent / 'Evidencias'
evidence.mkdir(exist_ok=True)
override = ROOT / 'override.cfg'
if override.exists():
    raise SystemExit('Ya existe override.cfg; no se sobrescribe.')
world_name = target[:-1] if target in ('4v', '5v') else target
name = f'Guardian M{world_name} QA Codex 20261206'
override.write_text('[application]\nconfig/name="' + name + '"\nconfig/use_custom_user_dir=true\nconfig/custom_user_dir="GuardianCodexQA/20261206/M' + target + '"\n', encoding='utf-8')
args = [GODOT, '--path', str(ROOT)]
if target not in ('visual', 'visual4', '4v', '5v'):
    args.append('--headless')
if target == 'import':
    args += ['--editor', '--import']
elif target in ('integracion', 'visual', 'visual4'):
    args += ['res://Tests/Integracion/qa_mundos45.tscn']
    if target == 'visual4':
        args += ['--', '--solo-m4']
elif target == '2':
    args += ['res://Tests/Mundo2/qa_bosque.tscn']
elif target == 'regresion':
    args += ['res://Tests/Integracion/regresion.tscn']
else:
    args += [f'res://Tests/Mundo{world_name}/qa.tscn']
start = time.monotonic()
timed_out = False
try:
    with (evidence / f'qa_{target}.log').open('w', encoding='utf-8') as log:
        try:
            result = subprocess.run(args, stdout=log, stderr=subprocess.STDOUT, timeout=900 if target == 'import' else (600 if target.startswith('visual') else 300))
            code = result.returncode
        except subprocess.TimeoutExpired:
            timed_out = True
            code = 124
finally:
    override.unlink()
process_code = code
errors = len(re.findall(r'^(?:SCRIPT )?ERROR:', (evidence / f'qa_{target}.log').read_text(encoding='utf-8', errors='replace'), re.MULTILINE))
if code == 0 and errors:
    code = 1
summary = dict(command=args, process_exit_code=process_code, exit_code=code, engine_errors=errors, timed_out=timed_out, seconds=round(time.monotonic()-start, 2), isolated_user_dir=f'GuardianCodexQA/20261206/M{target}')
(evidence / f'qa_{target}.json').write_text(json.dumps(summary, indent=2), encoding='utf-8')
print(json.dumps(summary))
sys.exit(code)
