"""Build 71427 collision measurements. No UI or imported line is a walkability oracle."""
import math, struct, heapq, json
import csv
from collections import Counter
from collections import defaultdict
from pathlib import Path

def review_joins(hall,jobs,geometry,ground,exterior):
 """Read-only review. A clear sample lane alone never certifies a route."""
 for name,x,y in [('West descent',-12,34.6875),('West ascent',82,56.375),('East descent',26,-56.375)]:
  lanes=[]
  for dx in range(-4,5):
   profile=[hall.ramps.get((x+dx,y+j/16)) for j in range(-8,9)]
   if profile[0] and profile[-1]:lanes.append((dx,sum(not p for p in profile)))
  print(name,'lane offset, absent samples',lanes,'center shoulder heights',
        [hall.ramps[x,y+j/16] for j in (-3,3)])
  if any(not n for _,n in lanes):raise RuntimeError('Review new stair profile')
 # The rejoin must have continuous support at the same level. Check
 # both sides of the route and keep every portal an obstacle.
 for i in range(26*16,58*16+1):
  for y in (14.5,15,15.5):
   if not any(abs(z)<.05 for z in hall.ramps[i/16,y]):raise RuntimeError('Unsupported west aisle')
 for group in hall.geometry:
  for u,v,lo,hi,idx in group:
   if hi<.1 or lo>2.2:continue
   n=max(1,math.ceil(math.dist(u,v)*16))
   for i in range(n+1):
    x,y=(a+(b-a)*i/n for a,b in zip(u,v))
    if 25.5<=x<=58.5 and 14.5<=y<=15.5:raise RuntimeError('Blocked west aisle')
 print('Faldrim west aisle: three supported lanes at the lower level')
 rows=defaultdict(list)
 with Path('../audit/components-71427.csv').open() as f:
  for r in csv.DictReader(f):
   if r['result'] in ('connected','covered by earlier repair'):continue
   first,last=[tuple(float(r[t]) for t in keys) for keys in (('x','y','z'),('nextX','nextY','nextZ'))]
   rows[int(r['floor'])].append((r['visit'],r['originalPoint'],first,last))
 def probe(h,p,q,offset):
  # Check bounded parallel lanes without relaxing the height rule.
  dx,dy=q[0]-p[0],q[1]-p[1]
  dist=math.hypot(dx,dy)
  if dist<.5:return 'stacked or coincident'
  if abs(q[2]-p[2])>dist*.85:return 'elevation change'
  z=p[2]
  n=math.ceil(dist*2)
  for i in range(n+1):
   x=round(p[0]+dx*i/n-dy*offset/dist)
   y=round(p[1]+dy*i/n+dx*offset/dist)
   levels=h.get((x,y))
   if not levels:return 'missing lane surface'
   level=min(levels,key=lambda t:(abs(t-z),t))
   if abs(level-z)>.85:return 'lane height break'
   z=level
  if abs(z-q[2])>=.5:return 'wrong landing'
  # A supported parallel lane is useful only if the player can reach
  # it from both surveyed endpoints. A missing shoulder breaks the join.
  for endpoint in (p,q):
   z=endpoint[2]
   for step in range(1,5):
    x=round(endpoint[0]-dy*offset*step/(4*dist))
    y=round(endpoint[1]+dx*offset*step/(4*dist))
    levels=h.get((x,y))
    if not levels:return 'disconnected shoulder'
    level=min(levels,key=lambda t:(abs(t-z),t))
    if abs(level-z)>.85:return 'disconnected shoulder'
    z=level
  return 'potential lane'
 counts=Counter()
 for fd,id,floors in jobs:
  for fl in floors:
   if not rows.get(fl):continue
   records=rows.pop(fl)
   if id:h=geometry(fd,id,fl)
   else:
    h=Floors()
    pts=[p[:2] for _,_,a,b in records for p in (a,b)]
    ground(fd,pts,h)
    exterior(fd,pts,h)
   for visit,n,p,q in records:
    reasons=[probe(h,p,q,offset) for offset in (0,-1,1,-2,2)]
    counts[next((r for r in ('potential lane','disconnected shoulder') if r in reasons),reasons[0])]+=1
    print(fl,visit,n,'|'.join(reasons))
 if rows:raise RuntimeError('Missing jobs '+str(list(rows)))
 print('Rechecked',sum(counts.values()),dict(counts))

class Floors(defaultdict):
 def __init__(self):
  super().__init__(set)
  self.geometry=([],[])
  self.ramps=defaultdict(list)
 def copy(self):
  other=Floors()
  other.update(self)
  other.geometry=self.geometry
  other.ramps=self.ramps
  return other
 def absorb(self,other):
  for dst,src in zip(self.geometry,other.geometry):dst.extend(src)
  for cell,values in other.items():self[cell].update(values)

