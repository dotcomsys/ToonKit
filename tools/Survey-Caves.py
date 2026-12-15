"""Extract numeric outdoor/indoor portal observations from a local Forever installation."""
import csv, json, math, struct, sys
from pathlib import Path

root = Path(__file__).resolve().parents[1] / ".sources/content"
sys.path.insert(0, str(root / "openmapplus/80c2bdf506624d0db0b3ca82cbf5ba234d74fcf0"))
import caves, casc
caves.OPENMAP = str(root / "openmap/c57b2f83c0ed986cc2c2aefb5cff3a64d1e4faee")
geometry_only = "--geometry-only" in sys.argv[1:]
args = [value for value in sys.argv[1:] if value != "--geometry-only"]
client = Path(args[0] if args else r"C:\Program Files (x86)\World of Warcraft")
casc.WOW, casc.DATA = str(client), str(client / "Data")
lines = (client / ".build.info").read_text().splitlines()
keys = [s.split("!")[0] for s in lines[0].split("|")]
build = next(r["Version"] for r in (dict(zip(keys,s.split("|"))) for s in lines[1:]) if r["Product"]=="wowf")
db = casc.CASC()
tiles, seen, records = {}, set(), []
maps = {}
terrain = {}
for c, fd in caves.WDT.items():
    b = dict(caves.chunks(db.file(fd)))["MAID"]
    maps[c] = [struct.unpack_from("<8I", b, 32*i)[1] for i in range(4096)]
    terrain[c] = [struct.unpack_from("<I", b, 32*i)[0] for i in range(4096)]

def candidates(c, box):
    for i, fd in enumerate(maps[c]):
        row,col = divmod(i,64)
        x,y = caves.MID-row*caves.TILE,caves.MID-col*caves.TILE
        if not fd or not caves.overlap((x-caves.TILE,y-caves.TILE,x,y),box):
            continue
        if fd not in tiles:
            tiles[fd] = list(caves.placements(db,fd))
        for obj in tiles[fd]:
            b = caves.world_box(obj)
            area = (b[2]-b[0])*(b[3]-b[1])+(box[2]-box[0])*(box[3]-box[1])
            yield caves.overlap(b,box)/area,obj

models = set()
def crossing(model_id,model,p,groups,offset=0):
    # Probe both adjoining groups perpendicular to this particular face.
    # Visibility portals can sit above a floor or span an impassable gap.
    start,n,nx,ny,nz,_=model["portals"][p]
    length=math.hypot(nx,ny)
    if length<.6:return None
    vertices=model["verts"][start:start+n]
    cx,cy=[sum(v[i] for v in vertices)/n for i in (0,1)]
    # Offset along the opening, never outside its vertical slice.
    lateral=[((y-cy)*nx-(x-cx)*ny)/length for x,y,_ in vertices]
    if offset:
        if not min(lateral)+.75<=offset<=max(lateral)-.75:return None
        cx-=offset*ny/length
        cy+=offset*nx/length
    bottom=min(v[2] for v in vertices)
    top=max(v[2] for v in vertices)
    if offset:
        cuts=[]
        for i,u in enumerate(lateral):
            v=lateral[i-1]
            if u==v or not min(u,v)<=offset<=max(u,v):continue
            cuts.append(vertices[i][2]+(vertices[i-1][2]-vertices[i][2])*(offset-u)/(v-u))
        if len(cuts)!=2:return None
        bottom,top=min(cuts),max(cuts)
        if top-bottom<2:return None
    ids=dict(caves.chunks(db.file(model_id)))['GFID']
    samples=[[] for _ in range(7)]
    for group in sorted(groups):
        fd=struct.unpack_from('<I',ids,4*group)[0]
        if not fd:continue
        chunks=dict(caves.chunks(db.file(fd)[88:]))
        verts=list(struct.iter_unpack('<3f',chunks['MOVT']))
        flags=struct.iter_unpack('<HH',chunks['MPY2']) if 'MPY2' in chunks else struct.iter_unpack('<BB',chunks['MOPY'])
        for (a,b,c),(flag,_) in zip(struct.iter_unpack('<HHH',chunks['MOVI']),flags):
            if not (flag&8 or flag&32 and not flag&4):continue
            x,y,z=verts[a];u,v,t=verts[b];r,s,h=verts[c]
            if not min(x,u,r)-3<=cx<=max(x,u,r)+3 or not min(y,v,s)-3<=cy<=max(y,v,s)+3:continue
            det=(u-x)*(s-y)-(v-y)*(r-x)
            if det<=1e-5:continue
            for i in range(7):
                dx=cx+(i-3)*nx/length-x
                dy=cy+(i-3)*ny/length-y
                m=(dx*(s-y)-dy*(r-x))/det
                k=(dy*(u-x)-dx*(v-y))/det
                height=z+m*(t-z)+k*(h-z)
                if min(m,k,1-m-k)>=-1e-5 and bottom-1<=height<=top-2:
                    samples[i].append((group,height))
    paths=[(g,g,z) for g,z in samples[0]]
    for row in samples[1:]:
        paths=list({(first,g,z) for first,last,prev in paths for g,z in row if abs(prev-z)<=.85 and (last==first or last==g)})
    return dict(supported=[bool(row) for row in samples],crosses=any(first!=last for first,last,_ in paths))

