"""Studio render for the attributed three.js Ferrari 458 Italia mesh.
blender --background --factory-startup --python tools/render_cars.py -- --variant all
Requires Blender 4.3+ and the official oidnDenoise CLI on PATH or --oidn PATH.
PNG output defaults to build/studio-renders; encode with tools/encode_frames.py.
"""
from pathlib import Path
import os
import bpy, math, argparse, sys, time, subprocess, shutil
import numpy as np
from mathutils import Vector, Matrix
ROOT=Path(__file__).resolve().parents[1]
p=argparse.ArgumentParser();p.add_argument('--sample',action='store_true');p.add_argument('--variant',choices=['all','rosso','aurum','vanta','verde'],default='all');p.add_argument('--samples',type=int,default=16);p.add_argument('--start',type=int,default=0);p.add_argument('--stop',type=int,default=24);p.add_argument('--width',type=int,default=1200);p.add_argument('--output',default=str(ROOT/'build/studio-renders'));p.add_argument('--model',default=str(ROOT/'assets/models/rosso.glb'));p.add_argument('--oidn',default=os.environ.get('OIDN_DENOISE', 'oidnDenoise'));p.add_argument('--threads',type=int,default=8);args=p.parse_args(sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else [])
COLORS={'rosso':(.37,.0017,.004),'aurum':(.72,.34,.008),'vanta':(.012,.10,.35),'verde':(.009,.22,.06)}
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
bpy.ops.import_scene.gltf(filepath=args.model)
meshes=[o for o in bpy.context.scene.objects if o.type=='MESH']
# Place the front at -X, keeping every original component transform intact.
rot=Matrix.Rotation(math.pi/2,4,'Z')
transforms={o.name:rot @ o.matrix_world for o in meshes}
for o in meshes:
    o.parent=None;o.matrix_world=transforms[o.name]
    if o.name == 'body':
        print('BODY_NORMALS', len(o.data.polygons), sum(p.use_smooth for p in o.data.polygons), o.data.has_custom_normals, flush=True)
        # Enable interpolation without discarding the artist's imported custom normals.
        for polygon in o.data.polygons: polygon.use_smooth = True
for o in list(bpy.context.scene.objects):
    if o.type=='EMPTY':bpy.data.objects.remove(o,do_unlink=True)

def mat(name,color,metal=0,rough=.3,coat=0,trans=0,emission=None):
    m=bpy.data.materials.get(name) or bpy.data.materials.new(name);m.use_nodes=True
    nt=m.node_tree;nt.nodes.clear();bs=nt.nodes.new('ShaderNodeBsdfPrincipled');out=nt.nodes.new('ShaderNodeOutputMaterial')
    bs.inputs['Base Color'].default_value=(*color,1);bs.inputs['Metallic'].default_value=metal;bs.inputs['Roughness'].default_value=rough
    bs.inputs['Coat Weight'].default_value=coat;bs.inputs['Coat Roughness'].default_value=.11;bs.inputs['IOR'].default_value=1.45;bs.inputs['Transmission Weight'].default_value=trans
    if emission:bs.inputs['Emission Color'].default_value=(*emission,1);bs.inputs['Emission Strength'].default_value=1.2
    nt.links.new(bs.outputs['BSDF'],out.inputs['Surface']);return m,bs
paint,bs=mat('Body_Color',COLORS[args.variant if args.variant != 'all' else 'rosso'],.62,.25,.28)
mat('Tires',(.010,.012,.014),0,.68)
mat('Glass_Gray',(.06,.09,.12),.05,.10,.2,.50)
mat('Projector_Glass',(.76,.85,.94),0,.08,.2,.9)
mat('Taillight_Glass',(.50,.002,.006),.05,.15,.3,.25,(.13,.001,.003))
mat('Turn_Signal_LED',(.80,.86,1),0,.12,0,0,(.7,.8,1))
mat('plastic_gray',(.025,.028,.033),0,.55)
mat('metal_gray',(.26,.29,.34),.92,.28)
mat('metal_chrome',(.64,.67,.72),.97,.17)
mat('Leather',(.015,.017,.02),0,.57)
mat('Leather_red',(.10,.009,.011),0,.47)
mat('Interior_dark',(.009,.011,.013),0,.64)
mat('Interior_light',(.05,.06,.07),.05,.48)
mat('Carpet',(.01,.013,.016),0,.91)
mat('Carbon_Fiber',(.008,.011,.014),.28,.32,.25)
mat('_0098_DodgerBlue',(.014,.024,.038),.05,.5)
mat('Ferrari_Yellow',(.95,.59,.005),.3,.23,.3)
# Forged silver wheel rims and brushed-steel brake rotors with matte black tires.
rim,_=mat('Forged Alloy',(.42,.45,.50),.94,.2,.15)
rotor,_=mat('Brake Rotor',(.20,.22,.25),.86,.36,.05)
for o in meshes:
    if o.name.startswith('rim_'):o.data.materials.clear();o.data.materials.append(rim)
    if o.name.startswith('brake') and o.name !='brakes':o.data.materials.clear();o.data.materials.append(rotor)
    if o.name=='glass':
        sol=o.modifiers.new('Physical glass thickness','SOLIDIFY');sol.thickness=.002
