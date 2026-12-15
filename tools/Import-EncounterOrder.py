"""Emit the encounter ordering fields from the pinned Forever client table."""
import csv
import hashlib
import json
from pathlib import Path
from collections import defaultdict

ROOT = Path(__file__).resolve().parents[1]
BUILD = "1.60.1.71427"
RELATIVE = f"network/{BUILD}/DungeonEncounter.csv"
INPUT = ROOT / ".sources/content" / RELATIVE
ADDON = ROOT / "ToonKit"
maps = defaultdict(dict)
with INPUT.open(encoding="utf-8-sig", newline="") as stream:
    for row in csv.DictReader(stream):
        if int(row["DifficultyID"]) == 0:
            maps[int(row["MapID"])][int(row["ID"])] = int(row["OrderIndex"])

lines = ["local addonName, ns = ...", f"-- Client {BUILD} DungeonEncounter.OrderIndex.", "ns.Data.encounterOrder={"]
for map_id, entries in sorted(maps.items()):
    values = ",".join(f"[{key}]={rank}" for key, rank in sorted(entries.items()))
    lines.append(f"    [{map_id}]={{{values}}},")
lines.append("}")
(ADDON / "Data/EncounterOrder.lua").write_text("\n".join(lines) + "\n", encoding="utf-8")

manifest_file = ADDON / "SOURCE-MANIFEST.json"
manifest = json.loads(manifest_file.read_text(encoding="utf-8"))
manifest["sources"] = [row for row in manifest["sources"] if row.get("localFile") != RELATIVE]
manifest["sources"].append(dict(
    component="encounter-order", localFile=RELATIVE,
    url=f"https://wago.tools/db2/DungeonEncounter/csv?build={BUILD}",
    revision=BUILD, sha256=hashlib.sha256(INPUT.read_bytes()).hexdigest(),
    purpose="Forever client encounter order fields",
))
manifest_file.write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
