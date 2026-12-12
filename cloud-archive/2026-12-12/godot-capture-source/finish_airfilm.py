from pathlib import Path
import json,math
import numpy as np
from scipy.signal import butter,sosfilt
import wave
P=Path('.local')
ROWS=json.loads((P/"airfilm_plan.json").read_text())
PLAN=[];caps=[]
last_out=0
for out_time,s0,s1,ep,shot,caption,style in ROWS:
 PLAN.append((last_out,out_time,s0,s1,shot,ep))
 if caption:
  caps.append((last_out+.65,out_time-.35,style,caption))
  if style=='Title':caps.append((last_out+1.8,out_time-.32,'Sub','太平洋 · 实机空战短片'))
 last_out=out_time
def stamp(t):
 m=int(t)//60;return f'0:{m:02d}:{t%60:05.2f}'
head='''[Script Info]
ScriptType: v4.00+
PlayResX: 896
PlayResY: 504
ScaledBorderAndShadow: yes
[V4+ Styles]
Format: Name,Fontname,Fontsize,PrimaryColour,SecondaryColour,OutlineColour,BackColour,Bold,Italic,Underline,StrikeOut,ScaleX,ScaleY,Spacing,Angle,BorderStyle,Outline,Shadow,Alignment,MarginL,MarginR,MarginV,Encoding
Style: Title,Noto Sans CJK SC,64,&H00EBF3F4,&H00FFFFFF,&H80242A27,&H70090202,-1,0,0,0,100,100,11,0,1,1,2,5,16,16,20,1
Style: Sub,Noto Sans CJK SC,20,&H00C4D9DF,&H00FFFFFF,&H60302F25,&H9014130C,0,0,0,0,100,100,4,0,1,1,2,5,16,16,20,1
Style: Ch,Noto Sans CJK SC,22,&H00E8F1F3,&H00FFFFFF,&H8019140D,&H8015120D,-1,0,0,0,100,100,1,0,1,1.6,1,2,20,20,27,1
Style: End,Noto Sans CJK SC,25,&H00E8F1F3,&H00FFFFFF,&H8019140D,&H8015120D,-1,0,0,0,100,100,2,0,1,1.4,1,5,16,16,20,1
[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
'''
with (P/'airfilm.ass').open('w') as f:
 f.write(head)
 for a,b,s,val in caps:
  pos=r'\pos(448,234)' if s=='Title' else r'\pos(448,294)' if s=='Sub' else ''
  f.write(f'Dialogue: 0,{stamp(a)},{stamp(b)},{s},,0,0,0,,{{\\fad(340,370){pos}}}{val}\n')
sr=44100; dur=64; n=dur*sr
rng=np.random.default_rng(1048)
t=np.arange(n,dtype=np.float32)/sr
out=np.zeros((n,2),np.float32)
def noise(bands,sz):return sosfilt(butter(2,bands,btype='bandpass',fs=sr,output='sos'),rng.standard_normal(sz)).astype('f')
def add(at,w,pan=0):
 i=max(0,int(at*sr));z=min(len(w),n-i)
 if z<1:return
 out[i:i+z,0]+=w[:z]*math.sqrt((1-pan)*.5)
 out[i:i+z,1]+=w[:z]*math.sqrt((1+pan)*.5)
wind=noise([80,930],n)
add(0,.035*wind,-.15);add(0,.018*np.roll(wind,1300),.40)
# Original ambience and restrained musical bed.
tone=lambda hz: np.sin(2*np.pi*hz*t)
score=.021*tone(55)+.013*tone(82.41)+.008*tone(110)+.008*tone(130.81)
envelope=.38+.42*(.5+.5*tone(.046))+.14*(.5+.5*tone(.129))
add(0,score*envelope)
for a,b,_,_,beat,ep in PLAN:
 k=int((b-a)*sr)
 s=np.arange(k,dtype=np.float32)/sr
 env=(np.minimum(1,s/.5)*np.minimum(1,((b-a)-s)/.45)).clip(0,1)
 hz={'us_pair':73,'jp_close':92,'us_fire':78,'meet':84,'us_close':76,'meet_late':89,
      'bomber_pair':57,'fighter_close':76,'intercept_pair':81,'bomber_smoke':55,'bomber_away':49}[beat]
 gain=.103 if beat not in ('meet','meet_late') else .079
 engine=(np.sin(2*np.pi*(hz*s+.09*np.sin(2*np.pi*.8*s)))+.50*np.sin(2*np.pi*(hz*2.02*s))+.21*np.sin(2*np.pi*(hz*3.01*s)))*(gain+.017*np.sin(2*np.pi*2.8*s))
 add(a,env*(engine+.10*noise([110,610],k)),.21 if beat in ('jp_close','bomber_smoke') else -.13)
for scene in (0,15,26,33,45,52,58):
 s=np.arange(sr*2)/sr
 add(scene,.078*np.sin(2*np.pi*(56*s-7*s*s))*np.exp(-2.6*s))
def media(s,sc):
 for a,b,x,y,key,ep in PLAN:
  if sc==ep and x<=s<y:return a+(b-a)*(s-x)/(y-x),key
 return None,None
last={}
for line in (P/'airfilm_main.jsonl').read_text().splitlines():
 r=json.loads(line); at,key=media(r['s'],r['scene']); kind=r['kind']; id=r['id']
 if at is None:continue
 pan=.45 if id.startswith('jp') or id=='bomber' else -.19
 if kind=='fired':
  if at-last.get(id,-1)<.081:continue
  last[id]=at
  s=np.arange(int(sr*.22))/sr
  add(at,.33*(noise([180,3300],len(s))*np.exp(-25*s)+.37*np.sin(2*np.pi*78*s)*np.exp(-30*s)),pan)
 elif kind=='hit':
  if at-last.get(id+'hit',-1)<.2:continue
  last[id+'hit']=at
  s=np.arange(int(sr*.19))/sr
  add(at,.16*noise([290,2600],len(s))*np.exp(-22*s),.35)
 elif kind=='damage_phase' and r['phase']=='crashing':
  s=np.arange(int(sr*1.4))/sr
  add(at,.16*(np.sin(2*np.pi*(51*s-7*s*s))*np.exp(-3*s)+noise([44,770],len(s))*np.exp(-4*s)),.23)
fade=np.minimum(1,t/1.1)*np.clip((dur-t)/2.6,0,1)
out=np.tanh(1.25*out)*fade[:,None]
with wave.open(str(P/'airfilm_mix.wav'),'wb') as w:
 w.setparams((2,2,sr,n,'NONE','not compressed'));w.writeframes((out*32767).astype('<i2').tobytes())
