"""Extract a minimal Forever recipe projection. No addon code is executed."""
import argparse
from hashlib import sha256
import json
from pathlib import Path
import re
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]
REVISION = '2026-12-15.5390b00d'
SOURCE = '84d6eb026317a4ba3fee865555365d9e5db0ac491ba2f472b97137feaebc6eba'
EXCLUSIONS = '075bae645dffb233267a03396121ac3e866d7cc28a9f55fc3456ebc5331bb07b'
DEST = ROOT / '.sources/content/foreverdb-recipes' / REVISION / 'recipes.txt'


def require(test, message):
    if not test:
        raise ValueError(message)


def project(source, exclusions, details=False):
    require(sha256(source).hexdigest() == SOURCE, 'Unreviewed ForeverDB release')
    require(sha256(exclusions).hexdigest() == EXCLUSIONS, 'Unreviewed Forever exclusion list')
    lines = source.decode('utf-8').splitlines()
    credit = lines[0]
    require(credit.startswith('-- Data: ForeverDB.net') and '1.60.1.71346' in credit, 'Missing credit/build')
    skills = json.loads((ROOT / 'tools/ForeverProfessions.json').read_text())
    # This negative check never supplies a recipe, name or reagent.
    hidden = set(map(int, re.findall(rb'\[(\d+)\]=true', exclusions)))
    require(len(hidden) == 275, 'Unexpected exclusion list')
    # Never import comparative ranks, drop sources or reagent overrides.
    # In the optional projection t names a tool, tf marks an observed
    # Forever trainer, mi suppresses an absent teaching item.
    observations, auxiliary = {}, {}
    if details:
        require(lines[6].startswith('ns.recipeInfo = {'), 'Unknown metadata layout')
        fields = re.findall(r'\[(\d+)\]=\{(.*?)(?=\},\[\d+\]=\{|\}\}\s*$)', lines[6])
        require(len(fields) == len({x for x, _ in fields}) == 2390, 'Check recipe metadata')
        for spell, body in fields:
            tool = re.search(r'(?:^|,)t="([a-zA-Z ,\x27-]+)"(?:,|$)', body)
            flags = set(re.findall(r'(?:^|,)(tf|mi)=1(?=,|$)', body))
            auxiliary[int(spell)] = [tool[1] if tool else '', 'tf' in flags, 'mi' in flags]
        require(sum(bool(v[0]) for v in auxiliary.values()) == 942, 'Tool names changed')
    table, labels = lines[3:5]
    require(table.startswith('ns.recipes = {') and labels.startswith('ns.names = {'), 'Unknown schema')
    sections = list(re.finditer(r'([A-Za-z]+|\["First Aid"\])=\{(?=\{)', table))
    recipes = {}
    product_names = {}
    total = 0
    rejected = set()
    for i, section in enumerate(sections):
        skill = skills[section[1].strip('[]"')]
        end = sections[i+1].start() if i+1 < len(sections) else len(table)
        rows = table[section.end():end-2]
        for row in json.loads('[' + rows.replace('{', '[').replace('}', ']') + ']'):
            total += 1
            require(len(row) in (13, 15), 'Unknown recipe layout')
            spell, name, materials = row[0], row[1], row[8]
            # The table omits Tinkerbox from its names. Check the exact
            # product ID for its display name only, never add the hidden craft.
            if spell == 1226206 and row[6] == 238737 and name == 'Tinkerbox':
                product_names[row[6]] = name
            if spell in hidden:
                rejected.add(spell)
                continue
            require(re.fullmatch(r'[1-9]\d*:[1-9]\d*(?:,[1-9]\d*:[1-9]\d*)*', materials), name)
            ids = sorted({int(slot.split(':')[0]) for slot in materials.split(',')})
            require(spell not in recipes, f'Ambiguous spell {spell}')
            recipes[spell] = [spell, skill, name, ids]
            if details:
                ingredients = [list(map(int, slot.split(':'))) for slot in materials.split(',')]
                require(len(ingredients) == len(ids), 'Ambiguous material amount')
                teaching = int(row[9][1:]) if re.fullmatch(r'i[1-9]\d*', row[9]) else 0
                thresholds = row[3:6] if 0 < row[3] <= row[4] <= row[5] <= 300 and (row[12] != 0 or row[2] <= row[3]) else [0, 0, 0]
                tools, trainer, absent = auxiliary.get(spell, ('', False, False))
                observations[spell] = [spell, row[6], row[2] if row[12] == 0 else 0, *thresholds,
                                       0 if absent else teaching, ingredients, tools, trainer]
    require(len(sections) == 12 and total == 2494 and rejected == hidden, 'Review input coverage')
    used = {item for _, _, _, ids in recipes.values() for item in ids}
    names = {int(item): json.loads(label)
             for item, label in re.findall(r'\[(\d+)\]=("(?:[^"\\]|\\.)*")', labels)
             if int(item) in used}
    names.update(product_names)
    require(len(names) == 533 and len(used) == 538, 'Review unnamed material IDs')
    data = dict(build=71346, recipes=sorted(recipes.values()), names=names)
    if details:
        data = dict(build=71346, entries=sorted(observations.values()))
    content = credit + '\n' + json.dumps(data, sort_keys=True, separators=(',', ':')) + '\n'
    return content.encode('utf-8')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('recipes', type=Path, help='ForeverDB 0.91.0 Data/Recipes.lua')
    parser.add_argument('professions', type=Path, help='LibProfessionDB 1.10.2 zip, Forever exclusion list only')
    parser.add_argument('--write', action='store_true', help='Write the projection instead of verifying it')
    parser.add_argument('--details', action='store_true', help='Reference quantities and craft results')
    args = parser.parse_args()
    if args.details:
        DEST = DEST.with_name('details.txt')
    with ZipFile(args.professions) as archive:
        result = project(args.recipes.read_bytes(), archive.read('ProfessionDB/Data/Forever/_core/HiddenRecipes.lua'), args.details)
    if args.write:
        DEST.parent.mkdir(parents=True, exist_ok=True)
        DEST.write_bytes(result)
    else:
        require(DEST.read_bytes() == result, 'Projection differs from reviewed source')
    print(sha256(result).hexdigest(), DEST.name)
