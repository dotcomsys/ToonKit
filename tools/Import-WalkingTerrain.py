"""Bundle the pinned GPL Polestar walking engine and its compressed terrain."""
import hashlib
import json
from pathlib import Path
import re
import sys
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]
REVISION = "5c8ae36b4b91d464b1492b80314ba8ea98f2e59f"
PREFIX = f"walking-terrain/{REVISION}"
COMPONENT = "walking-terrain"
CONTENT = ROOT / ".sources/content"
ADDON = ROOT / "ToonKit"
PACKS = {
    0: "ToonKit_WalkingEK",
    1: "ToonKit_WalkingKalimdor",
    2991: "ToonKit_WalkingZephras",
}
ENGINE = "ToonKit_WalkingEngine"
manifest_file = ADDON / "SOURCE-MANIFEST.json"
manifest = json.loads(manifest_file.read_text(encoding="utf-8"))
manifest["sources"] = [row for row in manifest["sources"] if row.get("component") != COMPONENT]
archive = ZipFile(sys.argv[1]) if len(sys.argv) > 1 else None


def source(name):
    relative = f"{PREFIX}/addon/{name}"
    path = CONTENT / relative
    if archive:
        raw = archive.read(f"polestar-{REVISION}/addon/{name}")
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(raw)
    else:
        raw = path.read_bytes()
    manifest["sources"].append(dict(
        component=COMPONENT, localFile=relative, revision=REVISION, license="GPL-3.0-or-later",
        url=f"https://github.com/fitzforge/polestar/blob/{REVISION}/addon/{name}",
        sha256=hashlib.sha256(raw).hexdigest(),
    ))
    return raw


base = "Polestar_Nav"
xml = source(f"{base}/Nav/Nav.xml").decode()
source(f"{base}/PACK.json")
addons = ("Polestar_Nav_EK", "Polestar_Nav_Kalimdor")
data = {map_id: [] for map_id in PACKS}
for name in re.findall(r'<Script file="([^"]+)"', xml):
    if name == "Chokepoints.lua":
        continue
    match = re.match(r"(?:Nav|Region)(\d+)", name)
    if not match or int(match[1]) not in data:
        raise ValueError(f"Unknown continent for {name}")
    data[int(match[1])].append(f"{base}/Nav/{name}")
for folder in addons:
    toc = source(f"{folder}/{folder}.toc").decode()
    map_id = 0 if folder.endswith("_EK") else 1
    data[map_id].extend(f"{folder}/{name}" for name in toc.splitlines() if name.endswith(".lua"))
engine = [f"{base}/Nav/Chokepoints.lua", f"{base}/Trails/Trails.lua"]
engine += [f"{base}/Routing/{name}.lua" for name in ("Costs", "PathGrid", "Path", "PathJobs")]
engine.append(f"{base}/API.lua")

def write_module(output, name, is_engine):
    body = source(name)
    leaf = Path(name).name
    # Bind the upstream globals inside ToonKit's private terrain namespace.
    header = (
        "local addonName, ns = ...\n"
        "local terrain=ns.WalkingTerrain\n"
        "local PolestarPathData=terrain.data\n"
        "local PolestarNavChokepoints=terrain.chokepoints\n"
    )
    if leaf == "Chokepoints.lua":
        body += b"\nterrain.chokepoints=PolestarNavChokepoints\n"
    elif is_engine:
        code = body.decode("utf-8-sig")
        if leaf == "PathGrid.lua":
            # ToonKit publishes the selected map pack before it starts a search.
            code = re.sub(
                r"\t\tlocal load = C_AddOns and C_AddOns.LoadAddOn\r?\n"
                r"\t\tif load then\r?\n\t\t\tpcall\(load, D.part\)\r?\n\t\tend\r?\n",
                "", code,
            )
        code = re.sub(r"^Polestar_(?:NavEngine|NavCosts) = .*\r?\n", "", code, flags=re.M)
        body = ("local Polestar\nlocal function loadModule(...)\n" + code + "\nend\nloadModule(addonName,terrain)\n").encode()
    (output / leaf).write_bytes(header.encode() + body)
    return leaf


def write_pack(folder, label, names, map_id=None):
    output = ROOT / folder
    output.mkdir(exist_ok=True)
    (output / "Namespace.lua").write_text(
        "local addonName, ns = ...\nns.WalkingTerrain={data={}}\n", encoding="utf-8"
    )
    files = ["Namespace.lua"] + [write_module(output, name, map_id is None) for name in names]
    payload = "terrain" if map_id is None else f"terrain.data[{map_id}]"
    prepare = "" if map_id is None else f"if {payload} then {payload}.part=addonName end\n"
    (output / "Ready.lua").write_text(
        "local addonName, ns = ...\nlocal terrain=ns.WalkingTerrain\n" + prepare
        + 'if EventRegistry and EventRegistry.TriggerEvent and EventRegistry.RegisterCallback then\n'
        + '    local function publish(_,name)\n'
        + f'        if name==addonName then EventRegistry:TriggerEvent("ToonKit.WalkingTerrain.Ready",addonName,{payload}) end\n'
        + '    end\n'
        + '    EventRegistry:RegisterCallback("ToonKit.WalkingTerrain.Request",publish,terrain)\n'
        + '    publish(nil,addonName)\n'
        + "end\n",
        encoding="utf-8",
    )
    toc = [
        "## Interface: 16001", f"## Title: ToonKit - {label}", "## LoadOnDemand: 1",
        "## Dependencies: ToonKit", "## Group: ToonKit", "## X-License: GPL-3.0-or-later",
        *files, "Ready.lua",
    ]
    (output / f"{folder}.toc").write_text("\n".join(toc) + "\n", encoding="utf-8")


write_pack(ENGINE, "Walking Engine", engine)
labels = {0: "Eastern Kingdoms Terrain", 1: "Kalimdor Terrain", 2991: "Zephras Isle Terrain"}
for map_id, folder in PACKS.items():
    write_pack(folder, labels[map_id], data[map_id], map_id)
for name in ("LICENSE", "CREDITS.md"):
    (ADDON / "Licenses" / ("Polestar-WalkingTerrain-" + name)).write_bytes(source(f"{base}/{name}"))
manifest_file.write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
print(f"Bundled {sum(map(len,data.values()))} terrain files and {len(engine)} router files in four load-on-demand packs.")
