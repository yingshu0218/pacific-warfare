from pathlib import Path
import math,os,sys
sys.path.insert(0,str(Path(__file__).parent))
from meshkit import *
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
shell=material('Carrier hull gray',(.29,.335,.343))
body=material('Painted steel',(.37,.399,.40))
trim=material('Cold deck edge',(.23,.27,.273))
deck=material('Wood flight deck',(.34,.282,.209))
deck_alt=material('Deck panels',(.293,.237,.178))
waterline=material('Dark boot zone',(.056,.067,.067))
under=material('Submerged red oxide',(.169,.071,.061))
glass=material('Bridge glazing',(.024,.043,.053))
shade=material('Steel overhang shadow',(.118,.151,.158))
railpaint=material('Weather rails',(.22,.275,.287))
line=material('Faded deck marking',(.52,.481,.364))
canvas=material('Boat cover canvas',(.403,.420,.405))
# From forward to aft, gaming geometry only; buttock and underside not derived from source.
s=[(-111,.04,7.56),(-106,3.98,7.40),(-99,7.33,7.22),(-89,9.95,6.93),(-75,11.38,6.65),(-59,12.42,6.40),(-39,12.95,6.25),(-17,13.16,6.15),(0,13.20,6.12),(21,13.15,6.12),(43,12.91,6.23),(62,12.45,6.31),(80,11.50,6.37),(96,9.39,6.40),(106,7.65,6.49),(111,4.35,6.55)]
zt=[1, .84,.68,.49,.33,.15,0,-.18,-.34,-.53,-.68,-.82,-.94,-1,-.94,-.82,-.68,-.53,-.34,-.18,0,.15,.33,.49,.68,.84,1]
vs=[]; fs=[]; n=len(zt)
for x,w,deckz in s:
 for k,t in enumerate(zt):
  z=t*(deckz if t>=0 else 7.07)
  shift=(7.1 if x<0 else -5.8)*max(0,(abs(x)-77)/34)*(1-t)**1.39/2**1.39
  wy=w*(.85+.15*max(t,0))*math.sqrt(max(0,1-max(0,-t)**2.7))
  vs.append((x+shift,wy*(1 if k<n//2 else -1),z))
for i in range(len(s)-1):
 a=i*n;b=a+n
 for j in range(n-1):
  p=(a+j,a+j+1,b+j+1,b+j);z=sum(vs[k][2] for k in p)/4
  fs.append((p,under if z<-.7 else waterline if z<.16 else shell,True))
 fs.append(((a,b,b+n-1,a+n-1),trim,False))
fs.append((tuple(range(n-1,-1,-1)),shell,False));fs.append((tuple(range(len(vs)-n,len(vs))),shell,False))
groups['ContinuousHull'][0].extend(vs);groups['ContinuousHull'][1].extend(fs)
# One continuous wood deck with restrained edge taper; separate overhang and covered volumes.
fd=[(-111,1.30),(-109,5.25),(-104,8.35),(-96,10.05),(-83,11.78),(-64,12.95),(-31,13.12),(0,13.35),(32,13.32),(63,12.92),(91,11.64),(103,8.82),(108,5.85),(109,2.1)]
def sections(tag,stations,z,h,top,edge):
 v=[]; f=[]
 for x,w in stations:v.extend([(x,-w,z),(x,w,z),(x,w,z+h),(x,-w,z+h)])
 for i in range(len(stations)-1):
  a=i*4;b=a+4
  for j in range(4):f.append(((a+j,a+(j+1)%4,b+(j+1)%4,b+j),top if j==2 else edge,False))
 f.extend([((3,2,1,0),edge,False),(tuple(range(len(v)-4,len(v))),edge,False)])
 k=groups[tag]; start=len(k[0]);k[0].extend(v);k[1].extend([(tuple(i+start for i in p),m,sw) for p,m,sw in f])
sections('Continuous Flight Deck',fd,15.10,.66,deck,trim)
hd=[(-92,3.88),(-85,6.97),(-71,8.86),(-53,9.71),(-25,10.09),(0,10.31),(26,10.23),(55,9.7),(75,8.82),(84,7.88),(89,5.98)]
sections('Upper Hull Riser',hd,5.92,5.34,body,shell)
sections('Hangar Exterior',[(x+1.50,w*.94) for x,w in hd],11.23,3.9,shade,body)
for x,w in [(-95,3.2),(-101,2.3),(-105,1.32),(94,5.79),(100,4.4),(106,2.5)]:
 for sg in (-1,1):
  y=sg*w
  bar('Deck Overhang Columns',(x,y,6.28),(x+(1 if x<0 else -1),y,15.15),.17,trim,12)
  bar('Deck Overhang Braces',(x,y,7.78),(x+(4.2 if x<0 else -4.2),y,15.14),.12,trim,10)
for x,w in ((-97,4.0),(-90,7.3),(93,6.2),(100,5.1)):
 rect('Fore and Aft Weather Platforms',x,0,6.50,2.57,w,.27,trim,.40)
# The starboard island is low, short, and forward of the long blank middle deck.
Y=11.48;X=-42.8
rect('Island Lower Foot',X,Y,14.68,6.96,2.20,3.80,body,.77)
rect('Island Bridge Level',X-.65,Y,18.22,5.45,1.96,2.35,body,.53)
rect('Island Lower Gallery',X-.73,Y,18.23,5.90,2.44,.38,trim,.62)
rect('Island Bridge Visor',X-.84,Y,20.52,5.87,2.24,.39,body,.68)
rect('Island Observation House',X+1.43,Y,20.89,2.5,1.57,2.28,body,.45)
rect('Island Roof Edge',X+1.33,Y,23.12,2.64,1.71,.30,trim,.40)
for yy in [Y-1.32,Y-.66,Y,Y+.66,Y+1.32]:rect('Bridge Forward Windows',X-6.107,yy,19.05,.043,.22,.71,glass,.032)
for sg in (-1,1):
 for j in range(8):
  rect('Bridge Side Windows',X-5.0+j*1.13,Y+sg*1.97,19.03,.30,.043,.57,glass,.029)
for yy in (Y-.85,Y,Y+.85):rect('Observation Windows',X-1.087,yy,21.64,.045,.244,.44,glass,.035)
bar('Island Mast',(X+3.03,Y,23.32),(X+4.30,Y,36.03),.114,trim,12)
for zz,span in ((29.25,4.86),(33.10,3.31)):bar('Island Yardarms',(X+3.55,Y-span/2,zz),(X+3.55,Y+span/2,zz),.064,trim)
for x,rad in [(-5.65,1.38),(6.02,1.56)]:
 pts=[(x,9.6,13),(x,11.6,12.28),(x,14.28,10.48),(x,15.08,9.22)]
 for a,b in zip(pts,pts[1:]):bar('Downturned Exhaust Exterior',a,b,rad,shade,16)
for sg in (-1,1):
 for xa,xb,yy,zz in ((-79,-56,11.55,10.42),(-54,-33,12.78,10.77),(-30,-7,13.56,10.90),(12,34,13.57,10.28),(37,65,13.04,10.14),(67,87,11.38,9.23)):
  y=sg*yy
  rect('Segmented Side Walkways',(xa+xb)/2,y,zz,(xb-xa)/2,.77,.24,trim,.44)
  for j in range(5):
   x=xa+1+(xb-xa-2)*j/4;bar('Walkway Diagonal Supports',(x,sg*(yy-2.42),zz-2.25),(x,y,zz+.05),.13,trim,10)
  for i in range(10):
   x=xa+(xb-xa)*i/9;bar('Walkway Rail Posts',(x,y+sg*.74,zz+.18),(x,y+sg*.74,zz+1.12),.049,railpaint,8)
  for dh in (.59,1.08):bar('Walkway Rails',(xa,y+sg*.74,zz+dh),(xb,y+sg*.74,zz+dh),.035,railpaint,8)
 for x,w in [(-69,10.5),(-57,11.65),(-35,12.30),(-15,12.80),(18,12.80),(32,12.70),(52,12.0),(68,11.5),(78,11.2)]:
  for dx in (-1.9,0,1.9):
   bar('Round Row of Hull Lights',(x+dx,sg*(w-.2),4.63),(x+dx,sg*(w+.34),4.63),.135,glass,10)
 for x,y,z in [(76,9.9,10.5),(57,11.75,10.40)]:
  oval('Utility Boat Shell',x,sg*y,z,[(0,1.91,.37,0),(.45,3.18,.78,0),(.75,3.65,.9,0)],body)
  oval('Utility Boat Covers',x,sg*y,z+.75,[(0,3.48,.84,0),(.25,3.21,.66,0)],canvas)
  for dx in (-2.3,2.3):
   for a,b in zip([(x+dx,sg*(y-.66),z-.50),(x+dx,sg*(y-.71),z+1.05),(x+dx,sg*(y+.17),z+1.52)],[(x+dx,sg*(y-.71),z+1.05),(x+dx,sg*(y+.17),z+1.52),(x+dx,sg*(y+.84),z+1.12)]):
    bar('Boat Handling Arch Silhouettes',a,b,.10,trim,10)
for a,b in ((-101,-57),(-44,-8),(5,47),(59,102)):
 for sg in (-1,1):rect('Muted Painted Deck Edge',(a+b)/2,sg*4.90,15.762,(b-a)/2,.055,.009,line,.016)
for x,a,b in ((-58,4.1,4.21),(-5,5.25,5.18),(49,5.13,4.80)):
 rect('Deck Surface Panel',x,0,15.761,a,b,.012,deck_alt,.32)
for x in (-97,-88,88,97):
 for sg in (-1,1):
  rect('Weather Deck Fixtures',x,sg*3.1,6.71,.37,.45,.36,trim,.11)
build()
bpy.ops.export_scene.gltf(filepath=str(Path(os.environ['SR_OUT'])/'soryu.glb'),export_yup=True)