class Structures:
 def __init__(self):
  self.floors={}
 def begin(self,h,w,conv,place):
  walls,ports=[],[]
  h.geometry=(walls,ports)
  verts=list(struct.iter_unpack('<3f',w.get('MOPV',b'')))
  scale=place['scale']/1024 if place['flags']&4 and place['scale'] else 1
  for i,(start,n,*_) in enumerate(struct.iter_unpack('<HH4f',w.get('MOPT',b''))):
   polygon=[(*conv(x,y),scale*z+place['pos'][1]) for x,y,z in verts[start:start+n]]
   if len(polygon)<3:continue
   lo,hi=min(p[2] for p in polygon),max(p[2] for p in polygon)
   if hi-lo<2:continue
   a,b=max(((a,b) for a in polygon for b in polygon),key=lambda pair:math.dist(pair[0][:2],pair[1][:2]))
   ports.append((a[:2],b[:2],lo,hi,i))
 def wall(self,h,a,b,c):
  low,high=min(a[2],b[2],c[2]),max(a[2],b[2],c[2])
  if high-low<1:return
  u,v=max(((a,b),(a,c),(b,c)),key=lambda pair:math.dist(pair[0][:2],pair[1][:2]))
  if math.dist(u[:2],v[:2])>=.5:h.geometry[0].append((u[:2],v[:2],low,high,-1))
 def floor(self,fl,h,records,fr,base,scale):
  a,b,c,d,e,f=fr
  def xy(p):return a*p[0]+b*p[1]+c,d*p[0]+e*p[1]+f
  cells=set()
  for (x,y,z),gap in records:
   if not gap:cells.add((round(x/12),round(y/12),round(z/8)))
  segments=self.floors.setdefault(fl,(base,scale,{}))[2]
  walls,ports=h.geometry
  for u,v,lo,hi,idx in ports+walls:
   mx,my=(u[0]+v[0])/2,(u[1]+v[1])/2
   length=math.dist(u,v)
   if length<1.6 or length>110:continue
   levels=[z for x in range(round(mx)-1,round(mx)+2) for y in range(round(my)-1,round(my)+2) for z in h.get((x,y),()) if lo-2<=z<=hi-1]
   if not levels:continue
   z=min(levels,key=lambda t:abs(t-lo))
   if not any((round(mx/12)+i,round(my/12)+j,round(z/8)+k) in cells for i in (0,-1,1,-2,2) for j in (0,-1,1,-2,2) for k in (0,-1,1)):continue
   x,y=xy(u);r,s=xy(v)
   if not all(0<=t<=1 for t in (x,y,r,s)):continue
   key=(*sorted((tuple(round(t,1) for t in u),tuple(round(t,1) for t in v))),round(z),idx)
   segments[key]=(idx>=0,length,'%.5f,%.5f,%.5f,%.5f,%.2f,%.2f,%d'%(x,y,r,s,(z-base)*scale,(hi-base)*scale,idx))
 def emit(self,out):
  out.append('ns.Data.architecture={')
  for fl,(base,scale,segments) in sorted(self.floors.items()):
   out.append(' [%d]={base=%.3f,scale=%.8f,edges={'%(fl,base,scale))
   # Hall side rooms are missing if only the longest walls survive.
   # Keep the full measured set there. Runtime culling happens after projection.
   ordered=sorted(segments.values(),reverse=True)
   out.extend('  '+line+',' for _,_,line in (ordered if fl==1030651 else ordered[:1200]))
   out.append(' }},')
  out.append('}')

