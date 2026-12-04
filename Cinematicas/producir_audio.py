"""Local Spanish narration (Piper ald, Unlicense dataset), with reproducible receipts."""
import hashlib
import json
import math
import pathlib
import shutil
import subprocess
import wave
from piper_tts import PiperVoice, SynthesisConfig
from piper_tts.config import PiperConfig
import onnxruntime

ROOT = pathlib.Path(__file__).resolve().parent
MODEL = pathlib.Path.home() / '.cache/guardian-audiovisual/es_MX-ald-medium.onnx'


def main():
    manifest = json.loads((ROOT / 'manifest.json').read_text(encoding='utf-8'))
    options = onnxruntime.SessionOptions()
    options.intra_op_num_threads = 2
    options.inter_op_num_threads = 1
    options.execution_mode = onnxruntime.ExecutionMode.ORT_SEQUENTIAL
    voice = PiperVoice(config=PiperConfig.from_dict(json.loads(MODEL.with_suffix('.onnx.json').read_text())), session=onnxruntime.InferenceSession(str(MODEL), sess_options=options, providers=['CPUExecutionProvider']))
    settings = SynthesisConfig(length_scale=1.04, noise_scale=0.5, noise_w_scale=0.333, sentence_silence=0.18)
    receipts = []
    effects = {'TG03':'doble_salto', 'TG04':'disparo', 'TG05':'recoger', 'TG06':'clasificar_bien', 'TG07':'reparacion', 'TG08':'baliza', 'TG09':'moneda', 'TE01':'aviso_mugrin', 'TE02':'impacto', 'J01':'rugido_basuron'}
    for entry in manifest['entries']:
        for shot in entry['shots']:
            destination = ROOT / shot['voice']
            destination.parent.mkdir(parents=True, exist_ok=True)
            # Phonetic spelling affects audio only; the correct names remain in subtitles.
            spoken = shot['narration'].replace('EcoBláster', 'eco bláster').replace('ecobláster', 'eco bláster').replace('XP', 'experiencia').replace('HUD', 'indicadores')
            signature = hashlib.sha256((spoken + str(settings)).encode()).hexdigest()
            stamp = destination.with_suffix('.json')
            if not destination.exists() or not stamp.exists() or json.loads(stamp.read_text()).get('signature') != signature:
                with wave.open(str(destination), 'wb') as output:
                    voice.synthesize_wav(spoken, output, settings)
                stamp.write_text(json.dumps({'signature':signature, 'model':'es_MX-ald-medium', 'text':spoken}, ensure_ascii=False), encoding='utf-8')
            with wave.open(str(destination)) as source:
                duration = source.getnframes() / source.getframerate()
            shot['voice_seconds'] = round(duration, 3)
            shot['seconds'] = max(shot['seconds'], math.ceil((duration + 0.9) * 30) / 30)
            sound = effects.get(entry['id'], 'reparacion' if int(shot['id']) == len(entry['shots']) else 'impacto')
            if entry['id'] == 'C01':
                sound = 'ecodato' if shot['id'] in ['02','05','07'] else 'baliza'
            source = ROOT.parent / f'Audio/Efectos/{sound}.wav'
            dest = ROOT / shot['effects']
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(source, dest)
            receipts.append({'id':entry['id'], 'shot':shot['id'], 'voice_seconds':duration, 'effects_source':source.relative_to(ROOT.parent).as_posix(), 'voice_sha256':hashlib.sha256(destination.read_bytes()).hexdigest()})
        print('AUDIO', entry['id'], flush=True)
    (ROOT / 'manifest.json').write_text(json.dumps(manifest, ensure_ascii=False, indent=2)+'\n', encoding='utf-8')
    (ROOT / 'Evidencias/audio.json').write_text(json.dumps(receipts, ensure_ascii=False, indent=2), encoding='utf-8')


if __name__ == '__main__':
    main()
