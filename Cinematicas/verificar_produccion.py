"""Evidence-based input/output QA. Editorial approval is deliberately separate."""
import argparse,hashlib,json,pathlib,re,subprocess,wave
from PIL import Image,ImageStat
from montaje import verify
ROOT=pathlib.Path(__file__).resolve().parent

def main():
    ap=argparse.ArgumentParser();ap.add_argument('--id',action='append');ap.add_argument('--decode',action='store_true');args=ap.parse_args()
    manifest=json.loads((ROOT/'manifest.json').read_text(encoding='utf-8'));rows=[];failed=False
    for entry in manifest['entries']:
        if args.id and entry['id'] not in args.id:continue
        row={'id':entry['id'],'title':entry['title'],'errors':[],'shots':[],'art_status':entry.get('art_status','unknown')}
        for shot in entry['shots']:
            sr={'id':shot['id']}
            try:
                image_path=ROOT/shot['image'];image=Image.open(image_path).convert('RGB')
                assert image.size==(1920,1080),'Image resolution'
                assert max(ImageStat.Stat(image.resize((96,54))).stddev)>5,'Empty or nearly flat image'
                sr['image_sha256']=hashlib.sha256(image_path.read_bytes()).hexdigest()
                with wave.open(str(ROOT/shot['voice'])) as voice:
                    sr['voice_seconds']=voice.getnframes()/voice.getframerate()
                    assert sr['voice_seconds']+.6<=shot['seconds'],'Clipped narration'
                assert (ROOT/shot['effects']).exists(),'Effects missing'
            except Exception as error:row['errors'].append(f"{shot['id']}: {error}")
            row['shots'].append(sr)
        try:
            video=ROOT/f"Exportados/{entry['id']}.mp4"
            row['video']=verify(video,sum(s['seconds'] for s in entry['shots']))
            subtitle=ROOT/f"Exportados/{entry['id']}.srt"
            content=subtitle.read_text(encoding='utf-8')
            assert len(re.findall(r' --> ',content))>=len(entry['shots']),'SRT cues missing'
            for block in content.strip().split('\n\n'):
                for line in block.splitlines()[2:]:assert len(line)<=46,'Subtitle line exceeds safe length'
            if args.decode:
                decoded=subprocess.run(['ffmpeg','-v','error','-i',str(video),'-map','0:v','-map','0:a','-f','null','-'],capture_output=True,text=True)
                assert decoded.returncode==0 and not decoded.stderr.strip(),decoded.stderr
                row['full_decode']='passed'
                audio=subprocess.run(['ffmpeg','-hide_banner','-i',str(video),'-vn','-af','volumedetect','-f','null','-'],capture_output=True,text=True)
                peak=re.search(r'max_volume: ([\-\d.]+) dB',audio.stderr)
                row['audio_peak_dbfs']=float(peak.group(1)) if peak else None
                assert peak and float(peak.group(1))<0,'Audio clipping or no measurable peak'
        except Exception as error:row['errors'].append(str(error))
        failed=failed or bool(row['errors']);rows.append(row)
        print(entry['id'],'OK' if not row['errors'] else row['errors'],flush=True)
    out=ROOT/'Evidencias'/('qa_'+('_'.join(args.id) if args.id else 'completa')+'.json')
    out.write_text(json.dumps({'passed':not failed,'entries':rows},ensure_ascii=False,indent=2),encoding='utf-8')
    return 1 if failed else 0

if __name__=='__main__':raise SystemExit(main())
