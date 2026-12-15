"""Read-only Forever 71427 route validation, run via Survey-DungeonFloors.py --verify-links.

Every accepted correction references an existing visit and point index.
Both landing heights, a continuous chain of collision faces and free space
on five parallel profiles are required. No new game geometry is emitted.
"""
import math,re
from math import floor, ceil
from pathlib import Path
from collections import defaultdict, Counter
def route_records(native):
 source=Path('Data/DungeonSurveys.lua').read_text(encoding='utf8')
 coordinates={}
 for m in re.finditer(r'\[(\d+)\]=\{base=([-.\d]+),scale=([-.\d]+)',source):
  coordinates[int(m[1])]=tuple(map(float,m.group(2,3)))
 proj={}
 for m in re.finditer(r'\[(\d+)\]=\{([-+e,.\d ]+)\}',source.split('ns.Data.pictureProjection={')[1].split('ns.Data.surveyLegs={')[0]):
  proj[int(m[1])]=tuple(map(float,m[2].split(',')))
 visits=defaultdict(list)
 signatures={}
 def add(f,s):
  f=int(f)
  base,scale=coordinates[f]
  raw=[float(v) for v in s.split(',') if v.strip()]
  key=len(raw)
  for v in raw:key=(key*131+math.floor(v*100000+.5))%2147483647
  signatures[f,len(visits[f])+1]=key
  pts=[]
  for u,v,z,gap in zip(raw[0::4],raw[1::4],raw[2::4],raw[3::4]):
   a,b,c,d,e,k=proj[f]
   x=((u-c)*e-(v-k)*b)/(a*e-b*d)
   y=((v-k)*a-(u-c)*d)/(a*e-b*d)
   z=base+z/scale
   pts.append(((x,y,z),int(gap)))
  visits[f].append(pts)
 for m in re.finditer(r'^\s*\[(\d+)\] = [^\n]*?world = \{ ([^}]+)',native,re.M):
  x0,y0,x1,y1=map(float,m[2].split(','))
  proj[int(m[1])]=(0,-1/(y1-y0),y1/(y1-y0),-1/(x1-x0),0,x1/(x1-x0))
 for m in re.finditer(r'\[(\d+)\]=\{([^{}]*)\}',source.split('ns.Data.floorSurveys={')[1].split('ns.Data.nativeSurveys={')[0]):
  add(m[1],m[2])
 for m in re.finditer(r'\[(\d+)\]=\{\n|points=\{([^{}]*)\}',source.split('ns.Data.nativeSurveys={')[1].split('ns.Data.floorNorth={')[0]):
  if m[1]:f=m[1]
  else:add(f,m[2])
 for m in re.finditer(r'points=\{([^{}]*)\}',source.split('ns.Data.surveyLegs={')[1].split('ns.Data.architecture={')[0]):
  add(1030651,m[1])
 return visits,signatures,proj,coordinates

