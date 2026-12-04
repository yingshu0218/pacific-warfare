from pathlib import Path
import sys,os,math
sys.path.insert(0,str(Path(__file__).parent))
from meshkit import *
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
shell=material('River hull gray',(.20,.258,.28))
paint=material('Light painted deckhouses',(.28,.321,.329))
deck=material('Deck surface (interpretive)',(.26,.225,.178))
boot=material('Waterline strip',(.044,.058,.066))
bottom=material('Shallow hull lower paint',(.143,.066,.059))
dark=material('Fittings',(.093,.131,.148))
glass=material('Shadowed glazing',(.018,.034,.045))
wire=material('Rails',(.23,.27,.273))
boat=material('Boat gray',(.32,.357,.367))
# H17 is a foreshortened bow view. Dimensions below only define the game model.
stations=[(-25.5,.04,2.77),(-24.4,.86,2.72),(-22.8,1.61,2.63),(-20.5,2.44,2.52),
(-17.7,3.12,2.47),(-14.6,3.60,2.41),(-10.9,3.86,2.36),(-7,4.0,2.32),(-5.4,4.04,2.30),
(-4.75,4.05,1.87),(0,4.10,1.81),(5.5,4.09,1.76),(11,3.99,1.74),(15.5,3.79,1.72),
(19.3,3.42,1.73),(22.4,3.05,1.78),(24.4,2.66,1.82),(25.18,2.36,1.84),(25.5,1.85,1.86)]
zs=[None,1.45,.95,.45,.14,-.25,-.53,-.91,-1.30,-1.58,-1.78,-1.91,-1.98,-2.,-1.98,-1.91,-1.78,-1.58,-1.30,-.91,-.53,-.25,.14,.45,.95,1.45,None]
vs=[]; fs=[]; n=len(zs)
def cross(x,w,d,z):
 t=(d-z)/(d+2.)
 shift=(1.68 if x<0 else -2.0)*max(0,(abs(x)-19)/6.5)*t**1.25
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
# Compact rectilinear wheelhouse, distinct open wings and a small sunshade.
rect('Fore Deck House',-10.0,0,2.35,4.17,2.80,1.27,paint,.45)
rect('Bridge Wing Deck',-10.70,0,3.60,3.33,3.15,.22,paint,.42)
rect('Wheelhouse',-11.24,0,3.80,2.31,1.94,1.31,paint,.24)
rect('Wheelhouse Visor',-11.31,0,5.08,2.64,2.27,.20,paint,.33)
rect('Pilot Roof',-10.14,0,5.26,1.39,1.25,.57,paint,.25)
for i in range(7):
 rect('Wheelhouse Front Panes',-13.57,(i-3)*.455,4.52,.025,.175,.34,glass,.018)
for s in (-1,1):
 for i in range(5):rect('Wheelhouse Side Panes',-12.72+i*.65,s*1.95,4.53,.252,.023,.34,glass,.02)
 rail('Bridge Wings',-13.31,s*2.88,-8.21,s*2.88,3.82,5)
# Covered aft passage and low service houses preserve the low long silhouette.
rect('Open Aft Deckhouse',7.9,0,1.74,4.37,2.46,1.20,paint,.52)
rect('After House Roof',7.82,0,2.92,4.55,2.56,.19,paint,.53)
rect('After Low Shelter',16.70,0,1.70,2.64,1.94,1.08,paint,.38)
rect('Shelter Shade',16.68,0,2.77,2.82,2.13,.14,paint,.46)
for s in (-1,1):
 rail('Service Roof Edge',4.04,s*2.31,11.36,s*2.31,3.103,7)
 for i in range(6):rect('Aft House Glazing',4.65+i*1.24,s*2.472,2.39,.33,.026,.29,glass,.026)
