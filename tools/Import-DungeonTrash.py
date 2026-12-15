"""Build the dungeon trash catalog from pinned Forever source files."""

import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CONTENT = ROOT / ".sources/content/fresh"
SPY = "3199e011c5fff6f2ccadaa5aca38e7b4f4b58765"
ATT = "2995ac89963fce7299b372801167ae419feaf0d9"
SPY_DIR = CONTENT / "WoW-Spyglass" / SPY / ".contribute/data/dungeons"
ATT_DIR = CONTENT / "AllTheThings" / ATT / ".contrib/.db/forever/dungeons & raids"
FAMILIES = {
    "stormwind_stockade": "the-stockade",
    "the_hall_of_thanes": "hall-of-thanes",
    "city_of_dalaran": "dalaran",
    "excavation_site_wetlands": "excavation-site",
    "zulfarrak": "zul-farrak",
    "sunken_temple": "the-temple-of-atal-hakkar",
    "deadmines": "the-deadmines",
}
MULTI = ("blackrock_spire", "scarlet_monastery", "dire_maul")
OUTSIDE_ROSTER = {"demon_fall_canyon", "karazhan_crypts", "the_searing_basin"}
ATT_FILENAMES = {
    "dalaran": "city of dalaran",
    "excavation-site": "excavation site - wetlands",
    "krol-dok-stronghold": "krol'dok stronghold",
    "the-shaper-s-terrace": "the shaper's terrace",
    "the-temple-of-atal-hakkar": "the temple of atal'hakkar",
    "zul-farrak": "zul'farrak",
}


def direct_items(text, indent):
    matches = re.finditer(r"(?m)^" + indent + r"i\((\d+)(?:, \{|\),)\s*--\s*(.+)$", text)
    for match in matches:
        tail = text[match.end():]
        metadata = re.split(r"(?m)^" + indent + r"\S", tail, maxsplit=1)[0]
        if re.search(r'\bproviders?\s*=|outside of the instance|TIMELINE\.REMOVED', metadata, re.I):
            continue
        name = re.sub(r" \([A-Z]+!\)$", "", match[2])
        yield int(match[1]), name


def normalized(name):
    return "".join(char for char in name.casefold() if char.isalnum())


def lua_string(value):
    return json.dumps(value, ensure_ascii=False)


def main():
    families = {}
    encounters = {}

    def add(slug, item, name, location, source):
        row = families.setdefault(slug, {}).setdefault(item, (name, {}))
        row[1].setdefault(location, source)

    for path in sorted(SPY_DIR.glob("*.json")):
        if path.stem in OUTSIDE_ROSTER:
            continue
        group = next((stem for stem in MULTI if path.stem.startswith(stem + "_")), None)
        slug = group.replace("_", "-") if group else FAMILIES.get(path.stem, path.stem.replace("_", "-"))
        dungeon = json.loads(path.read_text(encoding="utf-8"))
        families.setdefault(slug, {})
        encounters.setdefault(slug, []).extend((dungeon, row) for row in dungeon.get("encounters", []))
        for row in dungeon.get("trash", []):
            if type(row.get("item")) is int and row["item"] > 0 and row.get("name"):
                add(slug, row["item"], row["name"], dungeon["name"], "Spyglass")
    supplemental_bosses = {}
    for slug, rows in families.items():
        path = ATT_DIR / (ATT_FILENAMES.get(slug, slug.replace("-", " ")) + ".lua")
        text = path.read_text(encoding="utf-8")
        sections = re.finditer(r"(?m)^(\t*)n\(ZONE_DROPS, \{\n([\s\S]*?)^\1\}\),", text)
        for section in sections:
            scope = ""
            if slug == "dire-maul":
                heading = re.findall(r"DIREMAUL_SUBMAP\(\d+, (WARPWOOD_QUARTER|GORDOK_COMMONS|CAPITAL_GARDENS),", text[:section.start()])
                scope = {"WARPWOOD_QUARTER": "Dire Maul: East", "GORDOK_COMMONS": "Dire Maul: North",
                         "CAPITAL_GARDENS": "Dire Maul: West"}.get(heading[-1] if heading else "", "")
            indent = section[1] + ("\t\t" if re.search(r"(?m)^" + section[1] + r"\tgroups = \{", section[2]) else "\t")
            for item, name in direct_items(section[2], indent):
                if item not in rows or scope:
                    add(slug, item, name, scope, "AllTheThings")
        by_name = {}
        for block in re.finditer(r"(?m)^(\t*)e\(\d+, \{\s*-- ([^\n]+)\n([\s\S]*?)^\1\}\),", text):
            by_name.setdefault(normalized(block[2]), []).append(block)
        name_counts = {}
        for _, encounter in encounters[slug]:
            key = normalized(encounter["name"])
            name_counts[key] = name_counts.get(key, 0) + 1
        for dungeon, encounter in encounters[slug]:
            key = normalized(encounter["name"])
            matches = by_name.get(key, [])
            if name_counts[key] != 1 or len(matches) != 1 or not encounter.get("id"):
                continue
            block = matches[0]
            existing = {item["item"] for item in encounter.get("loot", [])}
            additions = {item: name for item, name in direct_items(block[3], block[1] + "\t\t") if item not in existing}
            if additions:
                supplemental_bosses[slug, dungeon["name"], encounter["id"]] = additions

    out = [
        "local addonName, ns = ...",
        "-- Generated with tools/Import-DungeonTrash.py. See SOURCES.md and the bundled MIT notices.",
        "ns.Data.dungeonTrash = {",
    ]
    for slug, rows in sorted(families.items()):
        out.append(f"    [{lua_string(slug)}] = {{")
        for item, (name, locations) in sorted(rows.items(), key=lambda row: (row[1][0].casefold(), row[0])):
            scope = ", ".join(location for location in locations if location)
            sources = " + ".join(sorted(set(locations.values())))
            reference = ",referenceOnly=true" if "Spyglass" not in locations.values() else ",foreverLive=true,sourceKnown=true,catalog=true"
            out.append(f"        {{id={item},name={lua_string(name)},wing={lua_string(scope)},provenance={lua_string(sources)}{reference}}},")
        out.append("    },")
    out.append("}")
    out.append("ns.Data.dungeonBossLoot = {")
    for (slug, wing, boss_id), rows in sorted(supplemental_bosses.items()):
        out.append(f"    [{lua_string(f'{slug}:{wing}:{boss_id}')}] = {{")
        for item, name in sorted(rows.items()):
            out.append(f"        {{id={item},name={lua_string(name)},referenceOnly=true,provenance=\"AllTheThings\"}},")
        out.append("    },")
    out.append("}")
    (ROOT / "ToonKit/Data/DungeonTrash.lua").write_text("\n".join(out) + "\n", encoding="utf-8")
    print(f"Imported {sum(map(len, families.values()))} trash loot records across {len(families)} dungeon families.")
    print(f"Imported {sum(map(len, supplemental_bosses.values()))} additional boss drop references.")


if __name__ == "__main__":
    main()
