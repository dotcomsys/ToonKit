"""Run from ToonKit with the locally installed Forever 71427 client and pinned inputs."""
from pathlib import Path
import sys,struct
sys.dont_write_bytecode=True
sys.path.insert(0,str(Path('../.sources/content/openmapplus/80c2bdf506624d0db0b3ca82cbf5ba234d74fcf0')))
import casc,caves
casc.WOW=r'C:\Program Files (x86)\World of Warcraft'
casc.DATA=casc.WOW+r'\Data'
builds=(Path(casc.WOW)/'.build.info').read_text(encoding='utf8').splitlines()
keys=[s.split('!')[0] for s in builds[0].split('|')]
client=next(row for row in (dict(zip(keys,s.split('|'))) for s in builds[1:]) if row.get('Product')=='wowf')
if client.get('Version')!='1.60.1.71427':
 raise RuntimeError('Review the new Forever build before replacing surveyed floors')
db=casc.CASC()
import math
def buildings(fd):
 w=dict(caves.chunks(db.file(fd)))
 if 'MODF' in w:yield from caves.placements(db,fd)
 for root,obj,*rest in struct.iter_unpack('<8I',w.get('MAID',b'')):
  if obj:yield from caves.placements(db,obj)

from collections import defaultdict
import re

src=Path('../.sources/content/forever-dungeon-routes/10e1ba4c2b507617440a3b0a7f52ecd519f7766a/ForeverDungeonRoutes/Data')
pics=(src/'Pictures.lua').read_text(encoding='utf8')
routes=(src/'DefaultRoutes.lua').read_text(encoding='utf8')
from DungeonArchitecture import Floors,Structures, hall_route
structures=Structures()
review_surface=None
def survey(fd,id,floors):
 place=next(b for b in buildings(fd) if b['id']==id)
 conv=caves.placer(place)
 w=dict(caves.chunks(db.file(id)))
 heights=Floors()
 structures.begin(heights,w,conv,place)
 for f, in list(struct.iter_unpack('<I',w['GFID']))[:len(w['MOGI'])//32]:
  if not f:continue
  d=dict(caves.chunks(db.file(f)[88:]))
  verts=[(*conv(x,y),z+place['pos'][1]) for x,y,z in struct.iter_unpack('<3f',d['MOVT'])]
  flags=struct.iter_unpack('<HH',d['MPY2']) if 'MPY2' in d else struct.iter_unpack('<BB',d['MOPY'])
  for (a,b,c),(flag,mat) in zip(struct.iter_unpack('<HHH',d['MOVI']),flags):
   if not (flag&8 or (flag&32 and not flag&4)):continue
   x,y,z=verts[a];u,v,t=verts[b];r,s,h=verts[c]
   a,b,c=u-x,v-y,t-z
   e,g,k=r-x,s-y,h-z
   det=a*g-b*e
   if abs(det)<.1*math.hypot(b*k-c*g,c*e-a*k):
    structures.wall(heights,(x,y,z),(u,v,t),(r,s,h))
   if det<=1e-5 or (b*k-c*g)**2+(c*e-a*k)**2>det*det:continue
   for i in range(math.ceil(min(x,u,r)),math.floor(max(x,u,r))+1):
    for j in range(math.ceil(min(y,v,s)),math.floor(max(y,v,s))+1):
     p=((i-x)*g-(j-y)*e)/det;q=(a*(j-y)-b*(i-x))/det
     if min(p,q,1-p-q)>=-1e-6:heights[i,j].add(round(z+p*c+q*k,1))
 for floor in floors:
  fr=pics.split('DR.Floors['+str(floor)+']')[1].split('frame = {')[1].split('}')[0]
  a,b,c,d,e,f=map(float,fr.split(','))
  def world(u,v):return (((u-c)*e-(v-f)*b)/(a*e-b*d),((v-f)*a-(u-c)*d)/(a*e-b*d))
  raw=routes.split('kind="main", floor='+str(floor)+',')[1].split('pts={')[1].split('}')[0]
  route=list(map(float,raw.split(',')))
  pts=[world(x,y) for x,y in zip(route[::2],route[1::2])]
  yield floor,heights,pts,(a,b,c,d,e,f)
jobs=[(7255103,114612,[1029991]),(6982267,7116370,[1029591,1029592]),(7252920,111202,[1029981])]

def ground(fd,pts,h):
 w=dict(caves.chunks(db.file(fd)))
 xmin,xmax=min(x for x,y in pts)-40,max(x for x,y in pts)+40
 ymin,ymax=min(y for x,y in pts)-40,max(y for x,y in pts)+40
 unit=100/3/8
 for root,*_ in struct.iter_unpack('<8I',w['MAID']):
  if not root:continue
  for tag,chunk in caves.chunks(db.file(root)):
   if tag!='MCNK':continue
   x,y,z=struct.unpack_from('<3f',chunk,104)
   if not (xmin<x<xmax+34 and ymin<y<ymax+34):continue
   ht=struct.unpack('<145f',dict(caves.chunks(chunk[128:]))['MCVT'])
   high=struct.unpack_from('<I',chunk)[0]&0x10000
   holes=int.from_bytes(chunk[20:28] if high else chunk[60:62],'little')
   if review_surface is not None:
    review_surface.chunk(x,y,z,ht,holes,high)
    continue
   for i in range(math.ceil(x-8*unit),math.ceil(x)):
    for j in range(math.ceil(y-8*unit),math.ceil(y)):
     u,v=(x-i)/unit,(y-j)/unit
     r,c=int(u),int(v)
     if max(r,c)>=8 or holes&(1<<(8*r+c if high else 4*(r//2)+c//2)):continue
     n=17*r+c
     u-=r;v-=c
     k=ht[n+9]
     if u+v<=1:
      val=(1-u-v)*ht[n]+abs(u-v)*ht[n+(17 if u>v else 1)]+2*min(u,v)*k
     else:
      val=(u+v-1)*ht[n+18]+abs(u-v)*ht[n+(17 if u>v else 1)]+2*(1-max(u,v))*k
     h[i,j].add(round(z+val,1))

import heapq
coverage=[]
unresolved=[]
review=[]

# Keep the search in the same portion of each dungeon as its guide.
# Never join disconnected floors through a short horizontal gap.
bands={1029991:(57,79,62),1029981:(123,180,135),1029591:(86,114,95)}
def trace(fl,h,pts,fr,supplement=None):
 lo,hi,base=bands[fl]
 a,b,c,d,e,f=fr
 scale=math.hypot(a*1002,d*668)
 def nearby(p):
  x,y=p
  for i in range(round(x)-3,round(x)+4):
   for j in range(round(y)-3,round(y)+4):
    for z in h.get((i,j),()):
     if lo<=z<=hi:yield (i,j,z)
 def join(start,goal,extra=0,corridor=None):
  x,y,z=goal
  queue=[(0,0,start)]
  cost={start:0}
  parent={}
  limit=math.dist(start,goal)*1.8+9+extra
  while queue:
   _,g,p=heapq.heappop(queue)
   if g>cost[p]:continue
   if p==goal:
    path=[]
    while p!=start:
     path.append(p)
     p=parent[p]
    return path[::-1]
   i,j,k=p
   for u in (i-1,i,i+1):
    for v in (j-1,j,j+1):
     if i==u and j==v:continue
     if corridor is not None and (u,v) not in corridor:continue
     length=math.hypot(u-i,v-j)
     for w in h.get((u,v),()):
      if not lo<=w<=hi or abs(w-k)>.85*length:continue
      if corridor is not None and i!=u and j!=v:
       # A diagonal touching only the corners of two platforms is not a crossing.
       if not any(abs(t-k)<=.85 and abs(t-w)<=.85 for cell in ((u,j),(i,v)) for t in h.get(cell,())):continue
      q=(u,v,w)
      score=g+length+.35*abs(w-k)
      total=score+math.hypot(x-u,y-v)
      if total>limit or cost.get(q,1e6)<=score:continue
      cost[q]=score
      parent[q]=p
      heapq.heappush(queue,(total,score,q))
  return None
 anchors=[pts[0]]
 for p,q in zip(pts,pts[1:]):
  n=math.ceil(math.dist(p,q)/10)
  for i in range(1,n+1):anchors.append(tuple(u+(v-u)*i/n for u,v in zip(p,q)))
 prev=None
 records=[]
 for x,y in anchors:
  target=min(nearby((x,y)),key=lambda p: math.hypot(x-p[0],y-p[1])+.4*abs(p[2]-(prev[2] if prev else base)),default=None)
  run=join(prev,target) if prev and target else None
  if run is None and prev and target:
   # Try nearby samples on this same level before declaring a break.
   for alt in sorted(nearby((x,y)),key=lambda p:math.dist(p,prev)+math.hypot(p[0]-x,p[1]-y))[:6]:
    if alt!=prev and alt!=target:
     run=join(prev,alt)
     if run is not None:
      target=alt
      break
  if run is None:
   records.append((target or (x,y,records[-1][0][2] if records else base),True))
  elif run:
   # Reduce short runs while retaining the approach to each guide turn.
   records.extend((p,False) for p in run[2:-1:3])
   records.append((target,False))
  prev=target
 # A guide anchor can land just off a curved ramp or inside scenery.
 # Retry across short breaks using only connected sampled cells. Keep
 # the original guide if the detour misses a turn or changes levels.
 repaired=[]
 for point,gap in records:
  repaired.append((point,gap))
  if len(repaired)<3 or not gap and not repaired[-2][1]:continue
  x,y,z=point
  if z not in h.get((x,y),()):continue
  for back in range(2,min(17,len(repaired)-1)+1):
   start=repaired[-1-back][0]
   if math.dist(start,point)>38:break
   if start[2] not in h.get(start[:2],()):continue
   via=repaired[-back:-1]
   if not gap and not any(g for _,g in via):break
   if any(math.dist(p[:2],point[:2])>40 for p,_ in via):break
   run=join(start,point,16)
   if not run:continue
   cursor=0
   for p,_ in via:
    cursor=min(range(cursor,len(run)),key=lambda j: math.dist(run[j][:2],p[:2]))
    if math.dist(run[cursor][:2],p[:2])>7:break
   else:
    repaired[-back:]=[(q,False) for q in run[2:-1:3]+[point]]
    break
 # Recover a connected stretch on either side of a bad snap. The first
 # pass may land on scenery above the route, then stay there for several
 # samples. Search from established approach and departure runs instead.
 records=repaired
 def bridge(left,right):
  src=records[left][0];dst=records[right][0]
  if src==dst or src[2] not in h.get(src[:2],()) or dst[2] not in h.get(dst[:2],()):return
  via=records[left+1:right]
  corridor=set()
  for (x,y,z),_ in records[left:right+1]:
   for i in range(round(x)-12,round(x)+13):
    for j in range(round(y)-12,round(y)+13):
     if (i-x)**2+(j-y)**2<=144:corridor.add((i,j))
  run=join(src,dst,32,corridor)
  if not run:return
  # Cover the guide in order, without skipping switchbacks. Exclude
  # short-circuits that leave the far side of a room unvisited.
  cursor=0
  for p,_ in via:
   while cursor<len(run) and math.dist(run[cursor][:2],p[:2])>11:cursor+=1
   if cursor==len(run):return
  last=src
  result=[]
  for i,q in enumerate(run):
   if i+1<len(run):
    nxt=run[i+1]
    if (q[0]-last[0],q[1]-last[1])==(nxt[0]-q[0],nxt[1]-q[1]) and abs(2*q[2]-last[2]-nxt[2])<.25:
     last=q
     continue
   result.append((q,False))
   last=q
  return result
 k=1
 while k<len(records):
  if not records[k][1]:
   k+=1
   continue
  end=k
  while end+1<len(records) and records[end+1][1]:end+=1
  fixed=False
  for margin in (0,2,5,10,16):
   left=max(0,k-1-margin);right=min(len(records)-1,end+margin)
   if right-left>52:break
   detour=bridge(left,right)
   if detour:
    records[left+1:right+1]=detour
    k=left+len(detour)+1
    fixed=True
    break
  if not fixed:k=end+1
 # On large maps a guide line can be off by the width of a bridge.
 # Find the approach and exit beyond the entire cluster of bad snaps.
 # Cost includes deviation from the guide. Never substitute a chord.
 radius=max(12,min(36,round(18/scale)))
 def crossing(left,right,detour=False):
  start=records[left][0];end=records[right][0]
  if start==end or start[2] not in h.get(start[:2],()) or end[2] not in h.get(end[:2],()):return
  points=[p for p,_ in records[left:right+1]]
  # Thin dense approach samples for the distance calculation only.
  spine=[points[0]]
  for p in points[1:-1]:
   if math.dist(spine[-1][:2],p[:2])>=5:spine.append(p)
  spine.append(end)
  spans=defaultdict(list)
  for x,y,_ in spine:
   for a in range(math.floor((x-radius)/12),math.floor((x+radius)/12)+1):
    for b in range(math.floor((y-radius)/12),math.floor((y+radius)/12)+1):
     spans[a,b].append((x,y))
  distances={}
  def offset(i,j):
   if (i,j) not in distances:
    distances[i,j]=min((math.hypot(i-x,j-y) for x,y in spans.get((i//12,j//12),())),default=radius+1)
   return distances[i,j]
  queue=[(0,0,start)]
  costs={start:0};parent={}
  limit=sum(math.dist(p[:2],q[:2]) for p,q in zip(points,points[1:]))*2.2+radius*2
  if detour:limit+=radius*2
  while queue:
   _,cost,p=heapq.heappop(queue)
   if cost>costs[p]:continue
   if p==end:
    path=[p]
    while p!=start:
     p=parent[p];path.append(p)
    path.reverse()
    idx=0
    for anchor in points:
     while idx<len(path) and math.dist(path[idx][:2],anchor[:2])>radius:idx+=1
     if idx==len(path):return
    keep=[]
    for a,b,c in zip(path,path[1:],path[2:]):
     if (b[0]-a[0],b[1]-a[1])!=(c[0]-b[0],c[1]-b[1]) or abs(2*b[2]-a[2]-c[2])>.24:
      keep.append((b,False))
    return keep+[(end,False)]
   i,j,k=p
   for u in (i-1,i,i+1):
    for v in (j-1,j,j+1):
     if (u==i and v==j) or offset(u,v)>radius:continue
     length=math.hypot(u-i,v-j)
     for w in h.get((u,v),()):
      if not lo<=w<=hi or abs(w-k)>.85*length:continue
      q=(u,v,w)
      g=cost+length*(1+(offset(u,v)/radius)**2)+.35*abs(w-k)
      if costs.get(q,1e9)<=g:continue
      total=g+math.hypot(end[0]-u,end[1]-v)
      if total>limit:continue
      if u!=i and v!=j and not any(abs(z-k)<=.85 and abs(z-w)<=.85 for cell in ((i,v),(u,j)) for z in h.get(cell,())):continue
      costs[q]=g;parent[q]=p
      heapq.heappush(queue,(total,g,q))
 k=1
 while k<len(records):
  if not records[k][1]:
   k+=1;continue
  end=k
  for j in range(k+1,min(k+65,len(records))):
   if j-end>10:break
   if records[j][1]:end=j
  for pad in (5,13,24):
   left=max(0,k-1-pad);right=min(len(records)-1,end+pad)
   path=crossing(left,right)
   if path:
    records[left+1:right+1]=path
    k=left+len(path)+1
    break
  else:
   # A failed long crossing can still contain smaller reachable stretches.
   if end>k+3:
    left=max(0,k-6);right=min(len(records)-1,k+7)
    path=crossing(left,right)
    if path:
     records[left+1:right+1]=path
     k=left+len(path)+1
     continue
   k+=1
   while k<len(records) and records[k][1]:k+=1
 # Bracket a bad snap independently on either side. A short bridge can
 # start on the guide but end several bends beyond its last missed point.
 k=1
 while k<len(records):
  if not records[k][1]:
   k+=1;continue
  end=k
  while end+1<len(records) and records[end+1][1]:end+=1
  for before,after in ((0,0),(2,9),(9,2),(3,22),(22,3),(11,33),(33,11),(38,38)):
   left=max(0,k-1-before);right=min(len(records)-1,end+after)
   if right-left>100:continue
   if math.dist(records[left][0],records[right][0])<radius/2:continue
   path=crossing(left,right)
   if path:
    records[left+1:right+1]=path
    k=left+len(path)+1
    break
  else:k=end+1
 # Break up long approaches around intermediate surveyed points. Both
 # legs must pass the same ordered corridor and elevation checks.
 before=sum(g for _,g in records[1:])
 k=1
 while k<len(records):
  if not records[k][1]:
   k+=1;continue
  end=k
  while end+1<len(records) and records[end+1][1]:end+=1
  def repair():
   for pad in (1,4,8,16,26,48):
    left=max(0,k-1-pad);right=min(len(records)-1,end+pad)
    if right-left>125:continue
    for mid in sorted(range(left+1,right),key=lambda j:abs(j-(k+end)/2))[:5]:
     p=records[mid][0]
     if p[2] not in h.get(p[:2],()):continue
     first=crossing(left,mid)
     if not first:continue
     second=crossing(mid,right)
     if second:return left,right,first+second
    path=crossing(left,right)
    if path:return left,right,path
  fixed=repair()
  if fixed:
   left,right,path=fixed
   records[left+1:right+1]=path
   k=left+len(path)+1
  else:k=end+1
 # Look for sampled brackets around several consecutive breaks
 # when a guide briefly snaps to another elevation in a stacked room.
 k=1
 while k<len(records):
  if not records[k][1]:
   k+=1;continue
  end=k
  while end+1<len(records) and records[end+1][1]:end+=1
  left=max(0,k-36);right=min(len(records)-1,end+35)
  def brackets():
   if end-k>60:return
   valid={j:records[j][0] for j in range(left,right+1) if j<k or j>=end}
   valid={j:p for j,p in valid.items() if p[2] in h.get(p[:2],())}
   for side in (range(k-1,left-1,-1),range(end,right+1)):
    if not any(j in valid for j in side):return
   # Only try new endpoints beside other unsupported joins. Moving
   # along an already continuous stretch cannot change components.
   starts=[j for j in range(k-1,left-1,-1) if j in valid and (j==k-1 or records[j+1][1] or j==left)]
   ends=[j for j in range(end,right+1) if j in valid and (j==end or records[j][1] or j==right)]
   pairs=sorted(((j-i,i,j) for i in starts for j in ends if i<k-1 or j>end))
   for _,i,j in pairs[:12]:
    if valid[i]==valid[j]:continue
    path=crossing(i,j)
    if path:return i,j,path
  fixed=brackets()
  if fixed:
   left,right,path=fixed
   records[left+1:right+1]=path
   k=left+len(path)+1
  else:k=end+1
 visit=1+sum(row[0]==fl for row in coverage)
 # Evaluate each original discontinuity against the connected components
 # of this visit's terrain. No edge across unsupported diagonals or decks.
 gaps=[i for i in range(1,len(records)) if records[i][1]]
 # Native minimap groups can omit the landing of a ramp. Search other
 # groups of the same placement only near a gap, within the elevation
 # envelope of its sampled approaches. Never use a substitute endpoint.
 if supplement and gaps:
  full=supplement()
  h=h.copy()
  for n in gaps:
   x,y,z=records[n][0]
   samples=[p[2] for p,_ in records[max(0,n-6):n+6] if p[2] in h.get(p[:2],())]
   if not samples:continue
   low,high=max(lo,min(samples)-3),min(hi,max(samples)+3)
   for i in range(round(x)-radius,round(x)+radius+1):
    for j in range(round(y)-radius,round(y)+radius+1):
     if h.get((i,j)):continue
     extra={v for v in full.get((i,j),()) if low<=v<=high}
     if extra:h[i,j]=extra
 cells={}
 for p,_ in records:
  x,y=p[:2]
  for ix in range(math.floor((x-radius)/16),math.floor((x+radius)/16)+1):
   for iy in range(math.floor((y-radius)/16),math.floor((y+radius)/16)+1):
    cells[ix,iy]=True
 components={}
 def component(p):
  if p[2] not in h.get(p[:2],()):return None
  if p in components:return components[p]
  ident=len(components)+1
  components[p]=ident
  stack=[p]
  while stack:
   i,j,k=stack.pop()
   for u in (i-1,i,i+1):
    for v in (j-1,j,j+1):
     if (u==i and v==j) or (u//16,v//16) not in cells:continue
     for z in h.get((u,v),()):
      q=u,v,z
      if q in components or not lo<=z<=hi or abs(z-k)>.85*math.hypot(u-i,v-j):continue
      if i!=u and j!=v and not any(lo<=w<=hi and abs(w-k)<=.85 and abs(w-z)<=.85 for cell in ((u,j),(i,v)) for w in h.get(cell,())):continue
      components[q]=ident
      stack.append(q)
  return ident
 # Keep original indices for provenance. Apply non-overlapping solutions
 # from right to left only after every candidate has been examined.
 fixes=[]
 last=0
 for n in gaps:
  p,q=records[n-1][0],records[n][0]
  cp,cq=component(p),component(q)
  status='missing surface' if None in (cp,cq) else 'separate surfaces' if cp!=cq else 'guide constraints'
  tries=0
  if n<=last:status='covered by earlier repair'
  else:
   starts=range(n-1,max(last-1,n-82),-1)
   ends=range(n,min(n+81,len(records)))
   pairs=[]
   for i in starts:
    u=records[i][0]
    group=component(u)
    if not group:continue
    for j in ends:
     v=records[j][0]
     if u!=v and j-i<=120 and component(v)==group:pairs.append((j-i,i,j))
   # Nearby brackets often differ by a single yard on the same approach.
   # Also sample longer approaches on both sides without widening the
   # corridor or relaxing the anchors, elevation or diagonal checks.
   candidates=sorted(pairs)[:16]
   if cp and cp==cq:
    for back,ahead in ((8,8),(16,16),(32,32),(56,56),(5,40),(40,5),(12,75),(75,12)):
     if not pairs:break
     pair=min(pairs,key=lambda row:abs(n-1-row[1]-back)+abs(row[2]-n-ahead))
     if pair not in candidates:candidates.append(pair)
   for _,i,j in candidates:
    tries+=1
    path=crossing(i,j)
    if not path and (tries<=3 or tries>16):path=crossing(i,j,True)
    if not path:continue
    fixes.append((i,j,path))
    last=j
    status='connected'
    break
  review.append((fl,visit,n+1,*p,*q,cp or '',cq or '',tries,status))
 for i,j,path in reversed(fixes):records[i+1:j+1]=path
 for n,((p,_),(q,gap)) in enumerate(zip(records,records[1:]),2):
  if not gap:continue
  def xy(point):
   x,y,_=point
   return (round(a*x+b*y+c,5),round(d*x+e*y+f,5))
  reason='missing sample' if any(point[2] not in h.get(point[:2],()) for point in (p,q)) else 'unresolved crossing'
  unresolved.append((fl,visit,n,*xy(p),*xy(q),reason))
 coverage.append((fl,before,sum(g for _,g in records[1:])))
 structures.floor(fl,h,records,fr,base,scale)
 terrain(fl,h,records,fr,base,scale)
 data=[]
 for (x,y,z),gap in records:
  data.append('%.5f,%.5f,%.2f,%d'%(a*x+b*y+c,d*x+e*y+f,(z-base)*scale,int(gap)))
 print(fl,len(records),'points,',sum(g for _,g in records)-1,'guide-only joins')
 return ',\n        '.join(','.join(data[i:i+5]) for i in range(0,len(data),5))

relief=defaultdict(dict)
offset_panels={}
def terrain(fl,h,records,fr,base,scale):
 # Spread out from actual supported approach cells, retaining distinct
 # stacked surfaces. Do not extrapolate across missing route segments.
 a,b,c,d,e,f=fr
 step=2 if scale>=1.8 else 4 if scale>=.75 else 8
 starts=set()
 for i,(p,gap) in enumerate(records):
  if not i or gap:continue
  q=records[i-1][0]
  n=max(1,round(max(abs(p[0]-q[0]),abs(p[1]-q[1]))))
  for t in range(n+1):
   x,y,z=(v+(u-v)*t/n for u,v in zip(p,q))
   x,y=round(x),round(y)
   for level in h.get((x,y),()):
    if abs(level-z)<.55:starts.add((x,y,level))
 if not starts:return
 seen=set(starts)
 # The Hall's chambers extend well beyond its centerline. Sample out to
 # the sides of the measured rooms. This never creates a navigation leg.
 reach=32 if fl==1030651 else max(9,step*2)
 for _ in range(reach):
  nxt=set()
  for x,y,z in starts:
   for cell in ((x-1,y),(x+1,y),(x,y-1),(x,y+1)):
    for w in h.get(cell,()):
     if abs(z-w)<=.85 and (*cell,w) not in seen:nxt.add((*cell,w))
  seen.update(nxt);starts=nxt
 for x,y,z in sorted(seen):
  if x%step or y%step and (fl!=1030651 or y%step!=step//2):continue
  levels={(0,0):z}
  for i in range(step+1):
   for j in range(step+1):
    if i==j==0:continue
    near=[levels[key] for key in ((i-1,j),(i,j-1)) if key in levels]
    candidates=[w for w in h.get((x+i,y+j),()) if (x+i,y+j,w) in seen and all(abs(w-u)<=.85 for u in near)]
    if not candidates:break
    levels[i,j]=min(candidates,key=lambda w:(abs(w-near[0]),w))
   else:continue
   break
  else:
   corners=[levels[ij] for ij in ((0,0),(step,0),(0,step),(step,step))]
   if abs(levels[step//2,step//2]-sum(corners)/4)>1:continue
   target=offset_panels if y%step else relief[fl]
   target[x,y,z]='%.5f,%.5f,'%(a*x+b*y+c,d*x+e*y+f)+','.join('%.2f'%((w-base)*scale) for w in corners)
   axes[fl]=(a*step,d*step,b*step,e*step)
axes={}
output=['local addonName, ns = ...','-- Forever build 71427. Rebuild with tools/Survey-DungeonFloors.py.',
 'ns.Data.surveyBuild=71427',
 '-- Guide anchors and frames from Forever Dungeon Routes (GPL-3.0-or-later).',
 '-- Map X, Y, relative height in map units, break before point (1 = guide only).',
 'ns.Data.floorSurveys={']
verify_links='--verify-links' in sys.argv
review_only='--review-joins' in sys.argv or verify_links
check_hall='--check-hall' in sys.argv
only='--hall-only' in sys.argv or review_only or check_hall
for job in ([] if only else jobs):
 for fl,h,pts,fr in survey(*job):
  if fl not in bands:continue
  if fl!=1029591:ground(job[0],pts,h)
  output.append('    [%s]={\n        %s\n    },'%(fl,trace(fl,h,pts,fr)))
output.append('}')

# Native minimap group numbers from the Forever tile IDs and community
# listfile 202612140109. Only sample groups belonging to the pictured floor.
groups={
 213:[0,1,2,3,4,11],
 291:[0,1,2,3,4,5,6,7,8,9,10,12,18,19,20,21,35,41],
 279:[0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22],
 310:[1,2,3,4,5,6,7,11,12,13,14,15,16,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,60,62,63,64,65],
 311:[20,58,59,61],
 312:[41,42,43,44,45,46,70],
 313:[41,47,48,49,50,51,56],
 314:[40,51,52,53,54,55,56],
 315:[55,57,77],
 221:[0,1,2,3,4,5,6,7,8,9,10,11,12,13,23],
 222:[14,15,16,17,18,19,20,21,22],
 225:[0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25],
 301:[0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,17,18,20,21,22,23,24,25],
 226:[8,9,10,11,12,14,16,19,20,22,52,53,55],
 227:[1,2,3,4,5,6,7,12,13,15,16,17,18,21,22,23,24,26,28,29,47,55,56,57,66],
 228:[25,27,37,42,43,44,45,46,54,58,59,60,61,62,63,64,65,67,68,69,70,71,72],
 229:[0,25,30,31,32,33,34,35,36,37,38,39,40,41,48,49,50,51],
 302:[0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23],
 303:[0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,21],
 304:[0,1,2,3,4,5,6,7,8,9,10,11,12,15,16,17,18],
 300:[0,1,2,3,4,5,6,7,8,12,13],
 305:[1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22],
 230:[0,1,2,3,4,5,6,7,9,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,30,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,50],
 231:[8,10,25,29,31],
 280:[0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,42],
 281:[21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41],
 220:[0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,61,62,63,64,65,66,67,68,69,70,71,72,73,74,75,76,77,78,79,80,81,82,83,84,85,86,87,88,89,90,91,92,93,94,95,96,97,98,99,100,101,102,103,104,105,106,107,108,109,110,111,112,113,114,115,116,117,118,119,120,121],
 242:[0,1,2,3,4,5,6,7,8,9,10,13,15,43,45,46],
 243:[11,12,14,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,44,47],
 239:[0,1,2,3,4,5,6,7,8,9,10,33,34,81,84,85,90,97,98],
 240:[37,74,75,76,77,78,79,82,83,86,87,88,89,91,92,93,94,95,96],
 236:[38,39,40,46,49,50,51,52,53],
 237:[47,48],
 238:[41,42,43,44,45,60,61,62],
 235:[12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27],
 306:[0,9,14],
 307:[1,2,3,4,5,7,9,11,12],
 308:[4,8,12,15,16,17,18],
 309:[10,11,15,19,20,21],
 317:[0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,40,41,42,43,49,50,53,54,61,62,63,64,65,66,67,68,69,70,71,72,73,74,75,76,77,78,79,80,81],
 318:[15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,44,45,46,47,48,51,52,55,56,57,58,59,60],
 248:[1,2,3,4,5,6,7],
 232:[0,1,2,3,4,5,6,7,8,9,10,11],
 163:[0,1,2,3,4,5,23,24,25,26,27,28,29,30,51,54,64],
 165:[6,7,8,9,10,11,40,41,42,53,56,57,58,59,60,61],
 164:[12,13,14,15,16,31,32,33,34,35,36,37,38,43,52],
 162:[17,18,19,20,21,22,39,44,45,46,47,48,49,50,55],
 167:[0,1,2,3],
 287:[1,6,7,8,9],
 288:[9,10,11,22],
 289:[11,15,16,17,18],
 290:[0,4,14,17,18,19,20,21],
 319:[5,6,7,8,9,10,11,13,14,15,16,17,18,19,20,21,23,24,25,27,28,29,33,37,38,39,40,41,43,44],
 321:[1,2,24,25,26,30,31,32,34,42,44],
 163:[0,1,2,3,4,5,23,24,25,26,27,28,29,30,51,54,64],
 165:[6,7,8,9,10,11,40,41,42,53,56,57,58,59,60,61],
 164:[12,13,14,15,16,31,32,33,34,35,36,37,38,43,52],
 162:[17,18,19,20,21,22,39,44,45,46,47,48,49,50,55],
 167:[0,1,2,3],
}
native_jobs=[
 (791169,None,[219]),(791432,None,[233]),(775637,None,[247]),(775840,None,[320]),
 (780178,108348,[287,288,289,290]),(775840,109057,[319,321]),
 (827115,110251,[163,165,164,162]),(827115,110048,[167]),
 (789981,109483,[213]),(780605,108483,[291,292]),(791429,7952328,[279]),
 (790796,109971,list(range(310,317))),(780169,109197,[221,222]),(791060,108631,[225]),
 (790640,109523,[301]),(782773,109621,list(range(226,230))),
 (788662,7958652,[302]),(788662,7958653,[303]),(788662,7958654,[304]),(788662,7958650,[305]),
 (790517,109503,[300]),(791372,109782,[230,231]),(788656,109415,[280,281]),
 (791166,5742583,[220]),(780172,8446058,[242,243]),(780814,109280,list(range(235,241))),
 (790713,111490,list(range(306,310))),(791063,7956013,[317,318]),
 (789922,109474,[248]),(788659,108286,[232]),(780175,7952332,list(range(250,256))+[1002295,1002296,1002297])
]
from statistics import median
native=(src/'Floors.lua').read_text(encoding='utf8')
def geometry(fd,id,fl,place=None):
 if place is None:place=next(b for b in buildings(fd) if b['id']==id)
 scale=place['scale']/1024 if place['flags']&4 and place['scale'] else 1
 conv=caves.placer(place) if any(place['pos']) else lambda x,y:(-x,-y)
 w=dict(caves.chunks(db.file(id)))
 heights=Floors()
 structures.begin(heights,w,conv,place)
 if review_surface is not None:
  for p,q,z,h,idx in heights.geometry[1]:
   review_surface.barrier(p,q,z,h,True)
 for idx,(f,) in enumerate(list(struct.iter_unpack('<I',w['GFID']))[:len(w['MOGI'])//32]):
  if fl in groups and idx not in groups[fl]:continue
  if not f:continue
  d=dict(caves.chunks(db.file(f)[88:]))
  verts=[(*conv(x,y),scale*z+place['pos'][1]) for x,y,z in struct.iter_unpack('<3f',d['MOVT'])]
  flags=struct.iter_unpack('<HH',d['MPY2']) if 'MPY2' in d else struct.iter_unpack('<BB',d['MOPY'])
  for (a,b,c),(flag,mat) in zip(struct.iter_unpack('<HHH',d['MOVI']),flags):
   if not (flag&8 or (flag&32 and not flag&4)):continue
   x,y,z=verts[a];u,v,t=verts[b];r,s,h=verts[c]
   if review_surface is not None:
    review_surface.add((x,y,z),(u,v,t),(r,s,h))
    continue
   a,b,c=u-x,v-y,t-z
   e,g,k=r-x,s-y,h-z
   det=a*g-b*e
   if abs(det)<.1*math.hypot(b*k-c*g,c*e-a*k):
    structures.wall(heights,(x,y,z),(u,v,t),(r,s,h))
   if det<=1e-5 or (b*k-c*g)**2+(c*e-a*k)**2>det*det:continue
   if review_only and id==7732775 and min(x,u,r)<=60 and max(x,u,r)>=24 and min(y,v,s)<=17 and max(y,v,s)>=12:
    # The west aisle is an authored rejoin, separate from Faldrim's
    # patrol symbol. Sample both shoulders as well as its center.
    for i in range(max(26*16,math.ceil(min(x,u,r)*16)),min(58*16,math.floor(max(x,u,r)*16))+1):
     for j in (14.5,15,15.5):
      p=((i/16-x)*g-(j-y)*e)/det;q=(a*(j-y)-b*(i/16-x))/det
      if min(p,q,1-p-q)>=-1e-6:heights.ramps[i/16,j].append(z+p*c+q*k)
   if id==7732775:
    for xx,yy in ((-12,32),(26,56),(82,56),(26,-56)):
     if min(x,u,r)>xx+4 or max(x,u,r)<xx-4 or min(y,v,s)>yy+4 or max(y,v,s)<yy-4:continue
     for i in range(xx-4,xx+5):
      for j in range((yy-4)*16,(yy+4)*16+1):
       p=((i-x)*g-(j/16-y)*e)/det;q=(a*(j/16-y)-b*(i-x))/det
       if min(p,q,1-p-q)>=-1e-6:heights.ramps[i,j/16].append(round(z+p*c+q*k,3))
   for i in range(math.ceil(min(x,u,r)),math.floor(max(x,u,r))+1):
    for j in range(math.ceil(min(y,v,s)),math.floor(max(y,v,s))+1):
     p=((i-x)*g-(j-y)*e)/det;q=(a*(j-y)-b*(i-x))/det
     if min(p,q,1-p-q)>=-1e-6:heights[i,j].add(round(z+p*c+q*k,1))

 return heights
def exterior(fd,pts,h):
 # Bridges and raised platforms are separate placements above outdoor
 # terrain. A placement can occur in several map tiles. Use its UID once.
 seen=set()
 for p in buildings(fd):
  if p['uid'] in seen or p['rot'][0] or p['rot'][2]:continue
  seen.add(p['uid'])
  x,y,u,v=caves.world_box(p)
  if not any(x-40<=a<=u+40 and y-40<=b<=v+40 for a,b in pts):continue
  h.absorb(geometry(fd,p['id'],None,p))
from functools import lru_cache
@lru_cache(maxsize=1)
def whole_placement(fd,id):
 return geometry(fd,id,None)
def survey_native(fd,id,fl):
 row=re.search(r'^\s*\['+str(fl)+r'\] = .*?world = \{ ([^}]+)',native,re.M)
 if not row:return
 x0,y0,x1,y1=map(float,row[1].split(','))
 fr=(0,-1/(y1-y0),y1/(y1-y0),-1/(x1-x0),0,x1/(x1-x0))
 h=geometry(fd,id,fl) if id else Floors()
 visits=[]
 for match in re.finditer(r'kind="main", floor='+str(fl)+r', t0=([\d.]+), t1=([\d.]+), [^\n]*?pts=\{([^}]+)',routes):
  raw=list(map(float,match[3].split(',')))
  pts=[(x1-v*(x1-x0),y1-u*(y1-y0)) for u,v in zip(raw[::2],raw[1::2])]
  visits.append((match,raw,pts))
 if not visits:return
 if not id:
  samples=[p for _,_,pts in visits for p in pts]
  ground(fd,samples,h)
  exterior(fd,samples,h)
 # Some minimap sets omit traversable groups or put the tile on a
 # neighboring floor. Supplement only empty cells near the guide's
 # elevation range. The same continuity rules still apply across seams.
 limits={310:(66,115),221:(-90,-24),222:(-55,-15),242:(-90,-35),
         243:(-120,-10),317:(110,158),318:(110,158)}
 if fl in limits:
  lo,hi=limits[fl]
  extra=whole_placement(fd,id)
  for cell,levels in extra.items():
   if not h.get(cell):
    additions={v for v in levels if lo<=v<=hi}
    if additions:h[cell]=additions
 # Use a common height datum across return visits and alternative runs.
 hits=[median(h[round(x),round(y)]) for _,_,pts in visits for x,y in pts if h.get((round(x),round(y)))]
 if not hits:return
 base=round(median(hits),1)
 bands[fl]=(*limits.get(fl,(-5000,5000)),base)
 result=[]
 for match,raw,pts in visits:
  data=trace(fl,h,pts,fr,(lambda:whole_placement(fd,id)) if id and fl in groups else None)
  result.append('    {first=%s,last=%s,startX=%s,startY=%s,points={\n        %s\n    }},'%(match[1],match[2],raw[0],raw[1],data))
 output.append('    [%s]={\n%s\n    },'%(fl,'\n'.join(result)))

output.append('ns.Data.nativeSurveys={')
for fd,id,floors in ([] if only else native_jobs):
 for fl in floors:
  survey_native(fd,id,fl)
output.append('}')

output.append('ns.Data.floorNorth={')
for key,angle in re.findall(r'\[(\d+)\] = \{ world = [^\n]*?north at ([-.\d]+) degrees', (src/'Minimaps.lua').read_text(encoding='utf8')):
 output.append('    [%s]=%s,'%(key,angle))
output.append('}')
# East, south and yards per display unit at each floor's center.
output.append('ns.Data.floorFrames={')
for key,box in re.findall(r'^\s*\[(\d+)\] = [^\n]*?world = \{ ([^}]+)',native,re.M):
 x0,y0,x1,y1=map(float,box.split(','))
 if x1>x0 and y1>y0:
  output.append('    [%s]={%.5f,%.5f,%.8f},'%(key,-(y0+y1)/2,-(x0+x1)/2,(y1-y0)/1002))
for row in pics.split('DR.Floors[')[1:]:
 if 'frame = {' not in row:continue
 key=row.split(']')[0]
 a,b,c,d,e,f=map(float,row.split('frame = {')[1].split('}')[0].split(','))
 det=a*e-b*d
 x=((.5-c)*e-(.5-f)*b)/det
 y=((.5-f)*a-(.5-c)*d)/det
 output.append('    [%s]={%.5f,%.5f,%.8f},'%(key,-y,-x,1/math.hypot(a*1002,d*668)))
output.append('}')
output.append('ns.Data.pictureProjection={')
for row in pics.split('DR.Floors[')[1:]:
 if 'frame = {' not in row:continue
 key=row.split(']')[0]
 frame=row.split('frame = {')[1].split('}')[0]
 output.append('    [%s]={%s},'%(key,frame.strip()))
output.append('}')
if verify_links:
 from VerifyDungeonLinks import check_all
 def load_surface(surface,fd,id,fl,pts):
  global review_surface
  review_surface=surface
  if id:
   geometry(fd,id,fl,dict(scale=1024,flags=0,pos=(0,0,0)) if id==7732775 else None)
  else:
   ground(fd,pts,Floors())
   exterior(fd,pts,Floors())
 check_all([(0,7732775,[1030651])]+jobs+native_jobs,load_surface,native)
 sys.exit(0)
hall=geometry(None,7732775,None,dict(scale=1024,flags=0,pos=(0,0,0)))
if review_only:
 from DungeonArchitecture import review_joins
 review_joins(hall,jobs+native_jobs,geometry,ground,exterior)
 sys.exit(0)
frame=tuple(map(float,pics.split('DR.Floors[1030651]')[1].split('frame = {')[1].split('}')[0].split(',')))
hall_route(hall,frame,structures,terrain,output,verify=check_hall)
# A narrow bridge can straddle two columns, neither completely supported.
# Use a second lattice displaced by two yards. Require the same 25 measured
# heights per panel and never overlap a primary panel at this elevation.
primary=defaultdict(list)
for x,y,z in relief[1030651]:primary[x,y].append(z)
for (x,y,z),face in offset_panels.items():
 if any(abs(z-k)<4 for j in (y-2,y+2) for k in primary[x,j]):continue
 relief[1030651][x,y,z]=face
structures.emit(output)
output.append('ns.Data.floorRelief={')
for fl,faces in relief.items():
 output.append('    [%d]={axes={%.8f,%.8f,%.8f,%.8f},cells={'%((fl,)+axes[fl]))
 output.extend('        '+face+',' for face in faces.values())
 output.append('    }},')
output.append('}')
print('Relief:',len(relief),'floors,',sum(map(len,relief.values())),'cells')
if only:
 # Replace only this instance in the baseline. Preserve the architecture
 # and measured height datums from other floors in a full run.
 target=Path('Data/DungeonSurveys.lua')
 old=target.read_text(encoding='utf8')
 rows='\n'.join(output)
 if check_hall:
  for name in ('surveyLegs','architecture','floorRelief'):
   block=rows.split('ns.Data.'+name+'={',1)[1].split('\n}',1)[0].strip()
   if not block or block not in old.split('ns.Data.'+name+'={',1)[1]:
    raise ValueError('Shipped Hall '+name+' differs from client 71427')
  print('Hall 71427 survey, portals, walls and floor samples match the shipped data')
  sys.exit(0)
 section='ns.Data.surveyLegs='+rows.split('ns.Data.surveyLegs=')[1].split('ns.Data.floorRelief=')[0]
 if 'ns.Data.architecture=' in old:
  other=old.split('ns.Data.architecture={')[1].split('\n}')[0]
  other=re.sub(r'\n \[1030651\]=.*?\n }},','',other,flags=re.S)
  section=section.replace('ns.Data.architecture={','ns.Data.architecture={'+other)
 mesh=old.split('ns.Data.floorRelief={')[1]
 mesh=re.sub(r'\n    \[1030651\]=.*?\n    }},','',mesh,flags=re.S)
 mesh=mesh.rstrip()[:-1]+rows.split('ns.Data.floorRelief={')[1].lstrip('\n')
 target.write_text(old.split('ns.Data.surveyLegs=')[0].split('ns.Data.floorRelief=')[0]+section+'ns.Data.floorRelief={'+mesh+'\n',encoding='utf8')
 sys.exit(0)
reports=Path('../audit')
reports.mkdir(exist_ok=True,parents=True)
(reports/'components-71427.csv').write_text('floor,visit,originalPoint,x,y,z,nextX,nextY,nextZ,component,nextComponent,searches,result\n'+''.join(','.join(map(str,r))+'\n' for r in review),encoding='utf8')
(reports/'floors-71427.csv').write_text('floor,baseline,remaining\n'+''.join('%s,%s,%s\n'%r for r in coverage),encoding='utf8')
(reports/'joins-71427.csv').write_text('floor,visit,point,fromX,fromY,toX,toY,reason\n'+''.join(','.join(map(str,r))+'\n' for r in unresolved),encoding='utf8')
print('Visits',len(coverage),'baseline',sum(r[1] for r in coverage),'remaining',sum(r[2] for r in coverage))
Path('Data/DungeonSurveys.lua').write_text('\n'.join(output)+'\n',encoding='utf8')

