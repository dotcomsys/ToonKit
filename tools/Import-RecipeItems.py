"""Index Forever teaching items by the spell they teach and the item's skill requirement."""

import argparse
import csv
import hashlib
import json
from collections import defaultdict
from pathlib import Path


ROOT = Path(__file__).resolve().parent.parent
BUILD = "1.60.1.71427"
CACHE = ROOT / ".sources/research/client-71427"
SNAPSHOT = ROOT / ".sources/content/recipe-items-1.60.1.71427.json"
TABLES = ("Item", "ItemSparse", "ItemXItemEffect", "ItemEffect", "SpellEffect")


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def rows(table):
    with (CACHE / f"{table}.csv").open(encoding="utf-8-sig", newline="") as stream:
        yield from csv.DictReader(stream)


def snapshot():
    recipes = {row["ID"] for row in rows("Item") if row["ClassID"] == "9"}
    requirements = {}
    for row in rows("ItemSparse"):
        skill, rank = int(row["RequiredSkill"] or 0), int(row["RequiredSkillRank"] or 0)
        if row["ID"] in recipes and skill > 0 and 0 < rank <= 300:
            requirements[row["ID"]] = (skill, rank)
    effects = {row["ID"]: (row["TriggerType"], row["SpellID"]) for row in rows("ItemEffect")}
    links = defaultdict(list)
    for row in rows("ItemXItemEffect"):
        item = row["ItemID"]
        effect = effects.get(row["ItemEffectID"])
        if item in requirements and effect:
            links[item].append(effect)

    learn = defaultdict(set)
    for row in rows("SpellEffect"):
        if row["DifficultyID"] == "0" and row["Effect"] == "36":
            learn[row["SpellID"]].add(int(row["EffectTriggerSpell"] or 0))
    by_spell = defaultdict(set)
    for item, item_effects in links.items():
        on_use_learns = set().union(*(learn[spell] for trigger, spell in item_effects if trigger == "0" and spell in learn))
        taught = on_use_learns - {0}
        if 0 in on_use_learns:
            taught.update(int(spell) for trigger, spell in item_effects if trigger == "6" and int(spell) > 0)
        for spell in taught:
            by_spell[spell].add((int(item), *requirements[item]))

    return {
        "build": BUILD,
        "sources": [
            {"url": f"https://wago.tools/db2/{name}/csv?build={BUILD}", "sha256": digest(CACHE / f"{name}.csv")}
            for name in TABLES
        ],
        "spells": {spell: sorted(entries) for spell, entries in sorted(by_spell.items())},
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--refresh", action="store_true", help="Refresh from the pinned raw CSV tables in .sources/research")
    args = parser.parse_args()
    if args.refresh:
        SNAPSHOT.write_text(json.dumps(snapshot(), separators=(",", ":")) + "\n", encoding="utf-8")
    data = json.loads(SNAPSHOT.read_text(encoding="utf-8"))
    lines = ["local addonName, ns = ...", f"-- Forever {BUILD} teaching item skill requirements.",
             f'ns.Data.recipeTeachingItems={{build="{BUILD.split(".")[-1]}",spells={{']
    for spell, entries in data["spells"].items():
        values = ",".join(f"{{{item},{skill},{rank}}}" for item, skill, rank in entries)
        lines.append(f"    [{spell}]={{{values}}},")
    lines.append("}}")
    (ROOT / "ToonKit/Data/RecipeTeachingItems.lua").write_text("\n".join(lines) + "\n", encoding="utf-8")

    manifest = ROOT / "ToonKit/SOURCE-MANIFEST.json"
    payload = json.loads(manifest.read_text(encoding="utf-8"))
    payload["sources"] = [entry for entry in payload["sources"] if entry.get("localFile") != SNAPSHOT.name]
    payload["sources"].append({
        "url": "https://wago.tools/db2",
        "localFile": SNAPSHOT.name,
        "sha256": digest(SNAPSHOT),
        "purpose": "Forever teaching item links and skill requirements from pinned client tables",
    })
    manifest.write_text(json.dumps(payload, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"{len(data['spells'])} taught spells, {sum(len(rows) for rows in data['spells'].values())} teaching-item relationships.")


if __name__ == "__main__":
    main()
