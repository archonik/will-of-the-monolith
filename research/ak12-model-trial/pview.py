import bpy,sys,re,os,mathutils
V=mathutils.Vector; src=open('explode.py').read(); G=eval(re.search(r'^G=(\{.*\})$',src,re.M).group(1))
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.wm.obj_import(filepath=os.path.abspath('parts.obj'),forward_axis='NEGATIVE_Z',up_axis='Y'); s=bpy.context.scene
for m in bpy.data.materials:
    m.use_nodes=True; b=next(x for x in m.node_tree.nodes if x.type=='BSDF_PRINCIPLED'); b.inputs['Base Color'].default_value=(*G[m.name],1); b.inputs['Roughness'].default_value=.6
cam=bpy.data.objects.new('c',bpy.data.cameras.new('c')); s.collection.objects.link(cam); s.camera=cam; cam.data.type='ORTHO'; cam.data.ortho_scale=.82; d=-V((-1,.12,.25)).normalized(); cam.location=V((0,.17,-.02))-d*3; cam.rotation_euler=d.to_track_quat('-Z','Y').to_euler()
for v,e in ((V((-1,-.6,1.5)),3),(V((-1,.8,.3)),1.5)):
    l=bpy.data.objects.new('l',bpy.data.lights.new('l','SUN')); l.data.energy=e; l.rotation_euler=(-v).to_track_quat('-Z','Y').to_euler(); s.collection.objects.link(l)
w=bpy.data.worlds.new('w'); s.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.45,.45,.5,1)
s.render.engine='CYCLES'; s.cycles.samples=32; s.render.resolution_x,s.render.resolution_y=1500,700; s.render.filepath=os.path.abspath('parts.png'); s.view_settings.view_transform='Standard'; bpy.ops.render.render(write_still=True)
