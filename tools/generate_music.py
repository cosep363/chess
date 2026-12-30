"""Create original, quiet instrumental loops. Requires Python and ffmpeg to rebuild."""
from array import array
from pathlib import Path
from math import sin, pi, exp
import random, subprocess, tempfile, wave, sys
ROOT=Path(__file__).resolve().parents[1]/'assets'/'music'
ROOT.mkdir(parents=True,exist_ok=True)
RATE=24000
DURATION=32
TRACKS=[
 ('cedar','Cedar Study',57,[[48,55,60,64],[45,52,57,60],[41,48,55,60],[43,50,57,59]]),
 ('glass','Glass Endgame',64,[[50,57,62,65],[46,53,58,62],[43,50,57,62],[48,55,60,64]]),
 ('dusk','Dusk Archive',60,[[45,52,57,60],[41,48,55,57],[48,55,60,64],[43,50,55,59]])]
def hz(n): return 440*2**((n-69)/12)
def render(name,title,bpm,chords):
 rng=random.Random(name)
 n=RATE*DURATION
 left=array('f',[0])*n; right=array('f',[0])*n
 beat=60/bpm
 def note(start,dur,pitch,amp,pan,kind):
  freq=hz(pitch); l=amp*(1-pan*.35); r=amp*(1+pan*.35)
  for j in range(int(dur*RATE)):
   t=j/RATE
   if kind=='pad':
    env=min(1,t/.65)*min(1,(dur-t)/.85)
    v=env*(sin(2*pi*freq*t)*.70+sin(2*pi*freq*1.0015*t)*.22+sin(2*pi*freq*2*t)*.08)
   else:
    env=min(1,t/.012)*exp(-t*(2.5 if kind=='bell' else 1.7))*min(1,(dur-t)/.16)
    v=env*(sin(2*pi*freq*t)+.28*sin(2*pi*freq*2.002*t)*exp(-t*2)+.10*sin(2*pi*freq*3.01*t)*exp(-t*4))
   idx=int(start*RATE)+j
   if 0<=idx<n:
    left[idx]+=v*l; right[idx]+=v*r
 # Four harmonic phrases, with pauses and soft stereo reflections.
 span=DURATION/8
 for bar in range(8):
  chord=chords[bar%len(chords)]
  start=bar*span
  for k,pitch in enumerate(chord):
   note(start,span+.05,pitch-12 if k==0 else pitch,.035,(-.7+.45*k),'pad')
  for step in range(4):
   t=start+step*span/4+.08
   pitch=chord[rng.choice([1,2,3])]+(12 if step==2 and bar%2 else 0)
   note(t,1.35,pitch,.075,(-.65 if step%2==0 else .65),'pluck')
   note(t+.19,1.05,pitch,.018,(.65 if step%2==0 else -.65),'bell')
 # Fade endpoints to silence for a clean repeat.
 pcm=array('h')
 for i in range(n):
  fade=min(1,i/(RATE*.12),(n-1-i)/(RATE*.35))
  for v in (left[i],right[i]): pcm.append(int(max(-1,min(1,v*fade))*30000))
 if sys.byteorder!='little': pcm.byteswap()
 with tempfile.TemporaryDirectory() as tmp:
  wav=Path(tmp)/'track.wav'
  with wave.open(str(wav),'wb') as w:
   w.setnchannels(2); w.setsampwidth(2); w.setframerate(RATE); w.writeframes(pcm.tobytes())
  subprocess.run(['ffmpeg','-hide_banner','-loglevel','error','-y','-i',str(wav),'-metadata','title='+title,'-metadata','artist=Chess Coach Studio','-c:a','libvorbis','-q:a','4',str(ROOT/(name+'.ogg'))],check=True)
for name,title,bpm,chords in TRACKS:
 render(name,title,bpm,chords)
 print(name)
