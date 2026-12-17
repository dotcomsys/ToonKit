"""Promote pinned licensed Forever facts. This is an importer, not a test runner."""
from pathlib import Path
import concurrent.futures
import hashlib
import json
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
SPY = 'e0752c03d792d6824cc1e28856a555104b4d5500'
ATT = 'aba13ac25c384edf481b2b2f0c6c827bbda618f5'
LIB = '1e2c39ce436068fc730b93784947429d63735f12'
ROSTER = [
 ('ragefire-chasm','Ragefire Chasm','ragefire_chasm'),
 ('hall-of-thanes','Hall of Thanes','the_hall_of_thanes'),
 ('ruins-of-lordaeron','Ruins of Lordaeron','ruins_of_lordaeron'),
 ('the-deadmines','The Deadmines','deadmines'),
 ('wailing-caverns','Wailing Caverns','wailing_caverns'),
 ('shadowfang-keep','Shadowfang Keep','shadowfang_keep'),
 ('blackfathom-deeps','Blackfathom Deeps','blackfathom_deeps'),
 ('the-stockade','Stormwind Stockade','stormwind_stockade'),
 ('razorfen-kraul','Razorfen Kraul','razorfen_kraul'),
 ('gnomeregan','Gnomeregan','gnomeregan'),
 ('excavation-site','Excavation Site: Wetlands','excavation_site_wetlands'),
 ('dalaran','City of Dalaran','city_of_dalaran'),
 ('scarlet-monastery','Scarlet Monastery','scarlet_monastery_graveyard scarlet_monastery_library scarlet_monastery_armory scarlet_monastery_cathedral'),
 ('razorfen-downs','Razorfen Downs','razorfen_downs'),
 ('the-drowned-city','The Drowned City','the_drowned_city'),
 ('uldaman','Uldaman','uldaman'),
 ('krol-dok-stronghold',"Krol'dok Stronghold",'krol_dok_stronghold'),
 ('maraudon','Maraudon','maraudon'),
 ('zul-farrak',"Zul'Farrak",'zulfarrak'),
 ('the-temple-of-atal-hakkar','Sunken Temple','sunken_temple'),
 ('alcaz-prison','Alcaz Prison','alcaz_prison'),
 ('blackrock-depths','Blackrock Depths','blackrock_depths'),
 ('blackrock-spire','Blackrock Spire','blackrock_spire_lower blackrock_spire_upper'),
 ('dire-maul','Dire Maul','dire_maul_east dire_maul_north dire_maul_west'),
 ('blackmaw-hold','Blackmaw Hold','blackmaw_hold'),
 ('stratholme','Stratholme','stratholme'),
 ('scholomance','Scholomance','scholomance'),
 ('the-shaper-s-terrace',"Shaper's Terrace",'the_shaper_s_terrace'),
]
# Read the exact source revisions from either the checkout or its source
# companion. GitHub's recursive tree exports are not redistribution inputs.
manifest_path = ROOT / 'ToonKit/SOURCE-MANIFEST.json'
manifest = json.loads(manifest_path.read_text(encoding='utf-8-sig'))
if manifest.get('ruleset') != 'forever' or manifest.get('interface') != 16001:
    raise ValueError('Require a Forever 16001 manifest')

def emit(rel, content):
    path = ROOT / 'ToonKit' / rel
    if '--check' in sys.argv:
        if path.read_text(encoding='utf-8-sig') != content:
            raise ValueError('Runtime differs from reviewed Forever projection: '+rel)
    else:
        path.write_text(content, encoding='utf-8')
pins = {(r.get('repository'),r.get('revision'),r.get('file')):r
        for r in manifest['sources'] if r.get('repository')}

def fetch(repo, revision, path):
    pin = pins[repo, revision, path]
    rel = pin.get('localFile') or repo.split('/')[-1] + '/' + path
    root = ROOT / '.sources/content'
    for dest in (root / rel, root / '.by-sha256' / pin['sha256'] / rel):
        if not dest.is_file():
            continue
        blob = dest.read_bytes()
        if hashlib.sha256(blob).hexdigest() == pin['sha256']:
            return blob.decode('utf-8')
    raise ValueError('Missing exact source ' + rel + ' at ' + revision)

def lua(value):
    if value is None: return 'nil'
    if value is True: return 'true'
    if value is False: return 'false'
    if isinstance(value, str): return json.dumps(value, ensure_ascii=False)
    if isinstance(value, (int, float)): return str(value)
    if isinstance(value, list): return '{' + ','.join(lua(x) for x in value) + '}'
    return '{' + ','.join('[' + lua(k) + ']=' + lua(v) for k,v in value.items() if v is not None) + '}'