# Only the one visible stack in this reference is represented.
rect('Stack Casing',-2.37,0,1.81,1.52,1.24,1.17,paint,.41)
oval('Confirmed Funnel Body',-2.37,0,2.97,[(0,.77,.68,0),(.31,.77,.68,.007),(3.96,.67,.59,.19)],paint)
oval('Funnel Rim',-2.37,0,6.91,[(0,.69,.62,.19),(.17,.70,.63,.202),(.27,.69,.62,.206)],dark)
oval('Funnel Top Shadow',-2.37,0,7.19,[(0,.60,.53,.21),(.015,.60,.53,.21)],glass)
for tag,x,z,top in [('Fore',-7.75,3.81,17.26),('Aft study',16.45,2.89,8.32)]:
 for low,up,r in [(0,.69,.088),(.69,.90,.056),(.90,1,.038)]:
  bar(tag+' Mast',(x+.16*low,0,z+(top-z)*low),(x+.16*up,0,z+(top-z)*up),r,dark,10)
 for f,u in [(.42,2.02),(.78,1.40)]:
  zz=z+(top-z)*f;bar(tag+' Yard',(x+.16*f,-u/2,zz),(x+.16*f,u/2,zz),.027,dark)
 for s in (-1,1):
  bar(tag+' Support',(x+.46,s*.91,z-.11),(x+.11,0,z+(top-z)*.64),.034,dark)
for s in (-1,1):
 for x in (2.31,):
  y=s*3.13; z=wh(x)[1]+.51
  oval('Utility Boat Shell',x,y,z,[(0,1.02,.30,0),(.29,1.96,.51,0),(.50,2.29,.57,0),(.56,2.32,.57,0)],boat)
  oval('Boat Shadow',x,y,z+.565,[(0,2.17,.48,0),(.018,2.17,.48,0)],dark)
  for off in (-.97,0,.98):rect('Utility Boat Thwarts',x+off,y,z+.58,.081,.43,.048,deck,.025)
  for off in (-1.47,1.48):
   q=wh(x+off)[1]
   rect('Boat Cradle',x+off,y,q-.025,.145,.45,z-q+.06,paint,.067)
   points=[(x+off,s*2.56,q),(x+off,s*2.58,z+.96),(x+off,s*2.77,z+1.24),
           (x+off,s*3.06,z+1.32),(x+off,s*3.28,z+1.11)]
   for a,b in zip(points,points[1:]):bar('Arch Davits',a,b,.054,dark,10)
 for a,b in [(-24.8,-19),(-18.2,-13),(-12,-7),(-6.6,-5.45),(-4.56,2),(2.6,9),(9.7,17),(17.9,24.6)]:
  num=math.ceil((b-a)/1.35);pts=[]
  for j in range(num+1):
   x=a+(b-a)*j/num;ww,zz=wh(x);pts.append((x,s*(ww-.13),zz))
  for x,y,z in pts:bar('Weather Deck Posts',(x,y,z-.03),(x,y,z+.52),.031,wire)
  for aa,bb in zip(pts,pts[1:]):
   for h in (.22,.50):bar('Sheer Rail',(aa[0],aa[1],aa[2]+h),(bb[0],bb[1],bb[2]+h),.019,wire)
 for x in range(-23,23,2):
  w,z=wh(x);zz=z-.42;a,y=cross(x,w,z,zz)
  bar('Port Light Dark Marks',(a,s*(y-.039),zz),(a,s*(y+.047),zz),.072,glass,10)
 for x in (-22.1,-19.7,-15.0,9.3,18.3,21.7,23.96):
  w,z=wh(x);y=s*(w-.47)
  oval('Deck Bollards',x,y,z-.025,[(0,.104,.104,0),(.19,.084,.093,0),(.22,.135,.130,0)],dark,14)
 for x,y,z1,h in [(-7.09,2.90,2.33,1.5),(10.02,2.67,1.74,1.38),(14.6,2.37,1.71,1.18)]:
  for t in [-.20,.20]:bar('Ladder Stiles',(x+t,s*y,z1),(x+t,s*(y-.39),z1+h),.024,wire)
  for i in range(1,6):
   t=i/6;yy=s*(y-.39*t);zz=z1+t*h
   bar('Ladder Rungs',(x-.20,yy,zz),(x+.20,yy,zz),.023,wire)
for x in (-22.7,-19.2,-16.3,6.5,13.3,20,22.8):
 _,z=wh(x);rect('Deck Hatches',x,0,z-.022,.36,.33,.14,paint,.12)
for x,ext in [(-24.96,1.02),(24.93,1.28)]:
 _,z=wh(x);bar('Flag Staff',(x,0,z),(x,0,z+ext),.041,dark)
build()
bpy.ops.export_scene.gltf(filepath=str(Path(os.environ['YR_OUT'])/'yongsui.glb'),export_yup=True)
