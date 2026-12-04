"""Original procedural character prototype; run with numpy + trimesh. Not a sculpt or skinned character."""
from pathlib import Path
from asset_palette import gltf_rgba
import math, numpy as np, trimesh as tm
from trimesh.transformations import rotation_matrix
ROOT=Path(__file__).resolve().parents[1]
s=tm.Scene()
colors={'skin':'b98262','shade':'8c5c46','hair':'352b26','cloth':'4d5545','shirt':'a6987e','pants':'353c42','leather':'76563e','metal':'69727a','rubber':'252a2c','scarf':'ad4a37','accent':'d69b4c','eye':'e8ddc7','pupil':'302d2a'}
def mesh(n,m,p,c):
 m.apply_translation(p); c=colors.get(c,c); rgba=gltf_rgba(c); m.visual=tm.visual.TextureVisuals(material=tm.visual.material.PBRMaterial(name=c,baseColorFactor=rgba,metallicFactor=.12 if c==colors["metal"] else 0.0,roughnessFactor=.86)); s.add_geometry(m,node_name=n,geom_name=n)
def ell(n,p,d,c,sub=2):
 m=tm.creation.icosphere(subdivisions=sub); m.apply_scale(np.array(d)/2); mesh(n,m,p,c)
def box(n,p,d,c,r=.025):
 # Convex hull of small spheres at inset box corners: bevels without a high-poly sculpt.
 d=np.array(d); r=min(r,float(min(d))*.45); sphere=tm.creation.icosphere(subdivisions=1).vertices*r
 pts=np.concatenate([sphere+np.array([x,y,z])*(d/2-r) for x in [-1,1] for y in [-1,1] for z in [-1,1]])
 mesh(n,tm.convex.convex_hull(pts),p,c)
def limb(n,a,b,r1,r2,c):
 a,b=np.array(a),np.array(b); v=b-a; length=np.linalg.norm(v); ang=np.arange(12)*2*np.pi/12
 verts=np.vstack([np.column_stack([r1*np.cos(ang),r1*np.sin(ang),np.full(12,-length/2)]),np.column_stack([r2*np.cos(ang),r2*np.sin(ang),np.full(12,length/2)])]); m=tm.convex.convex_hull(verts); m.apply_transform(tm.geometry.align_vectors([0,0,1],v)); mesh(n,m,(a+b)/2,c)
# Z up until export; +Y is front.
ell('pelvis',(0,0,.88),(.45,.32,.27),'pants'); ell('torso',(0,0,1.19),(.58,.37,.56),'cloth'); box('shirt',(0,.168,1.20),(.24,.07,.40),'shirt'); box('belt',(0,.02,.91),(.49,.34,.09),'leather'); box('buckle',(0,.205,.91),(.10,.035,.065),'metal');
ell('neck',(0,0,1.48),(.16,.17,.18),'skin'); ell('scarf',(0,.03,1.48),(.34,.31,.13),'scarf'); box('scarf_tail',(.10,.19,1.36),(.105,.045,.24),'scarf');
ell('head',(0,.016,1.68),(.325,.29,.36),'skin'); ell('jaw',(0,.063,1.59),(.27,.24,.19),'skin'); ell('hair_cap',(0,-.02,1.80),(.35,.31,.18),'hair');
for i in range(4):ell('hair_lock_'+str(i),(-.105+i*.064,.075,1.823-i*.012),(.12,.19,.13),'hair',1)
for k,side in [(-1,'L'),(1,'R')]:
 ell('ear_'+side,(k*.158,.015,1.68),(.07,.08,.12),'skin'); ell('eye_'+side,(k*.071,.145,1.704),(.071,.025,.035),'eye',1); ell('pupil_'+side,(k*.071,.159,1.704),(.025,.012,.028),'pupil',1); box('brow_'+side,(k*.072,.145,1.747),(.088,.028,.024),'hair',.008)
 x=k*.145; limb('thigh_'+side,(x,0,.91),(x*1.12,.012,.52),.115,.095,'pants'); limb('shin_'+side,(x*1.12,.012,.52),(x*1.3,0,.19),.083,.08,'pants'); box('knee_pad_'+side,(x*1.12,.08,.51),(.18,.11,.20),'metal'); box('boot_'+side,(x*1.3,.065,.115),(.20,.34,.22),'leather'); box('sole_'+side,(x*1.3,.075,.035),(.215,.35,.07),'rubber'); box('cargo_'+side,(x*1.52,0,.72),(.115,.16,.19),'cloth');
 a=(k*.30,0,1.38); b=(k*.40,.01,1.17); c=(k*.44,.04,.94); ell('shoulder_'+side,a,(.23,.25,.25),'cloth'); limb('upperarm_'+side,a,b,.105,.09,'cloth'); limb('forearm_'+side,b,c,.085,.065,'skin'); ell('glove_'+side,(c[0],c[1],.90),(.15,.14,.18),'rubber'); box('wrist_'+side,(c[0],c[1],.965),(.15,.13,.06),'leather'); box('strap_'+side,(k*.19,.19,1.23),(.075,.035,.43),'leather'); box('pouch_'+side,(k*.19,.19,1.00),(.14,.12,.14),'leather')
ell('nose',(0,.164,1.666),(.067,.085,.085),'skin',1); ell('beard',(0,.105,1.565),(.225,.16,.095),'hair'); box('mouth',(0,.186,1.603),(.085,.014,.015),'shade',.005)
box('backpack',(0,-.24,1.21),(.43,.27,.48),'leather',.045); box('pack_flap',(0,-.39,1.35),(.42,.065,.19),'cloth'); limb('bedroll',(-.22,-.29,1.49),(.22,-.29,1.49),.095,.095,'shirt'); box('radio',(-.17,.23,1.31),(.095,.065,.15),'rubber'); limb('antenna',(-.17,.23,1.37),(-.17,.23,1.52),.012,.012,'rubber'); box('radio_screen',(-.17,.268,1.34),(.057,.014,.04),'accent');
s.apply_transform(rotation_matrix(-math.pi/2,[1,0,0])); dest=ROOT/'assets/characters/mason.glb'; dest.write_bytes(s.export(file_type='glb')); print('Mason prototype:',sum(len(m.faces) for m in s.geometry.values()),'triangles',len(s.geometry),'parts')
