from pathlib import Path
import sys,os,math
sys.path.insert(0,str(Path(__file__).parent))
from meshkit import *
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
shell=material('River hull gray',(.33,.384,.385))
paint=material('Light painted deckhouses',(.49,.504,.474))
deck=material('Deck surface (interpretive)',(.26,.225,.178))
boot=material('Waterline strip',(.044,.058,.066))
bottom=material('Shallow hull lower paint',(.143,.066,.059))
dark=material('Fittings',(.093,.131,.148))
glass=material('Shadowed glazing',(.018,.034,.045))
wire=material('Rails',(.23,.27,.273))
boat=material('Boat gray',(.32,.357,.367))
# H23 oblique bow view. Model dimensions are estimates for the static gallery.
stations=[(-20,.04,3.10),(-19.1,.60,3.04),(-17.8,1.42,2.96),(-16,2.07,2.85),
(-14,2.53,2.78),(-12,2.88,2.67),(-9,3.13,2.58),(-6,3.26,2.47),(-3.2,3.30,2.34),
(-2.2,3.30,1.96),(0,3.27,1.83),(3.8,3.23,1.75),(8,3.12,1.69),(12,2.92,1.67),
(15,2.65,1.68),(17.4,2.35,1.69),(18.7,2.06,1.70),(20,1.43,1.70)]
zs=[None,1.45,.95,.45,.14,-.25,-.53,-.91,-1.30,-1.58,-1.78,-1.91,-1.98,-2.,-1.98,-1.91,-1.78,-1.58,-1.30,-.91,-.53,-.25,.14,.45,.95,1.45,None]
vs=[]; fs=[]; n=len(zs)
def cross(x,w,d,z):
 t=(d-z)/(d+2.)
 shift=(2.42 if x<0 else -1.85)*max(0,(abs(x)-14)/6.)*t**1.25
 return x+shift,w*math.sqrt(max(0,1-t**4))*(1-.27*t if x<0 else 1-.12*t)
