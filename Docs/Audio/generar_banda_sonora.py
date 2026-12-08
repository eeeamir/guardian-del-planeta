import ctypes as C,numpy as np,subprocess,random
from pathlib import Path
O=Path(__file__).resolve().parents[2] / 'Audio' / 'BandaSonora';O.mkdir(exist_ok=True)
R=32000; L=C.CDLL('libfluidsynth.so.3'); P=C.c_void_p; I=C.c_int; D=C.c_double; S=C.c_char_p
def fn(n,a,r=I):
 f=getattr(L,n);f.argtypes=a;f.restype=r;return f
s=fn('new_fluid_settings',[],P)();fn('fluid_settings_setnum',[P,S,D])(s,b'synth.sample-rate',R);fn('fluid_settings_setnum',[P,S,D])(s,b'synth.gain',.6)
f=fn('new_fluid_synth',[P],P)(s);sf=fn('fluid_synth_sfload',[P,S,I])(f,b'/usr/share/sounds/sf2/default-GM.sf2',1)
pg=fn('fluid_synth_program_select',[P,I,I,I,I]);on=fn('fluid_synth_noteon',[P,I,I,I]);off=fn('fluid_synth_noteoff',[P,I,I]);cc=fn('fluid_synth_cc',[P,I,I,I]);reset=fn('fluid_synth_system_reset',[P]);wr=fn('fluid_synth_write_float',[P,I,P,I,I,P,I,I])
# original chord progressions, melody and arrangements
cfg=[('m1_dia_solar',90,[(48,[60,64,67,71]),(45,[57,60,64,67]),(41,[57,60,65,67]),(43,[55,59,62,69]),(52,[59,64,67,71]),(45,[60,64,67,72]),(41,[57,60,65,69]),(43,[55,60,62,67])],[24,11,73,48,33,89]),('m2_raices_heridas',99,[(50,[57,62,65,69]),(46,[58,62,65,69]),(48,[55,60,64,67]),(45,[57,60,64,67]),(43,[55,58,62,65]),(46,[58,62,65,69]),(50,[57,62,64,65]),(45,[57,61,64,67])],[15,10,71,48,33,89]),('m3_ciudad_sin_cielo',108,[(47,[54,59,62,66]),(43,[55,59,62,66]),(45,[57,60,64,66]),(42,[54,57,61,64]),(47,[54,59,62,65]),(40,[52,55,59,62]),(43,[55,59,62,66]),(42,[54,58,61,64])],[4,10,81,48,38,95]),('m1_rey_basuron',132,[(40,[52,55,59,62]),(40,[52,55,57,62]),(36,[48,52,55,59]),(38,[50,54,57,60]),(40,[52,55,59,64]),(43,[55,58,62,65]),(36,[48,52,55,62]),(35,[47,51,54,57])],[30,29,81,48,34,89]),('m2_tronchador',144,[(38,[50,53,57,60]),(38,[50,55,57,60]),(34,[46,50,53,57]),(36,[48,52,55,58]),(38,[50,53,57,65]),(41,[53,57,60,64]),(34,[46,50,53,60]),(33,[45,49,52,55])],[30,29,81,48,34,89]),('m3_senor_smog',150,[(35,[47,50,54,59]),(31,[43,47,50,54]),(33,[45,48,52,57]),(30,[42,46,49,52]),(35,[47,50,54,59]),(28,[40,43,47,52]),(31,[43,47,50,54]),(30,[42,46,49,54])],[30,29,81,48,38,61])]
for m,(name,bpm,prog,patch) in enumerate(cfg):
 reset(f);boss=m>=3;beat=60/bpm;bars=24;N=round(bars*4*beat*R);ev=[];rng=random.Random(100+m)
 for ch,p in enumerate(patch):
  pg(f,ch,sf,0,p);cc(f,ch,7,[88,72,83,68,100,58][ch]);cc(f,ch,10,[40,86,64,52,64,80][ch]);cc(f,ch,91,[36,46,34,45,12,45][ch]);cc(f,ch,93,14 if ch in (1,3,5) else 4)
 pg(f,9,sf,128,0);cc(f,9,7,106 if boss else 72);cc(f,9,91,22)
 def note(ch,n,t,d,v):
  a=round(t*beat*R);b=a+max(1,round(d*beat*R));ev.extend([(a,1,ch,n,int(v)),(b,0,ch,n,0)])
 for b in range(bars):
  k=b%8;sec=b//8;t=b*4;root,ns=prog[k]
  for j,n in enumerate(ns):
   note(3,n,t,3.85,(55 if boss else 38)+sec*3);note(5,n-12 if j<2 else n,t+.06*j,3.65,32+m*3)
  if not boss:
   for j,p in enumerate([[0,1.5,2.5],[0,1.5,2,3.5],[0,1,2.5,3.5]][m]):note(4,root if j!=2 else root+7,t+p,.72,66+sec*4)
   for j,i in enumerate([[0,2,1,3,2,1,3,2],[0,1,2,3,1,2,0,3],[0,2,1,0,3,1,2,1]][m]):
    if m==2 and j in (3,6) and sec!=1:continue
    note(0,ns[i]+(12 if m==0 and j in (3,7) else 0),t+j*.5,.43,50+sec*4+7*(j%2==0)+rng.randint(-4,4))
   for p in [0.75,2.75]:note(1,ns[(k+int(p))%4]+12,t+p,.9,43+sec*4)
   if k%2==0 or sec==1:
    for j,p in enumerate([.25,1.5,2.5,3.25]):
     if j==3 and sec==0:continue
     i=[[2,3,1,2],[2,1,3,0],[1,2,3,1]][m][(j+k//2)%4];note(2,ns[i]+12,t+p,.65 if j==3 else .85,52+sec*5)
   for p in ([0,2] if m==0 else [0,2.5] if m==1 else [0,1.5,2.5]):note(9,36,t+p,.12,43+m*8+sec*3)
   for p in [1,3]:note(9,38 if m==2 else 37,t+p,.12,42+m*5)
   for j in range(8):note(9,42,t+j*.5,.08,24+m*3+(j%2)*8)
  else:
   pat=[[0,.5,1.5,2,2.75,3.5],[0,.25,.75,1.5,2,2.5,3,3.5],[0,.5,.75,1.5,2,2.25,2.75,3.5]][m-3]
   for j,p in enumerate(pat):
    n=root if j%4!=3 else root+(7 if k%2==0 else 3);d=.18 if j%3 else .30
    for ch,v in [(0,90),(1,78)]:
     note(ch,n+12,t+p+.012*ch,d,v+sec*4);note(ch,n+19,t+p+.012*ch,d,v-17+sec*3)
    note(4,n,t+p,d+.08,96+sec*3);note(9,36,t+p,.10,98 if p%1==0 else 79)
   if k%2==0 or sec!=0:
    seq=[[0,2,1,3,2],[2,1,3,2,0],[1,3,2,0,3]][m-3]
    for j,p in enumerate([0,.75,1.5,2.5,3.25] if sec!=1 else [0,.5,1.5,2,3]):note(2,ns[seq[(j+k//2)%5]]+12,t+p,.62 if j!=3 else .72,73+sec*5+(6 if m==5 else 0))
   if m==5:
    for p in [0,2.5]:
     for n in ns[:3]:note(5,n+12,t+p,.6,76+sec*4)
   for p in [1,3]:note(9,38,t+p,.11,101+sec*4);note(9,40,t+p,.1,71)
   for j in range(8 if sec!=1 else 16):note(9,42,t+j*(.5 if sec!=1 else .25),.07,51+18*(j%2==0))
   if k%4==0:note(9,49,t,.5,90)
   if k==7:
    for j,n in enumerate([45,47,48,50]):note(9,n,t+3+j*.25,.12,82+j*3)
 # render two cycles for effects tails
 ev=sorted(ev+[(a+N,b,c,d,e) for a,b,c,d,e in ev]);y=np.zeros((2*N,2),np.float32);cur=0
 for a,typ,ch,n,v in ev:
  if a>=2*N:break
  if a>cur:
   ptr=y.ctypes.data+cur*8;wr(f,a-cur,ptr,0,2,ptr,1,2);cur=a
  if typ:on(f,ch,n,v)
  else:off(f,ch,n)
 if cur<2*N:
  ptr=y.ctypes.data+cur*8;wr(f,2*N-cur,ptr,0,2,ptr,1,2)
 y=y[N:].copy()
 # original cinematic sub and metal accents, stronger on final boss
 for b in range(bars):
  a=round(b*4*beat*R);z=round((b+1)*4*beat*R);t=np.arange(z-a,dtype=np.float32)/R;root,ns=prog[b%8];env=np.maximum(0,np.minimum(1,t/.09)*np.minimum(1,(len(t)/R-t)/.18))
  if m>=2:
   hz=max(35,440*2**((root-12-69)/12));p=2*np.pi*hz*t;v=(np.sin(p)+.23*np.sin(2*p))*(.6+.4*np.sin(np.pi*t/beat)**2)*env;y[a:z]+=(v*(.025 if m==2 else .055 if m<5 else .085))[:,None]
  if boss and b%4==0:
   q=t[:int(R*.85)];v=np.sin(2*np.pi*(43*q+5*(1-np.exp(-10*q))))*np.exp(-5*q)*np.minimum(q/.008,1);y[a:a+len(q)]+=(v*.15)[:,None]
 # match boundary at 20 ms, normalize with headroom
 n=640;w=np.linspace(0,1,n,dtype=np.float32)[:,None];edge=(y[0]+y[-1])/2;y[:n]=edge*(1-w)+y[:n]*w;y[-n:]=y[-n:]*(1-w)+edge*w
 target=[.095,.105,.115,.14,.15,.165][m];y=np.tanh(y*(target/max(np.sqrt(np.mean(y*y)),1e-6))*1.12)/1.12;y*=min(1,.9/max(np.max(np.abs(y)),1e-6));p=O/(name+'.ogg');subprocess.run(['ffmpeg','-y','-v','error','-f','f32le','-ar',str(R),'-ac','2','-i','-','-c:a','libvorbis','-q:a','5',str(p)],input=y.astype('<f4').tobytes(),check=True);print(name,round(N/R,2),p.stat().st_size,flush=True)
