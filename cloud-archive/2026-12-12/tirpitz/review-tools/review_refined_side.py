import bpy
from mathutils import Vector
from pathlib import Path
out=Path(__file__).parent/'shots'
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(out/'tirpitz-refined-side.glb'))
scene=bpy.context.scene
scene.render.engine='CYCLES'
scene.cycles.samples=8
scene.cycles.use_denoising=False
scene.render.resolution_x=1600
scene.render.resolution_y=680
scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG'
scene.world=bpy.data.worlds.new('Sky')
scene.world.use_nodes=True
scene.world.node_tree.nodes.get('Background').inputs[0].default_value=(.29,.40,.54,1)
scene.world.node_tree.nodes.get('Background').inputs[1].default_value=.66
def aim(obj, at):
    obj.rotation_euler=(Vector(at)-obj.location).to_track_quat('-Z','Y').to_euler()
bpy.ops.object.light_add(type='SUN', location=(-130,125,190))
sun=bpy.context.object
sun.data.energy=2.1
aim(sun,(0,30,0))
bpy.ops.mesh.primitive_plane_add(size=690,location=(0,0,-.22))
sea=bpy.data.materials.new('Inspection water')
sea.diffuse_color=(.11,.20,.27,1)
bpy.context.object.data.materials.append(sea)
bpy.ops.object.camera_add()
cam=bpy.context.object
scene.camera=cam
cam.data.type='ORTHO'
cam.data.clip_end=900
for name,pos,at,size in [('Tirpitz-refined-side-local',(-155,70,115),(0,0,9),138),('Tirpitz-refined-side-other',(155,-55,91),(0,0,9),138)]:
    cam.location=pos
    aim(cam,at)
    cam.data.ortho_scale=size
    scene.render.filepath=str(out/(name+'.png'))
    bpy.ops.render.render(write_still=True)
