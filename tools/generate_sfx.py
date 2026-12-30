import math, random, wave, struct
from pathlib import Path
out=Path(__file__).resolve().parents[1] / 'assets' / 'sfx'
out.mkdir(parents=True,exist_ok=True)
# Original synthesized ceramic impacts. Each file is a single non-musical effect.
profiles={
 'select':(0.065,0.14,1.45), 'move':(0.14,0.45,1.0),
 'capture':(0.20,0.62,0.82), 'castle':(0.19,0.48,0.92),
 'promotion':(0.26,0.48,1.12), 'check':(0.21,0.52,1.22),
 'finish':(0.34,0.55,0.87)}
rate=44100
for kind,(duration,level,tune) in profiles.items():
 for variant in range(3):
  rng=random.Random(f'{kind}{variant}')
  freq=tune*(1+0.022*(variant-1))
  modes=[(720,0.43,37),(1180,0.28,49),(1940,0.17,69),(2870,0.09,95),(4120,0.04,120)]
  samples=[]
  for i in range(int(rate*duration)):
   t=i/rate
   attack=min(1,t/0.0012)
   tail=min(1,max(0,(duration-t)/0.012))
   v=sum(a*math.sin(2*math.pi*f*freq*t)*math.exp(-d*t) for f,a,d in modes)
   v+=rng.uniform(-1,1)*0.25*math.exp(-190*t)
   if kind in ('capture','castle','promotion','check','finish'):
    delay={'capture':0.012,'castle':0.045,'promotion':0.037,'check':0.032,'finish':0.060}[kind]
    if t>delay:
     u=t-delay
     v+=0.36*math.sin(2*math.pi*980*freq*u)*math.exp(-48*u)*min(1,u/0.001)
   samples.append(int(max(-1,min(1,v*attack*tail*level))*32767))
  with wave.open(str(out/f'{kind}_{variant}.wav'),'wb') as w:
   w.setnchannels(1); w.setsampwidth(2); w.setframerate(rate)
   w.writeframes(struct.pack('<'+'h'*len(samples),*samples))
