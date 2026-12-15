"""Import recorded Forever profession trainer requirements by recipe spell ID."""

import csv
import hashlib
import json
from pathlib import Path


ROOT = Path(__file__).resolve().parent.parent
CONTENT = ROOT / ".sources/content"
REVISION = "c1bf99bc2835bbe1b2dad82fb99f994c0cfffe33"
RELATIVE = Path("efficient-games-trainers") / REVISION
RECENT = "cc1a3c7a35079b9d1b5e4fdbbd742d7fbaad036a"
NEWER = ("71309","71346")
BASE = f"https://raw.githubusercontent.com/JIVESCORP/eg-link-output-wowf/{REVISION}"
BUILDS = ("70790", "70840", "70862", "70888", "70938", "70959", "71037", "71091", "71139")
PROFESSION_IDS = (129, 164, 165, 171, 182, 185, 186, 197, 202, 333, 356, 393, 3012)
FACTION_HUBS = {
    **dict.fromkeys((1426, 1429, 1438, 1453, 1455, 1457), "Alliance"),
    **dict.fromkeys((1411, 1412, 1420, 1454, 1456, 1458), "Horde"),
}


def quote(value):
    return json.dumps(value, ensure_ascii=False)


def manifest_entry(path, url):
    return {
        "revision": path.parent.name,
        "sha256": hashlib.sha256((CONTENT / path).read_bytes()).hexdigest(),
        "localFile": path.as_posix(),
        "license": "CC BY 4.0",
        "url": url,
    }


def main():
    skill_path = CONTENT / "reagent-uses/1.60.1.71427/SkillLine.csv"
    with skill_path.open(encoding="utf-8-sig", newline="") as file:
        skills = {
            row["DisplayName_lang"]: int(row["ID"])
            for row in csv.DictReader(file)
            if int(row["ID"]) in PROFESSION_IDS
        }

    observations = {}
    trainer_names = {}
    trainer_hubs = {}
    trainer_positions = {}
    sources = [manifest_entry(RELATIVE / "LICENSE", f"{BASE}/LICENSE")]
    recent=RELATIVE.parent/RECENT
    sources.append(manifest_entry(recent/'LICENSE',BASE.replace(REVISION,RECENT)+'/LICENSE'))
    conflicts={}
    for build in BUILDS+NEWER:
        path = (recent if build in NEWER else RELATIVE) / f"{build}.json"
        sources.append(manifest_entry(path, f"{BASE.replace(REVISION,path.parent.name)}/data/wowf/1.60.1.{build}/trainers.json"))
        payload = json.loads((CONTENT / path).read_text(encoding="utf-8"))
        meta = payload["meta"]
        if (meta["product"], meta["schemaVersion"], meta["clientBuild"]) != ("wowf", 1, f"1.60.1.{build}"):
            raise ValueError(f"Unexpected trainer data: {path}")
        for trainer_id, trainer in payload["trainers"].items():
            npc = int(trainer_id)
            for point in trainer.get("positions", []):
                map_id, x, y = point.get("uiMap"), point.get("mapX"), point.get("mapY")
                if (type(map_id) is int and map_id > 0 and type(x) in (int, float)
                        and type(y) in (int, float) and 0 <= x <= 1 and 0 <= y <= 1
                        and (x != 0 or y != 0) and trainer.get("name")):
                    trainer_positions[npc] = (map_id, x, y, trainer["name"])
                    break
            for service in trainer.get("services", {}).values():
                spell, skill, rank = service.get("spellId"), skills.get(service.get("skill")), service.get("skillRank")
                if not (type(spell) is int and spell > 0 and skill and type(rank) is int and 0 < rank <= 300):
                    continue
                npc = int(trainer_id)
                trainer_names[npc] = trainer.get("name") or f"NPC #{npc}"
                for position in trainer.get("positions", []):
                    faction = FACTION_HUBS.get(position.get("uiMap"))
                    if faction:
                        trainer_hubs.setdefault(npc, set()).add(faction)
                level = service.get("level")
                level = level if type(level) is int and level > 0 else 0
                group=observations.setdefault(spell,{})
                previous=group.get(npc)
                key=f'{spell}/{npc}/{build}'
                result=(skill,rank,level,build)
                if previous and previous[-1]==build and previous!=result:
                    conflicts[key]=[previous,result]
                    del group[npc]
                elif key not in conflicts:
                    group[npc]=result

    (ROOT/'audit').mkdir(exist_ok=True)
    (ROOT/'audit/trainer-conflicts.json').write_text(json.dumps(conflicts,indent=2)+'\n',encoding='utf-8')

    lines = [
        "local addonName, ns = ...",
        "-- Data from Efficient Games (https://efficient.games), licensed under CC BY 4.0.",
        "-- Adapted to the latest observed positive rank per recipe and trainer. See SOURCES.md.",
        "ns.Data.trainerRanks = {names={",
    ]
    lines.extend(f"    [{npc}]={quote(name)}," for npc, name in sorted(trainer_names.items()))
    lines.append("}, spells={")
    for spell, trainers in sorted(observations.items()):
        rows = [
            f"{{{npc},{skill},{rank},{level},{quote(build)}}}"
            for npc, (skill, rank, level, build) in sorted(trainers.items())
        ]
        lines.append(f"    [{spell}]={{{','.join(rows)}}},")
    lines.append("}, factions={")
    for npc, factions in sorted(trainer_hubs.items()):
        if len(factions) == 1:
            lines.append(f"    [{npc}]={quote(next(iter(factions)))},")
    lines.append("}, positions={")
    for npc, (map_id, x, y, name) in sorted(trainer_positions.items()):
        lines.append(f"    [{npc}]={{{map_id},{x},{y},{quote(name)}}},")
    lines.append("}}")
    (ROOT / "ToonKit/Data/TrainerRanks.lua").write_text("\n".join(lines) + "\n", encoding="utf-8")

    manifest_path = ROOT / "ToonKit/SOURCE-MANIFEST.json"
    manifest = json.loads(manifest_path.read_text(encoding="utf-8-sig"))
    prefix = "efficient-games-trainers/"
    pinned = {row["localFile"]: row for row in manifest["sources"] if row.get("localFile", "").startswith(prefix)}
    if any(pinned.get(row["localFile"], {}).get("sha256") != row["sha256"] for row in sources):
        manifest["sources"] = [row for row in manifest["sources"] if not row.get("localFile", "").startswith(prefix)] + sources
        manifest_path.write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"Imported {len(observations)} spells from {len(trainer_names)} trainers.")


if __name__ == "__main__":
    main()
