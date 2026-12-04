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
# H19 Jan. 1937 side-quarter photograph; scale and submerged sections are exhibit art.
stations=[(-29,.03,2.85),(-28.2,.65,2.81),(-26.7,1.32,2.73),
(-24,2.37,2.62),(-21,3.10,2.54),(-17,3.52,2.43),(-13,3.86,2.37),
(-9,4.05,2.31),(-4.4,4.17,2.24),(-3.55,4.19,1.92),
(0,4.20,1.85),(5,4.17,1.82),(10,4.02,1.80),(15,3.91,1.79),
(20,3.71,1.78),(24,3.35,1.78),(26.2,2.97,1.78),(28,2.48,1.79),(29,1.88,1.79)]
zs=[None,1.45,.95,.45,.14,-.25,-.53,-.91,-1.30,-1.58,-1.78,-1.91,-1.98,-2.,-1.98,-1.91,-1.78,-1.58,-1.30,-.91,-.53,-.25,.14,.45,.95,1.45,None]
vs=[]; fs=[]; n=len(zs)
def cross(x,w,d,z):
 t=(d-z)/(d+2.)
 shift=(1.30 if x<0 else -2.35)*max(0,(abs(x)-22)/7.0)*t**1.25
 return x+shift,w*math.sqrt(max(0,1-t**4))*(1-.145*t)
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
# The compact two-step bridge and long lower gallery are distinct in H19.
rect('Bridge House',-10.0,0,2.26,4.85,3.06,1.25,paint,.47)
rect('Lower Bridge Gallery',-10.25,0,3.49,5.04,3.37,.23,paint,.38)
rect('Wheelhouse',-11.49,0,3.70,2.57,2.14,1.39,paint,.28)
rect('Wheelhouse Roof',-11.55,0,5.08,2.73,2.26,.17,paint,.29)
rect('Upper Lookout House',-11.29,0,5.24,1.91,1.55,1.03,paint,.20)
rect('Bridge Lookout Roof',-11.26,0,6.26,2.04,1.67,.17,paint,.23)
rect('Wheelhouse Link',-7.60,0,3.71,1.17,1.32,.89,paint,.26)
for x,z,n,span in ((-14.08,4.51,7,.55),(-13.21,5.80,5,.54)):
 for i in range(n):
  rect('Forward Bridge Glazing',x,(i-(n-1)/2)*span,z,.031,.18,.27,glass,.021)
for s in (-1,1):
 for x in (-12.9,-12.1,-11.3,-10.5,-9.6):
  rect('Side Bridge Windows',x,s*2.15,4.44,.27,.030,.39,glass,.018)
 for x in (-12.1,-11,-10):
  rect('Top House Windows',x,s*1.563,5.79,.235,.026,.29,glass,.02)
 rail('Bridge Wings',-14.0,s*3.23,-5.7,s*3.23,3.72,7)
# Twin close, near-vertical centerline funnels. They remain separate visible meshes.
for tag,x,h in (('Forward',-2.95,4.58),('Aft',1.18,4.50)):
 rect(tag+' Stack Base',x,0,1.96,1.26,1.08,.96,paint,.35)
 oval(tag+' Funnel Body',x,0,2.9,[(0,.86,.75,0),(.27,.86,.75,0),(h,.78,.70,.14)],dark,32)
 for z in (4.11,6.85):
  oval(tag+' Funnel Band',x,0,z,[(0,.855,.754,.06),(.065,.855,.754,.06)],wire,32)
 oval(tag+' Funnel Rim',x,0,2.9+h-.04,[(0,.81,.73,.14),(.15,.83,.75,.145),(.23,.82,.74,.15)],dark,32)
 oval(tag+' Funnel Shade',x,0,2.9+h+.171,[(0,.69,.61,.15),(.022,.69,.61,.15)],glass,32)
# Low machinery / passage housing with aft platform. Inferred underside and opposite side.
rect('Midship Service House',5.9,0,1.80,5.23,2.87,1.37,paint,.42)
rect('Midship Passage Canopy',6.14,0,3.13,5.75,3.28,.19,paint,.44)
rect('Low After Cabin',17.02,0,1.77,3.78,2.35,1.18,paint,.48)
rect('After Cabin Roof',16.90,0,2.92,4.08,2.54,.18,paint,.48)
rect('Aft Lookout Platform',14.3,0,5.0,.62,.56,.58,paint,.095)
for label,x,z,up in [('Forward',-8.72,5.25,18.3),('After',14.30,2.87,9.3)]:
 bar(label+' Mast',(x,0,z),(x+.22,0,up),.068,dark,10)
 for f,w in [(.49,1.64),(.75,2.19)]:
  hh=z+(up-z)*f; bar(label+' Yard',(x+.22*f,-w/2,hh),(x+.22*f,w/2,hh),.029,dark)
 for s in (-1,1):
  bar(label+' Stays',(x+.22,0,up-.25),(x+3.1,s*2.0,3.85 if x<0 else 3.10),.018,wire,8)