repo = 'Karl-HeinzSchneider/WoW-Spyglass'
paths = {file for repository, revision, file in pins if repository == repo and revision == SPY}
if len(paths) != 69:
    raise ValueError("Review the changed Spyglass journal inventory")
jobs = []
for _, _, stems in ROSTER:
    for stem in stems.split():
        for directory in ('dungeons/', 'quests/dungeons/'):
            path = '.contribute/data/' + directory + stem + '.json'
            if path in paths: jobs.append(path)
def read(path): return path, json.loads(fetch(repo, SPY, path))
with concurrent.futures.ThreadPoolExecutor(max_workers=8) as pool:
    data = dict(pool.map(read, jobs))
fetch(repo, SPY, 'LICENSE')
fetch('ATTWoWAddon/AllTheThings', ATT, 'LICENSE')
library = fetch('coffeelover1010/library-guide-forever', LIB, 'Books.lua')
fetch('coffeelover1010/library-guide-forever', LIB, 'LICENSE')
fetch('coffeelover1010/library-guide-forever', LIB, 'docs/data-sources-2026-11-08.md')
attbooks = fetch('ATTWoWAddon/AllTheThings', ATT, '.contrib/.db/forever/expansion features/library books.lua')
donations = set(int(x) for x in re.findall(r'^\s*(\d+),', attbooks.split('local allBookSourceQuests = {',1)[1].split('};',1)[0], re.M))
providers = {int(item): int(quest) for quest, item in re.findall(
    r'\bq\((\d+), \{[^\n]*\n\s*(?:qs = |provider = \{ "i", )(\d+)', attbooks)}
books = {int(i): (int(q) if q != 'false' else None) for i,q in re.findall(r'^\s*\{(\d+),(\d+|false),"', library, re.M)}
if set(providers.values()) != donations or any(books.get(item) != quest for item, quest in providers.items()):
    raise ValueError('Review library item-to-donation identity conflicts')
journals, quests = [], []
for slug, name, stems in ROSTER:
    d = dict(key=slug, slug=slug, name=name, encounters=[], maps=[], source='Spyglass Forever MIT', revision=SPY, availability='source-listed', foreverLive=True)
    qlist = dict(slug=slug, name=name, source='Spyglass Forever MIT', revision=SPY, foreverLive=True, alliance=[], horde=[])
    qseen = set()
    access = []
    for stem in stems.split():
        source = data.get('.contribute/data/dungeons/' + stem + '.json', {})
        access.append(source.get('requiredLevel'))
        minimum, maximum = source.get('minLevel'), source.get('maxLevel')
        if minimum: d['min'] = min(d.get('min',minimum),minimum)
        if maximum: d['max'] = max(d.get('max',maximum),maximum)
        d.setdefault('background', source.get('background'))
        d.setdefault('backgroundCoords', source.get('backgroundCoords'))
        # Source map is a GameMap/instance ID, not a UIMap ID.
        d.setdefault('instanceID', source.get('map'))
        if source.get('map') and not any(m['instanceID']==source['map'] and m['name']==(source.get('name') or name) for m in d['maps']):
            d['maps'].append(dict(instanceID=source['map'],name=source.get('name') or name))
        d.setdefault('zoneMap', source.get('zone'))
        point = source.get('entrance')
        if isinstance(point,list) and len(point)>=3:
            d.setdefault('entrance',dict(map=point[0],x=point[1]/100,y=point[2]/100))
        for encounter in source.get('encounters',[]):
            e = {k: encounter[k] for k in ('id','name','npc','displayID','level') if k in encounter}
            e['wing'] = source.get('name')
            e['instanceID'] = source.get('map')
            e['loot'] = [dict(id=x['item'],name=x.get('name'),sourceKnown=True,foreverLive=True,provenance='Spyglass Forever MIT '+SPY) for x in encounter.get('loot',[]) if isinstance(x,dict) and x.get('item')]
            d['encounters'].append(e)
        qsource = data.get('.contribute/data/quests/dungeons/' + stem + '.json', {})
        for q in qsource.get('quests',[]):
            if q.get('id') in qseen: continue
            qseen.add(q.get('id'))
            r = dict(id=q.get('id'),title=q.get('name'),req=q.get('requiredLevel'),level=q.get('level') or q.get('requiredLevel'),side=q.get('side','both').lower(),goal=q.get('objective'),note=q.get('description'),foreverLive=True,source='Spyglass Forever MIT',revision=SPY)
            if q.get('class'): r['class']=str(q['class']).upper()
            if q.get('classes'): r['classes']=q['classes']
            r['rewardLayoutUnknown']=True
            needs=q.get('requires')
            if needs: r['prerequisites']=needs; r['needsId']=needs[0]
            for field,target,label in [('start','startAt','from'),('turnIn','turnInAt','turnIn')]:
                p=q.get(field) or {};r[label]=p.get('npc')
                loc=p.get('location')
                if isinstance(loc,list) and len(loc)>=3:r[target]=dict(map=loc[0],x=loc[1],y=loc[2],place=p.get('description') or p.get('npc'))
                elif p.get('description'):r[target]=dict(place=p['description'])
            # Author's prose contradicts its structured pickup. Do not produce a precise pickup pin.
            if r['id']==96772:r.pop('startAt',None);r['from']=None;r['note']='Pickup source is conflicting; use native quest evidence.'
            r['choice']=[dict(id=x['item'],name=x.get('name')) for x in q.get('items',[]) if isinstance(x,dict) and x.get('item')]
            qlist[len([k for k in qlist if isinstance(k,int)])+1]=r
    d['levelsUnknown']=not d.get('min') or not d.get('max')
    d['min']=d.get('min',1);d['max']=d.get('max',60)
    # Do not apply one wing's restriction to an entire family. Retain the
    # previous planning floor for incomplete evidence, visibly labelled.
    if len(set(access)) == 1 and type(access[0]) is int and 1 <= access[0] <= 60:
        d['required']=access[0]
    else:
        d['required']=d['min']
        d['entryLevelUnknown']=True
    qlist['min']=d['min'];qlist['max']=d['max'];qlist['zone']=None
    journals.append(d);quests.append(qlist)
