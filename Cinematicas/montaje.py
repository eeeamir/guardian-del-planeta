"""Validated 1080p motion-comic assembly. Uses only manifest production inputs."""
import argparse, concurrent.futures, hashlib, json, pathlib, shutil, subprocess, tempfile, textwrap, wave
ROOT = pathlib.Path(__file__).resolve().parent

def run(cmd, **kw):
    return subprocess.run([str(x) for x in cmd], check=True, **kw)

def timestamp(sec):
    h, ms = divmod(round(sec*1000), 3600000)
    m, ms = divmod(ms, 60000)
    s, ms = divmod(ms, 1000)
    return f'{h:02}:{m:02}:{s:02},{ms:03}'

def cues(shot, start=0):
    groups = textwrap.wrap(shot['narration'], 88, break_long_words=False, break_on_hyphens=False)
    begin = start + .3
    available = min(float(shot['seconds'])-.6, float(shot.get('voice_seconds',shot['seconds']))+.15)
    total = sum(len(g) for g in groups)
    result = []
    for group in groups:
        end = begin + available*len(group)/total
        result.append((begin,end,'\n'.join(textwrap.wrap(group,46,break_long_words=False))))
        begin = end
    return result

def srt(path, rows):
    path.write_text('\n'.join(f'{i}\n{timestamp(a)} --> {timestamp(b)}\n{t}\n' for i,(a,b,t) in enumerate(rows,1)),encoding='utf-8')

def probe(path):
    return json.loads(subprocess.check_output(['ffprobe','-v','error','-show_format','-show_streams','-of','json',str(path)],text=True,encoding='utf-8'))

def verify(path, duration):
    data = probe(path)
    video = next(s for s in data['streams'] if s['codec_type']=='video')
    audio = next(s for s in data['streams'] if s['codec_type']=='audio')
    assert (video['width'],video['height'],video['codec_name'],video['r_frame_rate']) == (1920,1080,'h264','30/1'), path
    assert audio['codec_name']=='aac', path
    assert abs(float(data['format']['duration'])-duration)<.2, path
    return {'duration':float(data['format']['duration']),'bytes':path.stat().st_size,'sha256':hashlib.sha256(path.read_bytes()).hexdigest()}

def production_signature(entry,data,encoder):
    digest=hashlib.sha256(json.dumps(entry,sort_keys=True).encode()+pathlib.Path(__file__).read_bytes())
    for shot in entry['shots']:
        for key in ('image','voice','effects'):
            p=ROOT/shot[key];digest.update(p.read_bytes() if p.exists() else b'MISSING')
    music=ROOT.parent/data['official_music'];digest.update(music.read_bytes())
    digest.update(encoder.encode())
    return digest.hexdigest()

