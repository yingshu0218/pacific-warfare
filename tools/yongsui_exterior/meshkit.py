import bpy,math
from mathutils import Vector
from math import sin,cos,pi
from collections import defaultdict
groups=defaultdict(lambda:[[],[]])
materials={}
def material(name,rgb,rough=.74):
 m=bpy.data.materials.new(name);m.diffuse_color=(*rgb,1);m.use_nodes=True
 p=m.node_tree.nodes.get('Principled BSDF');p.inputs['Base Color'].default_value=(*rgb,1);p.inputs['Roughness'].default_value=rough
 materials[name]=m;return name
def add(label,verts,faces,material,smooth=False):
 v,f=groups[label];n=len(v);v.extend(verts)
 f.extend((tuple(i+n for i in p),material,smooth and len(p)==4) for p in faces)
def sweep(label,rings,material,smooth=False):
 v=sum(rings,[]);n=len(rings[0]);f=[tuple(range(n-1,-1,-1))]
 for j in range(len(rings)-1):
  a=j*n;b=a+n
  for i in range(n):
   k=(i+1)%n;f.append((a+i,a+k,b+k,b+i))
 f.append(tuple(range(len(v)-n,len(v))))
 add(label,v,f,material,smooth)
def oval(label,x,y,z,levels,m,n=24):
 rings=[[(x+dx+hx*cos(i*2*pi/n),y+hy*sin(i*2*pi/n),z+h) for i in range(n)] for h,hx,hy,dx in levels]
 sweep(label,rings,m,True)
def rect(label,x,y,z,a,b,h,m,r=.24):
 r=min(r,a*.48,b*.48)
 p=[(-a+r,-b),(a-r,-b),(a,-b+r),(a,b-r),(a-r,b),(-a+r,b),(-a,b-r),(-a,-b+r)]
 sweep(label,[[(x+dx,y+dy,w) for dx,dy in p] for w in (z,z+h)],m)
def bar(label,start,end,r,m,n=8):
 a,b=Vector(start),Vector(end);dv=(b-a).normalized()
 x=dv.cross(Vector((0,0,1)))
 if x.length_squared<.01:x=dv.cross(Vector((0,1,0)))
 x.normalize();y=dv.cross(x)
 rings=[[tuple(c+x*(r*cos(t*2*pi/n))+y*(r*sin(t*2*pi/n))) for t in range(n)] for c in (a,b)]
 sweep(label,rings,m,True)
def build():
 import bmesh
 for name,(v,f) in groups.items():
  md=bpy.data.meshes.new(name);md.from_pydata(v,[],[a[0] for a in f]);md.update()
  ms=list(dict.fromkeys(a[1] for a in f))
  for m in ms:md.materials.append(materials[m])
  for p,(_,m,s) in zip(md.polygons,f):p.material_index=ms.index(m);p.use_smooth=s
  bm=bmesh.new();bm.from_mesh(md);bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces));bm.to_mesh(md);bm.free()
  bpy.context.collection.objects.link(bpy.data.objects.new(name,md))