for s in (-1,1):
 for x in (-15.3,-6.8,4.8,18.55):
  _,z=wh(x)
  oval('Small Deck Vents',x,s*1.21,z-.03,[(0,.20,.19,0),(.56,.19,.18,0),(.76,.27,.24,.14)],paint,16)
 for x in (4.2,8.7):
  y=s*3.08; z=3.30
  oval('Utility Boat',x,y,z,[(0,.91,.26,0),(.24,1.42,.43,0),(.47,1.79,.56,0),(.51,1.82,.57,0)],boat)
  oval('Utility Boat Interior',x,y,z+.51,[(0,1.67,.48,0),(.014,1.68,.48,0)],dark)
  for off in (-.70,0,.70):
   rect('Boat Benches',x+off,y,z+.509,.067,.40,.058,deck,.025)
  for off in (-1.20,1.21):
   zz=wh(x+off)[1]
   rect('Boat Support',x+off,y,3.28,.105,.48,.21,paint,.048)
   points=[(x+off,s*2.83,zz),(x+off,s*2.93,4.29),(x+off,s*3.09,4.61),
          (x+off,s*3.35,4.72),(x+off,s*3.58,4.49),(x+off,s*3.66,4.23)]
   for a,b in zip(points,points[1:]):bar('Arch Davits',a,b,.046,dark,10)
 for x in range(-26,27):
  if x%3==0: continue
  w,z=wh(x)
  zz=z-.40;a,wr=cross(x,w,z,zz)
  bar('Port Light Marks',(a,s*(wr-.024),zz),(a,s*(wr+.034),zz),.064,glass,10)
 for lo,hi in [(-28.3,-22),(-21.8,-15.5),(-15.15,-7),(-6.85,-4.4),(-3.64,-.25),(0,10.72),(11,18.5),(19,27.8),(28.1,28.7)]:
  n=math.ceil((hi-lo)/1.20); pts=[]
  for j in range(n+1):
   x=lo+(hi-lo)*j/n; w,z=wh(x); pts.append((x,s*(w-.12),z))
  for x,y,z in pts: bar('Sheer Rail Posts',(x,y,z-.015),(x,y,z+.53),.025,wire,8)
  for a,b in zip(pts,pts[1:]):
   for h in (.24,.49):bar('Sheer Rail Wires',(a[0],a[1],a[2]+h),(b[0],b[1],b[2]+h),.019,wire,8)
 for x in (-24.5,-20.3,20,23,26.8):
  w,z=wh(x)
  oval('Mooring Fixtures',x,s*(w-.50),z-.02,[(0,.11,.11,0),(.17,.089,.092,0),(.21,.125,.12,0)],dark,14)
 for x in (2.35,3.7,5.23,6.55,8.01,9.21):
  rect('Midship Side Doors',x,s*2.89,2.22,.21,.03,.64,glass,.03)
 for x,y,z0 in ((-5.8,2.87,2.26),(11.55,2.87,1.81)):
  height=1.44
  for d in (-.20,.20):
   bar('Ladder Sides',(x+d,s*y,z0),(x+d,s*(y-.52),z0+height),.026,wire)
  for j in range(1,7):
   t=j/7; yo=s*(y-.52*t); zo=z0+height*t
   bar('Ladder Steps',(x-.20,yo,zo),(x+.20,yo,zo),.023,wire)
for x in (-24,-18.5,-15.8,12.5,20.8,24.3,27):
 _,z=wh(x);rect('Weather Hatches',x,0,z-.02,.34,.31,.16,paint,.12)
for x,ext in ((-28.68,1.12),(28.43,1.71)):
 _,z=wh(x);bar('Flag Staff',(x,0,z),(x+.30,0,z+ext),.039,wire)
build()
bpy.ops.export_scene.gltf(filepath=str(Path(os.environ['MQ_OUT'])/'minquan.glb'),export_yup=True)
