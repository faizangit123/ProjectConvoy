"""Generate original, static GLB blockouts. Requires numpy and trimesh; no external art."""
from pathlib import Path
from asset_palette import gltf_rgba
import math, numpy as np, trimesh as tm
from trimesh.transformations import rotation_matrix
ROOT=Path(__file__).resolve().parents[1]/'assets'
COL={'skin':'ba8767','cloth':'424e48','dark':'333940','metal':'68747b','rubber':'24272b','sand':'b49b72','orange':'db8334','red':'a94f41','white':'e8e0ce','glass':'628c9b','infected':'888d68','violet':'776488','green':'6f8b56'}
def rgba(c):
 return gltf_rgba(COL.get(c,c))
def add(s,n,m,p,c,rot=None):
 if rot is not None:m.apply_transform(rot)
 m.apply_translation(p);m.visual=tm.visual.TextureVisuals(material=tm.visual.material.PBRMaterial(name=c,baseColorFactor=rgba(c),metallicFactor=0.12 if c=='metal' else 0,roughnessFactor=.83));s.add_geometry(m,node_name=n,geom_name=n)
def box(s,n,p,d,c):add(s,n,tm.creation.box(extents=d),p,c)
def ball(s,n,p,d,c):
 m=tm.creation.icosphere(subdivisions=2);m.apply_scale(np.array(d)/2);add(s,n,m,p,c)
def limb(s,n,a,b,r,c):
 a,b=np.array(a),np.array(b);v=b-a; m=tm.creation.cylinder(radius=r,height=np.linalg.norm(v),sections=8);m.apply_transform(tm.geometry.align_vectors([0,0,1],v));add(s,n,m,(a+b)/2,c)
def save(s,group,name):
 # trimesh world Z-up -> glTF Y-up; forward -Z in Godot
 s.apply_transform(rotation_matrix(-math.pi/2,[1,0,0]));p=ROOT/group/(name+'.glb');p.parent.mkdir(parents=True,exist_ok=True);p.write_bytes(s.export(file_type='glb'))
def humanoid(name,group,scale=1,w=.48,body='cloth',skin='skin',accent='orange',kind='leader'):
 s=tm.Scene(); h=1.8*scale; W=w*scale; S=scale
 def B(n,p,d,c):box(s,n,tuple(x*S for x in p),tuple(x*S for x in d),c)
 def E(n,p,d,c):ball(s,n,tuple(x*S for x in p),tuple(x*S for x in d),c)
 def L(n,a,b,r,c):limb(s,n,np.array(a)*S,np.array(b)*S,r*S,c)
 hip=.86; shoulder=1.38; head=1.65
 if kind in ['crawler','stalker']:hip=.48;shoulder=.86;head=1.0
 if kind in ['runner','leaper']:W*=.79
 w=W/S
 E('torso',(0,0,(hip+shoulder)/2),(w,.33,shoulder-hip+.14),body);B('belt',(0,0,hip),(w*.95,.34,.10),'dark');E('head',(0,.015,head),(.29,.28,.34),skin)
 if group=='characters':
  E('hair',(0,0,head+.10),(.31,.28,.17),'33302e');B('chest_patch',(.11,.17,shoulder-.12),(.10,.04,.10),accent);B('backpack',(0,-.22,shoulder-.18),(w*.78,.25,.46),accent)
 else:
  for k in [-1,1]:E('eye'+str(k),(k*.065,.138,head+.02),(.041,.025,.042),accent)
 for k in [-1,1]:
  x=k*w*.34; ankle=(x*1.2,.04,.12); knee=(x,.07,hip*.50); L('thigh'+str(k),(x,0,hip),knee,.11 if w<.65 else .16,body);L('shin'+str(k),knee,ankle,.09,body);B('boot'+str(k),(ankle[0],.09,.095),(.19,.30,.17),'dark');
  a=(k*w*.60,0,shoulder-.04); b=(k*(w*.74+.05),.055,shoulder-.29); c=(k*(w*.83+.10),.11,shoulder-.48);L('upperarm'+str(k),a,b,.10 if w<.65 else .17,body);L('forearm'+str(k),b,c,.08 if w<.65 else .14,skin);E('hand'+str(k),c,(.14,.14,.18),skin)
 if kind=='leader':B('scarf',(0,.04,1.48),(.36,.31,.10),'red')
 if kind=='medic':B('medical_satchel',(.29,-.08,.83),(.25,.22,.32),'white');B('kit_mark',(.29,.04,.86),(.12,.025,.035),'red')
 if kind=='engineer':B('toolbox',(.33,.05,.65),(.30,.22,.27),'orange');E('cap',(0,0,1.76),(.34,.33,.12),'sand')
 if kind=='scout':E('hood',(0,-.06,1.66),(.36,.30,.37),'violet');B('sensor',(.25,.15,1.26),(.13,.09,.12),'dark')
 if kind=='defender':B('shield',(-.53,.20,.99),(.46,.12,.62),'metal');B('shield_stripe',(-.53,.27,.99),(.10,.02,.52),accent)
 if kind in ['spitter','bomber','spore','mutant','boss']:
  for i,(x,z) in enumerate([(-w*.36,shoulder+.01),(w*.36,shoulder+.01),(0,shoulder-.18)]):E('growth'+str(i),(x,.14,z),(.28,.26,.30),accent)
 if kind in ['armored','tank','boss']:B('chest_armor',(0,.16,shoulder-.17),(w,.17,.40),'metal')
 if kind in ['screamer','spore']:E('crest',(0,-.10,head+.23),(.28,.28,.32),accent)
 if kind=='leaper':
  for k in [-1,1]:L('claw'+str(k),(k*(w*.83+.10),.11,shoulder-.48),(k*(w*.83+.23),.28,shoulder-.63),.04,accent)
 save(s,group,name)
