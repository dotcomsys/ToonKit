"""Compile numeric Forever equipment restrictions independently of acquisition."""
import csv,hashlib,json,sys
from pathlib import Path
from collections import defaultdict
root=Path(__file__).resolve().parents[1]
build='1.60.1.71427'
snapshot=root/'.sources/content'/('proficiencies-'+build+'.json')
cache=root/'.sources/research/client-71427'
manifest=root/'ToonKit/SOURCE-MANIFEST.json'
catalog=json.loads(manifest.read_text(encoding='utf-8'))
sha=lambda data:hashlib.sha256(data).hexdigest()
if '--refresh' in sys.argv:
    sources=[]
    def rows(name):
        file=cache/(name+'.csv')
        sources.append(dict(url=f'https://wago.tools/db2/{name}/csv?build={build}',sha256=sha(file.read_bytes())))
        with file.open(encoding='utf-8-sig',newline='') as f:yield from csv.DictReader(f)
    bits={r['ID']:int(r['PlayableRaceBit']) for r in rows('ChrRaces') if int(r['ID']) in (*range(1,9),95,96)}
    skills=defaultdict(list)
    for row in rows('SkillRaceClassInfo'):
        skill=row['SkillID']
        if int(skill) in (43,44,45,46,54,55,118,136,160,172,173,176,226,228,229,293,413,414,415,433,473):
            skills[skill].append([int(row[k]) for k in ('ClassMask','RaceMasks_0','RaceMasks_1','MinLevel','Availability')])
    masks={}
    for r in rows('ItemSparse'):
        if int(r['InventoryType'])==0:continue
        mask=[int(r['AllowableClass'])&1535,int(r['AllowableRace_0'])&255,int(r['AllowableRace_1'])&3]
        if mask!=[1535,255,3]:masks[r['ID']]=mask
    if not masks or len(bits)!=10 or len(skills)!=21:raise ValueError('Incomplete roster or proficiency input')
    snapshot.write_text(json.dumps(dict(build=build,sources=sources,bits=bits,skills=skills,masks=masks),separators=(',',':')),encoding='utf-8')
facts=json.loads(snapshot.read_text(encoding='utf-8'))
pin=next((x for x in catalog['sources'] if x.get('localFile')==snapshot.name),None)
digest=sha(snapshot.read_bytes())
if facts['build']!=build or pin and pin['sha256']!=digest:raise ValueError('Review changed proficiency input')
if not pin:
    catalog['sources'].append(dict(component='Equipment restrictions',localFile=snapshot.name,revision=build,
        url='https://wago.tools/db2',sha256=digest,purpose='Class, race and level masks. Table hashes in snapshot.'))
    manifest.write_text(json.dumps(catalog,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
array=lambda values:'{'+','.join(map(str,values))+'}'
lines=['local addonName, ns = ...','-- Generated from Forever '+build+' by tools/Import-Proficiencies.py.',
       'ns.Data.proficiencyBuild=71427','ns.Data.proficiencyRules={']
for skill,values in facts['skills'].items():lines.append('    ['+skill+']='+array(map(array,values))+',')
lines+=['}','ns.Data.proficiencyRaceBits='+array('['+k+']='+str(v) for k,v in facts['bits'].items()),
        'ns.Data.equipmentItemMasks={}']
groups=defaultdict(list)
for item,mask in facts['masks'].items():groups[tuple(mask)].append(item)
for mask,ids in sorted(groups.items()):
    lines+=['do','    local mask='+array(mask),'    for id in string.gmatch("'+' '.join(ids)+'","%d+") do ns.Data.equipmentItemMasks[tonumber(id)]=mask end','end']
(root/'ToonKit/Data/GearProficiencies.lua').write_text('\n'.join(lines)+'\n',encoding='utf-8')
print(len(facts['masks']),'item restrictions,',len(facts['skills']),'proficiency lines')
