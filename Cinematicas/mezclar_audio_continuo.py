"""Rebuild complete audio without re-encoding or changing any video packets."""
import json,pathlib,shutil,subprocess,tempfile
from montaje import production_signature,verify
ROOT=pathlib.Path(__file__).resolve().parent
def video_hash(path):
    return subprocess.check_output(['ffmpeg','-v','error','-i',str(path),'-map','0:v','-c','copy','-f','hash','-hash','sha256','-'],text=True).strip()
def main():
    data=json.loads((ROOT/'manifest.json').read_text(encoding='utf-8'))
    for entry in data['entries']:
        video=ROOT/f"Exportados/{entry['id']}.mp4";receipt=video.with_suffix('.json')
        previous=json.loads(receipt.read_text(encoding='utf-8'))
        if previous.get('audio_recipe')=='continuous_music_1':continue
        duration=sum(s['seconds'] for s in entry['shots'])
        before=video_hash(video)
        with tempfile.TemporaryDirectory(prefix='guardian-audio-') as directory:
            target=pathlib.Path(directory)/'continuous.mp4'
            command=['ffmpeg','-hide_banner','-loglevel','error','-y','-i',str(video)]
            filters=[];parts=[]
            for i,shot in enumerate(entry['shots']):
                voice=1+i*2;effect=voice+1;seconds=shot['seconds']
                command+=['-i',str(ROOT/shot['voice']),'-i',str(ROOT/shot['effects'])]
                filters += [f'[{voice}:a]aresample=48000,loudnorm=I=-17:TP=-2:LRA=7,aresample=48000,adelay=300:all=1,apad,atrim=duration={seconds},asetpts=PTS-STARTPTS[v{i}]',f'[{effect}:a]aresample=48000,volume=0.25,adelay=500:all=1,apad,atrim=duration={seconds},asetpts=PTS-STARTPTS[e{i}]',f'[v{i}][e{i}]amix=inputs=2:duration=first:normalize=0,alimiter=limit=0.89:level=0,aformat=sample_fmts=fltp:sample_rates=48000:channel_layouts=stereo[s{i}]']
                parts.append(f'[s{i}]')
            music=1+len(entry['shots'])*2
            command+=['-stream_loop','-1','-i',str(ROOT.parent/data['official_music'])]
            filters += [''.join(parts)+f'concat=n={len(parts)}:v=0:a=1[joined]',f'[{music}:a]aresample=48000,volume=0.045,afade=t=in:d=0.4,afade=t=out:st={duration-.5}:d=0.5[m]','[joined][m]amix=inputs=2:duration=first:normalize=0,alimiter=limit=0.89:level=0[a]']
            command+=['-filter_complex_threads','1','-filter_complex',';'.join(filters),'-map','0:v','-map','[a]','-t',str(duration),'-c:v','copy','-c:a','aac','-b:a','192k','-ar','48000','-ac','2','-movflags','+faststart',str(target)]
            subprocess.run(command,check=True)
            assert video_hash(target)==before,'Video packets changed during audio replacement'
            current=verify(target,duration)
            shutil.copy2(target,video)
        previous.update(current)
        previous.update(signature=production_signature(entry,data,previous.get('encoder','h264_qsv')),audio_recipe='continuous_music_1',video_packets_unchanged=True)
        receipt.write_text(json.dumps(previous,indent=2),encoding='utf-8')
        print('MEZCLA CONTINUA',entry['id'],flush=True)
if __name__=='__main__':main()
