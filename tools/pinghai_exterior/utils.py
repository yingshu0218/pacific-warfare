import bpy, math, sys, os
from mathutils import Vector
from math import sin,cos,pi
bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.delete(use_global=False)
def mat(name,c,rough=.72):
 m=bpy.data.materials.new(name);m.diffuse_color=(*c,1);m.use_nodes=True
 p=m.node_tree.nodes.get('Principled BSDF');p.inputs['Base Color'].default_value=(*c,1);p.inputs['Roughness'].default_value=rough;return m
def finish(o,n,m):
 o.name=n;o.data.materials.append(m);return o
def mesh(n,v,f,m,mats=None,ids=None,smooth=False):
 me=bpy.data.meshes.new(n);me.from_pydata(v,[],f);me.update()
 o=bpy.data.objects.new(n,me);bpy.context.collection.objects.link(o);finish(o,n,m)
 for a in mats or []:me.materials.append(a)
 for p in me.polygons:
  if ids is not None:p.material_index=ids[p.index]
  p.use_smooth=smooth and len(p.vertices)==4
 return o
def box(n,c,d,m,bevel=0):
 bpy.ops.mesh.primitive_cube_add(size=1,location=c);o=bpy.context.object;o.dimensions=d
 bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
 if bevel:
  b=o.modifiers.new('Softened edge','BEVEL');b.width=bevel;b.segments=2
  o.modifiers.new('Weighted normals','WEIGHTED_NORMAL')
 return finish(o,n,m)
def loft(n,c,levels,m,steps=32):
 v=[];f=[]
 for z,a,b,dx in levels:
  v += [(c[0]+dx+a*cos(i*2*pi/steps),c[1]+b*sin(i*2*pi/steps),c[2]+z) for i in range(steps)]
 f.append(tuple(reversed(range(steps))))
 for j in range(len(levels)-1):
  for i in range(steps):
   k=(i+1)%steps;s=j*steps;t=s+steps;f.append((s+i,s+k,t+k,t+i))
 s=(len(levels)-1)*steps;f.append(tuple(range(s,s+steps)))
 return mesh(n,v,f,m,smooth=True)
def rod(n,a,b,r,m,sides=10):
 a,b=Vector(a),Vector(b);d=b-a
 bpy.ops.mesh.primitive_cylinder_add(vertices=sides,radius=r,depth=d.length,location=(a+b)/2)
 o=bpy.context.object;o.rotation_mode='QUATERNION';o.rotation_quaternion=d.to_track_quat('Z','Y');return finish(o,n,m)
def profile(n,points,z,h,m):
 q=len(points);v=[(a,b,z0) for z0 in (z,z+h) for a,b in points]
 f=[tuple(reversed(range(q))),tuple(range(q,2*q))]+[(i,(i+1)%q,(i+1)%q+q,i+q) for i in range(q)]
 return mesh(n,v,f,m)
def chamfer(n,x,y,z,hl,hw,h,m,r=.7):
 r=min(r,hl*.4,hw*.4)
 p=[(-hl+r,-hw),(hl-r,-hw),(hl,-hw+r),(hl,hw-r),(hl-r,hw),(-hl+r,hw),(-hl,hw-r),(-hl,-hw+r)]
 return profile(n,[(x+a,y+b) for a,b in p],z,h,m)
