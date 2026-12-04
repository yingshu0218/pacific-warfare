from pathlib import Path
import sys,os,math
sys.path.insert(0,str(Path(__file__).parent))
from meshkit import *
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
shell=material('Slate hull',(.22,.255,.267))
paint=material('Grey upperworks',(.265,.302,.315))
deck=material('Deck surface • interpretation',(.302,.268,.208))
boot=material('Waterline stripe art',(.038,.049,.051))
bottom=material('Waterline bottom art',(.174,.078,.073))
fitting=material('Dark deck details',(.12,.153,.157))
window=material('Bridge window shadows',(.018,.035,.044))
wire=material('Rail paint',(.23,.27,.273))
boat=material('Utility boat grey',(.327,.349,.34))
# Source H13 defines the profile qualitatively; sizes are game-mesh units.
stations=[(-36.5,.04,3.54),(-34.8,.56,3.50),(-32.8,1.31,3.38),(-30,2.25,3.29),(-26.5,3.08,3.23),(-22,3.86,3.16),(-18,4.27,3.12),(-13,4.52,3.08),(-9,4.67,3.05),(-5,4.76,3.01),(-4.42,4.78,2.99),(-3.36,4.79,1.95),(0,4.8,1.93),(4,4.81,1.92),(9,4.74,1.90),(14,4.54,1.88),(19,4.18,1.86),(24,3.71,1.85),(28,3.23,1.85),(31,2.73,1.87),(33.5,2.24,1.91),(35.2,1.87,1.97),(36.05,1.60,2.00),(36.5,1.13,2.02)]
levels=[None,1.64,1.03,.44,.12,-.36,-.72,-1.12,-1.49,-1.84,-2.14,-2.40,-2.61,-2.68,-2.61,-2.40,-2.14,-1.84,-1.49,-1.12,-.72,-.36,.12,.44,1.03,1.64,None]
def cross(x,b,d,z):
 t=(d-z)/(d+2.68)
 sway=(1.68 if x<0 else -2.91)*max(0,(abs(x)-26)/10.5)*t**1.4
 return x+sway,b*math.sqrt(max(0,1-t*t))*(1-.18*t)
