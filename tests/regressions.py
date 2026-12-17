"""Common requirements for the checkout and actual packaged addon."""
from pathlib import Path
import hashlib
import json

ROOT = Path(__file__).resolve().parents[1]
REQUIRED = set("""
blueprint class-prep coverage flights gear hall journey load market materials
native-items preservation production professions qol qol-ui raids routes talents
party-quests equipment wowhead material-browser journey-workflow auction-panel providers layout-187 xp-legacy saved-187
market-depth provider-claims auctions gathering acceptance-188 layout-188
""".split())


def discover():
    cases = sorted(Path('tests').glob('*.lua'))
    missing = REQUIRED.difference(case.stem for case in cases)
    if missing:
        raise RuntimeError(f"Missing mandatory regressions: {sorted(missing)}")
    return cases


def check_links(visible):
    # Keep the reviewed 1.85 baseline independent of future generator changes.
    source = ROOT / '.sources/content/foreverdb-recipes/2026-12-15.5390b00d/recipes.txt'
    data = source.read_bytes()
    if hashlib.sha256(data).hexdigest() != 'bb1e3bfc75abab91d8d7f88ef8aa4f84431912e4395302ecd462c07206bd4f05':
        raise RuntimeError('Review the crafting baseline and document coverage before replacing it')
    catalog = json.loads(data.split(b'\n', 1)[1])
    expected = {f'{spell},{line},{item}' for spell, line, _, items in catalog['recipes'] for item in items}
    notes = (ROOT / '.sources/content/toonkit-craft-notes/1.85/forever.json').read_bytes()
    if hashlib.sha256(notes).hexdigest() != 'b15dc8d7e75ca85eb65e0090557b668aae02c364a9a73bc1ead4f9aa1ad5592d':
        raise RuntimeError('Review craft note changes against the feature baseline')
    for spell, line, _, items, source in json.loads(notes)['recipes']:
        for item in items:
            key = f'{spell},{line},{item}'
            if visible[key] != source:
                raise RuntimeError(f'Lost {source} classification for {key}')
            expected.add(key)
    missing = expected.difference(visible.keys())
    if missing:
        raise RuntimeError(f'Lost {len(missing)} material links (spell,skill,item): {sorted(missing)[:12]}')
    print('Checked individual catalog links', len(expected), flush=True)
