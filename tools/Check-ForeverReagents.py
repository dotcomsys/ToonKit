"""Compare ForeverDB.net's licensed Recipes.lua with a local Forever DBCache.bin.

Usage: python tools/Check-ForeverReagents.py Recipes.lua DBCache.bin
Use the original addon data file and _forever_/Cache/ADB/enUS/DBCache.bin.
Read-only, offline. No Lua execution, raw rows, local paths or cache exports.
The cache contains hotfixes only. Absence does not validate a recipe.
"""
import argparse
import hashlib
import json
from pathlib import Path
import re
import struct
import sys


# Data from ForeverDB.net (https://foreverdb.net), addon 0.91.0, data 2026-12-15.5390b00d
RECIPES_SHA256 = "84d6eb026317a4ba3fee865555365d9e5db0ac491ba2f472b97137feaebc6eba"
# Only the 227 SpellReagents payloads, ordered by record ID. Other tables,
# account-specific content and the cache header do not contribute to this pin.
HOTFIX_SHA256 = "233bc7c60f7c28ae572fac4e769e9131f14ca8003e2bfa6fba4de142be43e82c"
# github.com/wowdev/WoWDBDefs @ f2c4dbfc99c01a4839beedc03d64fbd4e8edc12d
# manifest.json and definitions/SpellReagents.dbd, 71427 layout FF40D202
SPELL_REAGENTS = 0xAB66C99F
HEADER = struct.Struct("<4sII32x")
ENTRY = struct.Struct("<4s7I")
REAGENTS = struct.Struct("<I8i8h8h8B")


def require(ok, message):
    if not ok:
        raise ValueError(message)


def recipes(raw):
    require(hashlib.sha256(raw).hexdigest() == RECIPES_SHA256, "Unrecognized recipe snapshot.")
    require(b"build 1.60.1.71346." in raw.splitlines()[0], "Unexpected reference build.")
    # Only ns.recipes, never ns.recipeInfo (which includes Classic comparisons).
    table = next(line for line in raw.decode().splitlines() if line.startswith("ns.recipes = "))
    index = {}
    for row in re.findall(r"\{([^{}]*)\}", table):
        fields = json.loads("[" + row + "]")
        spell = fields[0]
        pairs = [tuple(map(int, pair.split(":"))) for pair in fields[8].split(",")]
        quantities = dict(pairs)
        require(len(pairs) == len(quantities) and all(i > 0 and n > 0 for i, n in pairs),
                "Invalid reference ingredients.")
        # A shared recipe may appear under two professions.
        require(index.setdefault(spell, quantities) == quantities, "Conflicting reference recipes.")
    require(len(index) == 2493 and sum(map(len, index.values())) == 8380,
            "Incomplete reference data.")
    return index


def verify(reference, cache):
    require(len(cache) >= HEADER.size and HEADER.unpack_from(cache) == (b"XFTH", 9, 71427),
            "Expected an XFTH v9 cache from Forever build 71427.")
    pos = HEADER.size
    payloads, matched, items, pushes = {}, set(), set(), set()
    links = skipped = differing = missing = 0
    while pos < len(cache):
        require(pos + ENTRY.size <= len(cache), "Incomplete cache entry.")
        tag, _, push, _, table, record, size, status = ENTRY.unpack_from(cache, pos)
        pos += ENTRY.size
        require(tag == b"XFTH" and pos + size <= len(cache), "Invalid cache frame.")
        pos += size
        if table != SPELL_REAGENTS:
            continue
        require(status == 1 and size == REAGENTS.size and record not in payloads,
                "Unexpected hotfix action, layout or duplicate record.")
        payloads[record] = cache[pos - size:pos]
        pushes.add(push)
        spell, *slots = REAGENTS.unpack(payloads[record])
        require(spell not in matched and not any(slots[16:]),
                "Multiple variants, recraft costs or alternative sources need review.")
        amounts = {}
        for item, count in zip(slots[:8], slots[8:16]):
            # The client retains some item IDs in slots reduced to zero by a hotfix.
            if count == 0:
                skipped += int(item > 0)
                continue
            require(item > 0 and count > 0 and item not in amounts, "Unsupported reagent slot.")
            amounts[item] = count
        matched.add(spell)
        if spell not in reference:
            missing += 1
        elif amounts != reference[spell]:
            differing += 1
        else:
            links += len(amounts)
            items.update(amounts)
    require(matched, "No SpellReagents hotfixes found.")
    digest = hashlib.sha256(b"".join(payloads[k] for k in sorted(payloads))).hexdigest()
    print(f"Forever 71427 vs 71346 reference. Hotfixes {min(pushes)}-{max(pushes)}.")
    print(f"{len(matched)} spells checked, {missing} absent from reference, {differing} differing.")
    require(not missing and not differing, "Reagent discrepancies need review.")
    require(digest == HOTFIX_SHA256, "Hotfix set changed or incomplete. Review before accepting.")
    print(f"{links} ingredient links matched across {len(items)} materials. "
          f"Ignored {skipped} zero-count slots with item IDs.")
    print(f"{len(reference) - len(matched)} other spells were not checked.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("recipes", type=Path, help="Original ForeverDB.net Data/Recipes.lua")
    parser.add_argument("cache", type=Path, help="Local Forever 71427 DBCache.bin")
    args = parser.parse_args()
    try:
        verify(recipes(args.recipes.read_bytes()), args.cache.read_bytes())
    except OSError:
        sys.exit("Could not read both inputs. Check the two local file paths.")
    except ValueError as exc:
        sys.exit(str(exc))


if __name__ == "__main__":
    main()
