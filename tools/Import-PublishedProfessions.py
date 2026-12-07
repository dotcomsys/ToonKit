"""Import recipe IDs, skill ranges and material counts from the published Forever tables.

Pass --refresh to update the development snapshot. Normal builds use the pinned facts.
"""
import hashlib
import json
from pathlib import Path
import re
import sys
from urllib.request import Request, urlopen

ROOT = Path(__file__).resolve().parents[1]
ADDON = ROOT / "ToonKit"
RELATIVE = "profession-leveling/wowhead-forever-facts.json"
SNAPSHOT = ROOT / ".sources/content" / RELATIVE
GUIDES = {171:"alchemy",164:"blacksmithing",185:"cooking",333:"enchanting",
          202:"engineering",129:"first-aid",165:"leatherworking",197:"tailoring"}
BASE = "https://www.wowhead.com/forever/profession-leveling-guides/"


def published_rows(slug):
    request = Request(BASE + slug, headers={"User-Agent": "ToonKit profession data import"})
    with urlopen(request, timeout=30) as response:
        html = response.read().decode("utf-8")
    result = []
    for row in re.findall(r"<tr\b[^>]*>(.*?)</tr>", html, re.S):
        skill = re.search(r'profession-steps-skill">\s*(\d+)\s*[–-]\s*(\d+)', row)
        if not skill:
            continue
        first, last = map(int, skill.groups())
        cells = re.findall(r"<td\b[^>]*>(.*?)</td>", row, re.S)
        if slug == "enchanting" and (first, last) == (2, 20):
            result.append(dict(first=first, last=last, task="disenchant"))
            continue
        spell = re.search(r'/spell=(\d+)', cells[1])
        count = re.search(r"\d+", cells[2])
        if not spell or not count:
            raise ValueError((slug, first, last))
        materials = {}
        for quantity, item in re.findall(r'(\d+)\s*<a\b[^>]*href="[^"]*/item=(\d+)', cells[3], re.S):
            materials[item] = materials.get(item, 0) + int(quantity)
        if not materials:
            raise ValueError(f"Missing material quantities for {slug} {first}–{last}")
        source = re.search(r'profession-steps-learned">([^<]+)', cells[4])
        teaching = re.search(r'/item=(\d+)', cells[4])
        prepare = re.search(r'\bCraft (\d+) and Save\b', cells[1], re.I)
        result.append(dict(first=first, last=last, spell=int(spell[1]), crafts=int(count[0]),
                           materials=materials, learned=source[1].strip() if source else None,
                           teaching=int(teaching[1]) if teaching else None,
                           prepare=int(prepare[1]) if prepare else None))
    if not result or result[0]["first"] != 1 or result[-1]["last"] != 300:
        raise ValueError(f"Incomplete guide ranges: {slug}")
    return result


if "--refresh" in sys.argv:
    facts = {str(skill): published_rows(slug) for skill, slug in GUIDES.items()}
    SNAPSHOT.parent.mkdir(parents=True, exist_ok=True)
    SNAPSHOT.write_text(json.dumps(facts, indent=2) + "\n", encoding="utf-8")
else:
    facts = json.loads(SNAPSHOT.read_text(encoding="utf-8"))

lines = ["local addonName, ns = ...", "-- Numeric recipe and leveling facts from Wowhead's published Forever tables.", "ns.Data.publishedProfessionPlans={"]
for skill, rows in facts.items():
    lines.append(f"    [{skill}]={{")
    for row in rows:
        fields = [f'first={row["first"]}', f'last={row["last"]}']
        if row.get("task"):
            fields.append("task=" + json.dumps(row["task"]))
        else:
            for key in ("spell", "crafts", "teaching", "prepare"):
                if row.get(key):
                    fields.append(f"{key}={row[key]}")
            if row.get("learned"):
                fields.append("learned=" + json.dumps(row["learned"]))
            amounts = ",".join(f"[{item}]={quantity}" for item, quantity in row["materials"].items())
            fields.append("materials={" + amounts + "}")
        lines.append("        {" + ",".join(fields) + "},")
    lines.append("    },")
lines.append("}")
(ADDON / "Data/PublishedProfessionPlans.lua").write_text("\n".join(lines) + "\n", encoding="utf-8")

manifest_file = ADDON / "SOURCE-MANIFEST.json"
manifest = json.loads(manifest_file.read_text(encoding="utf-8"))
manifest["sources"] = [row for row in manifest["sources"] if row.get("component") != "published-profession-facts"]
manifest["sources"].append(dict(
    component="published-profession-facts", localFile=RELATIVE,
    url=BASE.rstrip("/"), sha256=hashlib.sha256(SNAPSHOT.read_bytes()).hexdigest(),
    purpose="Recipe and item IDs, skill intervals and material totals; excludes guide prose",
))
manifest_file.write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