vs=[]; fs=[]; n=len(levels)
for x,w,d in stations:
 for j,l in enumerate(levels):
  z=d if l is None else l
  a,b=cross(x,w,d,z);vs.append((a,b*(1 if j<n//2 else -1),z))
for i in range(len(stations)-1):
 a=i*n;b=a+n
 for j in range(n-1):
  p=(a+j,a+j+1,b+j+1,b+j);z=sum(vs[k][2] for k in p)/4
  fs.append((p,bottom if z<-.36 else boot if z<.12 else shell,True))
 fs.append(((a,b,b+n-1,a+n-1),deck,False))
fs.append((tuple(range(n-1,-1,-1)),shell,False));fs.append((tuple(range(len(vs)-n,len(vs))),shell,False))
g=groups['ContinuousHull'];g[0].extend(vs);g[1].extend(fs)
def wh(x):
 for (a,b,d),(c,e,f) in zip(stations,stations[1:]):
  if a<=x<=c:
   t=(x-a)/(c-a);return b*(1-t)+e*t,d*(1-t)+f*t
 raise ValueError(x)
def railing(k,x,y,X,Y,z,steps=6):
 for i in range(steps+1):
  a=x+(X-x)*i/steps;b=y+(Y-y)*i/steps
  bar(k+' Posts',(a,b,z-.02),(a,b,z+.52),.029,wire,8)
 for h in (.22,.5):bar(k+' Rails',(x,y,z+h),(X,Y,z+h),.021,wire,8)
# Compact angular bridge, low independent structures well behind it.
rect('Fore Deck House',-8.38,0,3.0,3.92,3.12,1.65,paint,.47)
rect('Bridge Column',-9.17,0,4.65,2.88,2.15,1.60,paint,.43)
rect('Bridge Wing Deck',-9.15,0,6.20,3.22,3.04,.22,paint,.48)
rect('Wheelhouse',-9.40,0,6.40,2.51,2.21,1.24,paint,.33)
rect('Bridge Roof',-9.40,0,7.63,2.67,2.39,.23,paint,.43)
rect('Upper Lookout',-8.52,0,7.85,1.18,1.16,.85,paint,.28)
rect('Roof Shade',-8.52,0,8.69,1.28,1.26,.14,paint,.33)
for i in range(7):
 rect('Bridge Front Window',-11.921,(i-3)*.51,6.91,.026,.21,.33,window,.019)
for sig in [-1,1]:
 for i in range(6):
  rect('Bridge Side Windows',-11.14+i*.68,sig*2.224,6.90,.265,.022,.34,window,.021)
 railing('Bridge Wing',-11.64,sig*2.80,-6.49,sig*2.80,6.43,6)
 railing('Bridge Equipment Roof',-11.19,sig*2.18,-7.55,sig*2.18,7.86,4)
# Both funnels have their own narrow casing and top; keep an open gap.
for tag,x,a,b,h in [('Forward',-.65,1.04,.82,4.13),('Aft',7.54,.99,.80,3.96)]:
 z=wh(x)[1]
 rect(tag+' Stack Base',x,0,z,2.08,2.31,.86,paint,.53)
 oval(tag+' Stack Body',x,0,z+.86,[(0,a,b,0),(.38,a*.99,b*.99,.03),(h,a*.89,b*.88,.24)],paint)
 oval(tag+' Stack Lip',x,0,z+.83+h,[(0,a*.90,b*.91,.24),(.22,a*.93,b*.94,.25),(.30,a*.90,b*.9,.27)],fitting)
 oval(tag+' Stack Dark Cap',x,0,z+1.145+h,[(0,a*.81,b*.79,.28),(.018,a*.81,b*.79,.28)],window)
rect('Midship Service House',4.15,0,1.92,1.62,1.81,1.01,paint,.31)
rect('Low Aft Service House',14.1,0,1.87,3.2,2.09,1.18,paint,.47)
rect('Aft Signal Shelter',17.2,0,3.03,1.33,1.35,.93,paint,.30)
rect('Quarterdeck Locker',25.1,0,1.84,1.55,1.70,.47,paint,.32)
for tag,x,z,top in [('Forward',-6.64,4.65,18.48),('Aft',17.27,4.0,12.86)]:
 for u,v,r in [(0,.69,.122),(.69,.90,.079),(.90,1,.041)]:
  bar(tag+' Mast',(x+.19*u,0,z+(top-z)*u),(x+.19*v,0,z+(top-z)*v),r,fitting,12)
 for y in (-1.13,1.13):
  bar(tag+' Stay',(x+.92,y,z),(x+.15,0,z+(top-z)*.71),.038,fitting,8)
 for k,w in [(.48,2.34),(.68,1.59),(.88,.94)]:
  zz=z+(top-z)*k
  bar(tag+' Yardarms',(x+.19*k,-w/2,zz),(x+.19*k,w/2,zz),.037,fitting,8)
 oval(tag+' Mast Platform',x,.04,z+(top-z)*.42,[(0,.38,.35,0),(.16,.40,.37,0)],paint,16)
for sig in (-1,1):
 for x in (4.11,11.44):
  y=sig*3.59;z=wh(x)[1]+.38
  oval('Utility Boat Shell',x,y,z,[(0,1.13,.37,0),(.18,1.86,.49,0),(.50,2.10,.57,0),(.58,2.16,.57,0)],boat)
  oval('Boat Inner Shadow',x,y,z+.58,[(0,1.98,.49,0),(.016,1.98,.49,0)],fitting)
  for off in (-.88,0,.92):rect('Utility Boat Thwarts',x+off,y,z+.60,.084,.44,.05,deck,.025)
  for off in (-1.20,1.20):
   zh=wh(x+off)[1]
   rect('Boat Cradle',x+off,y,zh,.17,.48,z-zh+.036,paint,.067)
   bar('Davit Uprights',(x+off,y-sig*.64,zh),(x+off,y-sig*.58,z+.98),.048,fitting,10)
   bar('Davit Arms',(x+off,y-sig*.58,z+.98),(x+off,y+sig*.02,z+1.10),.046,fitting,10)
 for a,b in [(-35,-29),(-28,-20),(-19,-11),(-10,-4.01),(-3.6,4),(5,12),(13,21),(22,28),(29,35.65)]:
  num=math.ceil((b-a)/1.53);pts=[]
  for j in range(num+1):
   x=a+(b-a)*j/num;ww,zz=wh(x);pts.append((x,sig*(ww-.14),zz))
  for x,y,z in pts:bar('Weather Deck Posts',(x,y,z-.035),(x,y,z+.54),.034,wire)
  for aa,bb in zip(pts,pts[1:]):
   for h in (.24,.52):bar('Sheer Rail',(aa[0],aa[1],aa[2]+h),(bb[0],bb[1],bb[2]+h),.020,wire)
 for x in range(-30,32,2):
  w,z=wh(x);zz=z-.54;a,y=cross(x,w,z,zz)
  bar('Port Light Dark Marks',(a,sig*(y-.042),zz),(a,sig*(y+.047),zz),.086,window,12)
 for x in (-32.4,-28,-17,1.5,19.5,27.7,32.6):
  w,z=wh(x);y=sig*(w-.58)
  oval('Mooring Bitts',x,y,z-.025,[(0,.123,.119,0),(.21,.105,.102,0),(.24,.156,.148,0)],fitting,14)
 for x,y,z1,h in [(-3.45,3.28,1.95,1.05),(-10.40,2.94,4.67,1.57),(13.0,2.15,1.91,1.13)]:
  z2=z1+h
  for t in [-.24,.24]:bar('Ladder Stiles',(x+t,sig*y,z1),(x+t,sig*(y-.49),z2),.027,wire)
  for i in range(1,6):
   t=i/6;yy=sig*(y-.49*t);zz=z1+t*h
   bar('Ladder Rungs',(x-.24,yy,zz),(x+.24,yy,zz),.026,wire)
 for x,y,z in [(-6.07,2.90,4.62),(3.2,1.46,2.93),(14.6,1.43,3.03),(24.4,1.22,1.88)]:
  oval('Deck Vent',x,sig*y,z,[(0,.17,.17,0),(.31,.17,.17,0),(.44,.26,.23,.055),(.47,.19,.18,.057)],fitting,14)
for x in (-32,-26,-21,3.8,10.6,20.8,29.3,33.2):
 _,z=wh(x);rect('Deck Hatches',x,0,z-.03,.46,.39,.18,paint,.14)
# Neutral deck attachment surfaces only; armament meshes are not part of this hull file.
for x in (-15.35,):
 _,z=wh(x);oval('Decorative Mounting Surface',x,0,z-.028,[(0,.92,.92,0),(.17,.91,.91,0)],fitting,28)
for x,ext in [(-35.6,1.23),(35.43,1.44)]:
 _,z=wh(x);bar('Flag Staff',(x,0,z),(x,0,z+ext),.05,fitting)
build()
bpy.ops.export_scene.gltf(filepath=str(Path(os.environ['YS_OUT'])/'yatsen.glb'),export_yup=True)
