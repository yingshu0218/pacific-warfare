from pathlib import Path
src=Path(__file__).parent
exec(compile((src/'utils.py').read_text(),str(src/'utils.py'),'exec'))
out=Path(os.environ['NING_OUT']); out.mkdir(parents=True,exist_ok=True)
grey=mat('Paint • grey',(.31,.36,.39)); light=mat('Paint • upper steel',(.38,.42,.44))
dark=mat('Paint • boot topping',(.065,.082,.087)); boot=mat('Paint • underwater',(.235,.102,.083))
deck=mat('Deck • timber (interpretive)',(.43,.345,.235)); steel=mat('Fittings',(.195,.228,.238))
glass=mat('Bridge windows',(.04,.07,.09),.43); line=mat('Rail wire',(.36,.4,.42))
canvas=mat('Boat covers',(.53,.51,.44))
# Longitudinal stations are game-art measurements with bow on -X, not archival CAD.
stations=[(-54.5,.08,3.8),(-51.9,.94,3.68),(-48.5,1.82,3.52),(-44,2.98,3.38),(-38,4.03,3.25),(-31,4.94,3.15),(-23,5.53,3.13),(-14,5.90,3.10),(-5,6,3.06),(4,6,3.02),(13,5.91,2.95),(22,5.64,2.84),(30,5.12,2.78),(38,4.28,2.70),(45,3.29,2.64),(50,2.29,2.63),(53.2,1.42,2.64),(55,.11,2.70)]
v=[]; f=[]; ids=[]
levels=[None,2.1,1.34,.65,.23,-.43,-.95,-1.50,-1.93,-2.32,-2.62,-2.86,-3.04,-3.10,-3.04,-2.86,-2.62,-2.32,-1.93,-1.50,-.95,-.43,.23,.65,1.34,2.1,None]
q=len(levels)
for x,b,z in stations:
 for j in range(q):
  # closed section with a planked deck over the crown and a deep rounded bilge;
  # bow and stern are swept below the waterline.
  zz=z if levels[j] is None else levels[j]
  drop=(z-zz)/(z+3.1)
  dx=(2.7 if x<0 else -2.1)*max(0,(abs(x)-41)/14)*(drop**1.5)
  y=b*math.sqrt(max(0,1-drop*drop))*(1-.20*drop)*(1 if j<q//2 else -1)
  v.append((x+dx,y,zz))
for i in range(len(stations)-1):
 for j in range(q-1):
  k=i*q+j;l=k+q;f.append((k,l,l+1,k+1));z=sum(v[a][2] for a in f[-1])/4
  ids.append(2 if z<-.43 else (1 if z<.23 else 0))
 k=i*q;l=k+q;f.append((k,k+q-1,l+q-1,l));ids.append(3)
f.append(tuple(range(q-1,-1,-1)));ids.append(0)
k=(len(stations)-1)*q;f.append(tuple(range(k,k+q)));ids.append(0)
hull=mesh('ContinuousHull',v,f,grey,[dark,boot,deck],ids,True)
for p in hull.data.polygons:
 if p.material_index==3:p.use_smooth=False
def wh(x):
 for (a,b,z),(c,d,e) in zip(stations,stations[1:]):
  if a<=x<=c:
   t=(x-a)/(c-a);return b*(1-t)+d*t,z*(1-t)+e*t
 return .08,3.8
# distinct forward forecastle and lower afterdeck
chamfer('Forecastle raised deck',-31,0,3.07,9.5,3.4,.65,grey,1.5)
chamfer('Forecastle deck surface',-31,0,3.72,9.44,3.34,.045,deck,1.5)
chamfer('Forward deckhouse',-15.3,0,3.06,9.0,4.55,1.85,grey,1.25)
chamfer('Forward waist promenade',-15.3,0,4.89,9.35,4.68,.19,light,1.4)
chamfer('Lower bridge tower',-18.3,0,4.98,4.52,3.16,2.06,grey,1.25)
chamfer('Bridge deck lip',-19.35,0,7.03,4.45,3.62,.25,light,1.15)
chamfer('Enclosed wheelhouse',-19.13,0,7.28,3.72,2.99,1.54,light,.9)
chamfer('Wheelhouse roof',-19.14,0,8.81,3.85,3.25,.21,grey,.98)
for j in range(7):
 y=(j-3)*.61
 box('Wheelhouse front pane',(-22.86,y,8.17),(.065,.48,.57),glass)
for side in (-1,1):
 for j in range(6):
  box('Wheelhouse side pane',(-21.65+j*.95,side*3.00,8.17),(.72,.052,.56),glass)
chamfer('Upper bridge',-16.75,0,9,2.06,1.85,2.0,grey,.68)
chamfer('Flag bridge platform',-16.7,0,11,2.2,2.05,.27,light,.8)
loft('Rounded observation hood',(-16.25,0,11.26),[(0,1.24,1.15,0),(1.05,1.18,1.09,0),(1.24,.82,.74,0)],light)
chamfer('Funnel machinery casing',-2.0,0,2.99,6.6,3.65,1.32,grey)
loft('Single oval funnel',( -2.4,0,4.30),[(0,2.05,1.67,0),(.3,2,1.6,.04),(6.85,1.84,1.49,.68),(7.05,1.82,1.46,.70)],grey)
loft('Funnel top rim',(-2.4,0,11.15),[(0,1.87,1.53,.68),(.35,1.87,1.53,.72)],steel)
loft('Funnel dark interior',(-1.68,0,11.51),[(0,1.70,1.35,0),(.025,1.70,1.35,0)],dark)
chamfer('After deckhouse',13.1,0,2.86,8.8,3.68,1.83,grey,1.2)
chamfer('After passage deck',13.1,0,4.68,8.97,3.78,.17,light,1.28)
chamfer('After raised terrace',25.2,0,2.76,3.6,2.62,.95,grey,1.2)
for x,z,sx,sy in [(-28.4,3.78,2.22,1.86),(27.5,3.43,2.40,1.93),(37.0,2.7,2.24,1.76)]:
 loft('Inert deck cover',(x,0,z),[(0,sx,sy,0),(.16,sx,sy,0),(1.07,sx*.95,sy*.95,0),(1.19,sx*.79,sy*.78,0)],light)
# front and aft masts; supports anchored on decks, not floating
for x,base,top,sweep in [(-11.3,4.95,24.5,-.32),(11.4,4.85,21.8,.36)]:
 for i in range(3):
  a=base+(top-base)*[0,.65,.87][i];b=base+(top-base)*[.65,.87,1][i]
  rod('Tapered mast',(x+sweep*(a-base)/(top-base),0,a),(x+sweep*(b-base)/(top-base),0,b),[.16,.102,.063][i],steel)
 for side in (-1,1):
  rod('Mast stay support',(x+2.8,side*2.1,base),(x+sweep*.75,0,base+(top-base)*.75),.068,steel)
 for k,z in enumerate([base+(top-base)*.52,base+(top-base)*.77,base+(top-base)*.91]):
  w=[3.0,2.25,1.2][k]
  rod('Yardarm',(x+sweep*.7,-w/2,z),(x+sweep*.7,w/2,z),.062,steel)
# Two boats with open dark interiors and solid cradle supports, prior near-side evidence only.
for side in (-1,1):
 for x in (-7.2,2.2):
  y=side*4.75;z=3.55
  loft('Boat hull',(x,y,z),[(0,2.22,.42,0),(.24,3.50,.62,0),(.61,3.78,.79,0),(.7,3.79,.80,0)],light)
  loft('Boat interior',(x,y,z+.695),[(0,3.60,.70,0),(.014,3.60,.70,0)],steel)
  for a in (-1.55,0,1.55):box('Boat thwart',(x+a,y,z+.735),(.21,1.15,.058),deck,.024)
  for a in (-2.3,2.3):
   box('Saddle',(x+a,y,3.35),(.35,1,.34),grey,.07)
   rod('Davit',(x+a,y-side*.75,3.14),(x+a,y-side*.75,4.6),.081,steel)
   rod('Davit bent head',(x+a,y-side*.75,4.6),(x+a,y+.1*side,4.96),.081,steel)
# Rails, hatches, capstans, portholes and ladders.
for side in [-1,1]:
 spans=[(-52,-41),(-40,-25),(-24,-9),(-8,7),(8,22),(23,39),(40,52)]
 for start,end in spans:
  nn=math.ceil((end-start)/2.05); rail=[]
  for i in range(nn+1):
   x=start+(end-start)*i/nn; w,z=wh(x); y=side*(w-.21)
   rail.append((x,y,z))
   rod('Stanchion',(x,y,z-.035),(x,y,z+.73),.046,line,8)
  for (x,y,z),(a,b,c) in zip(rail,rail[1:]):
   for lev in (.33,.72):rod('Guardrail',(x,y,z+lev),(a,b,c+lev),.028,line,6)
 for x in list(range(-47,-25,2))+list(range(20,49,2)):
  w,z=wh(x); ph=math.asin(.83/(z+3.1)); y=w*cos(ph)*(1-.20*sin(ph))
  rod('Dark scuttle',(x,side*(y-.025),z-.83),(x,side*(y+.046),z-.83),.135,dark,12)
 for x in (-40,-34,-14,8,37,45,50):
  w,z=wh(x); y=side*(w-.76)
  loft('Mooring bollard',(x,y,z),[(0,.22,.22,0),(.36,.20,.20,0),(.38,.28,.28,0)],steel,12)
 for x in (-23,6.5,16.5):
  z=wh(x)[1]; y=side*(wh(x)[0]-.75)
  for a in (-.34,.34):
   rod('Access ladder rail',(x+a,y,z),(x+a,y-side*.9,z+1.54),.038,line,6)
  for i in range(7):
   u=i/6
   rod('Access ladder rung',(x-.34,y-side*.9*u,z+1.54*u),(x+.34,y-side*.9*u,z+1.54*u),.035,line,6)
for x in (-47,-41,-35,15,34,45,49):
 w,z=wh(x);chamfer('Vent or hatch',x,0,z,.69,.51,.24,steel,.23)
# Access and ventilation break up the broad upper surfaces without asserting hidden historical fittings.
for x,y,length,width,z in [(-15.3,0,17.4,8.70,5.08),(-19.35,0,8.3,6.85,7.28),(13.1,0,16.8,7.08,4.86)]:
 for side in (-1,1):
  y0=y+side*width/2
  nums=4 if length<10 else 7
  for i in range(nums+1):
   x0=x-length/2+i*length/nums
   rod('Upper deck post',(x0,y0,z),(x0,y0,z+.66),.038,line,8)
  for h in (.29,.64):rod('Upper deck guard',(x-length/2,y0,z+h),(x+length/2,y0,z+h),.026,line,6)
for x,z0 in [(7.2,4.85),(16.7,4.85),(19.5,4.85),(-24.2,5.06),(-9.25,5.06)]:
 for side in (-1,1):
  y=side*(2.1 if x>0 else 3.6)
  loft('Deck vent',(x,y,z0),[(0,.26,.26,0),(.34,.24,.24,0),(.49,.33,.29,0),(.52,.28,.24,0)],steel,16)
for x,z0,half in [(10.5,3.4,3.68),(17.7,3.4,3.68),(-12,3.55,4.55),(-10.35,3.55,4.55)]:
 for side in (-1,1):
  box('Deckhouse door frame',(x,side*(half+.014),z0+.44),(.55,.055,.88),steel,.04)
  box('Deckhouse access door',(x,side*(half+.046),z0+.44),(.44,.022,.75),grey,.03)
for x,y,z0 in [(-20,2.5,9.02),(-20,-2.5,9.02),(-13.8,1.35,11.27)]:
 loft('Bridge detail',(x,y,z0),[(0,.29,.29,0),(.36,.20,.20,0),(.45,.32,.32,0)],steel,16)
# Apply modifiers and join per semantic group to keep the static asset small and efficient.
from collections import defaultdict
groups=defaultdict(list)
for o in list(bpy.context.scene.objects):
 if o.type=='MESH':
  groups[o.name.split('.')[0]].append(o)
for label,obs in groups.items():
 bpy.ops.object.select_all(action='DESELECT')
 for o in obs:
  bpy.context.view_layer.objects.active=o
  for m in list(o.modifiers):bpy.ops.object.modifier_apply(modifier=m.name)
  o.select_set(True)
 bpy.context.view_layer.objects.active=obs[0]
 if len(obs)>1:bpy.ops.object.join()
# Recalculate exterior normals on the custom closed hull before glTF conversion.
bpy.ops.object.select_all(action='DESELECT');hull.select_set(True);bpy.context.view_layer.objects.active=hull
bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.mesh.normals_make_consistent(inside=False);bpy.ops.object.mode_set(mode='OBJECT')
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(filepath=str(out/'ninghai.glb'),use_selection=True,export_apply=True,export_yup=True)
scene=bpy.context.scene
scene.render.engine='CYCLES';scene.cycles.samples=24;scene.cycles.use_denoising=False
scene.world.use_nodes=True; scene.world.node_tree.nodes['Background'].inputs[0].default_value=(.55,.65,.72,1);scene.world.node_tree.nodes['Background'].inputs[1].default_value=.47
sea=mat('Water stage',(.055,.15,.18),.93)
box('Render-only water plane',(0,0,-.39),(750,750,.5),sea)
def target(o,p):o.rotation_euler=(Vector(p)-o.location).to_track_quat('-Z','Y').to_euler()
for name,loc,en,size in [('Key',(-35,-64,84),1150000,48),('Fill',(28,38,42),410000,48)]:
 bpy.ops.object.light_add(type='AREA',location=loc);o=bpy.context.object;o.name=name;o.data.energy=en;o.data.shape='DISK';o.data.size=size;target(o,(0,0,0))
bpy.ops.object.camera_add();cam=bpy.context.object;scene.camera=cam;cam.data.type='ORTHO'
scene.render.resolution_x=1120;scene.render.resolution_y=620;scene.render.resolution_percentage=100
if not os.environ.get('NING_SKIP_PREVIEWS'):
 for n,loc,scale,p in [('bow-quarter',(-77,-99,58),124,(0,0,5)),('side',(0,-140,9),122,(0,0,7)),('plan',(0,.0001,140),121,(0,0,0)),('aft-quarter',(75,-95,56),118,(0,0,5))]:
  cam.location=loc;target(cam,p)
  if n=='plan': cam.rotation_euler=(0,0,0)
  cam.data.ortho_scale=scale;scene.render.filepath=str(out/(n+'.png'));bpy.ops.render.render(write_still=True)