probes={}
sideways={}
def collect(name,c,score,obj):
    if not score or (c,obj["uid"]) in seen: return
    seen.add((c,obj["uid"]))
    model = caves.wmo(db,obj["id"])
    projected = caves.placer(obj)
    sides = {}
    for p,g,_,_ in model["refs"]: sides.setdefault(p,set()).add(g)
    points = []
    for p,groups in sides.items():
        if len(groups)!=2 or sum(bool(model["gflags"][g]&8) for g in groups)!=1: continue
        start,n,nx,ny,nz,_ = model["portals"][p]
        if n<3: continue
        vertices = model["verts"][start:start+n]
        x,y = projected(*(sum(v[i] for v in vertices)/n for i in (0,1)))
        height = max(v[2] for v in vertices)-min(v[2] for v in vertices)
        if score<0 or len(sides)>4:
            key=f"{c}-{obj['uid']}:{p}"
            primary=probes[key]=crossing(obj["id"],model,p,groups)
            if primary and not primary["crosses"]:
                for offset in (-1,1,-2,2,-3,3):
                    result=crossing(obj["id"],model,p,groups,offset)
                    if result:sideways.setdefault(key,[]).append(dict(result,offset=offset))
        points.append([round(x,2),round(y,2),round(height,2),round(abs(nz),3),p])
    if points:
        records.append(dict(c=c,uid=obj["uid"],model=obj["id"],name=name,score=round(score,4),points=points))
        if score>=.2 and len(points)<=4: models.add(obj["id"])

for name,c,*box in caves.places():
    collect(name,c,*max(candidates(c,box),key=lambda pair: pair[0],default=(0,None)))
# Search every placed copy of a model independently matched to a cave map.
# Keep these distinct from the mapped placements. Never inherit a place name.
for c,files in maps.items():
    for fd in files:
        if not fd: continue
        if fd not in tiles: tiles[fd]=list(caves.placements(db,fd))
        for obj in tiles[fd]:
            if obj["id"] in models and not obj["rot"][0] and not obj["rot"][2]:
                collect(None,c,-1,obj)
if build != '1.60.1.71427':
    raise ValueError("Expected Forever 1.60.1.71427 for the pinned AreaTable")
dest = root / "portal-survey" / build
dest.mkdir(parents=True,exist_ok=True)
areas = None
if not geometry_only:
    areas={int(r['ID']):r for r in csv.DictReader((dest/'AreaTable.csv').open(encoding='utf-8-sig'))}
cache={}
def location(c,x,y):
    row,col=(math.floor((caves.MID-v)/caves.TILE) for v in (x,y))
    fd=terrain[c][row*64+col]
    if not fd:return None
    if fd not in cache:
        chunks=[]
        for tag,b in caves.chunks(db.file(fd)):
            if tag!='MCNK':continue
            tx,ty=struct.unpack_from('<ff',b,104)
            chunks.append((tx,ty,struct.unpack_from('<I',b,52)[0]))
        cache[fd]=chunks
    ids={a for tx,ty,a in cache[fd] if 0<=tx-x<caves.TILE/16 and 0<=ty-y<caves.TILE/16}
    if len(ids)!=1:return None
    ident=ids.pop()
    # The terrain chunk itself supplies the raw numeric area. No names,
    # parents or fields joined from any external table in this export.
    if geometry_only:return ident or None
    chain=[]
    while ident and ident not in chain:
        area=areas.get(ident)
        if not area or int(area['ContinentID'])!=c:return None
        chain.append(ident)
        ident=int(area['ParentAreaID'])
    if ident or not chain:return None
    return [chain[0],areas[chain[0]]['AreaName_lang'],areas[chain[-1]]['AreaName_lang']]
for record in records:
    for point in record['points']:
        point.append(location(record['c'],*point[:2]))
if geometry_only:
    (dest/"doors-geometry.json").write_text(json.dumps(records,indent=1)+"\n",encoding="utf8")
    print(build,len(records),"geometry placements",sum(len(r["points"]) for r in records),"portal faces")
    sys.exit(0)
(dest/"doors.json").write_text(json.dumps(records,indent=1)+"\n",encoding="utf8")
(dest/"thresholds.json").write_text(json.dumps(probes,indent=1,sort_keys=True)+"\n",encoding="utf8")
(dest/"offsets.json").write_text(json.dumps(sideways,indent=1,sort_keys=True)+"\n",encoding="utf8")
print(sum(bool(p[-1]) for r in records for p in r['points']),"terrain area matches")
print(build,len(records),"placements",sum(len(r["points"]) for r in records),"portal faces")