# Rubber microtexture is resolved physically by Cycles.
nt=bpy.data.materials['Tires'].node_tree;bs=next(n for n in nt.nodes if n.type=='BSDF_PRINCIPLED');tex=nt.nodes.new('ShaderNodeTexNoise');tex.inputs['Scale'].default_value=240;tex.inputs['Detail'].default_value=2
bump=nt.nodes.new('ShaderNodeBump');bump.inputs['Strength'].default_value=.12;bump.inputs['Distance'].default_value=.0015;nt.links.new(tex.outputs['Fac'],bump.inputs['Height']);nt.links.new(bump.outputs['Normal'],bs.inputs['Normal'])
# Rendered shadow catcher: transparent background, real grounding/contact shadow.
bpy.ops.mesh.primitive_plane_add(size=200,location=(0,0,-.008));floor=bpy.context.object;floor.name='Studio shadow catcher';floor.is_shadow_catcher=True
m,_=mat('Ground',(.18,.18,.18),0,.6);floor.data.materials.append(m)

def aim(o,target):o.rotation_euler=(Vector(target)-o.location).to_track_quat('-Z','Y').to_euler()
def area(name,location,power,size,size_y,target,color=(1,1,1)):
    d=bpy.data.lights.new(name,'AREA');d.energy=power;d.shape='RECTANGLE';d.size=size;d.size_y=size_y;d.color=color;o=bpy.data.objects.new(name,d);bpy.context.collection.objects.link(o);o.location=location;aim(o,target)
area('Overhead strip',(1.0,.5,5.3),320,5.8,.65,(0,0,.5))
area('Front key',(-.5,-4,3.2),240,4,.65,(-.5,0,.7),(1,.95,.9))
area('Cool rim',(1,3,3.2),600,5,.9,(0,0,.8),(.8,.9,1))
area('Front fill',(-5,2,1.8),100,2.5,2,(-1,0,.5))
area('Side strip',(1,-4,2),160,5,.6,(0,0,.7))
camdata=bpy.data.cameras.new('Camera');cam=bpy.data.objects.new('Camera',camdata);bpy.context.collection.objects.link(cam);camdata.type='ORTHO';camdata.ortho_scale=5.55
scene=bpy.context.scene;scene.camera=cam
scene.world.use_nodes=True;scene.world.node_tree.nodes.get('Background').inputs[0].default_value=(.24,.28,.33,1);scene.world.node_tree.nodes.get('Background').inputs[1].default_value=.33
scene.render.engine='CYCLES';scene.cycles.samples=args.samples;scene.cycles.use_adaptive_sampling=True;scene.cycles.adaptive_threshold=.03;scene.cycles.adaptive_min_samples=8;scene.cycles.caustics_reflective=False;scene.cycles.caustics_refractive=False;scene.cycles.sample_clamp_indirect=1.5;scene.cycles.use_denoising=False;scene.cycles.max_bounces=4;scene.cycles.transparent_max_bounces=6;scene.cycles.transmission_bounces=3;scene.cycles.diffuse_bounces=2;scene.cycles.glossy_bounces=3
scene.render.resolution_x=args.width;scene.render.resolution_y=round(args.width*690/1200);scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG';scene.render.image_settings.color_mode='RGBA';scene.render.film_transparent=True;scene.render.image_settings.compression=30
scene.render.threads_mode='FIXED';scene.render.threads=args.threads;scene.render.use_persistent_data=True
scene.view_settings.view_transform='AgX';scene.view_settings.look='AgX - Medium High Contrast';scene.view_settings.exposure=.1

