"""Extract numeric outdoor/indoor portal observations from a local Forever installation."""
import json, math, struct, sys
from pathlib import Path

root = Path(__file__).resolve().parents[1] / ".sources/content"
sys.path.insert(0, str(root / "openmapplus/80c2bdf506624d0db0b3ca82cbf5ba234d74fcf0"))
import caves, casc
caves.OPENMAP = str(root / "openmap/c57b2f83c0ed986cc2c2aefb5cff3a64d1e4faee")
client = Path(sys.argv[1] if len(sys.argv)>1 else r"C:\Program Files (x86)\World of Warcraft")
casc.WOW, casc.DATA = str(client), str(client / "Data")
lines = (client / ".build.info").read_text().splitlines()
keys = [s.split("!")[0] for s in lines[0].split("|")]
build = next(r["Version"] for r in (dict(zip(keys,s.split("|"))) for s in lines[1:]) if r["Product"]=="wowf")
db = casc.CASC()
tiles, seen, records = {}, set(), []
maps = {}
for c, fd in caves.WDT.items():
    b = dict(caves.chunks(db.file(fd)))["MAID"]
    maps[c] = [struct.unpack_from("<8I", b, 32*i)[1] for i in range(4096)]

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
dest = root / "portal-survey" / build
dest.mkdir(parents=True,exist_ok=True)
(dest/"doors.json").write_text(json.dumps(records,indent=1)+"\n",encoding="utf8")
print(build,len(records),"placements",sum(len(r["points"]) for r in records),"portal faces")