def render(entry,data,args):
    out=ROOT/'Exportados';out.mkdir(exist_ok=True)
    name=entry['id']+('_BORRADOR' if args.draft else '')
    dest=out/f'{name}.mp4'; receipt=out/f'{name}.json'
    signature=production_signature(entry,data,args.encoder);duration=sum(s['seconds'] for s in entry['shots'])
    music=ROOT.parent/data['official_music']
    if not args.force and dest.exists() and receipt.exists() and json.loads(receipt.read_text()).get('signature')==signature:
        verify(dest,duration); print('Sin cambios:',name,flush=True);return
    with tempfile.TemporaryDirectory(prefix='guardian-comic-') as directory:
        tmp=pathlib.Path(directory); subtitles=[];elapsed=0
        for i,shot in enumerate(entry['shots']):
            sec=shot['seconds'];frames=round(sec*30);camera=shot['camera']
            z={'push_in':f'1+0.065*on/{frames-1}','pull_out':f'1.065-0.065*on/{frames-1}','pan_right':'1.065','pan_up':'1.065'}.get(camera,'1')
            if entry['kind'].startswith('tutorial'):z='1'
            x=f'(iw-iw/zoom)*on/{frames-1}' if camera=='pan_right' else '(iw-iw/zoom)/2'
            y=f'(ih-ih/zoom)*(1-on/{frames-1})' if camera=='pan_up' else '(ih-ih/zoom)/2'
            srt(tmp/'panel.srt',cues(shot))
            title=entry['id']+'  /  '+entry['title']+('  [BORRADOR]' if args.draft else '')
            if entry.get('art_status')=='provisional':title+='  [ESCENA DE DESARROLLO]'
            (tmp/'title.txt').write_text(title,encoding='utf-8')
            actions=shot.get('capture_source',{}).get('actions',[])
            impact=any(a in ['shot','clean'] or a.startswith('tool:') for a in actions)
            flash=",drawbox=color=white@0.12:t=fill:enable='between(t,0.5,0.57)'" if impact else ''
            vf=(f"scale=2304:1296,zoompan=z='{z}':x='{x}':y='{y}':d={frames}:s=1536x864:fps=30"+flash+","
                "pad=1920:1080:192:80:color=0x0a1422,drawbox=x=188:y=76:w=1544:h=872:color=0x61d3ba:t=3,"
                "drawtext=fontfile='C\\:/Windows/Fonts/arialbd.ttf':textfile=title.txt:fontsize=30:fontcolor=0xe4faf1:x=52:y=25,"
                "subtitles=panel.srt:force_style='FontName=Arial,FontSize=12,PrimaryColour=&HFFFFFF,OutlineColour=&H22140A,BorderStyle=3,Outline=1,Shadow=0,MarginV=8,Alignment=2',"
                f"fade=t=in:st=0:d=0.22,fade=t=out:st={sec-.22}:d=0.22,format=yuv420p")
            cmd=['ffmpeg','-hide_banner','-loglevel','error','-y','-threads','2','-i',ROOT/shot['image']]
            for key in ('voice','effects'):
                p=ROOT/shot[key];cmd+=['-i',p] if p.exists() else ['-f','lavfi','-i','anullsrc=r=48000:cl=stereo']
            mix=('[1:a]aresample=48000,loudnorm=I=-17:TP=-2:LRA=7,adelay=300:all=1,apad[v];'
                 '[2:a]aresample=48000,volume=.25,adelay=500:all=1,apad[e];'
                 '[v][e]amix=inputs=2:duration=first:normalize=0,alimiter=limit=0.89:level=0[a]')
            codec=['-c:v','h264_qsv','-global_quality','20','-preset','medium','-look_ahead','0'] if args.encoder=='h264_qsv' else ['-c:v','libx264','-preset','veryfast','-crf','20','-threads','4']
            cmd+=['-filter_complex_threads','1','-filter_complex',mix,'-vf',vf,'-map','0:v','-map','[a]','-t',sec]+codec+['-c:a','aac','-b:a','192k','-ar','48000','-ac','2',tmp/f'{i:03}.mp4']
            run(cmd,cwd=tmp)
            subtitles+=cues(shot,elapsed);elapsed+=sec
        (tmp/'list.txt').write_text(''.join(f"file '{i:03}.mp4'\n" for i in range(len(entry['shots']))),encoding='utf-8')
        srt(out/f'{name}.srt',subtitles)
        staging=tmp/'complete.mp4'
        bed=f'[1:a]aresample=48000,volume=0.045,afade=t=in:d=0.4,afade=t=out:st={duration-.5}:d=0.5[m];[0:a][m]amix=inputs=2:duration=first:normalize=0,alimiter=limit=0.89:level=0[a]'
        run(['ffmpeg','-hide_banner','-loglevel','error','-y','-f','concat','-safe','0','-i',tmp/'list.txt','-stream_loop','-1','-i',music,'-filter_complex',bed,'-map','0:v','-map','[a]','-c:v','copy','-c:a','aac','-b:a','192k','-ar','48000','-ac','2','-movflags','+faststart',staging])
        result=verify(staging,duration);shutil.copy2(staging,dest)
        receipt.write_text(json.dumps({**result,'signature':signature,'encoder':args.encoder,'draft':args.draft,'audio_recipe':'continuous_music_1','subtitles':'burned + SRT','editorial_review':'pending'},indent=2),encoding='utf-8')
        print('Renderizado:',name,result['duration'],'s',flush=True)

def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--id',action='append');ap.add_argument('--check',action='store_true');ap.add_argument('--draft',action='store_true');ap.add_argument('--force',action='store_true');ap.add_argument('--jobs',type=int,default=1)
    ap.add_argument('--encoder',choices=['auto','libx264','h264_qsv'],default='auto')
    args=ap.parse_args();data=json.loads((ROOT/'manifest.json').read_text(encoding='utf-8'))
    entries=[e for e in data['entries'] if not args.id or e['id'] in args.id]
    if not entries or args.id and set(args.id)!={e['id'] for e in entries}:ap.error('ID desconocido')
    missing=[]
    for e in entries:
        for s in e['shots']:
            if s['seconds']<=.6:ap.error('Duración inválida')
            for key in ('image','voice','effects'):
                if not (ROOT/s[key]).is_file() and (key=='image' or not args.draft):missing.append(s[key])
            if (ROOT/s['voice']).is_file():
                with wave.open(str(ROOT/s['voice'])) as w:
                    if w.getnframes()/w.getframerate()+.6>s['seconds']:ap.error('Voz excede viñeta: '+s['voice'])
    if missing:print('Entradas pendientes:\n'+'\n'.join(missing));return 2
    if args.check:print(f'Entradas presentes: {len(entries)} videos, {sum(len(e["shots"]) for e in entries)} viñetas');return 0
    if not shutil.which('ffmpeg') or not shutil.which('ffprobe'):ap.error('Se requieren FFmpeg y ffprobe')
    if args.encoder=='auto':
        with tempfile.TemporaryDirectory(prefix='guardian-encoder-') as directory:
            test=subprocess.run(['ffmpeg','-hide_banner','-loglevel','error','-y','-f','lavfi','-i','color=c=black:s=1920x1080:r=30','-frames:v','2','-c:v','h264_qsv',str(pathlib.Path(directory)/'test.mp4')],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
            args.encoder='h264_qsv' if test.returncode==0 else 'libx264'
    print('Codificador:',args.encoder,flush=True)
    with concurrent.futures.ThreadPoolExecutor(max_workers=max(1,args.jobs)) as pool:list(pool.map(lambda e:render(e,data,args),entries))
    return 0
