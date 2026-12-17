"""Adapt pinned Polestar Forever gathering guides to the ToonKit journal."""
import argparse
import hashlib
import json
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
REVISION = "5c8ae36b4b91d464b1492b80314ba8ea98f2e59f"
INPUTS = ROOT / ".sources/content"
GUIDES = {"fishing": 356, "herbalism": 182, "mining": 186, "skinning": 393}
AREA = re.compile(r'^area (.+?) "([^"]+)" (near )?lvl (\d+) (.+)$')
COORD = re.compile(r'\b(stands|at) ((?:\d+(?:\.\d+)?,\d+(?:\.\d+)? ?)+)')


def read_guide(path, profession):
    bands = []
    step = None
    for raw in path.read_text(encoding="utf-8-sig").splitlines():
        verb, _, value = raw.strip().partition(" ")
        if verb == "section":
            first, last = map(int, value.rsplit(" ", 1)[1].split("-"))
            bands.append(dict(first=first, last=last, steps=[]))
        elif verb == "step":
            title = value.split(" · Professions tab", 1)[0].split(" · Fishing:", 1)[0]
            step = dict(title=title, notes=[], areas=[])
            bands[-1]["steps"].append(step)
        elif step is not None and verb in {"tip", "note"}:
            step["notes"].append(value)
        elif step is not None and verb == "skill":
            step["target"] = int(value.rsplit(" ", 1)[1])
        elif step is not None and verb == "area":
            zone, name, near, level, fields = AREA.fullmatch(raw.strip()).groups()
            only = re.search(r'\bonly ([\w,]+)', fields)
            nodes = re.search(r'\bnodes "([^"]+)"', fields)
            skill = re.search(r'\bskill (\d+)', fields)
            beasts = re.search(r'\blevels (\d+-\d+)', fields)
            coords = dict(COORD.findall(fields))
            location = dict(zone=zone, name="Near " + name if near else name, level=int(level))
            if only:
                location["only"] = only[1].split(",")
            if nodes:
                location["nodes"] = nodes[1].replace(",", ", ")
            if skill:
                location["skill"] = int(skill[1])
            if beasts:
                location["beasts"] = beasts[1]
            points = coords.get("stands") if profession == "fishing" else coords.get("at")
            if points:
                location["points"] = points.strip().replace(" ", " → ")
            step["areas"].append(location)
    if profession == "mining":
        # The upstream Mining itinerary mixes ore gathering and smelting.
        # Keep its gathering circuits, rank training and native skill targets.
        for band in bands:
            band["steps"] = [
                row for row in band["steps"]
                if row["title"].startswith(("Learn Mining", "Buy a Mining Pick", "Turn on", "Train "))
                or "target" in row
            ]
        first = bands[0]["steps"][-1]
        first["notes"] = ["Circle the listed deposits and keep gathering until Mining reaches 65."]
    return bands


def lua(value):
    if isinstance(value, str):
        return json.dumps(value, ensure_ascii=False)
    if isinstance(value, int):
        return str(value)
    if isinstance(value, list):
        return "{" + ",".join(map(lua, value)) + "}"
    return "{" + ",".join(f"{key}={lua(item)}" for key, item in value.items()) + "}"


parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--check", action="store_true", help="Verify pinned guides and generated data without writing.")
args = parser.parse_args()
manifest_path = ROOT / "ToonKit/SOURCE-MANIFEST.json"
manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
component = "profession-gathering"
prior = [row for row in manifest["sources"] if row.get("component") == component]
manifest["sources"] = [row for row in manifest["sources"] if row.get("component") != component]
output = ["local addonName, ns = ...", "-- Polestar Forever 0.4.4.2 (GPL-3.0-only), adapted for ToonKit.", "ns.Data.professionGathering={"]
for profession, skill_id in GUIDES.items():
    name = f"guides/forever/professions/{profession}.guide"
    relative = f"polestar-solo/{REVISION}/{name}"
    path = INPUTS / relative
    if args.check and profession == "mining":
        notes = path.read_text(encoding="utf-8-sig")
        expected = dict(re.findall(r"^\s*tip (.+?)s need Mining skill (\d+)\.", notes, re.MULTILINE))
        runtime = (ROOT / "ToonKit/Systems/Gathering.lua").read_text(encoding="utf-8")
        ore_table = runtime.partition("local oreSkills={")[2].partition("}")[0]
        actual = dict(re.findall(r'\["([^"]+)"\]\s*=\s*(\d+)', ore_table))
        if not expected or expected != actual:
            raise SystemExit(f"Mining thresholds differ from pinned Forever tips: {expected} vs {actual}")
    manifest["sources"].append(dict(
        url=f"https://github.com/fitzforge/polestar/blob/{REVISION}/{name}",
        revision=REVISION, localFile=relative, sha256=hashlib.sha256(path.read_bytes()).hexdigest(),
        license="GPL-3.0-only", component=component,
    ))
    output.append(f"    [{skill_id}]={{")
    for band in read_guide(path, profession):
        output.append(f"        {lua(band)},")
    output.append("    },")
output.append("}")
destination = ROOT / "ToonKit/Data/ProfessionGathering.lua"
content = "\n".join(output) + "\n"
if args.check:
    generated = manifest["sources"][-len(GUIDES):]
    if sorted(prior, key=lambda r: r["url"]) != sorted(generated, key=lambda r: r["url"]):
        raise SystemExit("Gathering guide inputs or source metadata differ from the pinned manifest")
    if destination.read_text(encoding="utf-8") != content:
        raise SystemExit("The installed gathering data differs from the pinned Forever inputs")
    print("Verified four Forever gathering guides, mining requirements and generated routes")
else:
    destination.write_text(content, encoding="utf-8")
    manifest_path.write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