class Surface:
 def __init__(self,segments):
  self.grid=defaultdict(list); self.block=defaultdict(list); self.ceilings=defaultdict(list)
  self.area=set()
  for p,q in segments:
   for i in range(floor((min(p[0],q[0])-12)/8),floor((max(p[0],q[0])+12)/8)+1):
    for j in range(floor((min(p[1],q[1])-12)/8),floor((max(p[1],q[1])+12)/8)+1):self.area.add((i,j))
 def chunk(self,x,y,z,ht,holes,high):
  # The stored single precision origin may differ between adjacent MCNK
  # chunks by 0.00065 yd. Index the shared terrain lattice by chunk ID,
  # never by expanding a triangle or tolerating a hole. Keep native Z.
  unit=100/24
  i,j=round(x/(8*unit)),round(y/(8*unit))
  if max(abs(i*8*unit-x),abs(j*8*unit-y))>=.002:
   raise ValueError('Not an aligned Forever terrain chunk')
  for row in range(8):
   for col in range(8):
    if holes&(1<<(8*row+col if high else 4*(row//2)+col//2)):continue
    a,b=8*i-row,8*j-col
    def point(u,v):
     return (a-u)*unit,(b-v)*unit,z+ht[17*(row+u)+col+v]
    corners=[point(0,0),point(1,0),point(1,1),point(0,1)]
    center=((a-.5)*unit,(b-.5)*unit,z+ht[17*row+col+9])
    for k in range(4):self.add(corners[k-1],corners[k],center)
 def add(self,p,q,r):
  x,y,z=p;u,v,t=q;r,s,h=r
  if (floor(x/8),floor(y/8)) not in self.area and (floor(u/8),floor(v/8)) not in self.area and (floor(r/8),floor(s/8)) not in self.area and max(abs(x-u),abs(x-r),abs(y-v),abs(y-s))<8:return
  a,b,c=u-x,v-y,t-z;e,g,k=r-x,s-y,h-z
  det=a*g-b*e
  if abs(det)<1.e-8 or (b*k-c*g)**2+(c*e-a*k)**2>det*det:
   ends=max((((x,y),(u,v)),((x,y),(r,s)),((u,v),(r,s))),key=lambda pair:math.dist(*pair))
   self.barrier(*ends,min(z,t,h),max(z,t,h))
   return
  tri=(x,y,z,g/det,-e/det,c,-b/det,a/det,k)
  grid=self.grid if det>0 else self.ceilings
  for i in range(floor(min(x,u,r)/8),floor(max(x,u,r)/8)+1):
   for j in range(floor(min(y,v,s)/8),floor(max(y,v,s)/8)+1):
    if (i,j) in self.area:grid[i,j].append(tri)
 def barrier(self,p,q,z,h,portal=False):
  for i in range(floor((min(p[0],q[0])-.5)/8),floor((max(p[0],q[0])+.5)/8)+1):
   for j in range(floor((min(p[1],q[1])-.5)/8),floor((max(p[1],q[1])+.5)/8)+1):
    if (i,j) in self.area:self.block[i,j].append((p,q,z,h,portal))
 def levels(self,x,y,ceilings=False):
  result=[]
  grid=self.ceilings if ceilings else self.grid
  for a,b,c,d,e,f,g,h,k in grid.get((floor(x/8),floor(y/8)),()):
   p=d*(x-a)+e*(y-b)
   if p<-.000001 or p>1.000001:continue
   q=g*(x-a)+h*(y-b)
   if q>=-.000001 and p+q<=1.000001:result.append(c+p*f+q*k)
  return result
 def clear(self,x,y,z):
  for (a,b),(c,d),lo,hi,portal in self.block.get((floor(x/8),floor(y/8)),()):
   if lo>z+1.9 or hi<z+.3:continue
   u,v=c-a,d-b
   k=max(0,min(1,((x-a)*u+(y-b)*v)/max(1e-8,u*u+v*v)))
   if (x-a-k*u)**2+(y-b-k*v)**2<.16:return 'portal' if portal else 'wall'
 def check(self,p,q,side=0):
  x,y,z=p
  dx,dy=q[0]-x,q[1]-y
  d=math.hypot(dx,dy)
  if d<.2:return 'coincident'
  if d>16:return 'too long'
  if abs(z-q[2])>.85*d:return 'height'
  n=ceil(d*16)
  tris=set()
  for i in range(n+1):
   u=x+dx*i/n-side*dy/d
   v=y+dy*i/n+side*dx/d
   tris.update(self.grid.get((floor(u/8),floor(v/8)),()))
  # Clip the lane against each triangle's three barycentric half-planes.
  # This catches narrow slots even between the 1/16-yd wall checks.
  intervals=[]
  for a,b,c,r,s,t,g,h,k in tris:
   X,Y=x-side*dy/d-a,y+side*dx/d-b
   u0=r*X+s*Y;v0=g*X+h*Y
   du=r*dx+s*dy;dv=g*dx+h*dy
   left,right=0,1
   for start,delta in ((u0,du),(v0,dv),(1-u0-v0,-du-dv)):
    if delta>1.e-12:left=max(left,-start/delta)
    elif delta< -1.e-12:right=min(right,-start/delta)
    elif start< -1.e-8:right=-1
   if right<=left+1.e-11:continue
   base=c+t*u0+k*v0
   rise=t*du+k*dv
   if abs(rise)>.85*d:continue
   if max(abs((base+rise*l)-(z+(q[2]-z)*l)) for l in (left,right))>.85:continue
   intervals.append((left,right,base,rise))
  end=0;last=z
  for l,r,b,k in sorted(intervals):
   if l>end+1.e-7:break
   if r<=end or abs(b+k*end-last)>(.11+abs(side)*.85 if not end else .015):continue
   end=r
   last=b+k*end
  if end<1-1.e-7:return 'discontinuous'
  if abs(last-q[2])>.11+abs(side)*.85:return 'wrong landing'
  # Cross-check actual elevations and reject walls, competing decks
  # and portals even when a path would continue on the other side.
  for i in range(n+1):
   u=x+dx*i/n-side*dy/d
   v=y+dy*i/n+side*dx/d
   levels=self.levels(u,v)
   if not levels:return 'empty'
   h=min(levels,key=lambda k:abs(k-z))
   if abs(h-z)>(.15+abs(side)*.85 if not i else .3):return 'step'
   if abs(h-(p[2]+(q[2]-p[2])*i/n))>1:return 'bend'
   if any(.25<r-h<2 for r in levels+self.levels(u,v,True)):return 'overlap'
   block=self.clear(u,v,h)
   if block:return block
   z=h
  if abs(z-q[2])>.15+abs(side)*.85:return 'end'
  return 'ok'

def corridor(surface,p,q):
 for side in (0,-.25,.25,-.5,.5):
  reason=surface.check(p,q,side)
  if reason!='ok':return reason
 return 'ok'

def find_turn(surface,p,q,transform,scale):
 # Native zone coordinates only. Compute the exact on-screen bend, then
 # transform back to world yards and independently verify both sections.
 a,b,c,d,e,k=transform
 if a or e or b>=0 or d>=0:return
 dx=q[0]-p[0];dy=q[1]-p[1]
 length=math.hypot(dx,dy)
 if length<1 or abs(q[2]-p[2])>length:return
 u,v=dy*b*1002,dx*d*668
 for offset in (0,-.5,.5,-1,1,-1.5,1.5,-2,2,-2.5,2.5,-3,3,-4,4,-5,5,-6,6):
  side=offset*scale/math.hypot(u,v)
  for t in (.5,.25,.75):
   x=p[0]+(t*v-side*u)/(668*d)
   y=p[1]+(t*u+side*v)/(1002*b)
   z=p[2]*(1-t)+q[2]*t
   for level in sorted(surface.levels(x,y)):
    rise=round((level-z)*8)/8
    if abs(rise)>1:continue
    m=x,y,z+rise
    if corridor(surface,p,m)=='ok' and corridor(surface,m,q)=='ok':return t,offset,rise

def check_all(jobs,load_surface,native):
 visits,signatures,projection,frames=route_records(native)
 counts=Counter()
 verified=[];bends=[]
 for fd,id,floors in jobs:
  for f in floors:
   rows=[(n,i,pts[i-1][0],p) for n,pts in enumerate(visits[f],1) for i,(p,g) in enumerate(pts) if i and g]
   if not rows:continue
   surface=Surface([(p,q) for n,i,p,q in rows])
   load_surface(surface,fd,id,f,[p[:2] for n,i,a,b in rows for p in (a,b)])
   hits=defaultdict(list)
   for n,i,p,q in rows:
    reason=corridor(surface,p,q)
    if reason!='ok':
     turn=find_turn(surface,p,q,projection[f],frames[f][1])
     if turn:
      reason='bend verified'
      bends.append((f,n,i+1,*turn))
    counts[reason]+=1
    if reason=='ok':hits[n].append(i+1)
   for n,points in hits.items():
    verified.append((f,n,signatures[f,n],points))
 expected=sum(gap for paths in visits.values() for path in paths for _,gap in path[1:])
 if sum(counts.values())!=expected:raise ValueError('Missing or duplicate visit')
 print('Checked',expected,dict(counts))
 # Runtime allow-list must match this build and exact survey contents.
 model=Path('Systems/DungeonModel.lua').read_text(encoding='utf8')
 pattern=r'\{floor=(\d+),visit=(\d+),route=\d+,instance=\d+,check=(\d+),joins=\{([\d,]+)\}\}'
 applied=[(int(f),int(v),int(key),list(map(int,indices.split(','))))
          for f,v,key,indices in re.findall(pattern,model)]
 if sorted(applied)!=sorted(verified):
  for row in verified:print(*row)
  raise ValueError('Recheck runtime joins against the installed build')
 turns=[]
 block=model.split('local bends={')[1].split('R.verifiedJoins')[0]
 for line in block.splitlines():
  if '[' in line:
   floor=int(line.split('[')[1].split(']')[0])
   visit=0
  if '{{' in line:
   visit+=1
   for turn in re.findall(r'\{([-.\d,]+)\}',line):
    turns.append((floor,visit,*map(float,turn.split(','))))
 if sorted(turns)!=sorted(bends):
  for row in bends:print(*row)
  raise ValueError('Recheck relative turns against the installed build')
 print('Verified',sum(len(row[3]) for row in applied),'seams and',len(turns),'turns on the loaded client')