output='local addonName, ns = ...\n-- Pinned current Forever authored facts, MIT. Reproduce with tools/Import-LiveForever.py.\n'
output+='ns.Data.liveForever = '+lua(dict(revision='forever-live-20261117',sourceBuild=70959,journals=journals,dungeons=quests,bookQuests=books,donationQuests={q:True for q in donations}))+'\n'
emit('Data/LiveForever.lua', output)
collections=[]
quoted=r'"(?:\\.|[^"\\])*"'
pattern=r'^\s*\{(\d+),(\d+|false),('+quoted+r'),('+quoted+r'),(\d+|nil),([\d.]+|nil),([\d.]+|nil),('+quoted+r')'
for match in re.finditer(pattern,library,re.M):
    item,quest,name,zone,map_id,x,y,detail=match.groups()
    if quest=='false' or providers.get(int(item)) != int(quest): continue
    record=dict(id='library:'+item,item=int(item),quest=int(quest),name=json.loads(name),zone=json.loads(zone),detail=json.loads(detail),source='Library Guide Forever + ATT Forever MIT',foreverLive=True,availability='source-listed',locations=[])
    if map_id!='nil' and x!='nil' and y!='nil' and item!='210177':
        record.update(map=int(map_id),x=float(x)/100,y=float(y)/100)
        record['locations']=[dict(map=record['map'],x=record['x'],y=record['y'],confidence='community report')]
    if item in ('203754','208860','203755'): record['donationFaction']='Alliance'
    if item in ('208185','207972','210177'): record['donationFaction']='Horde'
    if item=='210177':record['detail']='Pickup coordinates disputed; no precise route offered.'
    if int(item) in (228132,228133,228134,228135,228136,228138,228140,228141):record['lateHandIn']=True
    collections.append(record)
emit('Data/Books.lua','local addonName, ns = ...\n-- Current pinned MIT donation identities; pickup confidence remains explicit.\nns.Data.collections = '+lua(collections)+'\n')
for repository, revision, label in [(repo,SPY,'Spyglass-Live'),('ATTWoWAddon/AllTheThings',ATT,'ATT-Library-Live'),('coffeelover1010/library-guide-forever',LIB,'LibraryGuide-Live')]:
    blob=fetch(repository,revision,'LICENSE').replace('\r\n','\n')
    emit('Licenses/'+label+'.txt', repository+'\nRevision: '+revision+'\n\n'+blob)
print('Verified' if '--check' in sys.argv else 'Generated',len(journals),'Forever journal families and',len(collections),'donation matches.')