HEROES=[('mason',1.04,.52,'cloth','ba8767','sand','leader'),('elena',.94,.42,'a94f41','d4a184','white','medic'),('rex',1.0,.67,'sand','a97b5b','orange','engineer'),('nova',.92,.39,'dark','bf947c','violet','scout'),('blaze',1.13,.77,'dark','a77b66','orange','defender')]
ENEMIES=[('walker',.98,.37,'sand','infected','orange','walker'),('runner',.95,.34,'dark','infected','red','runner'),('spitter',1.03,.42,'green','infected','green','spitter'),('crawler',.83,.42,'dark','infected','red','crawler'),('bruiser',1.17,.76,'sand','infected','orange','bruiser'),('screamer',1.02,.37,'violet','infected','orange','screamer'),('bomber',1.09,.81,'green','infected','orange','bomber'),('stalker',.92,.39,'dark','infected','violet','stalker'),('armored',1.12,.63,'dark','infected','orange','armored'),('leaper',1.0,.43,'violet','infected','orange','leaper'),('spore_caster',1.08,.55,'green','infected','green','spore'),('overlord',1.65,.90,'dark','infected','red','boss')]
for group,rows in [('characters',HEROES),('enemies',ENEMIES)]:
 for name,scale,w,body,skin,accent,kind in rows:humanoid(name,group,scale,w,body,skin,accent,kind)
VEHICLES=[('pickup',1.0,'red','cargo'),('scout',.84,'sand','sensor'),('armored_transport',1.15,'dark','armor'),('medical_van',1.12,'white','medical'),('supply_truck',1.32,'sand','cargo'),('battle_truck',1.22,'green','defense'),('repair_truck',1.24,'orange','repair'),('command_rv',1.35,'glass','command'),('advanced_rover',1.08,'glass','sensor'),('mobile_fortress',1.55,'dark','armor')]
for name,q,c,kind in VEHICLES:
 s=tm.Scene();w=1.85*q;l=3.8*q
 box(s,'chassis',(0,0,.57*q),(w,l,.36*q),'dark');box(s,'body',(0,0,.86*q),(w*.96,l*.94,.48*q),c);box(s,'cabin',(0,.48*q,1.38*q),(w*.90,1.45*q,.80*q),c);box(s,'windshield',(0,1.22*q,1.48*q),(w*.80,.05,.44*q),'glass');box(s,'hood',(0,1.42*q,1.04*q),(w*.91,.80*q,.28*q),c);box(s,'bumper',(0,l*.50,.65*q),(w*1.05,.22,.24*q),'metal')
 for k in [-1,1]:
  for j in [-1,1]:
   limb(s,'wheel_%s_%s'%(k,j),(k*w*.43,j*l*.32,.45*q),(k*w*.58,j*l*.32,.45*q),.43*q,'rubber');limb(s,'hub_%s_%s'%(k,j),(k*w*.59,j*l*.32,.45*q),(k*w*.60,j*l*.32,.45*q),.21*q,'metal')
  box(s,'light'+str(k),(k*w*.31,l*.47,1.03*q),(.30*q,.10,.17*q),'white')
 if kind in ['medical','armor','command']:box(s,'rear_module',(0,-.75*q,1.40*q),(w*.94,1.65*q,1.05*q),c)
 else:
  for i in [-1,1]:box(s,'cargo'+str(i),(i*w*.24,-1.0*q,1.25*q),(w*.42,.9*q,.6*q),'sand')
 if kind in ['sensor','command']:limb(s,'antenna',(0,-.4*q,1.9*q),(0,-.4*q,2.65*q),.045,'metal')
 if kind=='repair':limb(s,'crane',(0,-.9*q,1.3*q),(0,-.2*q,2.5*q),.14*q,'orange')
 if kind=='defense':box(s,'roof_shield',(0,0,1.95*q),(w*.8,.85,.35),'metal')
 save(s,'vehicles',name)
BUILDINGS=[('hq',4,3,2.5,'sand'),('garage',4,4,2.2,'metal'),('clinic',3,3,2.0,'white'),('housing',3,2.5,1.9,'sand'),('workshop',3.5,3,2,'orange'),('storage',3,3,1.8,'green'),('power',2.5,2.5,2,'metal'),('farm',4,3,.25,'green'),('watchtower',1.8,1.8,3.2,'sand'),('radio',2.5,2.5,2,'glass'),('research',3,3,2,'glass')]
for name,w,l,h,c in BUILDINGS:
 s=tm.Scene();box(s,'base',(0,0,.1),(w+.3,l+.3,.2),'dark');box(s,'walls',(0,0,h/2+.2),(w,l,h),c);box(s,'roof',(0,0,h+.25),(w+.2,l+.2,.2),'dark');box(s,'door',(0,l/2+.02,.85),(min(w*.4,1.3),.08,min(h,1.5)),'dark')
 if name in ['radio','watchtower']:limb(s,'mast',(0,0,h+.3),(0,0,h+1.8),.07,'metal')
 if name=='farm':
  for i in range(4):box(s,'row'+str(i),(-w*.36+i*w*.24,0,.48),(.35,l*.8,.18),'green')
 save(s,'buildings',name)
for name,d,c in [('road',(7,12,.15),'dark'),('barrier',(1.8,.55,.8),'sand'),('crate',(.75,.75,.75),'sand'),('container',(2.4,5.5,2.5),'metal'),('supply_cache',(1.1,.8,.6),'orange'),('concrete_wall',(3,.35,1.8),'metal')]:
 s=tm.Scene();box(s,name,(0,0,d[2]/2),d,c);save(s,'environments',name)
print('Generated',len(list(ROOT.rglob('*.glb'))),'static GLB blockouts')
