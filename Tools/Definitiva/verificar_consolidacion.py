"""QA reproducible con perfiles aislados. No toca partidas ni opciones del jugador.

python Tools/Definitiva/verificar_consolidacion.py --godot RUTA_AL_EJECUTABLE
Agregar --visual para capturas/benchmark; --solo agua,smog para una selección.
"""
from pathlib import Path
import argparse
import json
import os
import shutil
import subprocess

ROOT = Path(__file__).resolve().parents[2]
CASOS = {
    "consolidacion": ("Tests/Definitiva/qa_consolidacion.tscn", [], 2, False),
    "m2": ("Tests/Mundo2/qa_bosque.tscn", [], 2, False),
    "m4": ("Tests/Mundo4/qa.tscn", [], 4, False),
    "m5": ("Tests/Mundo5/qa.tscn", [], 5, False),
    "agua": ("Tests/Definitiva/qa_agua.tscn", [], 4, False),
    "cielo": ("Tests/Definitiva/qa_cielo.tscn", ["--", "5-1", "5-2", "5-3"], 5, False),
    "presentacion": ("Tests/Definitiva/qa_presentacion.tscn", [], 4, True),
    "smog": ("Tests/Definitiva/qa_smog_visual.tscn", [], 3, True),
}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", default=shutil.which("godot") or shutil.which("godot4"))
    parser.add_argument("--visual", action="store_true")
    parser.add_argument("--solo", help="Nombres separados por coma: " + ",".join(CASOS))
    args = parser.parse_args()
    if not args.godot:
        parser.error("Indica --godot con un ejecutable de Godot 4.")
    nombres = args.solo.split(",") if args.solo else [n for n, c in CASOS.items() if args.visual or not c[3]]
    if any(n not in CASOS for n in nombres):
        parser.error("Caso desconocido.")
    if not args.visual and any(CASOS[n][3] for n in nombres):
        parser.error("Las pruebas gráficas requieren --visual.")
    override = ROOT / "override.cfg"
    if override.exists():
        parser.error("Existe override.cfg. Se conserva; no se inicia la prueba.")
    destino = ROOT / "Docs/Consolidacion/Evidencias"
    destino.mkdir(parents=True, exist_ok=True)
    entorno = os.environ.copy()
    entorno["QA_EVIDENCE_DIR"] = "Docs/Consolidacion/Evidencias"
    entorno["QA_RESULT"] = str(destino / "consolidacion.json")
    resultados = []
    # La creación exclusiva impide sobrescribir un override creado por otro proceso.
    with override.open("x", encoding="utf-8") as archivo:
        archivo.write("; Override temporal de QA de consolidación\n")
    try:
        for nombre in nombres:
            escena, extras, mundo, visual = CASOS[nombre]
            override.write_text(
                '[application]\n'
                f'config/name="Guardian M{mundo} QA Consolidacion"\n'
                'config/use_custom_user_dir=true\n'
                f'config/custom_user_dir="GuardianCodexQA/Consolidacion/{nombre}"\n',
                encoding="utf-8",
            )
            comando = [args.godot]
            if not visual:
                comando.append("--headless")
            comando += ["--path", str(ROOT), "res://" + escena] + extras
            log = destino / f"{nombre}.log"
            print("Ejecutando", nombre, flush=True)
            with log.open("w", encoding="utf-8") as salida:
                try:
                    proceso = subprocess.run(comando, cwd=ROOT, env=entorno, stdout=salida,
                                             stderr=subprocess.STDOUT, timeout=360)
                    codigo = proceso.returncode
                except subprocess.TimeoutExpired:
                    codigo = 124
            texto = log.read_text(encoding="utf-8", errors="replace")
            errores = any(t in texto for t in ["SCRIPT ERROR:", "ERROR:", "FAIL |", "FAIL M"])
            aprobado = codigo == 0 and not errores
            resultados.append({"caso": nombre, "salida": codigo, "aprobado": aprobado,
                               "renderizado": visual, "log": log.relative_to(ROOT).as_posix()})
            print(nombre, "PASS" if aprobado else "FAIL", "salida", codigo, flush=True)
    finally:
        override.unlink()
    (destino / ("ejecucion_" + "_".join(nombres) + ".json")).write_text(
        json.dumps(resultados, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return 0 if all(r["aprobado"] for r in resultados) else 1


if __name__ == "__main__":
    raise SystemExit(main())
