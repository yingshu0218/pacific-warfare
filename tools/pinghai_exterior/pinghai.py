from pathlib import Path
src=Path(__file__).parent
exec(compile((src/'utils.py').read_text(),str(src/'utils.py'),'exec'))
out=Path(os.environ['PING_OUT']);out.mkdir(parents=True,exist_ok=True)
grey=mat('External steel | charcoal grey',(.175,.212,.233))
light=mat('Painted upperworks',(.246,.284,.303))
dark=mat('Boot stripe',(.036,.047,.054))
red=mat('Underbody paint, inferred',(.142,.070,.062))
deck=mat('Weather deck, inferred',(.294,.257,.195))
steel=mat('Steel fittings',(.109,.146,.154))
glass=mat('Deep wheelhouse glass',(.028,.052,.067),.34)
wire=mat('Rails and edgework',(.227,.268,.292))
boatmat=mat('Utility boat off-grey',(.34,.37,.35))
# Profile knots drawn from H14 after normalizing bow-to-stern. Width and stern
# counter are artistic interpretations where this port bow image is occluded.
stations=[
(-54.85,.04,4.69),(-53.1,.51,4.64),(-50.4,1.31,4.53),(-47,2.06,4.40),
(-42.5,3.13,4.24),(-37.3,4.14,4.12),(-32,4.82,4.00),(-26,5.33,3.95),
(-19.5,5.67,3.92),(-13,5.86,3.91),(-6,5.98,3.88),(0,6,3.85),
(4.5,5.98,3.82),(5.45,5.96,3.82),(5.54,5.96,3.12),(9.2,5.93,3.08),
(15.5,5.78,3.04),(21.5,5.56,3.01),(27.5,5.24,2.99),(32.7,4.85,2.96),
(36.5,4.51,2.95),(36.59,4.50,2.55),(38.7,4.26,2.54),(44,3.66,2.54),(48,3.06,2.55),(51.6,2.35,2.57),
(53.9,1.44,2.59),(54.85,.10,2.61)]
water_levels=[None,2.35,1.72,1.05,.22,-.42,-.97,-1.42,-1.88,-2.35,-2.76,-3.08,-3.23,-3.31,-3.23,-3.08,-2.76,-2.35,-1.88,-1.42,-.97,-.42,.22,1.05,1.72,2.35,None]
q=len(water_levels);v=[];faces=[];mids=[]
for x,b,z in stations:
 for j,w in enumerate(water_levels):
  zz=z if w is None else w
  t=(z-zz)/(z+3.31)
  y=b*math.sqrt(max(0,1-t*t))*(1-.17*t)*(1 if j<q//2 else -1)
  sweep=(2.95 if x<0 else -3.15)*max(0,(abs(x)-42)/12.85)*t**1.30
  v.append((x+sweep,y,zz))
for i in range(len(stations)-1):
 for j in range(q-1):
  a=i*q+j;faces.append((a,a+q,a+q+1,a+1))
  zn=sum(v[k][2] for k in faces[-1])/4
  mids.append(2 if zn<-.42 else 1 if zn<.22 else 0)
 a=i*q;faces.append((a,a+q-1,a+2*q-1,a+q));mids.append(3)
faces.extend([tuple(range(q-1,-1,-1)),tuple(range(len(v)-q,len(v)))]);mids.extend([0,0])
hull=mesh('ContinuousHull',v,faces,grey,[dark,red,deck],mids,True)
for f in hull.data.polygons:
 if f.material_index==3:f.use_smooth=False
def section(x):
 for (a,b,z),(c,d,e) in zip(stations,stations[1:]):
  if a<=x<=c:
   t=(x-a)/(c-a);return b*(1-t)+d*t,z*(1-t)+e*t
 raise ValueError(x)
def bars(n,start,end,z,count=7):
 x,y=start;u,w=end
 for i in range(count+1):
  a=x+(u-x)*i/count;b=y+(w-y)*i/count
  rod(n+' post',(a,b,z-.02),(a,b,z+.65),.043,wire,8)
 for h in [.29,.62]:
  rod(n+' rail',(x,y,z+h),(u,w,z+h),.028,wire,8)
# Forward angular bridge with deep lower stem, projecting wing deck,
# inset window ribbon and a separate tall upper lookout.
chamfer('Forward deckhouse shoulders',-10.8,0,3.85,10.65,4.58,1.40,grey,1.25)
chamfer('Lower bridge tapered pedestal',-12.75,0,5.24,4.60,3.04,2.65,grey,.90)
chamfer('Bridge projecting wing slab',-13.75,0,7.87,4.62,3.98,.32,light,.95)
chamfer('Pilot house',-13.98,0,8.16,3.89,3.22,1.48,light,.71)
chamfer('Pilot house roof',-13.92,0,9.62,4.15,3.49,.27,grey,.82)
for i in range(8):
 yy=(i-3.5)*.69
 box('Front bridge window',(-17.88,yy,9.05),(.041,.58,.49),glass,.035)
for side in (-1,1):
 for i in range(7):
  xx=-16.8+i*.93
  box('Side bridge window',(xx,side*3.225,9.05),(.71,.035,.49),glass,.035)
 bars('Bridge wing edge',(-16.95,side*3.70),(-10.99,side*3.70),8.19,5)
 bars('Bridge roof edge',(-16.15,side*3.27),(-11.23,side*3.27),9.9,5)
chamfer('Lookout tower neck',-11.48,0,9.86,1.66,1.52,1.75,grey,.48)
chamfer('Upper lookout enclosure',-11.27,0,11.58,1.91,1.87,1.28,light,.42)
chamfer('Lookout peaked roof trim',-11.28,0,12.84,2.05,1.98,.28,grey,.72)
for side in (-1,1):
 for i in range(3):box('High lookout window',(-12.22+i*.90,side*1.885,12.38),(.64,.045,.45),glass,.035)
for i in range(4):box('Looking forward',(-13.19,(i-1.5)*.76,12.38),(.044,.63,.45),glass,.028)
# Raked single funnel. Outer lip and dark opening are separate material surfaces.
chamfer('Funnel apron',1.6,0,3.83,4.10,3.52,1.27,grey,1.00)
loft('One raked oval funnel',(1.78,0,5.08),[(0,2.30,1.68,0),(.22,2.28,1.67,.035),(1.36,2.22,1.61,.24),(5.40,2.08,1.53,1.25),(5.73,2.08,1.54,1.34)],grey)
loft('Funnel lip',(3.12,0,10.79),[(0,2.10,1.56,0),(.36,2.11,1.57,.07),(.43,2.05,1.51,.09)],steel)
loft('Dark funnel top interior',(3.21,0,11.23),[(0,1.87,1.35,0),(.029,1.87,1.35,0)],dark)
for y in [-.73,-.24,.24,.73]:rod('Dark interior grille',(1.76,y,11.275),(4.59,y,11.275),.039,steel,8)
# After deckhouse levels descend toward a visible long quarterdeck.
chamfer('After deckhouse foundation',21.0,0,2.71,8.95,3.95,1.69,grey,1.37)
chamfer('After deckhouse lower terrace',21.0,0,4.39,9.08,4.02,.19,light,1.46)
chamfer('After housing central body',20.35,0,4.57,4.90,2.71,1.50,grey,.80)
chamfer('After house upper walk',20.33,0,6.04,5.02,2.79,.15,light,.80)
chamfer('Signal recess',17.7,0,6.18,1.70,1.08,.65,grey,.40)
chamfer('Aft ventilation casing',25.1,0,4.56,1.48,1.68,.62,steel,.42)
for s in (-1,1):
 bars('Aft terrace edge',(13.2,s*3.78),(28.8,s*3.78),4.59,8)
 bars('Aft upper edge',(16.5,s*2.48),(24.4,s*2.48),6.20,5)
# Neutral exterior covers instead of functionality or verified installation claims.
for x,z,l,w,h in [(-28.1,3.96,2.23,1.67,1.21),(33.2,2.94,2.39,1.80,1.17),(42.1,2.51,2.02,1.65,.89)]:
 loft('Inert deck cover',(x,0,z),[(0,l,w,0),(.13,l,w,0),(h-.15,l*.94,w*.94,0),(h,l*.81,w*.82,0)],light)
# Slim masts; additional rear rigging is deliberately minimal due to smoke in source.
for x,z,top,sweep in [(-7.45,5.26,25.1,.35),(17.5,6.20,19.35,.58)]:
 for lo,hi,r in [(0,.65,.145),(.65,.87,.105),(.87,1,.055)]:
  rod('Mast trunk',(x+sweep*lo,0,z+(top-z)*lo),(x+sweep*hi,0,z+(top-z)*hi),r,steel,12)
 for side in (-1,1):
  rod('Mast diagonal',(x+2.2,side*2.16,z),(x+sweep*.75,0,z+(top-z)*.75),.068,steel)
 for t,w in [(.51,2.0),(.68,2.68),(.79,3.35),(.915,2.25)]:
  zz=z+(top-z)*t
  rod('Mast yardarm',(x+sweep*t,-w/2,zz),(x+sweep*t,w/2,zz),.050,steel,10)
# Boats on cradles alongside the transition between forecastle and quarterdeck.
for side in (-1,1):
 for x,l in [(.70,2.83),(9.55,2.63)]:
  w,z=section(x);y=side*4.66
  zb=max(section(x+d)[1] for d in [-l,0,l])+.15
  loft('Roadstead boat hull',(x,y,zb),[(0,l*.64,.31,0),(.23,l*.88,.49,0),(.49,l,.65,0),(.57,l,.67,0)],boatmat)
  loft('Boat interior',(x,y,zb+.58),[(0,l*.93,.59,0),(.024,l*.93,.59,0)],steel)
  for a in (-1.18,0,1.19):box('Boat transverse seat',(x+a,y,zb+.64),(.19,1.01,.071),deck,.027)
  for a in (-1.52,1.52):
   qz=section(x+a)[1];box('Boat cradle',(x+a,y,(qz+zb)/2),(.23,.65,zb-qz+.10),light,.05)
   rod('Davit stem',(x+a,y-side*.79,qz),(x+a,y-side*.72,zb+1.02),.070,steel,10)
   rod('Curved davit end',(x+a,y-side*.72,zb+1.02),(x+a,y+.2*side,zb+1.30),.062,steel,10)
for side in (-1,1):
 for start,end in [(-53,-41),(-40,-30),(-29,-21),(-20,-6),(-5,4.56),(6.27,12),(12.8,26),(27,35.9),(37.3,42),(43,53)]:
  nw=math.ceil((end-start)/1.83); pts=[]
  for j in range(nw+1):
   x=start+(end-start)*j/nw; w,z=section(x); pts.append((x,side*(w-.215),z))
  for (x,y,z) in pts:
   rod('Sheer rail post',(x,y,z-.06),(x,y,z+.62),.038,wire,8)
  for a,b in zip(pts,pts[1:]):
   for h in (.27,.61):
    rod('Sheer guard',(a[0],a[1],a[2]+h),(b[0],b[1],b[2]+h),.023,wire,8)
 for x in [-46,-43,-40,-37,-34,-31,-28,-25,-22,-19,-16,-13,11,14,17,20,23,26,29,32,35,38,41,44,47]:
  w,z=section(x);dz=.63 if x<0 else .53;t=dz/(z+3.31)
  yy=w*math.sqrt(1-t*t)*(1-.17*t)
  rod('Scuttle rim',(x,side*(yy-.041),z-dz),(x,side*(yy+.031),z-dz),.127,steel,12)
  rod('Scuttle dark insert',(x,side*(yy+.031),z-dz),(x,side*(yy+.050),z-dz),.093,glass,12)
 for x in [-24,-21,-18,-15,-12,-9,-6,-3,0,3,7,10,13,16,19,22,25,28,31,34,38,41,44]:
  w,z=section(x);zz=1.05; t=(z-zz)/(z+3.31)
  yy=w*math.sqrt(1-t*t)*(1-.17*t)
  rod('Lower hull scuttle',(x,side*(yy-.04),zz),(x,side*(yy+.047),zz),.094,glass,10)
 x=-48.55; w,z=section(x); yy=side*(w-.075)
 for dx,dz in [(0,0),(.25,.31),(.44,.63)]:
  if dx:
   rod('Anchor arm detail',(x,yy,z-.83),(x-dx,yy+.015*side,z-.83+dz),.082,steel,10)
   rod('Anchor arm detail',(x,yy,z-.83),(x+dx,yy+.015*side,z-.83+dz),.075,steel,10)
 rod('Anchor shank',(x,yy,z-.81),(x-.28,yy+.08*side,z+.01),.094,steel,10)
 for x in (-48,-43,-34,-20,21,33,39,46,50):
  w,z=section(x);y=side*(w-.70)
  loft('Deck mooring bollard',(x,y,z),[(0,.21,.20,0),(.30,.17,.16,0),(.34,.25,.23,0)],steel,12)
 for x,y,z0,dz in [(-20.8,4.62,3.91,1.37),(13.7,4.13,3.05,1.57),(-10.17,3.58,5.26,2.58)]:
  for dx in (-.28,.28):
   rod('Access ladder side',(x+dx,side*y,z0),(x+dx,side*(y-.52),z0+dz),.033,wire,8)
  for i in range(1,math.ceil(dz/.23)):
   t=i/(math.ceil(dz/.23))
   rod('Access ladder tread',(x-.28,side*(y-.52*t),z0+dz*t),(x+.28,side*(y-.52*t),z0+dz*t),.035,wire,8)
 for x,z,y in [(-4,4.19,4.59),(-8.5,4.23,4.59),(21.3,3.02,3.96),(26.3,3.02,3.96)]:
  box('Service door surround',(x,side*y,z+.42),(.58,.07,.82),steel,.05)
  box('Service door painted insert',(x,side*(y+.045),z+.42),(.44,.039,.70),grey,.03)
 for x,yy,z in [(-23,2.65,3.94),(-10.1,3.66,5.26),(-4.4,3.30,5.26),(23.7,2.3,6.19),(29.4,2.38,4.59)]:
  loft('Deck intake vent',(x,side*yy,z),[(0,.22,.22,0),(.36,.22,.22,0),(.52,.33,.27,0),(.57,.22,.19,0)],steel,16)
for x in [-49,-44,-37,15.9,28.4,37,46,49.5]:
 w,z=section(x);chamfer('Raised hatch',x,0,z-.04,.69,.55,.24,grey,.24)
for x,base,height in [(-54,4.66,1.73),(53.4,2.58,2.03)]:
 rod('Flagstaff',(x,0,base),(x,0,base+height),.068,steel,10)
# Merge repeated fittings into semantic nodes, preserving separate materials.
from collections import defaultdict
g=defaultdict(list)
for o in bpy.context.scene.objects:
 if o.type=='MESH':g[o.name.split('.')[0]].append(o)
for label,obs in g.items():
 bpy.ops.object.select_all(action='DESELECT')
 for o in obs:
  bpy.context.view_layer.objects.active=o
  for m in list(o.modifiers):bpy.ops.object.modifier_apply(modifier=m.name)
  o.select_set(True)
 bpy.context.view_layer.objects.active=obs[0]
 if len(obs)>1:bpy.ops.object.join()
bpy.ops.object.select_all(action='DESELECT');hull.select_set(True);bpy.context.view_layer.objects.active=hull
bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.mesh.normals_make_consistent(inside=False);bpy.ops.object.mode_set(mode='OBJECT')
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(filepath=str(out/'pinghai.glb'),use_selection=True,export_apply=True,export_yup=True)
