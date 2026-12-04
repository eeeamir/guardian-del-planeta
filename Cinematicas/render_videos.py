#!/usr/bin/env python3
"""Render motion comics from real game captures. No placeholder art. Python 3 + FFmpeg."""
import argparse, json, subprocess, pathlib, shutil, tempfile, sys, wave
ROOT = pathlib.Path(__file__).resolve().parent
def run(*args):
    subprocess.run([str(a) for a in args], check=True)
def path(p):
    return ROOT / p
def timestamp(s):
    ms=round(s*1000); h,ms=divmod(ms,3600000); m,ms=divmod(ms,60000); sec,ms=divmod(ms,1000)
    return f"{h:02}:{m:02}:{sec:02},{ms:03}"
def main():
    ap=argparse.ArgumentParser()
    ap.add_argument("--id", action="append", help="Video ID; repeat or omit for all")
    ap.add_argument("--check", action="store_true")
    ap.add_argument("--draft", action="store_true", help="Allow missing voice/effects, NEVER missing official images")
    args=ap.parse_args()
    data=json.loads((ROOT/"manifest.json").read_text(encoding="utf-8"))
    entries=[e for e in data["entries"] if not args.id or e["id"] in args.id]
    if args.id and set(args.id)!={e["id"] for e in entries}: ap.error("Unknown ID")
    if not entries: ap.error("No entries")
    missing=[]
    for e in entries:
        for s in e["shots"]:
            for key in ("image","voice","effects"):
                if not path(s[key]).is_file() and (key=="image" or not args.draft):
                    missing.append(s[key])
    if missing:
        print("Missing production inputs:", *missing, sep="\n")
        return 2
    if args.check:
        print(f"Inputs present for {len(entries)} sequences"); return 0
    ff=shutil.which("ffmpeg")
    if not ff: ap.error("Install FFmpeg and add it to PATH")
    out=ROOT/"Exportados"; out.mkdir(exist_ok=True)
    music=ROOT.parent/data["official_music"]
    if not music.is_file(): ap.error("Official music missing")
    for e in entries:
        with tempfile.TemporaryDirectory(prefix="guardian-") as tmp:
            tmp=pathlib.Path(tmp); clips=[]; subtitles=[]; elapsed=0
            for i,s in enumerate(e["shots"]):
                sec=float(s["seconds"]); frames=round(sec*30)
                if path(s["voice"]).is_file():
                    with wave.open(str(path(s["voice"])), "rb") as w:
                        if w.getnframes()/w.getframerate()>sec: raise ValueError(f"Narration exceeds panel duration: {s['voice']}")
                zoom={"push_in":"1+0.08*on/"+str(max(1,frames-1)), "pull_out":"1.08-0.08*on/"+str(max(1,frames-1)), "pan_right":"1.08"}[s["camera"]]
                x="(iw-iw/zoom)*on/"+str(max(1,frames-1)) if s["camera"]=="pan_right" else "(iw-iw/zoom)/2"
                vf=f"scale=3840:2160:force_original_aspect_ratio=increase,crop=3840:2160,zoompan=z='{zoom}':x='{x}':y='(ih-ih/zoom)/2':d={frames}:s=1920x1080:fps=30,fade=t=in:st=0:d=0.3,fade=t=out:st={sec-0.3}:d=0.3,format=yuv420p"
                clip=tmp/f"{i:03}.mp4"
                cmd=[ff,"-hide_banner","-loglevel","error","-y","-i",path(s["image"])]
                for key in ("voice","effects"):
                    if path(s[key]).is_file(): cmd+=["-i",path(s[key])]
                    else: cmd+=["-f","lavfi","-i","anullsrc=r=48000:cl=stereo"]
                cmd+=["-filter_complex","[1:a]aresample=48000,apad[v];[2:a]aresample=48000,volume=0.35,apad[e];[v][e]amix=inputs=2:duration=longest:normalize=0,alimiter=limit=0.85[a]","-vf",vf,"-map","0:v:0","-map","[a]","-t",str(sec),"-c:v","libx264","-preset","fast","-crf","20","-c:a","aac","-ar","48000","-ac","2",clip]
                run(*cmd)
                clips.append(clip.name)
                subtitles += [str(i+1),f"{timestamp(elapsed)} --> {timestamp(elapsed+sec)}",s["narration"],""]
                elapsed+=sec
            (tmp/"list.txt").write_text("".join(f"file '{c}'\n" for c in clips),encoding="utf-8")
            (out/(e["id"]+".srt")).write_text("\n".join(subtitles),encoding="utf-8")
            run(ff,"-hide_banner","-loglevel","error","-y","-f","concat","-safe","0","-i",tmp/"list.txt","-stream_loop","-1","-i",music,"-filter_complex","[1:a]volume=0.10,aresample=48000[m];[0:a][m]amix=inputs=2:duration=first:normalize=0,alimiter=limit=0.9[a]","-map","0:v:0","-map","[a]","-c:v","copy","-c:a","aac","-ar","48000","-ac","2","-movflags","+faststart",out/(e["id"]+".mp4"))
            print("Rendered",e["id"])
    return 0
if __name__=="__main__": sys.exit(main())