def hall_route(h,fr,structures,terrain,out,verify=False):
 # Architectural checkpoints in world coordinates. The 71346 survey and
 # owner's closed-door report constrain the order, never the links or Z.
 spec=json.loads(Path('../tools/hall-3065.json').read_text())
 if spec['build']!=71427:raise ValueError('Hall constraints require a matching survey build')
 walls,ports=h.geometry
 blocked=defaultdict(list)
 for u,v,lo,hi,idx in walls+ports:
  if idx>=0 and idx not in spec['closed']:continue
  n=max(1,math.ceil(math.dist(u,v)*3))
  for j in range(n+1):
   cell=tuple(round(a+(b-a)*j/n) for a,b in zip(u,v))
   blocked[cell].append((lo,hi))
 def clear(x,y,z):return not any(lo<=z+1.5 and hi>=z+.8 for lo,hi in blocked.get((x,y),()))
 def nearest(p):
  x,y,z=p
  return min(((i,j,t) for i in range(x-3,x+4) for j in range(y-3,y+4) for t in h.get((i,j),()) if abs(t-z)<2 and clear(i,j,t)),key=lambda q:(math.dist(q,p),q),default=None)
 def tread(p,q):
  # Test actual triangle heights at 1/16 yard intervals on both sides
  # of stair seams. No interpolation between disconnected triangles.
  if abs(p[2]-q[2])>1.3:return False
  z=p[2]
  for n in range(17):
   x,y=(round((a*(16-n)+b*n)/16,4) for a,b in zip(p[:2],q[:2]))
   levels=h.ramps.get((x,y))
   if not levels:return False
   k=min(levels,key=lambda v:abs(v-z))
   if abs(k-z)>.3:return False
   z=k
  return abs(z-q[2])<.1
 def link(p,q):
  queue=[(0,0,p)]
  costs={p:0};prev={}
  while queue:
   _,dist,r=heapq.heappop(queue)
   if dist!=costs[r]:continue
   if r==q:
    path=[]
    while r!=p:path.append(r);r=prev[r]
    return path[::-1]
   x,y,z=r
   for i,j in ((x-1,y),(x+1,y),(x,y-1),(x,y+1)):
    for k in sorted(h.get((i,j),())):
     t=i,j,k
     if not clear(*t) or (abs(k-z)>.85 and not tread(r,t)):continue
     g=dist+1+.4*abs(k-z);total=g+math.dist(t,q)
     if total>math.dist(p,q)*1.9+8 or costs.get(t,1e9)<=g:continue
     prev[t]=r;costs[t]=g;heapq.heappush(queue,(total,g,t))
 def simplify(points):
  for i,r in enumerate(points):
   if i and i<len(points)-1 and all(abs(2*b-a-c)<.06 for a,b,c in zip(points[i-1],r,points[i+1])):continue
   yield r
 a,b,c,d,e,f=fr;scale=math.hypot(a*1002,d*668)
 out.append('ns.Data.surveyLegs={ [%d]={'%spec['floor'])
 audit={'portals':ports,'legs':[]}
 audit['stairs']=[[x,y,sorted(h.get((x,y),())),[r for r in sorted(h.get((x,y),())) if clear(x,y,r)]] for x,begin,end in [(-12,19,36),(26,40,60),(82,40,60),(26,-59,-39)] for y in range(begin,end)]
 audit['seams']={str((x,y)):[[j/16,sorted(h.ramps.get((x,j/16),()))] for j in range(y*16,(y+3)*16+1)] for x,y in [(-12,32),(26,55),(82,55),(26,-57)]}
 for leg in spec['legs']:
  data=[];records=[];gaps=[];last=None;markers=[]
  for n,anchor in enumerate(leg['anchors']):
   target=nearest(anchor)
   path=link(last,target) if last and target else None
   if n and path is None:gaps.append([leg['anchors'][n-1],anchor])
   if path is None:records.append((target or anchor,True))
   else:records.extend((r,False) for r in list(simplify([last]+path))[1:])
   if str(n) in leg.get('markers',{}):markers.append('[%d]="%s"'%(2*len(records)-1,leg['markers'][str(n)]))
   last=target
  for (x,y,z),gap in records:data.append('%.6f,%.6f,%.3f,%d'%(a*x+b*y+c,d*x+e*y+f,z*scale,int(gap)))
  audit['legs'].append(dict(encounter=leg['encounter'],gaps=gaps,samples=records))
  out.append('  {instance=%d,route=%d,visit=1,encounter=%s,markers={%s},points={%s}},'%(spec['instance'],spec['route'],leg['encounter'],','.join(markers),','.join(data)))
  structures.floor(spec['floor'],h,records,fr,0,scale)
  terrain(spec['floor'],h,records,fr,0,scale)
 out.append('}}')
 report=Path('../audit/hall-71427.json')
 if verify:
  if json.loads(report.read_text())!=json.loads(json.dumps(audit)):
   raise ValueError('Hall samples differ from the reviewed collision report')
  # A matching report cannot by itself establish correct choice of doors.
  # Test the line intersection with every portal along the measured path.
  crossed=[]
  samples=audit['legs'][0]['samples']
  for (p,_),(q,gap) in zip(samples,samples[1:]):
   if gap:continue
   dx,dy=q[0]-p[0],q[1]-p[1]
   for u,v,lo,hi,idx in ports:
    ex,ey=v[0]-u[0],v[1]-u[1]
    det=dx*ey-dy*ex
    if abs(det)<1e-9:continue
    a,b=u[0]-p[0],u[1]-p[1]
    t=(a*ey-b*ex)/det
    s=(a*dy-b*dx)/det
    if 0<t<=1 and 0<=s<=1 and lo<=p[2]+t*(q[2]-p[2])+1<=hi:crossed.append(idx)
  print('Hall collision portals, in traversal order:',crossed)
  # 17/18 enter the west passage, 23 leads north, 5/8 are the
  # far stair. Never cross the central gate 0 or the near stair 4/7.
  if set(crossed).intersection(spec['closed']) or crossed!=[17,18,23,5,8]:
   raise ValueError('Unexpected Hall doorway traversal')
 else:report.write_text(json.dumps(audit,indent=1)+'\n')
