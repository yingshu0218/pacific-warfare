from pathlib import Path
import json,math
import numpy as np
from scipy.signal import butter,sosfilt
import wave
P=Path('.local')
PLAN=[
(0,7,0,6.5,'harbor'),(7,16,6.5,10.9,'formation'),(16,24,10.9,19.5,'ridge'),
(24,34,19.5,39.5,'escort'),(34,43,39.5,51,'japanese'),(43,52,51,62.8,'tail'),
(52,63,62.8,73,'bay'),(63,72,73,78,'fall'),(72,81,78,86.5,'field'),(81,91,86.5,94,'impact'),
(91,103,103,116,'second'),(103,111,116,139,'smoke'),(111,120,149,171,'leave')]
caps=[
(1.0,6.8,'Title','青岬空袭'),(3.0,6.6,'Sub','太平洋 · 架空战事实录'),
(8.0,13.5,'Ch','01  /  轰炸机编队进入青岬'),
(17.2,22.6,'Ch','日海军 · 军港高地防空'),
(25.2,31.5,'Ch','F6F-5 · 掩护 B-25J'),
(35.2,41.5,'Ch','02  /  日军零战接敌'),
(44.1,49.4,'Ch','B-25J · 炮塔还击'),
(55.2,60.0,'Ch','弹舱开启 · 投弹'),
(73.1,78.7,'Ch','日陆军 · 野战机场防空'),
(82.4,88.3,'Ch','03  /  青岬机场遭轰炸'),
(93.0,99.2,'Ch','第二架零战再度拦截'),
(111.6,115.4,'Ch','轰炸机编队撤出'),
(116.3,119.6,'End','太 平 洋    /    PACIFIC WARFARE')]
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
with (P/'raid.ass').open('w') as f:
 f.write(head)
 for a,b,s,val in caps:
  pos=r'\pos(448,234)' if s=='Title' else r'\pos(448,294)' if s=='Sub' else ''
  f.write(f'Dialogue: 0,{stamp(a)},{stamp(b)},{s},,0,0,0,,{{\\fad(340,370){pos}}}{val}\n')
sr=44100; dur=120; n=dur*sr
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
for a,b,_,_,beat in PLAN:
 k=int((b-a)*sr)
 s=np.arange(k,dtype=np.float32)/sr
 env=(np.minimum(1,s/.55)*np.minimum(1,((b-a)-s)/.6)).clip(0,1)
 if beat in ['formation','escort','japanese','tail','bay','second','smoke','leave']:
  hz={'formation':76,'escort':91,'japanese':108,'tail':73,'bay':74,'second':111,'smoke':98,'leave':74}[beat]
  engine=(np.sin(2*np.pi*(hz*s+.06*np.sin(2*np.pi*.6*s)))+.55*np.sin(2*np.pi*(hz*2.01*s))+.25*np.sin(2*np.pi*(hz*3.03*s)))*(.07+.016*np.sin(2*np.pi*3.1*s))
  add(a,env*(engine+.06*noise([110,360],k)),.18 if beat in ('japanese','second') else -.15)
 elif beat=='fall':
  add(a,env*(.105*noise([130,1700],k)+.045*np.sin(2*np.pi*(390*s-10*s*s))),-.27)
for scene in (7,16,34,52,81,91,111):
 s=np.arange(sr*2)/sr
 add(scene,.063*np.sin(2*np.pi*(56*s-7*s*s))*np.exp(-3*s))
def media(s):
 for a,b,x,y,key in PLAN:
  if x<=s<y:return a+(b-a)*(s-x)/(y-x),key
 return None,None
last={}
for line in (P/'movie_events.jsonl').read_text().splitlines():
 r=json.loads(line); at,key=media(r['s']); kind=r['kind']; id=r['id']
 if at is None:continue
 if kind=='fired':
  if at-last.get(id,-1)<.08:continue
  last[id]=at
  ground='aa_' in id or id.endswith('_aa')
  close=(key=='ridge' and id=='jp_harbor_aa_ridge') or (key=='field' and id=='jp_airfield_aa') or (key=='second' and id=='jp_intercept_2') or (key=='tail' and id.startswith('us_b25'))
  s=np.arange(int(sr*.28))/sr
  level=.21 if close else (.06 if ground else .044)
  add(at,level*(noise([140,3100],len(s))*np.exp(-24*s)+.42*np.sin(2*np.pi*83*s)*np.exp(-27*s)),.42 if id.startswith('jp') else -.3)
 elif kind=='bomb_explosion' and key=='impact':
  s=np.arange(sr*2)/sr
  add(at,.24*(np.sin(2*np.pi*(47*s-5*s*s))*np.exp(-4*s)+.72*noise([39,460],len(s))*np.exp(-3*s)),rng.uniform(-.5,.5))
 elif kind=='bomb_released' and key=='bay':
  s=np.arange(int(sr*.23))/sr
  add(at,.15*noise([320,1600],len(s))*np.exp(-25*s),-.08)
fade=np.minimum(1,t/1.1)*np.clip((dur-t)/2.6,0,1)
out=np.tanh(1.25*out)*fade[:,None]
with wave.open(str(P/'raid_mix.wav'),'wb') as w:
 w.setparams((2,2,sr,n,'NONE','not compressed'));w.writeframes((out*32767).astype('<i2').tobytes())