for x,w,d in stations:
 for j,l in enumerate(zs):
  z=d if l is None else l
  a,b=cross(x,w,d,z);vs.append((a,b*(1 if j<n//2 else -1),z))
for i in range(len(stations)-1):
 a=i*n;b=a+n
 for j in range(n-1):
  p=(a+j,a+j+1,b+j+1,b+j);z=sum(vs[k][2] for k in p)/4
  fs.append((p,bottom if z<-.25 else boot if z<.14 else shell,True))
 fs.append(((a,b,b+n-1,a+n-1),deck,False))
fs.append((tuple(range(n-1,-1,-1)),shell,False));fs.append((tuple(range(len(vs)-n,len(vs))),shell,False))
g=groups['ContinuousHull'];g[0].extend(vs);g[1].extend(fs)
def wh(x):
 for (a,b,d),(c,e,f) in zip(stations,stations[1:]):
  if a<=x<=c:
   t=(x-a)/(c-a);return b*(1-t)+e*t,d*(1-t)+f*t
 raise ValueError(x)
def rail(k,x,y,X,Y,z,steps=6):
 for i in range(steps+1):
  a=x+(X-x)*i/steps;b=y+(Y-y)*i/steps
  bar(k+' Posts',(a,b,z-.025),(a,b,z+.52),.029,wire,8)
 for h in (.22,.5):bar(k+' Rails',(x,y,z+h),(X,Y,z+h),.021,wire,8)
# The wheelhouse is a single tall box with an oversized visor, not a stepped bridge stack.
rect('Wheelhouse Base',-7.9,0,2.47,3.4,2.50,.59,paint,.16)
rect('Wheelhouse Box',-8.2,0,2.98,3.12,2.14,2.12,paint,.14)
rect('Projecting Wheelhouse Visor',-8.24,0,5.04,3.56,2.50,.33,paint,.23)
rect('Shallow Roof Cap',-8.28,0,5.35,3.28,2.30,.09,paint,.19)
for y in [-1.66,-1.11,-.56,0,.56,1.11,1.66]:
 rect('Bridge Dark Front Windows',-11.33,y,4.0,.030,.214,.69,glass,.037)
for s in [-1,1]:
 for x in [-10.36,-9.6,-8.84,-8.08,-7.32,-6.56]:
  rect('Bridge Dark Side Windows',x,s*2.15,4.02,.261,.027,.63,glass,.036)
 rect('Side Bridge Door',-6.12,s*2.148,3.04,.245,.031,.91,dark,.047)
 rail('Wheelhouse Visor Rail',-11.32,s*2.28,-5.22,s*2.28,5.32)
# One visible stack abaft the bridge; rim and centerline placement are interpretive.
rect('Stack Casing',-1.6,0,1.9,1.35,1.1,1.3,paint,.29)
oval('Confirmed Funnel Body',-1.61,0,3.18,[(0,.72,.68,0),(.38,.72,.68,.02),(3.63,.65,.59,.22)],dark,32)
oval('Funnel Rim',-1.60,0,6.78,[(0,.69,.63,.22),(.16,.71,.64,.23),(.25,.68,.62,.24)],dark,32)
oval('Funnel Dark Cap',-1.60,0,7.035,[(0,.58,.54,.24),(.018,.58,.54,.24)],glass,32)
rect('Covered Midship Deck',4.70,0,1.75,4.20,2.4,1.10,paint,.43)
rect('Low Midship Canopy',4.66,0,2.83,4.36,2.50,.17,paint,.38)
rect('Aft Deckhouse',13.05,0,1.65,2.38,1.91,.89,paint,.38)
rect('Aft Deckhouse Roof',13.01,0,2.51,2.54,2.04,.16,paint,.42)
bar('Tall Mast',(-4.18,0,2.35),(-3.17,0,16.9),.088,dark,12)
for x,z,w in [(-3.68,9.55,3.53),(-3.36,14.4,2.44)]:
 bar('Mast Yardarms',(x,-w/2,z),(x,w/2,z),.033,wire)
bar('Short Aft Staff',(17.6,0,1.67),(17.8,0,4.10),.049,wire)
bar('Foredeck Staff',(-19.4,0,3.05),(-19.33,0,4.85),.033,wire)
for s in [-1,1]:
 for x in [-18.10,-14.45,-11.8,2.35,9.4,14.85,17.92]:
  w,z=wh(x)
  oval('Mooring Fixtures',x,s*(w-.47),z-.02,[(0,.11,.11,0),(.15,.089,.092,0),(.19,.127,.12,0)],dark,14)
 y=s*2.42;x=4.97;z=3.04
 oval('Davit Boat Hull',x,y,z,[(0,.88,.25,0),(.24,1.42,.41,0),(.48,1.68,.54,0)],boat)
 oval('Davit Boat Interior',x,y,z+.48,[(0,1.58,.46,0),(.014,1.58,.46,0)],glass)
 for bx in [x-1.31,x+1.29]:
  _,bz=wh(bx)
  pts=[(bx,s*2.15,bz-.04),(bx,s*2.18,3.70),(bx,s*2.43,4.22),(bx,s*2.67,4.35),(bx,s*2.94,4.11)]
  for aa,bb in zip(pts,pts[1:]):bar('Arch Davits',aa,bb,.058,wire,10)
  bar('Boat Davit Line',pts[-1],(bx,s*2.58,3.50),.020,wire,8)
 for x in range(-16,19,2):
  w,z=wh(x); zz=z-.48;a,c=cross(x,w,z,zz)
  bar('Hull Port Lights',(a,s*(c-.036),zz),(a,s*(c+.038),zz),.083,glass,10)
 for lo,hi in [(-19.35,-14),(-13.7,-9.6),(-9.3,-4.7),(-4.4,-3.22),(-2.22,4),(4.30,10.05),(10.35,14.8),(15.1,19.65)]:
  pts=[];n=math.ceil((hi-lo)/1.07)
  for j in range(n+1):
   x=lo+(hi-lo)*j/n;w,z=wh(x);pts.append((x,s*(w-.12),z))
  for x,y,z in pts:bar('Weather Rails Posts',(x,y,z-.025),(x,y,z+.47),.028,wire,8)
  for a,b in zip(pts,pts[1:]):
   for h in (.22,.44):bar('Weather Rails Wires',(a[0],a[1],a[2]+h),(b[0],b[1],b[2]+h),.019,wire,8)
for x in [-17.2,-14.5,10.33,16.03,18.86]:
 _,z=wh(x);rect('Static Deck Hatches',x,0,z-.018,.32,.29,.145,paint,.110)
build()
bpy.ops.export_scene.gltf(filepath=str(Path(os.environ['SN_OUT'])/'suning.glb'),export_yup=True)
