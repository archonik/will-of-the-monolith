import bpy,sys,os,mathutils
V=mathutils.Vector; obj,out,mode,paint=sys.argv[-4:]
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.wm.obj_import(filepath=obj,forward_axis='NEGATIVE_Z',up_axis='Y')
s=bpy.context.scene
def build(m,n,tint=None):
    m.use_nodes=True; t=m.node_tree; b=next(x for x in t.nodes if x.type=='BSDF_PRINCIPLED'); L=t.links.new; N=t.nodes.new
    p=('mono_body.png' if paint=='mono' and 'body' in n else n+'.dds')
    i=N('ShaderNodeTexImage'); i.image=bpy.data.images.load(os.path.abspath(p)); col=i.outputs['Color']
    if tint:
        bw=N('ShaderNodeRGBToBW'); L(col,bw.inputs[0]); mul=N('ShaderNodeMath'); mul.operation='MULTIPLY_ADD'; mul.inputs[1].default_value=2.2; mul.inputs[2].default_value=.45; L(bw.outputs[0],mul.inputs[0])
        c=N('ShaderNodeVectorMath'); c.operation='SCALE'; c.inputs[0].default_value=tint; L(mul.outputs[0],c.inputs['Scale']); col=c.outputs[0]
    L(col,b.inputs['Base Color'])
    if os.path.exists(n+'_bump.dds'):  # X-Ray bump: R gloss, G z, B y, A x
        j=N('ShaderNodeTexImage'); j.image=bpy.data.images.load(os.path.abspath(n+'_bump.dds')); j.image.colorspace_settings.name='Non-Color'; j.image.alpha_mode='CHANNEL_PACKED'
        q=N('ShaderNodeSeparateColor'); L(j.outputs['Color'],q.inputs[0]); r=N('ShaderNodeCombineColor'); L(j.outputs['Alpha'],r.inputs[0]); L(q.outputs[2],r.inputs[1]); L(q.outputs[1],r.inputs[2])
        nm=N('ShaderNodeNormalMap'); L(r.outputs[0],nm.inputs['Color']); L(nm.outputs[0],b.inputs['Normal']); mr=N('ShaderNodeMapRange'); mr.inputs['To Min'].default_value=.75; mr.inputs['To Max'].default_value=.2; L(q.outputs[0],mr.inputs['Value']); L(mr.outputs[0],b.inputs['Roughness'])
    b.inputs['Metallic'].default_value=.2
for m in [m for m in bpy.data.materials if os.path.exists(m.name.split('|')[-1].split('.')[0]+'.dds')]: build(m,m.name.split('|')[-1].split('.')[0])
OLIVE=(.11,.10,.045)
for o in [o for o in bpy.data.objects if o.type=='MESH']:
    if False:
        g=bpy.data.materials.new('olive'); build(g,'wpn_mak12_body',OLIVE); o.data.materials.append(g)
        for f in o.data.polygons:
            c=o.matrix_world@f.center
            recv=-.075<c.y<.10 and -.02<c.z<.026 and abs(c.x)>.004; brl=c.y>.245 and c.z<.045
            if recv or brl: f.material_index=1
pts=[o.matrix_world@v.co for o in bpy.data.objects if o.type=='MESH' for v in o.data.vertices if (o.matrix_world@v.co).y>-.5]
lo=V(map(min,zip(*pts))); hi=V(map(max,zip(*pts))); c=(lo+hi)/2; print('BOX',lo,hi)
cam=bpy.data.objects.new('c',bpy.data.cameras.new('c')); s.collection.objects.link(cam); s.camera=cam
if mode=='fpv': cam.data.lens_unit='FOV'; cam.data.angle=.85; cam.location=V((-.13,lo.y-.02,.17)); d=V((.03,lo.y+.45,-.02))-cam.location
else: cam.data.type='ORTHO'; cam.data.ortho_scale=(hi.y-lo.y)*1.06; d=-V((-1 if paint=='mono' else 1,.12,.3)).normalized(); cam.location=c-d*3
cam.data.clip_start=.005; cam.rotation_euler=d.to_track_quat('-Z','Y').to_euler()
for v,e in ((V((-.6,-.6,1.5)),4),(V((1.5,-.4,.5)),3)):
    l=bpy.data.objects.new('l',bpy.data.lights.new('l','SUN')); l.data.energy=e; l.rotation_euler=(-v).to_track_quat('-Z','Y').to_euler(); s.collection.objects.link(l)
w=bpy.data.worlds.new('w'); s.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.5,.5,.55,1)
s.render.engine='CYCLES'; s.cycles.samples=32; s.render.resolution_x,s.render.resolution_y=(1100,760) if mode=='fpv' else (1700,720); s.render.filepath=os.path.abspath(out); s.view_settings.view_transform='Standard'; bpy.ops.render.render(write_still=True)