# Native render pipeline: Cycles linear EXR passes -> Intel OIDN -> Blender AgX PNG.
# Beauty, albedo, normals and original alpha remain in render coordinates throughout.
OIDN=shutil.which(args.oidn) or args.oidn
scene.view_layers[0].cycles.denoising_store_passes=True
scene.view_layers[0].update_render_passes()
scene.use_nodes=True
nt=scene.node_tree;nt.nodes.clear()
rl=nt.nodes.new('CompositorNodeRLayers')
comp=nt.nodes.new('CompositorNodeComposite');nt.links.new(rl.outputs['Image'],comp.inputs['Image'])
fout=nt.nodes.new('CompositorNodeOutputFile');fout.format.file_format='OPEN_EXR';fout.format.color_depth='32';fout.format.color_mode='RGBA';fout.format.exr_codec='ZIP'
fout.file_slots.clear()
for label,socket in [('beauty','Image'),('albedo','Denoising Albedo'),('normal','Denoising Normal')]:
    fout.file_slots.new(label);fout.file_slots[-1].path=label+'_';nt.links.new(rl.outputs[socket],fout.inputs[label])

def pfm_write(path, rgb):
    arr=np.asarray(rgb,dtype='<f4')
    with open(path,'wb') as f:
        f.write(f'PF\n{arr.shape[1]} {arr.shape[0]}\n-1.0\n'.encode());f.write(arr.tobytes())

def pfm_read(path):
    with open(path,'rb') as f:
        assert f.readline().strip()==b'PF';w,h=map(int,f.readline().split());scale=float(f.readline());data=np.frombuffer(f.read(),dtype='<f4' if scale<0 else '>f4').reshape(h,w,3).copy()
    return data

def load_exr(path,noncolor=False):
    im=bpy.data.images.load(str(path),check_existing=False)
    if noncolor:im.colorspace_settings.name='Non-Color'
    w,h=im.size[:];pix=np.empty(w*h*4,np.float32);im.pixels.foreach_get(pix);bpy.data.images.remove(im)
    return pix.reshape(h,w,4)

variants = list(COLORS) if args.variant == 'all' else [args.variant]
for variant in variants:
    paint.node_tree.nodes.get('Principled BSDF').inputs['Base Color'].default_value = (*COLORS[variant], 1)
    out=Path(args.output)/variant;out.mkdir(parents=True,exist_ok=True)
    for i in range(args.start,args.start+1 if args.sample else args.stop):
        az=math.radians(220+i*15);r=9;cam.location=(r*math.cos(az),r*math.sin(az),.65+r*math.tan(math.radians(10)));aim(cam,(0,0,.65))
        tmp=out/f'_linear_{i:02}';tmp.mkdir(parents=True,exist_ok=True);fout.base_path=str(tmp)
        scene.render.filepath=str(out/f'{i:02}.png')
        start=time.monotonic();bpy.ops.render.render(write_still=False)
        beauty=load_exr(tmp/'beauty_0001.exr');albedo=load_exr(tmp/'albedo_0001.exr',True);normal=load_exr(tmp/'normal_0001.exr',True)
        pfm_write(tmp/'beauty.pfm',beauty[:,:,:3]);pfm_write(tmp/'albedo.pfm',albedo[:,:,:3]);pfm_write(tmp/'normal.pfm',normal[:,:,:3])
        subprocess.run([str(OIDN),'-d','cpu','--hdr',str(tmp/'beauty.pfm'),'--alb',str(tmp/'albedo.pfm'),'--nrm',str(tmp/'normal.pfm'),'--threads',str(args.threads),'--affinity','0','-q','high','-o',str(tmp/'denoised.pfm')],check=True)
        rgb=pfm_read(tmp/'denoised.pfm');beauty[:,:,:3]=rgb
        final=bpy.data.images.new(f'Final_{i:02}',width=args.width,height=scene.render.resolution_y,alpha=True,float_buffer=True)
        final.colorspace_settings.name='Linear Rec.709';final.pixels.foreach_set(beauty.ravel());final.update()
        final.save_render(str(out/f'{i:02}.png'),scene=scene);bpy.data.images.remove(final)
        shutil.rmtree(tmp)
        print(f'FRAME {variant} {i:02d} {time.monotonic()-start:.2f}s',flush=True)
